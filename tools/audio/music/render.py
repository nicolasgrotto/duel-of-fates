import argparse
import hashlib
import json
import math
from pathlib import Path
import subprocess
import sys
import tempfile
import wave

import numpy as np

ROOT = Path(__file__).resolve().parents[3]
RATE = 44100
LAYERS = ('base', 'percussion', 'tension')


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
        output.setnchannels(1)
        output.setsampwidth(2)
        output.setframerate(RATE)
        output.writeframes(np.rint(np.clip(signal, -1, 1) * 32767).astype('<i2').tobytes())


def encode(source, target):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-fflags', '+bitexact', '-i', str(source), '-map_metadata', '-1', '-c:a', 'libvorbis', '-q:a', '3', '-flags:a', '+bitexact', str(target)], check=True)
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


def resource(track):
    name = track['id']
    lines = ['[gd_resource type="Resource" script_class="MusicData" format=3]', '', '[ext_resource type="Script" path="res://data/audio/music_data.gd" id="script"]']
    for layer in LAYERS:
        lines.append(f'[ext_resource type="AudioStream" path="res://assets/audio/music/{name}_{layer}.ogg" id="{layer}"]')
    lines.extend(['', '[resource]', 'script = ExtResource("script")'])
    lines.extend(f'{layer} = ExtResource("{layer}")' for layer in LAYERS)
    (ROOT / 'data/audio' / (name + '_music.tres')).write_text('\n'.join(lines) + '\n', encoding='utf-8')


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--track', default='all')
    parser.add_argument('--verify', action='store_true')
    args = parser.parse_args()
    catalog = json.loads(Path(__file__).with_name('compositions.json').read_text(encoding='utf-8'))
    tracks = [t for t in catalog if args.track == 'all' or t['id'] == args.track]
    assert tracks, args.track
    records = []
    for track in tracks:
        masters = ROOT / ('assets/audio/music' if track['id'] == 'test_menu' else 'art/source/audio')
        records.extend(generate(track, ROOT / 'assets/audio/music', masters))
        if track['id'] != 'test_menu':
            resource(track)
    if args.verify:
        with tempfile.TemporaryDirectory() as temp:
            repeats = []
            for track in tracks:
                repeats.extend(generate(track, Path(temp) / 'ogg', Path(temp) / 'wav'))
            assert records == repeats, 'Audio is not reproducible'
    report = ROOT / 'tools/audio/music' / ('manifest_' + args.track + '.json')
    report.write_text(json.dumps(records, indent=2) + '\n', encoding='utf-8')
    print(f'{len(records)} outputs; exact hashes verified: {args.verify}; OGG {sum(r["ogg_bytes"] for r in records)} bytes')


if __name__ == '__main__':
    main()
