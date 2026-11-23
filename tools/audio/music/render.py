import argparse
import hashlib
import json
import math
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
import wave

import numpy as np

import arena_scores
import hybrid
import mode_scores

ROOT = Path(__file__).resolve().parents[3]
RATE = 44100
LAYERS = ('base', 'percussion', 'tension')
CLIMAX_TENSION_GAIN = 10 ** (-3 / 20)
TARGET_LUFS = -20
MAX_PEAK = 0.65
MAX_TRUE_PEAK_DB = -1.2
MAX_SEAM_DELTA = 0.004
HYBRID_VORBIS_QUALITY = 2
BANK_MANIFEST = Path(__file__).with_name('vsco2ce_manifest.json')


def oscillator(frequency, seconds, brightness=0.25):
    t = np.arange(round(seconds * RATE), dtype=np.float64) / RATE
    phase = 2 * np.pi * frequency * t
    return np.sin(phase + brightness * np.sin(phase * 2))


def note(frequency, seconds, brightness=0.25):
    signal = oscillator(frequency, seconds, brightness)
    x = np.linspace(0, 1, signal.size)
    return signal * np.minimum(x * 12, 1) ** 2 * np.minimum((1 - x) * 8, 1) ** 2


def place(target, sound, start):
    begin = round(start * RATE) % len(target)
    first = min(len(sound), len(target) - begin)
    target[begin:begin + first] += sound[:first]
    remaining = sound[first:]
    target[:len(remaining)] += remaining


def frequency(semitones):
    return 73.4161919794 * 2 ** (semitones / 12)


def compose(track):
    beat = 60 / track['bpm']
    seconds = track['bars'] * 4 * beat
    count = round(seconds * RATE)
    stems = [np.zeros(count, dtype=np.float64) for _ in LAYERS]
    rng = np.random.default_rng(track['seed'])
    roots = track['roots']
    for bar in range(track['bars']):
        root = roots[bar % len(roots)]
        start = bar * 4 * beat
        for interval, gain in ((0, 0.13), (7, 0.055), (14, 0.025)):
            place(stems[0], note(frequency(root + interval), 5 * beat, 0.15) * gain, start)
        place(stems[0], note(frequency(root - 12), 3.8 * beat, 0.32) * 0.09, start)
        for index, interval in enumerate(track['motif']):
            offset = (0, 1.5, 2, 3)[index]
            place(stems[0], note(frequency(interval + 24), beat * 0.85, 0.35) * 0.028, start + offset * beat)
        for step in range(8):
            time = start + step * beat / 2
            length = round(0.28 * RATE)
            t = np.arange(length) / RATE
            kick = np.sin(2 * np.pi * (48 * t + 2.8 * (1 - np.exp(-t * 22)))) * np.exp(-t * 17)
            air = rng.normal(0, 1, length)
            air = np.convolve(air, np.ones(7) / 7, mode='same')
            pulse = (kick * (0.18 if step % 2 == 0 else 0.08) + air * 0.035 * np.exp(-t * 45))
            pulse *= np.minimum(t / 0.003, 1)
            place(stems[1], pulse, time)
            arp = note(frequency(root + (0, 7, 14, 10)[step % 4] + 24), beat * 0.43, 0.65)
            place(stems[2], arp * 0.048, time)
        place(stems[2], note(frequency(root + 26), 4.5 * beat, 0.12) * 0.035, start)
    for stem in stems:
        stem += np.roll(stem, round(beat * RATE * 0.75)) * 0.16
        stem -= stem.mean()
        seam = round(0.02 * RATE)
        stem[:seam] *= np.linspace(0, 1, seam) ** 2
        stem[-seam:] *= np.linspace(1, 0, seam) ** 2
        if not track['loop']:
            tail = round(1.2 * RATE)
            stem[-tail:] *= np.linspace(1, 0, tail) ** 2
    total_peak = np.max(np.abs(sum(stems)))
    gain = min(1, 0.65 / total_peak)
    return [stem * gain for stem in stems]


def wav(path, signal):
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), 'wb') as output:
        output.setnchannels(signal.shape[1] if signal.ndim == 2 else 1)
        output.setsampwidth(2)
        output.setframerate(RATE)
        output.writeframes(np.rint(np.clip(signal, -1, 1) * 32767).astype('<i2').tobytes())


def encode(source, target, quality=3):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-fflags', '+bitexact', '-i', str(source), '-map_metadata', '-1', '-c:a', 'libvorbis', '-q:a', str(quality), '-flags:a', '+bitexact', str(target)], check=True)
    data = bytearray(target.read_bytes())
    serial = hashlib.sha256(source.read_bytes()).digest()[:4]
    table = []
    for value in range(256):
        crc = value << 24
        for bit in range(8):
            crc = ((crc << 1) ^ (0x04c11db7 if crc & 0x80000000 else 0)) & 0xffffffff
        table.append(crc)
    offset = 0
    while offset < len(data):
        assert data[offset:offset + 4] == b'OggS'
        segments = data[offset + 26]
        size = 27 + segments + sum(data[offset + 27:offset + 27 + segments])
        data[offset + 14:offset + 18] = serial
        data[offset + 22:offset + 26] = b'\x00' * 4
        crc = 0
        for byte in data[offset:offset + size]:
            crc = ((crc << 8) ^ table[((crc >> 24) ^ byte) & 255]) & 0xffffffff
        data[offset + 22:offset + 26] = crc.to_bytes(4, 'little')
        offset += size
    target.write_bytes(data)


def decoded(path):
    result = subprocess.run(['ffmpeg', '-v', 'error', '-i', str(path), '-f', 'f32le', '-acodec', 'pcm_f32le', '-'], check=True, stdout=subprocess.PIPE)
    return np.frombuffer(result.stdout, dtype='<f4')


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def generate(track, folder, masters):
    folder.mkdir(parents=True, exist_ok=True)
    signals = compose(track)
    if track['id'] == 'test_menu':
        names = ['test_menu']
        signals = [sum(signals)]
    else:
        names = [track['id'] + '_' + layer for layer in LAYERS]
    records = []
    for name, signal in zip(names, signals):
        source = masters / (name + '.wav')
        target = folder / (name + '.ogg')
        wav(source, signal)
        encode(source, target)
        game = decoded(target)
        assert len(game) == len(signal), (name, len(game), len(signal))
        peak = float(np.max(np.abs(game)))
        seam = float(abs(game[0] - game[-1]))
        assert peak < 10 ** (-1 / 20), (name, peak)
        assert seam <= 0.004, (name, seam)
        records.append({'id': name, 'samples': len(signal), 'rate': RATE, 'loop': track['loop'], 'peak_dbfs': round(20 * math.log10(peak), 4), 'seam_delta': seam, 'ogg_bytes': target.stat().st_size, 'wav_sha256': digest(source), 'ogg_sha256': digest(target)})
    return records


def loudness(path):
    report = subprocess.run(
        ['ffmpeg', '-hide_banner', '-nostats', '-i', str(path),
         '-af', 'loudnorm=print_format=json', '-f', 'null', '-'],
        check=True, capture_output=True, text=True
    ).stderr
    metrics, _ = json.JSONDecoder().raw_decode(report[report.rfind('{'):])
    return float(metrics['input_i']), float(metrics['input_tp'])


def climax_mix(stems):
    mix = stems['base']
    if 'percussion' in stems:
        mix = mix + stems['percussion']
    if 'tension' in stems:
        mix = mix + CLIMAX_TENSION_GAIN * stems['tension']
    return mix


def mastering_gain(signal, probe, target=TARGET_LUFS):
    wav(probe, signal)
    lufs, _ = loudness(probe)
    return min(10 ** ((target - lufs) / 20), MAX_PEAK / np.max(np.abs(signal)))


def balanced_stems(stems):
    for _ in range(3):
        mix = climax_mix(stems)
        if 'climax' in stems:
            mix = mix + stems['climax']
        bands = spectral_energy(mix)
        bass = bands['120_500']
        mids = bands['500_2000']
        if bass >= 22 and 21 <= mids <= 44:
            break
        target = min(40, max(25, mids))
        middle_gain = 10 * math.log10((target * (100 - mids)) / (max(mids, 0.01) * (100 - target)))
        body_gain = max(0, 10 * math.log10(30 / max(bass, 0.01))) if bass < 22 else 0
        curve = ((0, 0), (108, 0), (132, body_gain), (470, body_gain), (515, middle_gain),
                 (940, middle_gain), (1250, middle_gain * 0.35), (1600, 0), (4000, 0))
        stems = {layer: hybrid.shape_spectrum(signal, curve, RATE).astype(np.float32)
                 for layer, signal in stems.items()}
        edge = round(0.02 * RATE)
        fade = np.linspace(0, 1, edge, dtype=np.float32)[:, None]
        for signal in stems.values():
            signal[:edge] *= fade
            signal[-edge:] *= fade[::-1]
    return stems


def generate_hybrid(track, folder, masters, bank):
    folder.mkdir(parents=True, exist_ok=True)
    masters.mkdir(parents=True, exist_ok=True)
    approved = json.loads(BANK_MANIFEST.read_text(encoding='utf-8'))['files']
    layers = track.get('layers', LAYERS)
    hybrid.checked_inputs(track, bank, layers, approved)
    stems = hybrid.compose(track, bank, layers, masters, RATE, note)
    if track.get('band_limits'):
        stems = balanced_stems(stems)

    with tempfile.TemporaryDirectory() as temporary:
        probe = Path(temporary) / 'mix.wav'
        mix = climax_mix(stems)
        if track.get('band_limits') and 'climax' in stems:
            mix = mix + stems['climax']
        gain = mastering_gain(mix, probe)
        if 'climax' in stems:
            gain = min(gain, MAX_PEAK / np.max(np.abs(climax_mix(stems) + stems['climax'])))
        return export_hybrid(track, folder, masters, stems, gain, probe)


def export_hybrid(track, folder, masters, stems, gain, probe):
    records = []
    rendered = {}
    for layer in stems:
        signal = stems[layer] * gain
        name = f'{track["id"]}_{layer}'
        source = masters / f'{name}.wav'
        target = folder / f'{name}.ogg'
        wav(source, signal)
        encode(source, target, track.get('vorbis_quality', HYBRID_VORBIS_QUALITY))
        game = decoded(target).reshape(-1, signal.shape[1])
        peak = float(np.max(np.abs(game)))
        seam = float(np.max(np.abs(game[0] - game[-1])))
        if game.shape != signal.shape or not 0 < peak < 10 ** (-1 / 20) or seam > MAX_SEAM_DELTA:
            raise ValueError(f'{name}: wrong duration, excessive peak or loop discontinuity')
        rendered[layer] = game
        records.append({
            'id': name, 'samples': len(game), 'channels': game.shape[1], 'rate': RATE,
            'loop': track['loop'], 'peak_dbfs': round(20 * math.log10(peak), 4),
            'seam_delta': seam, 'ogg_bytes': target.stat().st_size,
            'midi_sha256': digest(masters / f'{name}.mid'), 'wav_sha256': digest(source),
            'ogg_sha256': digest(target)
        })

    mix = climax_mix(rendered)
    mix_seam = float(np.max(np.abs(mix[0] - mix[-1])))
    if mix_seam > MAX_SEAM_DELTA:
        raise ValueError(f'Mix loop discontinuity: {mix_seam}')
    preview = masters / f'{track["id"]}_mix.wav'
    wav(preview, mix)
    lufs, true_peak = loudness(preview)
    if not TARGET_LUFS - 2 <= lufs <= TARGET_LUFS + 2 or true_peak >= MAX_TRUE_PEAK_DB:
        raise ValueError(f'{preview.name}: {lufs} LUFS, {true_peak} dBTP')
    records.append({'id': preview.stem, 'samples': len(mix), 'channels': mix.shape[1],
                    'rate': RATE, 'lufs': lufs, 'peak_dbtp': true_peak, 'seam_delta': mix_seam,
                    'wav_sha256': digest(preview)})

    if track.get('measure_bands'):
        records[-1]['energy_bands_pct'] = spectral_energy(mix)
        if 'climax' in rendered:
            final = mix + rendered['climax']
            climax_preview = masters / f'{track["id"]}_climax_mix.wav'
            wav(climax_preview, final)
            final_lufs, final_peak = loudness(climax_preview)
            if not TARGET_LUFS - 2 <= final_lufs <= TARGET_LUFS + 2 or final_peak >= MAX_TRUE_PEAK_DB:
                raise ValueError(f'{climax_preview.name}: {final_lufs} LUFS, {final_peak} dBTP')
            records.append({'id': climax_preview.stem, 'samples': len(final), 'channels': 2,
                            'rate': RATE, 'lufs': final_lufs, 'peak_dbtp': final_peak,
                            'seam_delta': float(np.max(np.abs(final[0] - final[-1]))),
                            'wav_sha256': digest(climax_preview), 'energy_bands_pct': spectral_energy(final)})
        if sum(record.get('ogg_bytes', 0) for record in records) >= 2 * 1024 ** 2:
            raise ValueError(f'{track["id"]}: exceeds 2 MiB compressed')
    if limits := track.get('band_limits'):
        for record in records:
            if bands := record.get('energy_bands_pct'):
                for band, (low, high) in limits.items():
                    if not low <= bands[band] <= high:
                        raise ValueError(f'{record["id"]}: {band} Hz energy {bands[band]}% outside [{low}, {high}]')
                if record['seam_delta'] > MAX_SEAM_DELTA:
                    raise ValueError(f'{record["id"]}: excessive mix seam delta')
        if abs(records[-1]['lufs'] - TARGET_LUFS) > 0.2:
            raise ValueError(f'{track["id"]}: maximum intensity deviates from target loudness')

    if 'comparison' in track:
        legacy = {}
        for layer in LAYERS:
            source = ROOT / 'assets/audio/music' / f'{track["comparison"]}_{layer}.ogg'
            legacy[layer] = np.resize(decoded(source), len(mix))[:, None]
        signal = np.repeat(climax_mix(legacy), 2, axis=1)
        comparison = masters / f'{track["id"]}_comparison.wav'
        wav(comparison, signal * mastering_gain(signal, probe, target=lufs))
        lufs, true_peak = loudness(comparison)
        records.append({'id': comparison.stem, 'samples': len(signal), 'channels': 2,
                        'rate': RATE, 'lufs': lufs, 'peak_dbtp': true_peak,
                        'wav_sha256': digest(comparison)})
    return records


def spectral_energy(signal):
    size = 8192
    windows = np.lib.stride_tricks.sliding_window_view(signal, size, axis=0)[::size // 2]
    taper = np.hanning(size)
    power = np.zeros(size // 2 + 1)
    for start in range(0, len(windows), 64):
        spectra = np.fft.rfft(windows[start:start + 64] * taper, axis=-1)
        power += np.sum(np.abs(spectra) ** 2, axis=(0, 1))
    frequency = np.fft.rfftfreq(size, 1 / RATE)
    bands = [('lt_120', 0, 120), ('120_500', 120, 500), ('500_2000', 500, 2000),
             ('2000_6000', 2000, 6000), ('gte_6000', 6000, np.inf)]
    return {name: round(100 * float(power[(frequency >= low) & (frequency < high)].sum() / power.sum()), 4)
            for name, low, high in bands}


def publish_hybrid(track, folder, masters, bank, verify):
    with tempfile.TemporaryDirectory(prefix='dof-hybrid-') as staging:
        stage = Path(staging)
        records = generate_hybrid(track, stage / 'ogg', stage / 'masters', bank)
        if verify:
            repeat = generate_hybrid(track, stage / 'repeat_ogg', stage / 'repeat_masters', bank)
            if repeat != records:
                raise ValueError('Hybrid audio is not reproducible')
        for source, destination in ((stage / 'ogg', folder), (stage / 'masters', masters)):
            destination.mkdir(parents=True, exist_ok=True)
            for path in sorted(source.iterdir()):
                if track.get('measure_bands') and path.suffix == '.wav' and not path.stem.endswith('_mix'):
                    continue
                target = destination / path.name
                if not target.is_file() or digest(target) != digest(path):
                    with tempfile.NamedTemporaryFile(dir=destination, suffix='.tmp', delete=False) as handle:
                        temporary = Path(handle.name)
                    try:
                        shutil.copyfile(path, temporary)
                        temporary.replace(target)
                    finally:
                        temporary.unlink(missing_ok=True)
    return records


def resource(track):
    name = track['id']
    lines = ['[gd_resource type="Resource" script_class="MusicData" format=3]', '', '[ext_resource type="Script" path="res://data/audio/music_data.gd" id="script"]']
    for layer in track.get('layers', LAYERS):
        lines.append(f'[ext_resource type="AudioStream" path="res://assets/audio/music/{name}_{layer}.ogg" id="{layer}"]')
    lines.extend(['', '[resource]', 'script = ExtResource("script")'])
    lines.extend(f'{layer} = ExtResource("{layer}")' for layer in LAYERS if layer in track.get('layers', LAYERS))
    if track.get('measure_bands'):
        lines.append('pitch = 1.0')
    if 'climax' in track.get('layers', ()):
        lines.append('metadata/climax = ExtResource("climax")')
    (ROOT / 'data/audio' / (name + '_music.tres')).write_text('\n'.join(lines) + '\n', encoding='utf-8', newline='\n')


def lot_report(tracks, records):
    indexed = {record['id']: record for record in records}
    output = []
    for track in tracks:
        name = track['id']
        stems = [indexed[f'{name}_{layer}'] | {'layer': layer} for layer in track['layers']]
        previews = [indexed[f'{name}_mix']]
        if 'climax' in track['layers']:
            previews.append(indexed[f'{name}_climax_mix'])
        entry = {'id': name, 'bpm': track['bpm'], 'tonic_midi': track['tonic'],
                 'seconds': round(stems[0]['samples'] / RATE, 4),
                 'ogg_bytes': sum(stem['ogg_bytes'] for stem in stems),
                 'stems': stems, 'previews': previews}
        if 'panel_seconds' in track:
            entry['panel_seconds'] = track['panel_seconds']
        if 'band_limits' in track:
            entry['band_limits_pct'] = track['band_limits']
        output.append(entry)
    return {'sample_rate_hz': RATE, 'ogg_bytes': sum(track['ogg_bytes'] for track in output),
            'tracks': output}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--track', default='all')
    parser.add_argument('--verify', action='store_true')
    parser.add_argument('--output', type=Path, help='render into a fresh folder without changing project assets')
    default_bank = ROOT / 'art/source/audio/samples/vsco2ce-1.1.0'
    parser.add_argument('--samples', type=Path, default=default_bank)
    args = parser.parse_args()
    catalog = json.loads(Path(__file__).with_name('compositions.json').read_text(encoding='utf-8'))
    lots = arena_scores.lots() | mode_scores.lots()
    catalog.extend(track for lot in lots.values() for track in lot)
    tracks = lots.get(args.track, [t for t in catalog
                                 if (args.track == 'all' and 'sections' not in t) or t['id'] == args.track])
    if not tracks:
        parser.error(f'unknown track: {args.track}')
    if args.output:
        args.output.mkdir(parents=True)
    output_audio = args.output / 'ogg' if args.output else ROOT / 'assets/audio/music'
    records = []
    for track in tracks:
        masters = ROOT / ('assets/audio/music' if track['id'] == 'test_menu' else 'art/source/audio')
        if args.output:
            masters = args.output / 'masters'
        if 'sections' in track:
            records.extend(publish_hybrid(track, output_audio, masters, args.samples, args.verify))
        else:
            records.extend(generate(track, output_audio, masters))
        if track['id'] != 'test_menu' and not args.output:
            resource(track)
    if args.verify and all('sections' not in track for track in tracks):
        with tempfile.TemporaryDirectory() as temp:
            repeats = []
            for track in tracks:
                repeats.extend(generate(track, Path(temp) / 'ogg', Path(temp) / 'wav'))
            assert records == repeats, 'Audio is not reproducible'
    report = (args.output or Path(__file__).parent) / ('manifest_' + args.track + '.json')
    payload = lot_report(tracks, records) if args.track in lots else records
    report.write_text(json.dumps(payload, indent=2) + '\n', encoding='utf-8')
    print(f'{len(records)} outputs; exact hashes verified: {args.verify}; OGG {sum(r.get("ogg_bytes", 0) for r in records)} bytes')


if __name__ == '__main__':
    main()
