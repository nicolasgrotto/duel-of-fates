from collections import defaultdict
from pathlib import Path
import re
import sys
import subprocess
import numpy as np
import json
sys.path.insert(0,'tools/audio/music')
from render import RATE, digest, loudness, wav

def stereo(path):
    data = subprocess.run(['ffmpeg', '-v', 'error', '-i', str(path), '-vn',
                           '-ar', str(RATE), '-ac', '2', '-f', 'f32le', '-'],
                          check=True, stdout=subprocess.PIPE).stdout
    return np.frombuffer(data, dtype='<f4').reshape(-1, 2)

def energy(audio, start, duration, bands):
    first = max(0, round(start * RATE))
    samples = audio[first:first + round(duration * RATE)]
    power = np.sum(np.abs(np.fft.rfft(samples * np.hanning(len(samples))[:, None], axis=0)) ** 2, axis=1)
    frequency = np.fft.rfftfreq(len(samples), 1 / RATE)
    return sum(power[(frequency >= lo) & (frequency < hi)].sum() for lo, hi in bands)

def margin(effect, music, start, duration, bands):
    return 10 * np.log10(energy(effect, start, duration, bands) / max(1e-16, energy(music, start, duration, bands)))

def summary(values):
    return {'windows': len(values), 'min_db': round(float(np.min(values)), 2),
            'p10_db': round(float(np.percentile(values, 10)), 2),
            'median_db': round(float(np.median(values)), 2)}

def mix(capture, preview, output=None):
    log = (capture / 'capture.log').read_bytes().replace(b'\x00', b'').decode('utf-8', errors='replace')
    music_db = float(re.search(r'AT95_MUSIC_DB ([\d.-]+)', log)[1])
    arena = re.search(r'AT95_ARENA (\S+)', log)[1]
    if arena != 'res://data/arenas/refinery_platform.tres':
        raise ValueError(f'Unexpected arena: {arena}')
    sfx = stereo(capture / 'duel.avi')
    blades = stereo(capture / 'blades.wav') * 10 ** (-3 / 20)
    music = stereo(preview)[:len(sfx)] * 10 ** (music_db / 20)
    combined = sfx + music
    events = [(float(time), label) for time, label in re.findall(r'AT95_EVENT ([\d.]+) (\w+)', log)
              if float(time) + 0.27 < len(music) / RATE]
    transients = defaultdict(list)
    for time, label in events:
        source = blades if label == 'swing' else sfx
        level = margin(source, music, time - 0.02, 0.18, ((500, 6000),))
        transients[label].append(level)
    quiet = [float(start) for start in np.arange(2, len(blades) / RATE - 0.5, 0.5)
             if not any(start - 0.6 < time < start + 0.6 for time, _ in events)
             and 0.00009 < np.mean(blades[round(start * RATE):round((start + 0.5) * RATE)] ** 2) < 0.0004]
    hum = {'70_90': summary([margin(blades, music, t, 0.5, ((70, 90),)) for t in quiet]),
           '140_175': summary([margin(blades, music, t, 0.5, ((140, 175),)) for t in quiet])}
    report = {'arena': arena, 'seed': 9501, 'seconds': round(len(sfx) / RATE, 4),
              'music_bus_db': music_db, 'blade_bus_db': -3.0,
              'impact_band_hz': [500, 6000], 'events': {label: summary(v) for label, v in sorted(transients.items())},
              'hum_band_margins': hum, 'mix_sample_peak_dbfs': float(20 * np.log10(np.max(np.abs(combined))))}
    if output is not None:
        output.mkdir(parents=True, exist_ok=True)
        wav(output / 'refinery_duel_sfx.wav', sfx)
        wav(output / 'refinery_duel_mix.wav', combined)
        report['mix_lufs'], report['mix_peak_dbtp'] = loudness(output / 'refinery_duel_mix.wav')
        report['wav_sha256'] = {p.name: digest(p) for p in sorted(output.glob('refinery_duel_*.wav'))}
    print(json.dumps(report, indent=2))

if __name__ == '__main__':
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument('capture', type=Path)
    parser.add_argument('music', type=Path)
    parser.add_argument('output', type=Path, nargs='?')
    args = parser.parse_args()
    mix(args.capture, args.music, args.output)
