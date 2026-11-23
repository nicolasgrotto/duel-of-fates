from dataclasses import dataclass

from arena_scores import BASE_LAYERS, instrument


@dataclass(frozen=True)
class Score:
    name: str
    bpm: int
    tonic: int
    seconds: int
    roots: tuple
    motif: tuple
    rhythm: tuple
    voice: str
    form: str = 'loop'
    layers: tuple = BASE_LAYERS
    pedal_octave: int = 0
    motif_gain: float = 0.44
    overtone_floor: int = 66


CLIMAX = BASE_LAYERS + ('climax',)
ONE_SHOT = ('base',)
MODES = (
    Score('mode_infiltration', 88, 47, 96, (0, -2, 3, -5), (0, 1, 7, 3), (0.5, 2.75), 'pluck'),
    Score('mode_incursion', 108, 52, 80, (0, 3, 5, -2), (0, 5, 7, 10), (0, 1.5, 2.5, 3.25), 'lead',
          motif_gain=0.31, overtone_floor=54),
    Score('mode_space', 112, 57, 80, (0, -5, 3, 7), (0, 7, 14, 10), (0.25, 1.25, 2.75, 3.5), 'glass',
          pedal_octave=-12, motif_gain=0.27, overtone_floor=54),
    Score('mode_hunt', 100, 53, 72, (0, 1, -3, -5), (0, 1, 6, 10), (0, 0.75, 2.25, 3.5), 'bell', layers=CLIMAX),
)
SIDE = (
    Score('side_refinery_conduits', 100, 50, 80, (0, 3, -2, -5), (0, 2, 5, 7), (0, 1.75, 2.5, 3.25), 'motor'),
    Score('side_crossfire_mine', 92, 54, 80, (0, -4, 5, 3), (0, 10, 15, 7), (0.75, 2, 3.5), 'glass', layers=CLIMAX),
    Score('side_suspended_rooftops', 104, 52, 72, (0, 7, 5, -2), (0, 12, 7, 14), (0.5, 1.5, 2.75, 3.5), 'pluck', layers=CLIMAX),
    Score('side_forge_passage', 112, 57, 72, (0, -5, 1, 3), (0, 3, 10, 7), (0, 0.5, 1.5, 2.75, 3.5), 'lead', layers=CLIMAX),
    Score('side_skyborne_deck', 116, 48, 72, (0, 5, 3, 7), (0, 7, 12, 15), (0.25, 1.5, 2.25, 3.25), 'air', layers=CLIMAX),
    Score('side_boss_sting', 80, 48, 3, (0,), (0, 1, 7, 12), (0,), 'lead', 'sting', ONE_SHOT),
)
SAGA = (
    Score('saga_hub', 72, 50, 96, (0, 5, 3, 7), (0, 7, 9, 2), (1.5, 3.25), 'air', layers=('base', 'percussion')),
    Score('saga_intro_aurora', 64, 50, 31, (0, 5, 3, 2, 7, 0), (0, 7, 10, 2), (0,), 'glass', 'aurora_intro', ONE_SHOT),
    Score('saga_intro_eclipse', 64, 50, 31, (0, -5, 1, -2, -5, 0), (0, -2, -5, -10), (0,), 'lead', 'eclipse_intro', ONE_SHOT),
    Score('saga_choice', 60, 50, 60, (0, 5, -5, 2), (0, 7, 2, 9), (2.5,), 'bell', layers=ONE_SHOT),
    Score('saga_epilogue_aurora', 68, 50, 75, (0, 5, 3, 7), (0, 7, 10, 2), (2.5,), 'air', 'aurora_end', ONE_SHOT),
    Score('saga_epilogue_eclipse', 68, 50, 75, (0, -2, -5, 1), (0, -2, -5, -10), (2.5,), 'glass', 'eclipse_end', ONE_SHOT),
)

STRINGS_EQ = ((0, -16), (90, -3), (190, 1), (360, 0), (700, -4), (1100, -12), (2200, -22), (4300, -31))
BRASS_EQ = ((0, -19), (110, -2), (220, 1), (450, 0), (700, -4), (1100, -15), (2000, -26), (4200, -34))
MELODY_EQ = ((0, -18), (140, -1), (330, 0), (560, 1), (750, -3), (1100, -16), (2000, -29), (4400, -36))
UNDERTONE = ((0, -17), (70, 0), (180, 0), (390, -2), (650, -7), (1050, -17), (2100, -29), (4300, -36))
PERCUSSION_EQ = ((0, -14), (60, 0), (140, 1), (280, 0), (520, -8), (1100, -20), (2300, -29), (4300, -35))
PANEL_SECONDS = {'aurora_intro': (6, 5, 5, 6, 5, 4), 'eclipse_intro': (6, 5, 6, 5, 5, 4)}


def instrumentation(score):
    story = score.layers == ONE_SHOT
    parts = {
        'pulse': instrument('base', 0.31 if not story else 0.19, 38, synth='motor', pan=-0.17, eq=UNDERTONE),
        'bow': instrument('base', 0.72, 42, sfz='CelloEnsSusVib.sfz', pan=-0.28, eq=STRINGS_EQ),
        'signal': instrument('base', score.motif_gain, 82, synth=score.voice, pan=0.31, eq=MELODY_EQ),
        'overtone': instrument('base', 0.22, 80, synth='air', pan=0.17, eq=MELODY_EQ),
    }
    if 'percussion' in score.layers or score.form == 'sting':
        layer = 'percussion' if 'percussion' in score.layers else 'base'
        parts['timpani'] = instrument(layer, 0.48 if score.form == 'sting' else 0.24, 47, sfz='Timpani.sfz', eq=PERCUSSION_EQ)
        parts['strike'] = instrument(layer, 0.15, 116, synth='impact', eq=PERCUSSION_EQ)
    if 'tension' in score.layers or story:
        layer = 'tension' if 'tension' in score.layers else 'base'
        parts['horn'] = instrument(layer, 0.58 if score.form == 'sting' else 0.33, 60, sfz='FHornSus.sfz', eq=BRASS_EQ)
    if 'climax' in score.layers:
        parts['peal'] = instrument('climax', 0.13, 14, synth='bell', eq=MELODY_EQ)
        parts['brass'] = instrument('climax', 0.24, 60, sfz='FHornSus.sfz', eq=BRASS_EQ)
    return parts


def register(score, root, interval, floor):
    return floor + (score.tonic + root + interval - floor) % 12 - score.tonic - root


def bar_notes(score, root, number, section):
    quiet = section == 2
    narrative = len(score.layers) == 1
    motif = score.motif[::-1] if quiet else score.motif
    third = 7 if score.name == 'saga_choice' or number % 2 == 0 else 3
    mid = register(score, root, motif[0], 60 if quiet else 64)
    spacing = (0, 1.5, 2, 3) if narrative else (0.25, 1, 2, 3.25)
    strength = 60 if quiet or narrative else 73
    rhythm = score.rhythm[:1] if quiet else score.rhythm
    pedal = score.pedal_octave
    if score.form == 'sting':
        return {'pulse': [(0, 0, 1.1, 83)], 'bow': [(0, 0, 2.1, 57)],
                'signal': [(0, 12, 0.48, 90)], 'overtone': [(0.25, 19, 1.9, 65)],
                'horn': [(0, 7, 1.45, 81), (0.12, 9, 1.45, 79)],
                'timpani': [(0, -2, 0.7, 81)], 'strike': [(0, 0, 0.45, 83)]}
    return {
        'pulse': [(0, pedal, 2.2, 56)] if quiet or narrative else [
            (0, pedal, 0.75, 67), (1.5, pedal, 0.55, 57), (2.75, pedal + 7, 0.7, 64)],
        'bow': [(0.12, register(score, root, third, 45), 3.42, 57)],
        'signal': [(at, mid + note - motif[0], min(1.0 if narrative else 0.58, 4 - at), strength + (i == 0) * 5)
                   for i, (at, note) in enumerate(zip(spacing, motif)) if not quiet or i in (0, 2)],
        'overtone': [(1.5 if number % 2 == 0 else 0.5, register(score, root, 7, score.overtone_floor), 2.3, 57)],
        'timpani': [(rhythm[0], register(score, root, 0, 36), 0.38, 65)],
        'strike': [(at, 0, min(0.26, 4 - at), 66 - 7 * (i % 2)) for i, at in enumerate(rhythm)],
        'horn': [(0.75, register(score, root, third, 48), 2.2, 57)],
        'peal': [(2.25, register(score, root, motif[-1], 63), 1.3, 65)] if not quiet else [],
        'brass': [(0.20, register(score, root, 7, 49), 2.65, 57)],
    }


def scenery(score, parts):
    seconds_per_beat = 60 / score.bpm
    panels = PANEL_SECONDS[score.form]
    bars = [{} for _ in range(9)]
    elapsed = 0
    for index, seconds in enumerate(panels):
        root = score.roots[index]
        tonic = register(score, root, 0, 64)
        shutter = 0.2 if index < 5 else 1.1
        notes = [('bow', 0.08, register(score, root, 7, 45), seconds - 1.4, 57),
                 ('pulse', 0.08, 0, 2.2, 55), ('overtone', 1.65, tonic + 7, 1.3, 61)]
        if index in (3, 4):
            notes.append(('horn', 0.25, register(score, root, 7, 48), 2.65, 57))
        if index == 5:
            notes.append(('signal', 0.28, tonic + score.motif[-1], 1.55, 60))
        else:
            notes.extend(('signal', at, tonic + note, length, 67)
                         for at, note, length in zip((0.22, 1.56, 2.12, 3.00), score.motif, (1.25, 0.5, 0.8, 0.7)))
        for part, at, pitch, length, velocity in notes:
            beat = (elapsed + at) / seconds_per_beat
            bar = int(beat // 4)
            bars[bar].setdefault(part, []).append((beat % 4, root + pitch,
                                                   min(length, seconds - at - shutter) / seconds_per_beat, velocity))
        elapsed += seconds
    return [{'name': 'picture', 'bars': len(bars), 'roots': [0],
             'parts': {part: [bar.get(part, []) for bar in bars] for part in parts}}]


def arrangement(score, parts):
    bars = max(1, round(score.seconds * score.bpm / 240))
    quarter, extra = divmod(bars, 4)
    sections = []
    for section, (name, count) in enumerate(zip(('arrival', 'motion', 'opening', 'return'),
                                                (quarter + extra, quarter, quarter, quarter))):
        if not count:
            continue
        roots = [score.roots[(i + section) % len(score.roots)] for i in range(count)]
        if section == 3:
            roots[-1] = 3 if score.form == 'aurora_end' else 0
        notes = [bar_notes(score, root, index, section) for index, root in enumerate(roots)]
        sections.append({'name': name, 'bars': count, 'roots': roots,
                         'parts': {part: [bar[part] for bar in notes] for part in parts}})
    return sections


def chart(score, seed):
    parts = instrumentation(score)
    picture = score.form in PANEL_SECONDS
    sections = scenery(score, parts) if picture else arrangement(score, parts)
    track = {'id': score.name, 'bpm': score.bpm, 'tonic': score.tonic, 'seed': seed,
             'loop': score.form == 'loop', 'layers': score.layers, 'vorbis_quality': 0,
             'sections': sections, 'instruments': parts, 'measure_bands': True,
             'band_limits': {'120_500': (20, 100), '500_2000': (20, 45)}}
    if picture:
        track['duration_seconds'] = score.seconds
        track['panel_seconds'] = PANEL_SECONDS[score.form]
    return track


def lots():
    return {name: [chart(score, seed + i) for i, score in enumerate(scores)]
            for name, scores, seed in (('at96_modes', MODES, 9620), ('at96_side', SIDE, 9640), ('at96_saga', SAGA, 9660))}
