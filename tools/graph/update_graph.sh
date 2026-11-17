#!/usr/bin/env bash
set -euo pipefail

if ! command -v graphify-godot >/dev/null 2>&1; then
	echo "graphify-godot not found. Install: pip install graphifyy git+https://codeberg.org/Drathal/graphify-godot.git" >&2
	exit 1
fi

cd "$(git rev-parse --show-toplevel)"
PYTHONHASHSEED=0 GRAPHIFY_MAX_WORKERS=1 graphify-godot update . --force "$@"
grep -m1 "files ·" graphify-out/GRAPH_REPORT.md
