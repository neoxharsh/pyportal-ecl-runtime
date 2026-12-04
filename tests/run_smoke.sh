#!/usr/bin/env sh
set -eu
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
mkdir -p "$ROOT/build"
python3 "$ROOT/tools/eclc.py" "$ROOT/tests/smoke.ecl" -o "$ROOT/build/smoke.ecb"
"$ROOT/build/ecl-run" "$ROOT/build/smoke.ecb"
