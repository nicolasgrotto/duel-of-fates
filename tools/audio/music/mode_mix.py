import argparse
from collections import defaultdict
from functools import lru_cache
import json
from pathlib import Path
import re

import numpy as np

from duel_mix import margin, stereo, summary
from render import RATE, ROOT, digest, loudness, wav


DEFAULT_MUSIC_DB = -9.94
TRANSIENTS = ((500, 6000),)
MACHINE = ((60, 250),)
ALARM = ((300, 3000),)
HUM = ((70, 90),)
FIXTURES = {
    'infiltration': (
        ('step', -24.0, (1.0, 1.45, 2.0), 0.14, TRANSIENTS),
        ('suspicion', -6.0, (3.5, 5.2), 0.19, ALARM),
        ('bolt_shot', -6.0, (6.3, 10.4, 13.3), 0.14, TRANSIENTS),
        ('bolt_deflect', -6.0, (6.53, 10.62, 13.51), 0.14, TRANSIENTS),
        ('alarm', -18.0, tuple(np.arange(8.0, 15.0, 1.0)), 0.50, ALARM),
    ),
    'incursion': (
        ('suspicion', -8.0, (1.1, 5.2, 10.2), 0.18, ALARM),
        ('bolt_shot', -6.0, (2.5, 2.75, 5.8, 10.8, 11.7), 0.14, TRANSIENTS),
        ('bolt_hit', -6.0, (2.8, 6.2, 11.05, 11.9), 0.17, TRANSIENTS),
        ('bolt_deflect', -6.0, (4.0, 7.8, 12.2), 0.14, TRANSIENTS),
        ('hit_heavy', -6.0, (6.8, 13.4), 0.22, TRANSIENTS),
    ),
    'space': (
        ('space/engine', -43.0, tuple(np.arange(0.0, 15.0, 1.0)), 0.50, MACHINE),
        ('space/shot', -9.0, (2.0, 2.3, 4.81, 7.1, 11.5), 0.11, TRANSIENTS),
        ('space/charge', -9.0, (3.6, 6.8, 10.7), 0.24, ALARM),
        ('space/shield', -9.0, (4.4, 7.85, 8.4), 0.18, TRANSIENTS),
        ('space/hull', -9.0, (5.1, 9.25), 0.19, TRANSIENTS),
        ('space/boost', -9.0, (5.6, 11.0), 0.23, TRANSIENTS),
        ('space/explosion', -9.0, (12.6, 14.0), 0.35, TRANSIENTS),
    ),
    'hunt': (
        ('blade_hum', -17.0, tuple(np.arange(0.0, 15.0, 1.0)), 0.50, HUM),
        ('swing_heavy', -3.0, (2.15, 5.0, 9.2, 13.05), 0.17, TRANSIENTS),
        ('block', 0.0, (2.37, 5.2, 9.4), 0.17, TRANSIENTS),
        ('power_thunder', -3.0, (6.65, 11.1), 0.29, TRANSIENTS),
        ('hit_heavy', 0.0, (3.1, 8.4, 13.3), 0.22, TRANSIENTS),
    ),
    'side': (
        ('jump', 0.0, (1.0, 2.1, 8.6), 0.17, TRANSIENTS),
        ('land', 0.0, (1.65, 2.9, 9.1), 0.20, TRANSIENTS),
        ('bolt_shot', -6.0, (4.3, 6.0, 10.35), 0.14, TRANSIENTS),
        ('block', 0.0, (4.5, 6.2, 10.54), 0.18, TRANSIENTS),
        ('swing_light', -3.0, (5.1, 7.0, 11.0), 0.16, TRANSIENTS),
        ('hit_light', 0.0, (5.28, 7.21, 11.19), 0.18, TRANSIENTS),
        ('power_repulse', -3.0, (8.0, 13.0), 0.30, TRANSIENTS),
    ),
    'sting': (('hit_heavy', -3.0, (0.85, 1.72), 0.22, TRANSIENTS),),
    'saga': (
        ('ui_move', -4.0, (1.2, 3.1, 5.4, 10.9), 0.12, TRANSIENTS),
        ('ui_confirm', -4.0, (2.2, 6.0, 12.3), 0.14, TRANSIENTS),
        ('ui_back', -4.0, (13.4,), 0.14, TRANSIENTS),
    ),
    'saga_scene': (
        ('ui_confirm', -4.0, (4.35, 8.55, 13.8), 0.14, TRANSIENTS),
        ('ui_back', -4.0, (14.1,), 0.14, TRANSIENTS),
    ),
}


def fixture_name(track):
    if track == 'side_boss_sting':
        return 'sting'
    if track.startswith('side_'):
        return 'side'
    if track.startswith('mode_'):
        return track.removeprefix('mode_')
    if track.startswith(('saga_intro_', 'saga_epilogue_')):
        return 'saga_scene'
    return 'saga'


@lru_cache(maxsize=1)
def bank():
    contents = (ROOT / 'data/audio/sound_bank.tres').read_text(encoding='utf-8')
    files = dict((identifier, file) for file, identifier in re.findall(r'path="res://([^"]+\.wav)" id="([^"]+)"', contents))
    names = dict(re.findall(r'&"([^"]+)": ExtResource\("([^"]+)"\)', contents))
    return {name: files[identifier] for name, identifier in names.items() if identifier in files}


@lru_cache(maxsize=32)
def source(name):
    if name.startswith('space/'):
        path = f'assets/audio/{name}.wav'
    elif name in ('suspicion', 'alarm'):
        path = f'assets/audio/infiltration/{name}.wav'
    else:
        path = bank()[name]
    return path, stereo(ROOT / path)


def envelope(audio):
    fade = min(round(0.045 * RATE), len(audio) // 4)
    audio[:fade] *= np.linspace(0, 1, fade)[:, None]
    audio[-fade:] *= np.linspace(1, 0, fade)[:, None]


def review(track, folder, masters):
    name = track['id']
    mode = fixture_name(name)
    music_path = masters / f'{name}_{"climax_mix" if len(track["previews"]) > 1 else "mix"}.wav'
    music_db = DEFAULT_MUSIC_DB - {'infiltration': 14.0, 'incursion': 14.0}.get(mode, 0.0)
    music = stereo(music_path)[:15 * RATE].copy() * 10 ** (music_db / 20)
    effects = np.zeros_like(music)
    events = defaultdict(list)
    sources = {}
    for effect, db, starts, window, bands in FIXTURES[mode]:
        path, voice = source(effect)
        sources[effect] = {'asset': path, 'sha256': digest(ROOT / path), 'gain_db': db,
                           'window_seconds': window, 'band_hz': bands, 'events_seconds': list(starts)}
        isolated = np.zeros_like(music)
        for seconds in starts:
            first = round(seconds * RATE)
            samples = min(len(voice), len(isolated) - first)
            isolated[first:first + samples] += voice[:samples] * 10 ** (db / 20)
        for seconds in starts:
            events[effect].append(margin(isolated, music, seconds, window, bands))
        effects += isolated
    envelope(music)
    envelope(effects)
    mixed = music + effects
    gain = min(1.0, 0.80 / np.max(np.abs(mixed)))
    preview = folder / f'{name}_with_effects.wav'
    dry = folder / f'{name}_effects_only.wav'
    wav(preview, mixed * gain)
    wav(dry, effects * gain)
    lufs, peak = loudness(preview)
    return {'id': name, 'fixture': mode, 'master': music_path.name, 'music_db': music_db,
            'sources': sources, 'effect_over_music_db': {effect: summary(values) for effect, values in events.items()},
            'seconds': round(len(mixed) / RATE, 4), 'lufs': lufs, 'peak_dbtp': peak,
            'wav_sha256': {path.name: digest(path) for path in (preview, dry)}}


def main():
    masters = ROOT / 'art/source/audio'
    parser = argparse.ArgumentParser()
    parser.add_argument('--output', type=Path, default=masters / 'review_at96')
    folder = parser.parse_args().output
    folder.mkdir()
    metadata = ROOT / 'tools/audio/music'
    tracks = [track for lot in ('modes', 'side', 'saga')
              for track in json.loads((metadata / f'manifest_at96_{lot}.json').read_text(encoding='utf-8'))['tracks']]
    report = {'method': 'scripted event timelines using the production game WAV assets, linear gains and no runtime panning',
              'tracks': [review(track, folder, masters) for track in tracks]}
    (metadata / 'manifest_at96_effects.json').write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8')


if __name__ == '__main__':
    main()
