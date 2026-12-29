#!/usr/bin/env bash
# How long Concaet's effects take by this computer's graphics card and by its processor, and
# whether they look the same, and how long whole frames do: ./card-speed.sh. A minute or two;
# ./card-speed.sh frames for the frames alone, a few seconds.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
. "$ROOT/env.sh"
mkdir -p "$ROOT/build"
cd "$ROOT/concaet-app"
ae build tests/card_speed.ae --lib . --lib "$ROOT/scene-kit" --lib "$ROOT/vendor/aether-ui" --lib "$ROOT/vendor/ae2d" --lib "$ROOT/vendor/aether" \
    -o "$ROOT/build/card-speed" >"$ROOT/build/card-speed.log" 2>&1 || { grep -A5 '^error' "$ROOT/build/card-speed.log" || tail -20 "$ROOT/build/card-speed.log"; exit 1; }
exec "$ROOT/build/card-speed" "$@"
