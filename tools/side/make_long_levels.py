"""Long platform levels (AT-82, AT-83, AT-84): writes data/side/levels/<id>.tres from the approved sheets in content/SIDE_ACTION.md."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
LEVELS = ROOT / "data" / "side" / "levels"
GROUND = 35.0

ENEMY_KINDS = {
    "blade": dict(character="guardian", tactic=0, outfit_index=1, armored=True, health_ratio=0.17, attack_range=87.0, sight_range=410.0, vertical_range=105.0, attack_interval=1.35, patrol_range=120.0),
    "shooter": dict(character="corsair", tactic=1, outfit_index=1, armored=True, health_ratio=0.26, attack_range=510.0, sight_range=535.0, vertical_range=83.0, attack_interval=1.8, retreat_range=200.0),
    "ledge_shooter": dict(character="corsair", tactic=1, outfit_index=1, armored=True, health_ratio=0.26, attack_range=510.0, sight_range=535.0, vertical_range=140.0, attack_interval=2.6),
    "shield": dict(character="bastion", tactic=2, outfit_index=2, armored=True, health_ratio=0.24, attack_range=98.0, sight_range=380.0, vertical_range=135.0, attack_interval=2.7, patrol_range=100.0),
    "turret": dict(character="lynx", tactic=3, outfit_index=1, armored=True, health_ratio=0.22, attack_range=490.0, sight_range=510.0, vertical_range=170.0, attack_interval=2.1),
    "heavy": dict(character="forge", tactic=4, outfit_index=1, armored=True, health_ratio=0.26, attack_range=112.0, sight_range=430.0, vertical_range=110.0, attack_interval=2.1, patrol_range=100.0),
    "sniper": dict(character="holster", tactic=6, outfit_index=1, armored=True, health_ratio=0.2, attack_range=900.0, sight_range=950.0, vertical_range=220.0, attack_interval=3.2, retreat_range=180.0),
    "grenadier": dict(character="ember", tactic=7, outfit_index=1, armored=True, health_ratio=0.22, attack_range=460.0, sight_range=520.0, vertical_range=160.0, attack_interval=2.6, retreat_range=150.0),
    "acrobat": dict(character="wasp", tactic=8, outfit_index=1, armored=True, health_ratio=0.2, attack_range=90.0, sight_range=480.0, vertical_range=200.0, attack_interval=1.6),
    "adept": dict(character="echo", tactic=9, outfit_index=1, armored=True, health_ratio=0.22, attack_range=380.0, sight_range=460.0, vertical_range=140.0, attack_interval=3.0, retreat_range=160.0),
}


BOSSES = {"boss_corsair": ("corsair", 0.7), "boss_heron": ("heron", 0.67), "boss_forge": ("forge", 0.86), "boss_lynx": ("lynx", 0.75)}


def ground(x0, x1):
    return (x0, -GROUND, x1 - x0, GROUND)


def block(x0, x1, top):
    return (x0, -GROUND, x1 - x0, top + GROUND)


def ledge(x0, width, top):
    return (x0, top - 15.0, width, 15.0)


REFINERY = dict(
    file="refinery_conduits", id="side_refinery", title="SIDE_REFINERY", briefing="SIDE_REFINERY_BRIEF", arena="refinery_platform",
    surface=0, loot_color="Color(0.72, 0.85, 0.85, 1)", start=(-1490.0, 0.0), bounds=(-1640.0, -255.0, 7240.0, 1100.0),
    exit=(5380.0, -8.0, 108.0, 120.0), needs_clear=False,
    platforms=[ground(-1640, -630), ground(-517, 1350), ground(1500, 2060), ground(2170, 2660), ground(2770, 5600)],
    one_way=[ledge(-1240, 278, 116), ledge(-580, 70, 53), ledge(-200, 200, 110), ledge(640, 160, 116), ledge(2300, 180, 120), ledge(4700, 260, 135)],
    checkpoints=[(40.0, 0.0), (1540.0, 0.0), (2840.0, 0.0), (4240.0, 0.0)],
    sections=[
        dict(id="mouth", start=-1.0e9, loot=(-1100.0, 116.0), cue=0),
        dict(id="valves", start=0.0, kind=2, title="SIDE_REFINERY_VALVES", loot=(720.0, 116.0), cue=1),
        dict(id="double_gap", start=1500.0, loot=(2390.0, 120.0), cue=1),
        dict(id="hangar", start=2800.0, kind=1, arena=(2800.0, -35.0, 1400.0, 420.0), title="SIDE_REFINERY_HANGAR", loot=(4150.0, 0.0), cue=2),
        dict(id="gate", start=4200.0, kind=6, area=(5380.0, -8.0, 108.0, 120.0), seconds=45.0, title="SIDE_REFINERY_GATE", loot=(5050.0, 0.0), cue=2),
    ],
    devices=[
        dict(kind=0, section=1, rect=(300.0, 0.0, 30.0, 80.0)),
        dict(kind=0, section=1, rect=(760.0, 0.0, 30.0, 80.0)),
        dict(kind=0, section=1, rect=(1180.0, 0.0, 30.0, 80.0), opens=[3]),
        dict(kind=5, section=1, rect=(1350.0, -35.0, 150.0, 35.0)),
    ],
    enemies=[
        ("blade", 0, -1100.0, 0.0), ("blade", 0, -300.0, 0.0), ("ledge_shooter", 0, -120.0, 110.0),
        ("blade", 1, 520.0, 0.0), ("shooter", 1, 1000.0, 0.0), ("shield", 1, 1250.0, 0.0),
        ("blade", 2, 1850.0, 0.0), ("blade", 2, 2350.0, 0.0), ("grenadier", 2, 2550.0, 0.0),
        ("shield", 3, 3400.0, 0.0), ("heavy", 3, 3750.0, 0.0),
        ("blade", 3, 3300.0, 0.0, 1), ("blade", 3, 3950.0, 0.0, 1), ("adept", 3, 3650.0, 0.0, 1),
        ("sniper", 4, 4830.0, 135.0), ("blade", 4, 4600.0, 0.0), ("blade", 4, 5100.0, 0.0),
    ],
)

MINE = dict(
    file="crossfire_mine", id="side_crossfire", title="SIDE_CROSSFIRE", briefing="SIDE_CROSSFIRE_BRIEF", arena="crystal_mine",
    surface=1, loot_color="Color(0.69, 0.59, 1, 1)", start=(-1440.0, 0.0), bounds=(-1600.0, -255.0, 7400.0, 1100.0),
    exit=(5640.0, -8.0, 108.0, 120.0), needs_clear=True,
    platforms=[(-1600.0, -42.0, 7400.0, 42.0)],
    one_way=[ledge(-1030, 310, 105), ledge(-250, 210, 120), ledge(700, 260, 129), ledge(1850, 220, 110), ledge(2300, 200, 150), ledge(3700, 220, 145), ledge(4100, 160, 110)],
    checkpoints=[(40.0, 0.0), (1540.0, 0.0), (2940.0, 0.0), (4340.0, 0.0)],
    boss_difficulty="hard",
    sections=[
        dict(id="rails", start=-1.0e9, loot=(-880.0, 105.0), cue=1),
        dict(id="generators", start=0.0, kind=3, title="SIDE_CROSSFIRE_GENERATORS", loot=(830.0, 129.0), cue=1),
        dict(id="shaft", start=1500.0, loot=(2400.0, 150.0), cue=1),
        dict(id="cells", start=2900.0, kind=4, title="SIDE_CROSSFIRE_CELLS", loot=(4170.0, 110.0), cue=1),
        dict(id="crystal", start=4300.0, kind=7, arena=(4500.0, -42.0, 1100.0, 420.0), cue=3),
    ],
    devices=[
        dict(kind=2, section=1, rect=(420.0, 0.0, 40.0, 90.0), health=40.0),
        dict(kind=2, section=1, rect=(1150.0, 0.0, 40.0, 90.0), health=40.0),
        dict(kind=3, section=3, rect=(3200.0, 0.0, 40.0, 90.0)),
        dict(kind=3, section=3, rect=(3560.0, 0.0, 40.0, 90.0)),
        dict(kind=3, section=3, rect=(4040.0, 0.0, 40.0, 90.0)),
    ],
    enemies=[
        ("boss_corsair", 4, 5200.0, 0.0),
        ("shield", 0, -1250.0, 0.0), ("ledge_shooter", 0, -880.0, 105.0), ("ledge_shooter", 0, -150.0, 120.0),
        ("turret", 1, 830.0, 129.0), ("shooter", 1, 1350.0, 0.0),
        ("grenadier", 2, 2650.0, 0.0), ("blade", 2, 2000.0, 0.0), ("blade", 2, 2450.0, 0.0),
        ("sniper", 3, 3810.0, 145.0), ("shield", 3, 3400.0, 0.0), ("blade", 3, 3900.0, 0.0),
    ],
)


ROOFTOPS = dict(
    file="suspended_rooftops", id="side_rooftops", title="SIDE_ROOFTOPS", briefing="SIDE_ROOFTOPS_BRIEF", arena="neon_rooftop",
    surface=2, loot_color="Color(0.49, 1, 0.78, 1)", start=(-1580.0, 0.0), bounds=(-1750.0, -255.0, 7800.0, 1100.0),
    exit=(5840.0, -8.0, 108.0, 120.0), needs_clear=False, boss_difficulty="normal",
    platforms=[ground(-1750, -850), block(-850, -510, 85), block(-510, -148, 158), block(-148, 242, 232), block(242, 512, 143),
               ground(512, 2900), ground(3010, 3600), ground(3850, 6050)],
    one_way=[ledge(-930, 80, 45), ledge(-590, 80, 122), ledge(-228, 80, 196), ledge(-653, 125, 219),
             ledge(1500, 200, 120), ledge(2050, 220, 125), (3600.0, -15.0, 250.0, 15.0), ledge(3650, 150, -90)],
    checkpoints=[(1040.0, 0.0), (3060.0, 0.0), (4740.0, 0.0)],
    sections=[
        dict(id="climb", start=-1.0e9, loot=(-590.0, 219.0), cue=0),
        dict(id="antennas", start=1000.0, kind=3, title="SIDE_ROOFTOPS_EMITTERS", loot=(1905.0, 0.0), cue=1),
        dict(id="cable_bridge", start=3000.0, kind=5, title="SIDE_ROOFTOPS_CONSOLE", area=(4250.0, -20.0, 440.0, 220.0), seconds=30.0,
             waves=[0.0, 9.0, 18.0], loot=(3725.0, -90.0), cue=2),
        dict(id="terrace", start=4700.0, kind=7, arena=(4800.0, -35.0, 1000.0, 420.0), cue=3),
    ],
    devices=[
        dict(kind=2, section=1, rect=(1300.0, 0.0, 40.0, 90.0), health=40.0),
        dict(kind=2, section=1, rect=(1850.0, 0.0, 40.0, 90.0), health=40.0),
        dict(kind=2, section=1, rect=(2450.0, 0.0, 40.0, 90.0), health=40.0),
    ],
    enemies=[
        ("boss_heron", 3, 5300.0, 0.0),
        ("shield", 0, 50.0, 232.0), ("heavy", 0, 347.0, 143.0),
        ("acrobat", 1, 1700.0, 0.0, 0, dict(jump_points=[(1600.0, 120.0), (2160.0, 125.0), (1400.0, 0.0)])),
        ("shooter", 1, 2650.0, 0.0), ("blade", 1, 2250.0, 0.0),
        ("acrobat", 2, 4050.0, 0.0, 1, dict(jump_points=[(4100.0, 0.0), (4500.0, 0.0), (3950.0, 0.0)])),
        ("shooter", 2, 3950.0, 0.0, 2), ("blade", 2, 4650.0, 0.0, 2),
        ("shield", 2, 4600.0, 0.0, 3), ("adept", 2, 3900.0, 0.0, 3),
    ],
)

FORGE = dict(
    file="forge_passage", id="side_forge", title="SIDE_FORGE", briefing="SIDE_FORGE_BRIEF", arena="magma_forge",
    surface=3, loot_color="Color(1, 0.57, 0.29, 1)", start=(-1630.0, 0.0), bounds=(-1800.0, -255.0, 8250.0, 1100.0),
    exit=(6240.0, -8.0, 108.0, 120.0), needs_clear=False, boss_difficulty="hard",
    platforms=[ground(-1800, -1000), ground(-890, -300), ground(-190, 1650), ground(1800, 6450),
               block(2200, 2300, 90), block(2750, 2850, 90)],
    one_way=[ledge(-1250, 150, 110), ledge(-650, 140, 100), ledge(1390, 120, 125), ledge(2140, 60, 45), ledge(2690, 60, 45)],
    checkpoints=[(690.0, 0.0), (1840.0, 0.0), (3540.0, 0.0), (5040.0, 0.0)],
    sections=[
        dict(id="broken_platforms", start=-1.0e9, loot=(-1175.0, 0.0), cue=0),
        dict(id="foundry", start=650.0, kind=2, title="SIDE_FORGE_LEVERS", loot=(1450.0, 125.0), cue=1),
        dict(id="presses", start=1800.0, loot=(2525.0, 0.0), cue=1),
        dict(id="yard", start=3500.0, kind=1, arena=(3600.0, -35.0, 1300.0, 420.0), title="SIDE_FORGE_YARD", loot=(4850.0, 0.0), cue=2),
        dict(id="forge_chamber", start=5000.0, kind=7, arena=(5100.0, -35.0, 1100.0, 420.0), cue=3),
    ],
    devices=[
        dict(kind=0, section=1, rect=(900.0, 0.0, 30.0, 80.0)),
        dict(kind=0, section=1, rect=(1450.0, 0.0, 30.0, 80.0), opens=[2]),
        dict(kind=5, section=1, rect=(1650.0, -35.0, 150.0, 35.0)),
    ],
    enemies=[
        ("boss_forge", 4, 5650.0, 0.0),
        ("blade", 0, -600.0, 0.0), ("shooter", 0, 200.0, 0.0), ("blade", 0, 450.0, 0.0),
        ("heavy", 1, 1200.0, 0.0), ("grenadier", 1, 1550.0, 0.0),
        ("acrobat", 2, 2500.0, 0.0, 0, dict(jump_points=[(2250.0, 90.0), (2800.0, 90.0), (2525.0, 0.0)])), ("blade", 2, 2600.0, 0.0), ("blade", 2, 3100.0, 0.0),
        ("shield", 3, 4000.0, 0.0), ("heavy", 3, 4400.0, 0.0), ("adept", 3, 4700.0, 0.0),
        ("blade", 3, 3750.0, 0.0, 1), ("blade", 3, 4750.0, 0.0, 1), ("shooter", 3, 4300.0, 0.0, 1),
    ],
)


DECK = dict(
    file="skyborne_deck", id="side_deck", title="SIDE_DECK", briefing="SIDE_DECK_BRIEF", arena="skyborne_deck",
    surface=4, loot_color="Color(0.95, 0.86, 0.45, 1)", start=(-1550.0, 0.0), bounds=(-1700.0, -255.0, 8000.0, 1100.0),
    exit=(6090.0, -8.0, 108.0, 120.0), needs_clear=False, boss_difficulty="hard",
    platforms=[ground(-1700, 2500), ground(2610, 6300), block(-900, -780, 70), block(-200, -60, 80), block(3000, 3120, 200)],
    one_way=[ledge(-1300, 200, 60), ledge(1450, 200, 129), ledge(1600, 150, 190), ledge(2100, 200, 140),
             ledge(2900, 100, 50), ledge(2900, 100, 100), ledge(2900, 100, 150),
             ledge(3120, 100, 150), ledge(3120, 100, 100), ledge(3120, 100, 50)],
    checkpoints=[(740.0, 0.0), (2650.0, 0.0), (3740.0, 0.0), (4990.0, 0.0)],
    sections=[
        dict(id="cargo_ramp", start=-1.0e9, loot=(-740.0, 0.0), cue=0),
        dict(id="deck_towers", start=700.0, kind=3, title="SIDE_DECK_TOWERS", loot=(1675.0, 190.0), cue=1),
        dict(id="mast", start=2600.0, loot=(3060.0, 200.0), cue=1),
        dict(id="command_bridge", start=3700.0, kind=2, title="SIDE_DECK_LOCKS", loot=(4300.0, 0.0), cue=2),
        dict(id="gate_control", start=4950.0, kind=7, arena=(5050.0, -35.0, 1000.0, 420.0), cue=3),
    ],
    devices=[
        dict(kind=2, section=1, rect=(1200.0, 0.0, 40.0, 110.0), health=50.0),
        dict(kind=2, section=1, rect=(1900.0, 0.0, 40.0, 110.0), health=50.0),
        dict(kind=1, section=3, rect=(3850.0, 0.0, 30.0, 80.0), opens=[5]),
        dict(kind=1, section=3, rect=(4050.0, 0.0, 30.0, 80.0), opens=[6]),
        dict(kind=1, section=3, rect=(4250.0, 0.0, 30.0, 80.0), opens=[7]),
        dict(kind=4, section=3, rect=(4900.0, 0.0, 30.0, 70.0)),
        dict(kind=4, section=3, rect=(4900.0, 70.0, 30.0, 70.0)),
        dict(kind=4, section=3, rect=(4900.0, 140.0, 30.0, 90.0)),
    ],
    enemies=[
        ("boss_lynx", 4, 5600.0, 0.0),
        ("blade", 0, -500.0, 0.0), ("blade", 0, 300.0, 0.0), ("shooter", 0, 550.0, 0.0),
        ("turret", 1, 1550.0, 129.0), ("sniper", 1, 2200.0, 140.0), ("blade", 1, 2350.0, 0.0),
        ("acrobat", 2, 2800.0, 0.0, 0, dict(jump_points=[(3060.0, 200.0), (2700.0, 0.0), (3400.0, 0.0)])), ("grenadier", 2, 3500.0, 0.0),
        ("blade", 3, 4500.0, 0.0), ("adept", 3, 4650.0, 0.0), ("shield", 3, 4800.0, 0.0),
    ],
)


ROOFTOPS_SAGA = dict(ROOFTOPS)
ROOFTOPS_SAGA.update(
    file="suspended_rooftops_saga", id="side_rooftops_saga", briefing="SIDE_ROOFTOPS_SAGA_BRIEF",
    bounds=(-1750.0, -255.0, 6750.0, 1100.0), exit=(4780.0, -8.0, 108.0, 120.0),
    platforms=ROOFTOPS["platforms"][:-1] + [ground(3850, 5000)],
    checkpoints=ROOFTOPS["checkpoints"][:2],
    sections=ROOFTOPS["sections"][:3],
    enemies=[enemy for enemy in ROOFTOPS["enemies"] if not enemy[0].startswith("boss_")],
)
ROOFTOPS_SAGA.pop("boss_difficulty")


def vec(values):
    return ", ".join(f"{v:g}" for v in values)


def rect(values):
    return f"Rect2({vec(values)})"


MUSIC = {"refinery_conduits": "side_refinery_conduits", "crossfire_mine": "side_crossfire_mine", "suspended_rooftops": "side_suspended_rooftops",
         "forge_passage": "side_forge_passage", "skyborne_deck": "side_skyborne_deck", "suspended_rooftops_saga": "side_suspended_rooftops"}


def write(level):
    characters = sorted({ENEMY_KINDS[e[0]]["character"] if e[0] in ENEMY_KINDS else BOSSES[e[0]][0] for e in level["enemies"]})
    out = ['[gd_resource type="Resource" script_class="SideLevelData" format=3]', "",
           '[ext_resource type="Script" path="res://data/side/side_level_data.gd" id="level"]',
           '[ext_resource type="Script" path="res://data/side/side_enemy_data.gd" id="enemy"]',
           '[ext_resource type="Script" path="res://data/side/side_section_data.gd" id="section_type"]',
           '[ext_resource type="Script" path="res://data/side/side_objective_data.gd" id="objective_type"]',
           '[ext_resource type="Script" path="res://data/side/side_device_data.gd" id="device_type"]',
           f'[ext_resource type="Resource" path="res://data/arenas/{level["arena"]}.tres" id="arena"]']
    for name in characters:
        out.append(f'[ext_resource type="Resource" path="res://data/characters/{name}/{name}.tres" id="{name}"]')
    out.append('[ext_resource type="Resource" path="res://data/powers/pull.tres" id="pull"]')
    out.append('[ext_resource type="Script" path="res://data/powers/power_data.gd" id="power_type"]')
    if level.get("boss_difficulty"):
        out.append(f'[ext_resource type="Resource" path="res://data/balance/ai/difficulty_{level["boss_difficulty"]}.tres" id="difficulty"]')
    if level["file"] in MUSIC:
        out.append(f'[ext_resource type="Resource" path="res://data/audio/{MUSIC[level["file"]]}_music.tres" id="music"]')
    out.append("")
    for index, entry in enumerate(level["enemies"]):
        kind, section, x, y = entry[:4]
        wave = entry[4] if len(entry) > 4 else 0
        extra = entry[5] if len(entry) > 5 else {}
        out += [f'[sub_resource type="Resource" id="enemy_{index}"]', 'script = ExtResource("enemy")']
        if kind in BOSSES:
            name, health = BOSSES[kind]
            out += [f'character = ExtResource("{name}")', "tactic = 5", "outfit_index = 0", "armored = false", f"health_ratio = {health}"]
        else:
            data = ENEMY_KINDS[kind]
            out += [f'character = ExtResource("{data["character"]}")', f'tactic = {data["tactic"]}', f'outfit_index = {data["outfit_index"]}',
                    f'armored = {"true" if data["armored"] else "false"}']
            for key in ("health_ratio", "attack_range", "sight_range", "vertical_range", "attack_interval", "patrol_range", "retreat_range"):
                if key in data:
                    out.append(f"{key} = {data[key]:g}" if key != "health_ratio" else f"{key} = {data[key]}")
            if kind == "adept":
                out.append('powers = Array[ExtResource("power_type")]([ExtResource("pull")])')
            if extra.get("jump_points"):
                out.append("jump_points = PackedVector2Array(" + ", ".join(vec(p) for p in extra["jump_points"]) + ")")
        out += [f"spawn = Vector2({x:g}, {y:g})", "facing = -1", f"section = {section}", f"wave = {wave}", ""]
    for index, data in enumerate(level["sections"]):
        if "kind" in data:
            out += [f'[sub_resource type="Resource" id="objective_{index}"]', 'script = ExtResource("objective_type")', f'kind = {data["kind"]}']
            if "title" in data:
                out.append(f'title_key = "{data["title"]}"')
            if "area" in data:
                out.append(f'area = {rect(data["area"])}')
            if "seconds" in data:
                out.append(f'seconds = {data["seconds"]:g}')
            if "waves" in data:
                out.append("wave_seconds = PackedFloat32Array(" + vec(data["waves"]) + ")")
            out.append("")
        out += [f'[sub_resource type="Resource" id="section_{index}"]', 'script = ExtResource("section_type")', f'id = &"{data["id"]}"',
                f'start_x = {data["start"]:g}' if data["start"] > -1.0e8 else "start_x = -1e+09"]
        if "kind" in data:
            out.append(f'objective = SubResource("objective_{index}")')
        if "arena" in data:
            out.append(f'arena = {rect(data["arena"])}')
        if "loot" in data:
            out += [f'loot_position = Vector2({vec(data["loot"])})', "has_loot = true"]
        out += [f'music_cue = {data["cue"]}', ""]
    for index, data in enumerate(level["devices"]):
        out += [f'[sub_resource type="Resource" id="device_{index}"]', 'script = ExtResource("device_type")', f'kind = {data["kind"]}',
                f'section = {data["section"]}', f'rect = {rect(data["rect"])}', f'health = {data.get("health", 0.0):g}']
        if data.get("opens"):
            out.append(f'opens = PackedInt32Array({vec(data["opens"])})')
        out.append("")
    out += ["[resource]", 'script = ExtResource("level")', f'id = &"{level["id"]}"', f'title_key = &"{level["title"]}"', f'briefing_key = &"{level["briefing"]}"',
            'arena = ExtResource("arena")', f'start_position = Vector2({vec(level["start"])})', "start_facing = 1", f'world_bounds = {rect(level["bounds"])}',
            "platforms = Array[Rect2]([" + ", ".join(rect(p) for p in level["platforms"]) + "])",
            "one_way_platforms = Array[Rect2]([" + ", ".join(rect(p) for p in level["one_way"]) + "])",
            "checkpoints = PackedVector2Array(" + ", ".join(vec(c) for c in level["checkpoints"]) + ")",
            'enemies = Array[ExtResource("enemy")]([' + ", ".join(f'SubResource("enemy_{i}")' for i in range(len(level["enemies"]))) + "])",
            f'exit_area = {rect(level["exit"])}', f'needs_clear = {"true" if level["needs_clear"] else "false"}', f'surface_index = {level["surface"]}',
            f'loot_color = {level["loot_color"]}',
            'sections = Array[ExtResource("section_type")]([' + ", ".join(f'SubResource("section_{i}")' for i in range(len(level["sections"]))) + "])",
            'devices = Array[ExtResource("device_type")]([' + ", ".join(f'SubResource("device_{i}")' for i in range(len(level["devices"]))) + "])"]
    if level.get("boss_difficulty"):
        out.append('boss_difficulty = ExtResource("difficulty")')
    if level["file"] in MUSIC:
        out.append('music = ExtResource("music")')
    (LEVELS / f'{level["file"]}.tres').write_text("\n".join(out) + "\n", encoding="utf-8", newline="\n")


def main():
    for level in (REFINERY, MINE, ROOFTOPS, FORGE, DECK, ROOFTOPS_SAGA):
        write(level)
        print(f'{level["file"]}: {len(level["sections"])} seções, {len(level["enemies"])} inimigos, {len(level["devices"])} dispositivos')


if __name__ == "__main__":
    main()
