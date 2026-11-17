"""Ferramenta de inspeção visual (plano 03, seção 5.3).

  python tools/inspect/run.py capture ids=guardian out=t01 [light=neutral,refinery] [seed=7] [set=q12,ev,ia20,screen] [res=720p,1080p]
  python tools/inspect/run.py sheet out=t01 [ids=P6]
  python tools/inspect/run.py face out=t01 [ids=P6] [scale=8]
  python tools/inspect/run.py overlay out=t01 [ids=P6] [poses=guard,attack_1] [scale=4]
  python tools/inspect/run.py layers out=t01 [ids=P18]
  python tools/inspect/run.py leftovers out=t01 [ids=P18] [poses=guard] [scale=2]
  python tools/inspect/run.py compare before=t01 after=t02
  python tools/inspect/run.py measure out=t01 [ids=P18] [glow=<execução com glow>]
  python tools/inspect/run.py live out=t01 [ids=P6]
  python tools/inspect/run.py ghost out=t01 [ids=P18]
  python tools/inspect/run.py arms out=t01 [ids=P18] [live=<execução com set=live>]
  python tools/inspect/run.py standard id=guardian [leftovers=<execução>] [arms=<execução>] [ghost=<execução>] [live=<execução>]

A captura roda a Godot com janela, passo fixo de 60 Hz e APPDATA numa pasta
temporária, e confere que os saves do autor saem iguais. Saída em build/inspect/<out>/.
"""

import argparse
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "report"))
import sheets  # noqa: E402
import structure  # noqa: E402
import measures  # noqa: E402
import live  # noqa: E402
import ghost  # noqa: E402
import arms  # noqa: E402
import anchor_edit  # noqa: E402
import standard  # noqa: E402

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "compare"))
import compare  # noqa: E402
import leftovers  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUTPUT = os.path.join(ROOT, "build", "inspect")
DEFAULT_GODOT = "C:/Users/nickg/Downloads/Godot_v4.7.2-stable_win64_console.exe"
CAPTURE_SCENE = "res://tools/inspect/capture/capture.tscn"
SETS_SCRIPT = os.path.join(ROOT, "tools", "inspect", "capture", "sets.gd")
WINDOW = "1280x720"
FIXED_FPS = "60"
APP_NAME = "Duel of Fates"
SAVES = ("progress.cfg", "settings.cfg")
MIN_FREE_BYTES = 1 << 30
ANCHOR_CORRECTIONS = os.path.join(ROOT, "tools", "art", "pipeline", "anchor_corrections.json")
PIPELINE = os.path.join(ROOT, "tools", "art", "pipeline", "run.py")
EXIT_DISK = 6
EXIT_SAVES = 5


def user_folder():
    return os.path.join(os.environ.get("APPDATA", ""), "Godot", "app_userdata", APP_NAME)


def digest(path):
    if not os.path.exists(path):
        return None
    with open(path, "rb") as handle:
        return hashlib.sha256(handle.read()).hexdigest()


def save_hashes():
    return {name: digest(os.path.join(user_folder(), name)) for name in SAVES}


def option(options, key):
    for item in options:
        if item.startswith(key + "="):
            return item.split("=", 1)[1]
    return None


def run_capture(args):
    free = shutil.disk_usage(ROOT).free
    if free < MIN_FREE_BYTES:
        print(f"disk almost full ({free // (1 << 20)} MB free): capture refused", file=sys.stderr)
        return EXIT_DISK
    out = option(args.options, "out")
    if out:
        shutil.rmtree(os.path.join(OUTPUT, out), ignore_errors=True)
    before = save_hashes()
    temporary = tempfile.mkdtemp(prefix="dof_inspect_")
    env = dict(os.environ, APPDATA=temporary)
    command = [args.godot, "--path", ROOT, "--resolution", WINDOW, "--fixed-fps", FIXED_FPS, CAPTURE_SCENE, "--"] + args.options
    try:
        code = subprocess.call(command, env=env)
    finally:
        shutil.rmtree(temporary, ignore_errors=True)
    after = save_hashes()
    record_run(out, command, before, after)
    for name in SAVES:
        print(f"{name}: before {before[name]} after {after[name]}")
    if before != after:
        print("author saves changed during the capture", file=sys.stderr)
        return EXIT_SAVES
    return code


def modified_files():
    status = subprocess.run(["git", "-C", ROOT, "status", "--porcelain", "--untracked-files=no"], capture_output=True, text=True, encoding="utf-8")
    return [line[3:] for line in status.stdout.splitlines() if line.strip()]


def record_run(out, command, before, after):
    if not out:
        return
    path = os.path.join(OUTPUT, out, "manifest.json")
    if not os.path.exists(path):
        return
    with open(path, encoding="utf-8") as handle:
        manifest = json.load(handle)
    manifest["launcher"] = " ".join(["python", "tools/inspect/run.py", "capture"] + command[command.index("--") + 1:])
    manifest["godot"] = " ".join(["godot"] + command[1:]).replace(ROOT, ".")
    manifest["modified"] = modified_files()
    manifest["saves"] = {name: {"before": before[name], "after": after[name]} for name in SAVES}
    with open(path, "w", encoding="utf-8", newline="\n") as handle:
        json.dump(manifest, handle, indent="\t", ensure_ascii=False)
        handle.write("\n")


def groups():
    with open(SETS_SCRIPT, encoding="utf-8") as handle:
        text = handle.read()
    return {name: re.findall(r'"(\w+)"', items) for name, items in re.findall(r'"(\w+)": \[([^\]]*)\]', text)}


def expand(ids):
    if not ids:
        return None
    known = groups()
    result = []
    for item in ids.split(","):
        for name in known.get(item, [item]):
            if name not in result:
                result.append(name)
    return result


def run_folder(args):
    out = option(args.options, "out")
    folder = os.path.join(OUTPUT, out or "")
    if not out or not os.path.exists(os.path.join(folder, "manifest.json")):
        print("missing capture: give out=<run> of an existing capture", file=sys.stderr)
        return None
    return folder


def report(paths):
    for path in paths:
        print(os.path.relpath(path, ROOT).replace(os.sep, "/"))
    return 0 if paths else 1


def run_sheet(args):
    folder = run_folder(args)
    if folder is None:
        return 2
    return report(sheets.write_sheets(folder, expand(option(args.options, "ids"))))


def run_face(args):
    folder = run_folder(args)
    if folder is None:
        return 2
    scale = int(option(args.options, "scale") or sheets.SCALES[-1])
    return report(sheets.write_faces(folder, expand(option(args.options, "ids")), scale))


def run_overlay(args):
    folder = run_folder(args)
    if folder is None:
        return 2
    poses = option(args.options, "poses")
    poses = tuple(poses.split(",")) if poses else structure.OVERLAY_POSES
    scale = int(option(args.options, "scale") or structure.OVERLAY_SCALE)
    return report(structure.write_overlay(folder, expand(option(args.options, "ids")), poses, scale))


def run_layers(args):
    folder = run_folder(args)
    if folder is None:
        return 2
    return report(structure.write_layers(folder, expand(option(args.options, "ids"))))


def run_leftovers(args):
    folder = run_folder(args)
    if folder is None:
        return 2
    ids = expand(option(args.options, "ids"))
    poses = tuple((option(args.options, "poses") or "guard").split(","))
    scale = int(option(args.options, "scale") or leftovers.SHEET_SCALE)
    return report(leftovers.write_report(folder, ids) + leftovers.write_sheets(folder, ids, poses, scale))


def run_compare(args):
    before = option(args.options, "before")
    after = option(args.options, "after")
    folders = [os.path.join(OUTPUT, name or "") for name in (before, after)]
    if not before or not after or not all(os.path.exists(os.path.join(folder, "manifest.json")) for folder in folders):
        print("missing capture: give before=<run> after=<run> of existing captures", file=sys.stderr)
        return 2
    return report(compare.write_diff(folders[0], folders[1], os.path.join(folders[1], "compare", "diff_" + before)))


def run_measure(args):
    folder = run_folder(args)
    if folder is None:
        return 2
    glow = option(args.options, "glow")
    glow_folder = os.path.join(OUTPUT, glow) if glow else None
    if glow_folder and not os.path.exists(os.path.join(glow_folder, "manifest.json")):
        print("missing capture: glow=<run> must be an existing capture", file=sys.stderr)
        return 2
    return report(measures.write(folder, expand(option(args.options, "ids")), glow_folder))


def run_live(args):
    folder = run_folder(args)
    if folder is None:
        return 2
    return report(live.write(folder, expand(option(args.options, "ids"))))


def run_ghost(args):
    folder = run_folder(args)
    if folder is None:
        return 2
    return report(ghost.write(folder, expand(option(args.options, "ids"))))


def run_arms(args):
    folder = run_folder(args)
    if folder is None:
        return 2
    live_name = option(args.options, "live")
    live_folder = os.path.join(OUTPUT, live_name) if live_name else None
    return report(arms.write(folder, expand(option(args.options, "ids")), live_folder))


def run_anchor(args):
    options = dict(item.split("=", 1) for item in args.options if "=" in item)
    identifier, frame = options.pop("id", None), options.pop("frame", None)
    values = anchor_edit.parse(options)
    if not identifier or not frame or not values:
        print("anchor: informe id=, frame= e ao menos uma de neck=, eye=, shoulder_front=, shoulder_back=, eye_visible=")
        return 2
    print(anchor_edit.apply_edit(ANCHOR_CORRECTIONS, identifier, frame, values))
    return subprocess.call([sys.executable, PIPELINE, "anchors", identifier])


def run_standard(args):
    identifier = option(args.options, "id")
    if not identifier:
        print("give id=<character>", file=sys.stderr)
        return 1
    runs = {f"{key}_run": option(args.options, key) for key in ("leftovers", "arms", "ghost", "live")}
    return report(standard.write(OUTPUT, identifier, runs))


def build_parser():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    commands = parser.add_subparsers(dest="command", required=True)
    capture = commands.add_parser("capture", help="captura em execução (Godot com janela)")
    capture.add_argument("--godot", default=os.environ.get("GODOT", DEFAULT_GODOT))
    capture.add_argument("options", nargs="*", help="ids=, out=, light=, seed=, set=q12|ev|ia20|screen|layers|leftovers|blade|live|finisher|ghost|arms, res=720p|1080p, synthetic=1")
    capture.set_defaults(handler=run_capture)
    sheet = commands.add_parser("sheet", help="folhas lado a lado (Q12 e EV) em x1, x4 e x8")
    sheet.add_argument("options", nargs="*", help="out=, ids=")
    sheet.set_defaults(handler=run_sheet)
    face = commands.add_parser("face", help="rostos ampliados (Q12), recortados pelo olho do rig")
    face.add_argument("options", nargs="*", help="out=, ids=, scale=")
    face.set_defaults(handler=run_face)
    overlay = commands.add_parser("overlay", help="pontos do rig (ombros, cotovelos, mãos, empunhadura, cabo, olho) sobre o quadro")
    overlay.add_argument("options", nargs="*", help="out=, ids=, poses=, scale=")
    overlay.set_defaults(handler=run_overlay)
    layers = commands.add_parser("layers", help="camadas visíveis com z e peças fora da lista do C3 (captura com set=layers)")
    layers.add_argument("options", nargs="*", help="out=, ids=")
    layers.set_defaults(handler=run_layers)
    remains = commands.add_parser("leftovers", help="sobras, origem por peça, escala do quadro (K3) e folha fonte | manequim | quadro (captura com set=leftovers)")
    remains.add_argument("options", nargs="*", help="out=, ids=, poses=, scale=")
    remains.set_defaults(handler=run_leftovers)
    diff = commands.add_parser("compare", help="antes/depois pixel a pixel entre duas execuções")
    diff.add_argument("options", nargs="*", help="before=, after=")
    diff.set_defaults(handler=run_compare)
    measure = commands.add_parser("measure", help="ΔE por região, linhas, slots e emissão no rosto, perfil da lâmina (captura com set=leftovers e set=blade)")
    measure.add_argument("options", nargs="*", help="out=, ids=, glow=")
    measure.set_defaults(handler=run_measure)
    vivid = commands.add_parser("live", help="resumo das métricas vivas por tick (captura com set=live)")
    vivid.add_argument("options", nargs="*", help="out=, ids=")
    vivid.set_defaults(handler=run_live)
    double = commands.add_parser("ghost", help="duplicação corporal por tick: tabela CSV, resumo e folha dos renders separados (captura com set=ghost)")
    double.add_argument("options", nargs="*", help="out=, ids=")
    double.set_defaults(handler=run_ghost)
    limbs = commands.add_parser("arms", help="Rodada 1: braços, juntas, empunhaduras e tronco por personagem, JSON e resumo (captura com set=arms; live= acrescenta o IA20)")
    limbs.add_argument("options", nargs="*", help="out=, ids=, live=")
    limbs.set_defaults(handler=run_arms)
    norm = commands.add_parser("standard", help="padrão de personagem novo (plano 03 §5.4): itens do quadro e da paleta, mais leftovers/measure, arms, ghost e live das execuções dadas")
    norm.add_argument("options", nargs="*", help="id=, leftovers=, arms=, ghost=, live=")
    norm.set_defaults(handler=run_standard)
    anchor = commands.add_parser("anchor", help="corrige uma âncora do quadro (tools/art/pipeline/anchor_corrections.json) e regrava o body_frames.tres pelo pipeline")
    anchor.add_argument("options", nargs="*", help="id=, frame=, neck=x,y, eye=x,y, shoulder_front=x,y, shoulder_back=x,y, eye_visible=0|1")
    anchor.set_defaults(handler=run_anchor)
    return parser


def main(argv=None):
    args = build_parser().parse_args(argv)
    return args.handler(args)


if __name__ == "__main__":
    sys.exit(main())
