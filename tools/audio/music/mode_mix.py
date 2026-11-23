import argparse
from functools import lru_cache
import json
import math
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
REVIEW_SECONDS = 15
REVIEW_WINDOWS = 5
MINIMUM_MARGIN_DB = 3.0
LEVEL_MARGIN_DB = 0.5
SECONDARY_EFFECTS = {'step', 'land', 'space/engine', 'ui_move', 'ui_confirm', 'ui_back'}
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
ADDITIONAL_EVENTS = {
    'infiltration': (
        ('bolt_hit', -6.0, (6.6, 10.7, 13.7), 0.17, TRANSIENTS),
        ('hit_light', -6.0, (4.7, 9.2), 0.18, TRANSIENTS),
        ('power_repulse', -6.0, (7.0, 11.8), 0.30, TRANSIENTS),
    ),
    'incursion': (
        ('bolt_reflect', -6.0, (3.2, 6.6, 12.5), 0.18, TRANSIENTS),
        ('power_repulse', -6.0, (7.2, 13.1), 0.30, TRANSIENTS),
    ),
    'space': (('space/missile', -9.0, (3.9, 8.1, 11.8), 0.24, TRANSIENTS),),
    'hunt': (
        ('hit_light', 0.0, (4.2, 10.7, 14.1), 0.18, TRANSIENTS),
        ('block_heavy', 0.0, (5.6, 9.75), 0.20, TRANSIENTS),
        ('power_pull', -3.0, (4.7, 12.4), 0.30, TRANSIENTS),
    ),
    'side': (
        ('bolt_deflect', -6.0, (4.6, 6.3, 10.65), 0.14, TRANSIENTS),
        ('bolt_hit', -6.0, (4.85, 6.4, 10.9), 0.17, TRANSIENTS),
        ('hit_heavy', 0.0, (5.8, 8.95, 12.4), 0.22, TRANSIENTS),
        ('block_heavy', 0.0, (5.9, 10.0), 0.20, TRANSIENTS),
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


def fixture_audio(mode, samples):
    effects = np.zeros((samples, 2), dtype=np.float32)
    clips = {}
    sources = {}
    for effect, db, starts, window, bands in FIXTURES[mode] + ADDITIONAL_EVENTS.get(mode, ()):
        path, voice = source(effect)
        sources[effect] = {'asset': path, 'sha256': digest(ROOT / path), 'gain_db': db,
                           'window_seconds': window, 'band_hz': bands, 'events_seconds': list(starts)}
        isolated = np.zeros_like(effects)
        for seconds in starts:
            first = round(seconds * RATE)
            count = min(len(voice), len(isolated) - first)
            isolated[first:first + count] += voice[:count] * 10 ** (db / 20)
        clips[effect] = isolated
        effects += isolated
    return effects, clips, sources


def effect_margins(music, clips, sources, offsets, music_db):
    gain = 10 ** (music_db / 20)
    result = {effect: [] for effect in clips}
    samples = len(next(iter(clips.values())))
    for offset in offsets:
        available = music[offset:offset + samples] * gain
        for effect, clip in clips.items():
            source = sources[effect]
            result[effect].extend(margin(clip, available, t, source['window_seconds'], source['band_hz'])
                                  for t in source['events_seconds'])
    return result


def audition_mix(path, music, effects):
    music = music.copy()
    effects = effects.copy()
    envelope(music)
    envelope(effects)
    mixed = music + effects
    gain = min(1.0, 0.80 / np.max(np.abs(mixed)))
    wav(path, mixed * gain)
    return effects * gain


def review(track, folder, masters, before_masters):
    name = track['id']
    mode = fixture_name(name)
    music_path = masters / f'{track["previews"][-1]["id"]}.wav'
    music_db = DEFAULT_MUSIC_DB - {'infiltration': 14.0, 'incursion': 14.0}.get(mode, 0.0)
    music = stereo(music_path)
    samples = min(len(music), REVIEW_SECONDS * RATE)
    offsets = sorted({round(value) for value in np.linspace(0, len(music) - samples, REVIEW_WINDOWS)})
    effects, clips, sources = fixture_audio(mode, samples)
    nominal = effect_margins(music, clips, sources, offsets, music_db)
    priority = sorted(set(clips) - SECONDARY_EFFECTS)
    weakest = min((min(nominal[effect]) for effect in priority), default=MINIMUM_MARGIN_DB + LEVEL_MARGIN_DB)
    trim = max(0, math.ceil((MINIMUM_MARGIN_DB + LEVEL_MARGIN_DB - weakest) * 2) / 2)
    review_db = music_db - trim
    accepted = effect_margins(music, clips, sources, offsets, review_db)
    if any(min(accepted[effect]) < MINIMUM_MARGIN_DB for effect in priority):
        raise ValueError(f'{name}: effect below the review margin')
    preview = folder / f'{name}_with_effects.wav'
    dry = folder / f'{name}_effects_only.wav'
    files = [preview, dry]
    dry_audio = audition_mix(preview, music[:samples] * 10 ** (review_db / 20), effects)
    wav(dry, dry_audio)
    if trim:
        nominal_preview = folder / f'{name}_nominal.wav'
        audition_mix(nominal_preview, music[:samples] * 10 ** (music_db / 20), effects)
        files.append(nominal_preview)
    lufs, peak = loudness(preview)
    before = stereo(before_masters / music_path.name)
    if before.shape != music.shape:
        raise ValueError(f'{name}: original and revised masters differ in duration or channel count')
    previous = effect_margins(before, clips, sources, offsets, music_db)
    return {'id': name, 'fixture': mode, 'master': music_path.name, 'music_db': review_db,
            'nominal_music_db': music_db, 'music_reduction_db': trim, 'priority_effects': priority,
            'fixture_offsets_seconds': [round(offset / RATE, 5) for offset in offsets],
            'sources': sources,
            'before_at_nominal_db': {effect: summary(values) for effect, values in previous.items()},
            'after_at_nominal_db': {effect: summary(values) for effect, values in nominal.items()},
            'effect_over_music_db': {effect: summary(values) for effect, values in accepted.items()},
            'seconds': round(samples / RATE, 4), 'lufs': lufs, 'peak_dbtp': peak,
            'wav_sha256': {path.name: digest(path) for path in files}}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--renders', type=Path, required=True)
    parser.add_argument('--before-masters', type=Path, default=ROOT / 'art/source/audio')
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    folder = args.output
    folder.mkdir()
    tracks = []
    for lot in ('modes', 'side', 'saga'):
        render = args.renders / lot
        manifest = json.loads((render / f'manifest_at96_{lot}.json').read_text(encoding='utf-8'))
        for track in manifest['tracks']:
            tracks.append(review(track, folder, render / 'masters', args.before_masters))
    report = {'method': 'fixed gains, original game WAV assets, five fixture positions per full track when duration allows, no impact ducking or panning',
              'minimum_priority_margin_db': MINIMUM_MARGIN_DB, 'tracks': tracks}
    (folder / 'manifest_at96_effects.json').write_text(json.dumps(report, indent=2) + '\n', encoding='utf-8')


if __name__ == '__main__':
    main()
