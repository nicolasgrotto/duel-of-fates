"""Saga campaign generator (AT-86): reads the approved script in content/SAGA.md and writes the Saga data.

Writes data/saga/chapters/c<N>.tres (chapters 1-4 and 6-9), data/saga/endings.tres, the conditional lines of
chapter 5 in data/saga/the_way_out.tres, the chapter list and flag map in data/saga/campaign.tres and the
SAGA_C<N>_*, SAGA_END_* and SAGA_INTRO_* keys in localization/strings.csv. Two runs give the same files.
"""
import csv
import io
import os
import re

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SAGA = os.path.join(ROOT, "content", "SAGA.md")
CHAPTERS = os.path.join(ROOT, "data", "saga", "chapters")
STRINGS = os.path.join(ROOT, "localization", "strings.csv")
CAMPAIGN = os.path.join(ROOT, "data", "saga", "campaign.tres")
WAY_OUT = os.path.join(ROOT, "data", "saga", "the_way_out.tres")
ENDINGS = os.path.join(ROOT, "data", "saga", "endings.tres")
STRING_ANCHOR = "SAGA_TITLE,Saga,Saga"
GENERATED_KEYS = re.compile(r"^SAGA_(C[1-9]_|END_|INTRO_)")

SPEAKERS = {
    "Narrador": "narrator", "Guardião": "guardian", "Eco": "echo", "Vespa": "wasp", "Brasa": "ember", "Bastião": "bastion",
    "Sombra": "shadow", "Sombra Desperta": "awakened_shadow", "Soberano": "sovereign", "Ceifador": "reaper", "Espelho": "mirror",
    "Garça": "heron", "Ancião": "elder", "Protagonista": "protagonist",
}
FORETOLD = {"Aurora": "foretold_eclipse", "Eclipse": "foretold"}
PATHS = {"Aurora": "A", "Eclipse": "E"}
KINDS = {"DIALOGUE": 0, "INFILTRATION": 1, "INCURSION": 2, "SPACE": 3, "SIDE": 4, "DUEL": 5, "HUNT": 6, "CHOICE": 7, "CUTSCENE": 8}
TUTORIALS = {
    "INFILTRATION": "res://data/blaster_ops/missions/training_infiltration.tres",
    "INCURSION": "res://data/blaster_ops/missions/training_incursion.tres",
    "SPACE": "res://data/space/missions/training_flight.tres",
    "SIDE": "res://data/side/levels/tutorial.tres",
    "DUEL": "res://data/lessons/tutorial.tres",
    "HUNT": "res://data/saga/tutorial_hunt.tres",
}
CONTENT_PATHS = {
    "infiltration": "res://data/infiltration/missions/%s.tres",
    "incursion": "res://data/blaster_ops/missions/%s.tres",
    "space": "res://data/space/missions/%s.tres",
    "side": "res://data/side/levels/%s.tres",
    "hunt": "res://data/saga/hunts/%s.tres",
}
PROVISIONAL = {"breach_line_mine": "breach_line"}
FACTION = {"A": ("1, 0.62, 0.73, 1", "0.7, 0.95, 1, 1"), "E": ("0.67, 0.9, 1, 1", "1, 0.75, 0.85, 1")}
DIALOGUE_ARENAS = {
    1: ("luminous_forest", "eclipse_citadel"), 2: ("refinery_platform", "refinery_platform"), 3: ("neon_rooftop", "neon_rooftop"),
    4: ("crystal_mine", "crystal_mine"), 6: ("refinery_platform", "eclipse_citadel"), 7: ("orbital_ring", "luminous_forest"),
    8: ("orbital_ring", "luminous_forest"), 9: ("flooded_sanctuary", "flooded_sanctuary"),
}
FLAG_BEATS = {"c3_routes": "routes", "c5_names": "names", "c6_line": "civil_line", "c9_fate": "fate"}
MILESTONES = (3, 6)
BRIEF_NOTE = re.compile(r"^O briefing d[oa] .+?\(chaves `SAGA_C\d_([A-Z]+)_[A-Z]+_A`")
BRIEF_NOTE_FLAG = re.compile(r'com `(\w+)=(\w+)`, "([^"]+)" / "([^"]+)"')


def table(lines, start):
    rows = []
    index = start
    while index < len(lines) and not lines[index].startswith("|"):
        index += 1
    index += 2
    while index < len(lines) and lines[index].startswith("|"):
        rows.append([cell.strip() for cell in lines[index].strip().strip("|").split("|")])
        index += 1
    return rows


def parse():
    text = open(SAGA, encoding="utf-8").read()
    section = text[text.index("## Roteiro da campanha completa"):text.index("### Mapa de conteúdo")]
    lines = section.splitlines()
    chapters = {}
    endings = []
    current = None
    economy = {}
    for index, line in enumerate(lines):
        heading = re.match(r"^### Capítulo (\d) · (.+?) / (.+?)(?: \(sem mudança\))?$", line)
        if heading:
            current = int(heading.group(1))
            chapters[current] = {"pt": heading.group(2), "en": heading.group(3), "beats": {}, "lines": {}, "choices": {}, "notes": {}}
            continue
        if line.startswith("### Finais") or line.startswith("### Economia"):
            current = None
        beats = re.match(r"^#### Batidas · (Aurora|Eclipse)$", line)
        if beats and current:
            chapters[current]["beats"][PATHS[beats.group(1)]] = table(lines, index + 1)
            continue
        talk = re.match(r"^#### Falas · (\S+) · (Aurora|Eclipse)$", line)
        if talk and current:
            chapters[current]["lines"][(talk.group(1), PATHS[talk.group(2)])] = table(lines, index + 1)
            continue
        choice = re.match(r"^#### Escolha · (\S+)$", line)
        if choice and current:
            chapters[current]["choices"][choice.group(1)] = table(lines, index + 1)
            continue
        note = BRIEF_NOTE.match(line)
        if note and current:
            chapters[current]["notes"][note.group(1).lower()] = BRIEF_NOTE_FLAG.findall(line)
            continue
        final = re.match(r"^#### Final · (\S+) · (.+?) / (.+)$", line)
        if final:
            route = re.search(r"Caminho (Aurora|Eclipse), `c9_fate=(\w+)`", "\n".join(lines[index:index + 4]))
            endings.append({"id": final.group(1), "pt": final.group(2), "en": final.group(3), "path": 0 if route.group(1) == "Aurora" else 1,
                            "fate": route.group(2), "lines": table(lines, index + 1)})
            continue
        if line.startswith("| Fácil |") or line.startswith("| Normal |") or line.startswith("| Difícil |"):
            cells = [cell.strip() for cell in line.strip().strip("|").split("|")]
            economy[cells[0]] = [int(value) for value in cells[1:10]]
    intros = {}
    for index, line in enumerate(lines):
        intro = re.match(r"^#### Intro · (\S+)$", line)
        if intro:
            intros[intro.group(1)] = table(lines, index + 1)
    return chapters, endings, economy, intros


def speaker(name, path):
    if name == "Predestinado":
        return FORETOLD["Aurora" if path == "A" else "Eclipse"]
    return SPEAKERS[name]


def requires(cell):
    return [] if cell == "—" else cell.split("+")


def packed(values):
    return "PackedStringArray(" + ", ".join(f'"{value}"' for value in values) + ")"


class Writer:
    def __init__(self):
        self.ext = []
        self.ext_ids = {}
        self.subs = []

    def resource(self, kind, path):
        if path not in self.ext_ids:
            self.ext_ids[path] = f"r{len(self.ext_ids)}"
            self.ext.append(f'[ext_resource type="{kind}" path="{path}" id="{self.ext_ids[path]}"]')
        return f'ExtResource("{self.ext_ids[path]}")'

    def sub(self, ident, fields):
        self.subs.append("\n".join([f'[sub_resource type="Resource" id="{ident}"]'] + fields))
        return f'SubResource("{ident}")'

    def text(self, header, body):
        return "\n".join([header, ""] + self.ext + [""] + ["\n\n".join(self.subs), "", body]) + "\n"


def chapter_resource(number, data, economy, strings):
    writer = Writer()
    script = {name: writer.resource("Script", path) for name, path in (
        ("chapter", "res://data/saga/saga_chapter.gd"), ("beat", "res://data/saga/saga_beat.gd"), ("option", "res://data/saga/saga_option.gd"),
        ("choice", "res://data/saga/saga_choice.gd"), ("line", "res://data/story/dialogue_line.gd"), ("encounter", "res://data/story/encounter_data.gd"),
        ("faction", "res://data/infiltration/infiltration_faction_look.gd"))}
    prefix = f"SAGA_C{number}"
    strings.append((f"{prefix}_TITLE", data["pt"], data["en"]))
    lists = {}
    for path in ("A", "E"):
        faction = writer.sub(f"faction_{path}", [f'script = {script["faction"]}', f"guards = Color({FACTION[path][0]})", f"captives = Color({FACTION[path][1]})"])
        refs = []
        for row in data["beats"][path]:
            ident, kind, content, title_pt, title_en, brief_pt, brief_en = row
            key = f"{prefix}_{ident.upper()}"
            strings.append((f"{key}_TITLE_{path}", title_pt, title_en))
            strings.append((f"{key}_BRIEF_{path}", brief_pt, brief_en))
            fields = [f'script = {script["beat"]}', f'id = &"{ident}"', f"kind = {KINDS[kind]}", f'title_key = "{key}_TITLE_{path}"', f'brief_key = "{key}_BRIEF_{path}"']
            notes = brief_notes(key, path, data["notes"].get(ident, []), strings)
            if notes:
                fields.append(f"brief_notes = Dictionary[String, String]({{{notes}}})")
            payload = payload_for(writer, script, number, path, ident, kind, content, data, strings)
            if payload:
                fields.append(f"payload = {payload}")
            if kind in TUTORIALS:
                fields.append(f'tutorial = {writer.resource("Resource", TUTORIALS[kind])}')
            if kind in ("INFILTRATION", "INCURSION"):
                fields.append(f"faction_look = {faction}")
            refs.append(writer.sub(f"beat_{path}_{ident}", fields))
        lists[path] = refs
    points = ", ".join(str(economy[name][number - 1]) for name in ("Fácil", "Normal", "Difícil"))
    body = "\n".join(["[resource]", f'script = {script["chapter"]}', f'id = &"c{number}"', f"number = {number}", f'title_key = "{prefix}_TITLE"',
                      f'aurora = Array[{script["beat"]}]([' + ", ".join(lists["A"]) + "])",
                      f'eclipse = Array[{script["beat"]}]([' + ", ".join(lists["E"]) + "])",
                      f"attribute_points = PackedInt32Array({points})", f'milestone = {"true" if number in MILESTONES else "false"}'])
    return writer.text('[gd_resource type="Resource" script_class="SagaChapter" format=3]', body)


def brief_notes(key, path, notes, strings):
    entries = []
    for flag, value, text_pt, text_en in notes:
        note_key = f"{key}_{value.upper()}_{path}"
        strings.append((note_key, text_pt, text_en))
        entries.append(f'"{flag}={value}": "{note_key}"')
    return ", ".join(entries)


def payload_for(writer, script, number, path, ident, kind, content, data, strings):
    prefix = f"SAGA_C{number}_{ident.upper()}"
    if kind == "DIALOGUE":
        lines = []
        for index, row in enumerate(data["lines"].get((ident, path), [])):
            who, text_pt, text_en, condition = row
            key = f"{prefix}_{path}{index + 1}"
            strings.append((key, text_pt, text_en))
            fields = [f'script = {script["line"]}', f'speaker = &"{speaker(who, path)}"', f'text_key = "{key}"']
            if requires(condition):
                fields.append(f"requires = {packed(requires(condition))}")
            lines.append(writer.sub(f"line_{path}_{ident}_{index}", fields))
        arena = DIALOGUE_ARENAS[number][0 if path == "A" else 1]
        first = data["lines"].get((ident, path), [["Narrador"]])[0][0]
        return writer.sub(f"talk_{path}_{ident}", [f'script = {script["encounter"]}', f'id = &"c{number}_{ident}"', f"chapter = {number}",
                                                    f'title_key = "{prefix}_TITLE_{path}"', f'opponent = &"{speaker(first, path)}"',
                                                    f'arena = {writer.resource("Resource", f"res://data/arenas/{arena}.tres")}',
                                                    f'before = Array[{script["line"]}]([' + ", ".join(lines) + "])"])
    family, _, value = content.partition(":")
    if kind == "DUEL":
        opponent, _, arena = value.partition("@")
        return writer.sub(f"duel_{path}_{ident}", [f'script = {script["encounter"]}', f'id = &"c{number}_{ident}"', f"chapter = {number}",
                                                    f'title_key = "{prefix}_TITLE_{path}"', f'opponent = &"{opponent}"',
                                                    f'arena = {writer.resource("Resource", f"res://data/arenas/{arena}.tres")}'])
    if kind == "CHOICE":
        options = []
        for row in data["choices"][value]:
            option, flag, title_pt, title_en, aurora_pt, aurora_en, eclipse_pt, eclipse_en, needs = row
            base = f"SAGA_C{number}_{value.upper()}_{option.upper()}"
            strings.append((f"{base}_TITLE", title_pt, title_en))
            strings.append((f"{base}_A", aurora_pt, aurora_en))
            strings.append((f"{base}_E", eclipse_pt, eclipse_en))
            fields = [f'script = {script["option"]}', f'id = &"{option}"', f'title_key = "{base}_TITLE"', f'response_key = "{base}_{path}"']
            if requires(needs):
                fields.append(f"requires = {packed(requires(needs))}")
            options.append(writer.sub(f"option_{path}_{option}", fields))
        return writer.sub(f"choice_{path}_{value}", [f'script = {script["choice"]}', f'options = Array[{script["option"]}]([' + ", ".join(options) + "])"])
    if kind == "CUTSCENE":
        if value == "ending":
            return writer.resource("Resource", "res://data/saga/endings.tres")
        scene = os.path.join(ROOT, "data", "cutscenes", f"{value}.tres")
        return writer.resource("Resource", f"res://data/cutscenes/{value}.tres") if os.path.exists(scene) else ""
    resource = PROVISIONAL.get(value, value)
    return writer.resource("Resource", CONTENT_PATHS[family] % resource)


def endings_resource(endings, strings):
    writer = Writer()
    set_script = writer.resource("Script", "res://data/saga/saga_ending_set.gd")
    ending_script = writer.resource("Script", "res://data/saga/saga_ending.gd")
    refs = []
    for ending in endings:
        key = f"SAGA_END_{ending['id'].upper()}"
        strings.append((f"{key}_TITLE", ending["pt"], ending["en"]))
        keys = []
        conditions = []
        for index, row in enumerate(ending["lines"]):
            strings.append((f"{key}_{index + 1}", row[0], row[1]))
            keys.append(f"{key}_{index + 1}")
            conditions.append("" if row[2] == "—" else row[2])
        refs.append(writer.sub(ending["id"], [f"script = {ending_script}", f'id = &"{ending["id"]}"', f"path = {ending['path']}", f'fate = &"{ending["fate"]}"',
                                              f'title_key = "{key}_TITLE"', f"lines = {packed(keys)}", f"conditions = {packed(conditions)}"]))
    body = "\n".join(["[resource]", f"script = {set_script}", f"endings = Array[{ending_script}]([" + ", ".join(refs) + "])"])
    return writer.text('[gd_resource type="Resource" script_class="SagaEndingSet" format=3]', body)


def chapter_five(chapters, strings):
    text = open(WAY_OUT, encoding="utf-8").read()
    data = chapters[5]
    for path, encounter in (("A", "aurora_intro"), ("E", "eclipse_intro")):
        rows = data["lines"].get(("dialogue", path), [])
        refs = []
        for index, (who, text_pt, text_en, condition) in enumerate(rows):
            key = f"SAGA_C5_DIALOGUE_{path}{index + 1}"
            strings.append((key, text_pt, text_en))
            ident = f"c5_route_{path}_{index}"
            refs.append(f'SubResource("{ident}")')
            if f'id="{ident}"' not in text:
                block = "\n".join([f'[sub_resource type="Resource" id="{ident}"]', 'script = ExtResource("line")', f'speaker = &"{speaker(who, path)}"',
                                   f'text_key = "{key}"', f"requires = {packed(requires(condition))}", "", ""])
                text = text.replace(f'[sub_resource type="Resource" id="{encounter}"]', block + f'[sub_resource type="Resource" id="{encounter}"]', 1)
        start = text.index(f'id="{encounter}"]')
        before = re.compile(r"before = Array\[ExtResource\(\"line\"\)\]\(\[(.*?)\]\)")
        match = before.search(text, start)
        current = [item.strip() for item in match.group(1).split(",") if item.strip()]
        merged = [item for item in current if "c5_route_" not in item] + refs
        text = text[:match.start()] + 'before = Array[ExtResource("line")]([' + ", ".join(merged) + "])" + text[match.end():]
    open(WAY_OUT, "w", encoding="utf-8", newline="\n").write(text)


def campaign(numbers):
    text = open(CAMPAIGN, encoding="utf-8").read()
    text = re.sub(r'\[ext_resource type="Resource" path="res://data/saga/chapters/c\d\.tres" id="chapter_c\d"\]\n', "", text)
    lines = [f'[ext_resource type="Resource" path="res://data/saga/chapters/c{n}.tres" id="chapter_c{n}"]' for n in numbers if n != 5]
    text = text.replace('[ext_resource type="Resource" path="res://data/saga/the_way_out.tres" id="chapter"]',
                        '[ext_resource type="Resource" path="res://data/saga/the_way_out.tres" id="chapter"]\n' + "\n".join(lines), 1)
    refs = ", ".join('ExtResource("chapter")' if n == 5 else f'ExtResource("chapter_c{n}")' for n in numbers)
    text = re.sub(r'chapters = Array\[ExtResource\("chapter_type"\)\]\(\[.*?\]\)', f'chapters = Array[ExtResource("chapter_type")]([{refs}])', text)
    flags = "{\n" + ",\n".join(f'"{flag}": &"{beat}"' for flag, beat in FLAG_BEATS.items()) + "\n}"
    text = re.sub(r"\nflag_beats = Dictionary\[String, StringName\]\(\{.*?\}\)", "", text, flags=re.S)
    text = text.rstrip("\n") + f"\nflag_beats = Dictionary[String, StringName]({flags})\n"
    open(CAMPAIGN, "w", encoding="utf-8", newline="\n").write(text)


def write_strings(strings):
    raw = io.open(STRINGS, encoding="utf-8", newline="").read()
    rows = raw.split("\n")
    kept = [row for row in rows if not GENERATED_KEYS.match(row)]
    buffer = io.StringIO()
    out = csv.writer(buffer, lineterminator="\n")
    seen = set()
    for key, pt, en in strings:
        if key not in seen:
            seen.add(key)
            out.writerow([key, pt, en])
    block = buffer.getvalue().rstrip("\n")
    anchor = kept.index(STRING_ANCHOR)
    kept[anchor + 1:anchor + 1] = block.split("\n")
    io.open(STRINGS, "w", encoding="utf-8", newline="").write("\n".join(kept))


def intro_strings(intros, strings):
    for ident, rows in intros.items():
        for index, row in enumerate(rows):
            strings.append((f"SAGA_INTRO_{ident.upper()}_{index + 1}", row[3], row[4]))


def main():
    chapters, endings, economy, intros = parse()
    os.makedirs(CHAPTERS, exist_ok=True)
    strings = []
    numbers = sorted(chapters)
    for number in numbers:
        if number == 5:
            continue
        with open(os.path.join(CHAPTERS, f"c{number}.tres"), "w", encoding="utf-8", newline="\n") as handle:
            handle.write(chapter_resource(number, chapters[number], economy, strings))
    with open(ENDINGS, "w", encoding="utf-8", newline="\n") as handle:
        handle.write(endings_resource(endings, strings))
    chapter_five(chapters, strings)
    intro_strings(intros, strings)
    campaign(numbers)
    write_strings(strings)
    print(f"{len(numbers)} capítulos, {len(endings)} finais, {len(strings)} chaves")


if __name__ == "__main__":
    main()
