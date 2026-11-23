from collections import Counter
from dataclasses import dataclass
from functools import lru_cache
import hashlib
from pathlib import Path
import re
import struct
import subprocess

import numpy as np


TICKS_PER_BEAT = 480


@dataclass(frozen=True)
class Note:
    start: int
    end: int
    channel: int
    key: int
    velocity: int


def score(track, stem):
    parts = [name for name, part in track['instruments'].items() if part['stem'] == stem]
    if not 1 <= len(parts) <= 16:
        raise ValueError(f'{stem}: expected 1 to 16 instruments')
    notes = []
    bar = 0
    for section in track['sections']:
        for index in range(section['bars']):
            root = track['tonic'] + section['roots'][index % len(section['roots'])]
            for channel, part in enumerate(parts):
                patterns = section['parts'].get(part, [[]])
                for beat, interval, duration, velocity in patterns[index % len(patterns)]:
                    start = round((bar * 4 + beat) * TICKS_PER_BEAT)
                    length = round(duration * TICKS_PER_BEAT)
                    key = root + interval
                    if beat < 0 or beat >= 4 or length <= 0 or not 0 <= key <= 127 or not 1 <= velocity <= 127:
                        raise ValueError(f'{section["name"]}, bar {bar + 1}, {part}: invalid note')
                    notes.append(Note(start, start + length, channel, key, velocity))
            bar += 1
    end = bar * 4 * TICKS_PER_BEAT
    if 'duration_seconds' in track:
        tempo = round(60_000_000 / track['bpm'])
        end = round(track['duration_seconds'] * 1_000_000 * TICKS_PER_BEAT / tempo)
    if any(note.end > end for note in notes):
        raise ValueError(f'{stem}: note extends past the end of the loop')
    return parts, notes, end


def vlq(number):
    groups = [number & 127]
    while number >= 128:
        number >>= 7
        groups.append((number & 127) | 128)
    return bytes(reversed(groups))


def write_midi(path, bpm, programs, notes, end):
    tempo = round(60_000_000 / bpm)
    timeline = [(0, b'\xff\x51\x03' + tempo.to_bytes(3, 'big'))]
    timeline.extend((0, bytes((0xc0 | channel, program))) for channel, program in enumerate(programs))
    timeline.sort(key=lambda event: event[0])
    events = [(note.start, bytes((0x90 | note.channel, note.key, note.velocity))) for note in notes]
    events.extend((note.end, bytes((0x80 | note.channel, note.key, 0))) for note in notes)
    timeline += sorted(events)
    timeline.append((end, b'\xff\x2f\x00'))
    data = bytearray()
    previous = 0
    for tick, message in timeline:
        data.extend(vlq(tick - previous) + message)
        previous = tick
    header = struct.pack('>4sIHHH4sI', b'MThd', 6, 0, 1, TICKS_PER_BEAT, b'MTrk', len(data))
    path.write_bytes(header + data)


def read_midi(path):
    data = path.read_bytes()
    header, size, format_id, tracks, division, chunk, length = struct.unpack_from('>4sIHHH4sI', data)
    if (header, size, format_id, tracks, division, chunk, length) != (b'MThd', 6, 0, 1, TICKS_PER_BEAT, b'MTrk', len(data) - 22):
        raise ValueError(f'{path.name}: invalid MIDI header')
    values = iter(data[22:])

    def read_vlq():
        result = 0
        for byte in values:
            result = (result << 7) | (byte & 127)
            if byte < 128:
                return result
        raise ValueError('Truncated MIDI delta or size')

    tick = 0
    tempo = 0
    active = {}
    notes = []
    while True:
        tick += read_vlq()
        status = next(values)
        if status == 255:
            event = next(values)
            payload = bytes(next(values) for _ in range(read_vlq()))
            if event == 0x51 and tick == 0:
                tempo = int.from_bytes(payload, 'big')
            elif event == 0x2f and tempo > 0 and not active:
                return sorted(notes, key=lambda note: (note.start, note.channel, note.key)), tick, tempo
            else:
                raise ValueError(f'{path.name}: unsupported MIDI meta event {event}')
        elif status & 0xf0 == 0xc0:
            next(values)
        else:
            address = (status & 15, next(values))
            velocity = next(values)
            if status & 0xf0 == 0x90 and velocity:
                if address in active:
                    raise ValueError(f'{path.name}: overlapping MIDI note {address} at {tick}')
                active[address] = (tick, velocity)
            elif status & 0xf0 in (0x80, 0x90):
                start, intensity = active.pop(address)
                notes.append(Note(start, tick, *address, intensity))
            else:
                raise ValueError(f'{path.name}: unsupported MIDI status {status}')


def read_patch(path):
    source = re.sub(r'//[^\n]*', '', path.read_text(encoding='utf-8-sig'))
    sections = re.split(r'<(\w+)>', source)
    control, global_fields, group = {}, {}, {}
    regions = []
    for header, text in zip(sections[1::2], sections[2::2]):
        fields = {key: value.strip() for key, value in re.findall(r'(\w+)=([^\n]+)', text)}
        if header == 'control':
            control = fields
        elif header == 'global':
            global_fields = fields
        elif header == 'group':
            group = fields
        elif header == 'region':
            region = global_fields | group | fields
            relative = control.get('default_path', '') + region['sample']
            region['sample'] = Path(relative.replace('\\', '/')).as_posix()
            regions.append(region)
        else:
            raise ValueError(f'{path.name}: unsupported SFZ header {header}')
    if not regions:
        raise ValueError(f'{path.name}: no SFZ regions')
    return regions


def instruments(bank, configs):
    return {name: read_patch(bank / part['sfz']) for name, part in configs.items() if 'sfz' in part}


def region_for(regions, key, velocity, hit):
    for region in regions:
        if not int(region.get('lokey', 0)) <= key <= int(region.get('hikey', 127)):
            continue
        if not int(region.get('lovel', 0)) <= velocity <= int(region.get('hivel', 127)):
            continue
        if hit % int(region.get('seq_length', 1)) + 1 == int(region.get('seq_position', 1)):
            return region
    raise ValueError(f'No SFZ region for note {key}, velocity {velocity}, hit {hit}')


def sample_paths(track, bank, layers):
    patches = instruments(bank, track['instruments'])
    paths = {'LICENSE'} | {config['sfz'] for config in track['instruments'].values() if 'sfz' in config}
    for layer in layers:
        parts, notes, _ = score(track, layer)
        hits = Counter()
        for note in sorted(notes, key=lambda note: (note.start, note.channel, note.key)):
            part = parts[note.channel]
            if part in patches:
                paths.add(region_for(patches[part], note.key, note.velocity, hits[part])['sample'])
                hits[part] += 1
    return sorted(paths)


def checked_inputs(track, bank, layers, approved):
    for name in sample_paths(track, bank, layers):
        path = bank / name
        if name not in approved or not path.is_file():
            raise ValueError(f'Missing approved SFZ input {name}; see the production brief')
        if hashlib.sha256(path.read_bytes()).hexdigest() != approved[name]:
            raise ValueError(f'SFZ input hash differs: {name}')


def synth_signal(kind, key, seconds, rng, rate, note):
    frequency = 440 * 2 ** ((key - 69) / 12)
    if kind == 'motor':
        signal = note(frequency, seconds, 0.24)
        return 0.72 * signal + 0.28 * note(frequency * 2, seconds, 0.43)
    if kind == 'lead':
        return 0.72 * note(frequency, seconds, 0.46) + 0.28 * note(frequency * 2.001, seconds, 0.2)
    if kind == 'air':
        return sum(weight * note(frequency * partial, seconds, 0.05)
                   for partial, weight in ((1, 0.14), (2, 0.5), (3, 0.29), (5, 0.07)))
    if kind in ('glass', 'bell', 'pluck'):
        partials = {
            'glass': ((1, 0.54), (2.01, 0.25), (3.98, 0.15), (8.11, 0.06)),
            'bell': ((1, 0.54), (2.71, 0.24), (5.43, 0.13), (9.0, 0.09)),
            'pluck': ((1, 0.69), (2, 0.15), (3, 0.1), (7, 0.06)),
        }
        time = np.arange(round(seconds * rate)) / rate
        sound = sum(weight * np.sin(2 * np.pi * frequency * partial * time)
                    * np.exp(-time * (2 + partial)) for partial, weight in partials[kind])
        return sound * np.clip(time / 0.008, 0, 1) * np.clip((seconds - time) / 0.035, 0, 1)
    if kind != 'impact':
        raise ValueError(f'Unknown synth voice: {kind}')
    t = np.arange(round(seconds * rate)) / rate
    body = np.sin(2 * np.pi * (frequency * t + 2 * (1 - np.exp(-t * 22)))) * np.exp(-t * 12)
    noise = rng.normal(0, 1, t.size)
    metal = (np.sin(2 * np.pi * frequency * 17.2 * t) * 0.16 + noise * 0.18) * np.exp(-t * 32)
    return (body * 0.72 + metal) * np.minimum(t / 0.004, 1) * np.minimum(1, (seconds - t) / 0.015)


def sample_signal(audio, region, note, seconds, rate):
    ratio = 2 ** ((note.key - int(region.get('pitch_keycenter', 60))) / 12)
    attack = float(region.get('ampeg_attack', 0))
    release = float(region.get('ampeg_release', 0))
    count = min(round((seconds + release) * rate), int((len(audio) - 1) / ratio) + 1)
    positions = np.arange(count) * ratio
    left = positions.astype(int)
    right = np.minimum(left + 1, len(audio) - 1)
    fraction = (positions - left)[:, None]
    signal = audio[left] * (1 - fraction) + audio[right] * fraction
    t = np.arange(count) / rate
    envelope = np.minimum(t / max(attack, 0.002), 1)
    envelope *= np.clip(1 - (t - seconds) / max(release, 0.002), 0, 1) ** 2
    envelope *= np.minimum(1, (count - 1 - np.arange(count)) / max(1, round(rate * 0.008)))
    return signal * envelope[:, None] * 10 ** (float(region.get('volume', 0)) / 20)


def shape_spectrum(signal, curve, rate):
    size = 1 << (len(signal) - 1).bit_length()
    frequencies = np.fft.rfftfreq(size, 1 / rate)
    breakpoints, gain_db = np.asarray(curve).T
    gain = 10 ** (np.interp(frequencies, breakpoints, gain_db) / 20)
    spectrum = np.fft.rfft(signal, n=size, axis=0)
    return np.fft.irfft(spectrum * gain[:, None], n=size, axis=0)[:len(signal)]


def compose(track, bank, layers, midi_folder, rate, synth_note):
    if track['loop'] not in (True, False) or not 60 <= track['bpm'] <= 120:
        raise ValueError('Invalid hybrid tempo or loop flag')
    configs = track['instruments']
    patches = instruments(bank, configs)
    stems = {}
    rng = np.random.default_rng(track['seed'])

    @lru_cache(maxsize=32)
    def sample(name):
        data = subprocess.run(['ffmpeg', '-v', 'error', '-i', str(bank / name), '-ar', str(rate),
                               '-ac', '2', '-f', 'f32le', '-'], check=True, stdout=subprocess.PIPE).stdout
        return np.frombuffer(data, dtype='<f4').reshape(-1, 2)

    for layer in layers:
        parts, notes, end = score(track, layer)
        midi = midi_folder / f'{track["id"]}_{layer}.mid'
        write_midi(midi, track['bpm'], [configs[part]['program'] for part in parts], notes, end)
        notes, end, tempo = read_midi(midi)
        seconds_per_tick = tempo / 1_000_000 / TICKS_PER_BEAT
        count = round(track.get('duration_seconds', end * seconds_per_tick) * rate)
        channels = 2 if layer == 'base' else 1
        stem = np.zeros((count, channels), dtype=np.float32)
        hits = Counter()
        for note in notes:
            part = parts[note.channel]
            config = configs[part]
            seconds = (note.end - note.start) * seconds_per_tick
            if part in patches:
                region = region_for(patches[part], note.key, note.velocity, hits[part])
                signal = sample_signal(sample(region['sample']), region, note, seconds, rate)
            else:
                signal = synth_signal(config['synth'], note.key, seconds, rng, rate, synth_note)[:, None]
            hits[part] += 1
            if 'eq' in config:
                signal = shape_spectrum(signal, config['eq'], rate)
            gain = config['gain'] * (note.velocity / 127) ** 1.25
            if channels == 1:
                signal = signal.mean(axis=1, keepdims=True)
            else:
                pan = config.get('pan', 0)
                gain = gain * np.sqrt([1 - pan, 1 + pan])
            signal = signal * gain
            start = round(note.start * seconds_per_tick * rate)
            split = min(len(signal), count - start)
            stem[start:start + split] += signal[:split]
            if track['loop'] and split < len(signal):
                stem[:len(signal) - split] += signal[split:]
        if layer in ('base', 'tension') and track['loop']:
            delay = round(0.75 * seconds_per_tick * TICKS_PER_BEAT * rate)
            stem += np.roll(stem, delay, axis=0) * 0.12
        stem -= stem.mean(axis=0)
        seam = round(0.02 * rate)
        stem[:seam] *= np.linspace(0, 1, seam, dtype=np.float32)[:, None] ** 2
        fade = seam if track['loop'] else round(1.2 * rate)
        stem[-fade:] *= np.linspace(1, 0, fade, dtype=np.float32)[:, None] ** 2
        stems[layer] = stem
    return stems
