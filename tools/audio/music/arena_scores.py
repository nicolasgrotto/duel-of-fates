from dataclasses import dataclass

BASE_LAYERS = ('base', 'percussion', 'tension')


@dataclass(frozen=True)
class Theme:
    name: str
    seconds: int
    bpm: int
    tonic: int
    chord_turn: tuple
    melody: tuple
    phrasing: tuple
    rhythm: tuple
    color: str
    orchestration: tuple
    climax: bool = False


LOT_A = (
    Theme('arena_refinery', 80, 96, 50, (0, -2, -5, 3), (0, 7, 10, 2),
          (0, 1.5, 2, 3), (0, 1.75, 2.5, 3.5), 'lead', (0.32, 0.46, 0.50, 0.68)),
    Theme('arena_sanctuary', 96, 72, 55, (0, -2, 5, 0), (2, 9, 7, 3),
          (0.5, 1.25, 2.75, 3.5), (0, 2.75), 'air', (0.11, 0.72, 0.30, 0.43)),
    Theme('arena_crystal_mine', 80, 88, 54, (0, 3, -4, -2), (0, 12, 7, 15),
          (0, 0.75, 2.25, 3.25), (0.5, 2, 3.25), 'glass', (0.24, 0.42, 0.61, 0.41)),
    Theme('arena_neon_rooftop', 72, 104, 52, (0, 5, 3, -2), (7, 12, 10, 3),
          (0.25, 1.25, 2.5, 3.25), (0, 0.75, 2, 3), 'pluck', (0.61, 0.25, 0.55, 0.26)),
    Theme('arena_orbital_ring', 96, 76, 57, (0, -4, 5, 7), (0, 2, 14, 12),
          (0, 1.25, 2, 3.5), (1.5, 3), 'air', (0.36, 0.40, 0.29, 0.52)),
    Theme('arena_luminous_forest', 96, 80, 50, (0, 5, -2, 2), (9, 7, 14, 3),
          (0.5, 1.75, 2.5, 3.25), (0.5, 1.5, 3), 'bell', (0.22, 0.72, 0.46, 0.33)),
)

LOT_B = (
    Theme('arena_glass_salt_flats', 80, 92, 59, (0, -4, -2, 5), (12, 14, 19, 7),
          (0, 1.75, 2.75, 3.5), (0, 2.5, 3.25), 'glass', (0.18, 0.47, 0.45, 0.53)),
    Theme('arena_skyborne_deck', 72, 112, 48, (0, 3, 7, -2), (0, 7, 15, 10),
          (0, 0.75, 1.75, 3.25), (0, 1.5, 2.75, 3.5), 'lead', (0.43, 0.33, 0.50, 0.42)),
    Theme('arena_snowbound_peak', 104, 70, 52, (0, 2, 5, -2), (14, 9, 7, 3),
          (0.75, 1.5, 2.75, 3.5), (1.75, 3.5), 'bell', (0.13, 0.74, 0.44, 0.32)),
    Theme('arena_eclipse_citadel', 88, 84, 50, (0, -5, -2, 0), (0, -2, -5, -10),
          (0, 1.5, 2.5, 3.25), (0, 2, 3.5), 'lead', (0.19, 0.58, 0.23, 0.71), True),
    Theme('arena_magma_forge', 72, 116, 57, (0, -5, -2, -4), (0, 3, 7, 10),
          (0.25, 1, 2.25, 3.5), (0, 0.75, 1.75, 2.5, 3.5), 'pluck', (0.52, 0.31, 0.33, 0.44), True),
    Theme('boss_awakened_shadow', 64, 120, 50, (0, -2, 3, -5), (0, 3, 1, 7),
          (0, 0.5, 1.75, 3), (0, 0.5, 1.5, 2.5, 3.5), 'lead', (0.48, 0.41, 0.49, 0.42), True),
    Theme('boss_sovereign', 80, 92, 48, (0, 3, 5, 7), (7, 12, 10, 7),
          (0, 1.75, 2.25, 3.25), (0, 1.5, 3), 'pluck', (0.25, 0.55, 0.30, 0.72), True),
    Theme('boss_elder', 88, 76, 55, (0, 5, 2, -2), (9, 7, 3, 2),
          (0, 1, 2.75, 3.5), (0, 2.25, 3.25), 'bell', (0.13, 0.78, 0.33, 0.46), True),
    Theme('boss_foretold', 72, 108, 50, (0, 5, -2, -5), (0, 7, 10, 2),
          (0, 1.5, 2, 3), (0, 1.5, 2.5, 3.25), 'air', (0.26, 0.60, 0.39, 0.60), True),
)

MID_FOCUS = ((0, -22), (90, -16), (200, -4), (500, 0), (1250, 2), (2000, -2), (5000, -7))
VOICE_EQ = ((0, -22), (110, -14), (165, -5), (310, 0), (6500, -2), (11000, -10))
REFINERY_PULSE_EQ = ((0, -24), (115, -19), (140, -19), (178, -16), (210, -4),
                     (310, 0), (6500, -2), (11000, -10))
REFINERY_STRINGS_EQ = ((0, -24), (115, -19), (140, -19), (178, -16), (210, -4),
                       (500, 0), (1250, 2), (2000, -2), (5000, -7))
DRUM_EQ = ((0, -22), (70, -12), (125, -4), (220, 0), (6000, -2), (12000, -9))


def voiced(theme, root, pitch, minimum):
    return minimum + (theme.tonic + root + pitch - minimum) % 12 - theme.tonic - root


def instrument(stem, gain, program, *, synth=None, sfz=None, pan=0, eq=None):
    result = {'stem': stem, 'gain': gain, 'program': program, 'pan': pan}
    result.update({'sfz': sfz} if sfz else {'synth': synth})
    if eq:
        result['eq'] = eq
    return result


def instrumentation(theme):
    pulse, strings, color, horn = theme.orchestration
    parts = {
        'pulse': instrument('base', pulse, 38, synth='motor', pan=-0.12, eq=VOICE_EQ),
        'cello': instrument('base', strings, 42, sfz='CelloEnsSusVib.sfz', pan=-0.27, eq=MID_FOCUS),
        'theme': instrument('base', 0.69 * color, 81, synth=theme.color, pan=0.32, eq=VOICE_EQ),
        'timpani': instrument('percussion', 0.26, 47, sfz='Timpani.sfz', eq=DRUM_EQ),
        'strike': instrument('percussion', 0.31, 116, synth='impact', eq=DRUM_EQ),
        'horn': instrument('tension', horn, 60, sfz='FHornSus.sfz', eq=MID_FOCUS),
        'figure': instrument('tension', 0.28 * color, 80, synth=theme.color, eq=VOICE_EQ),
    }
    if theme.name == 'arena_refinery':
        parts['pulse']['eq'] = REFINERY_PULSE_EQ
        parts['cello']['eq'] = REFINERY_STRINGS_EQ
        parts['horn']['eq'] = REFINERY_STRINGS_EQ
    if theme.climax:
        parts['climax_horn'] = instrument('climax', horn * 0.55, 60, sfz='FHornSus.sfz', eq=MID_FOCUS)
        parts['climax_peal'] = instrument('climax', color * 0.34, 14, synth='bell', eq=VOICE_EQ)
    return parts


def phrase(theme, root, index, section):
    opening, development, bridge, return_home = range(4)
    foreground = index % 2 == 0
    sparse = section == bridge or (section == opening and index % 4 == 3)
    motif = theme.melody
    aurora_call = theme.name == 'boss_foretold' and section in (opening, return_home)
    eclipse_reply = theme.name == 'boss_foretold' and not aurora_call
    if eclipse_reply:
        motif = (0, -2, -5, -10)
    elif section == bridge:
        motif = tuple(reversed(motif))
    pulse = [(0, 0, 2.6, 63)] if sparse else [(0, 0, 1.36, 70), (1.5, 0, 0.65, 59), (2.5, 7, 1.16, 67)]
    lead_octave = 0 if eclipse_reply else 12
    lead_lengths = (1.5, 0.5, 1, 1) if aurora_call else (0.64,) * 4
    bar_limit = 4 if aurora_call else 3.95
    lead = [(beat, lead_octave + note, min(duration, bar_limit - beat), 60 + 4 * (n == 0))
            for n, (beat, note, duration) in enumerate(zip(theme.phrasing, motif, lead_lengths))
            if foreground or n > 1]
    if sparse and not foreground:
        lead = []
    cello_pitch = voiced(theme, root, 7 if foreground else 3, 50)
    cello = [(0.12, cello_pitch, 3.35, 56)]
    if section == development and index % 4 == 2:
        cello = [(0, cello_pitch, 1.55, 59), (1.75, voiced(theme, root, 9, 50), 1.95, 57)]
    hits = theme.rhythm[::2] if sparse else theme.rhythm
    strike = [(at, voiced(theme, root, 0 if n % 2 == 0 else 7, 45),
               min(0.31, 3.98 - at), 77 - 9 * (n % 2)) for n, at in enumerate(hits)]
    timpani = [(hits[0], voiced(theme, root, 0, 36), min(0.42, 3.94 - hits[0]), 65)]
    swell = 2.35 if section in (development, return_home) else 1.45
    horn = [(0.75, voiced(theme, root, motif[0] if foreground else motif[2], 53), swell, 57)]
    figure = [(at, 19 + motif[n], min(0.34, 3.98 - at), 64)
              for n, at in enumerate(theme.phrasing) if not sparse or n == 2]
    parts = {'pulse': pulse, 'cello': cello, 'theme': lead, 'timpani': timpani,
             'strike': strike, 'horn': horn, 'figure': figure}
    if theme.climax:
        parts['climax_horn'] = [(0, voiced(theme, root, motif[1], 53), 2.95, 58)] if foreground else [
            (1.25, voiced(theme, root, 7, 53), 2.25, 56)]
        parts['climax_peal'] = [(2.5, 24 + motif[3], 1.18, 63)] if not sparse else []
    return parts


def chart(theme, seed):
    bars = round(theme.seconds * theme.bpm / 240)
    quarter = bars // 4
    counts = (quarter, quarter + bars % 4, quarter, quarter)
    names = ('exposition', 'development', 'bridge', 'recapitulation')
    roots = theme.chord_turn
    progressions = (roots, roots[2:] + roots[:2], (roots[1], roots[3], roots[2], roots[0]), roots)
    sections = []
    for section, (name, count, progression) in enumerate(zip(names, counts, progressions)):
        roots = [progression[i % len(progression)] for i in range(count)]
        if section == 3:
            roots[-1] = 0
        patterns = [phrase(theme, root, i, section) for i, root in enumerate(roots)]
        parts = {part: [bar[part] for bar in patterns] for part in patterns[0]}
        sections.append({'name': name, 'bars': count, 'roots': roots, 'parts': parts})
    return {'id': theme.name, 'bpm': theme.bpm, 'tonic': theme.tonic, 'seed': seed, 'loop': True,
            'measure_bands': True, 'layers': BASE_LAYERS + ('climax',) if theme.climax else BASE_LAYERS,
            'vorbis_quality': 0 if theme.climax or theme.seconds > 96 else 1,
            'sections': sections, 'instruments': instrumentation(theme)}


def lots():
    charts = [chart(theme, 9501 + i) for i, theme in enumerate(LOT_A + LOT_B)]
    return {'at95_a': charts[:len(LOT_A)], 'at95_b': charts[len(LOT_A):]}
