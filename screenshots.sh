#!/usr/bin/env bash
# The pictures in the apps' READMEs, made again: ./screenshots.sh [daw-app] [concaet-app]
# Each app runs unseen and is driven by its tests/shots.ae, over songs and films made here.
# They go to <app>/screenshots, at twice the size, for a screen that shows it.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
. "$ROOT/env.sh"
. "$ROOT/window.sh"
OUT="$ROOT/build/shots"; mkdir -p "$OUT"
LIBS=(--lib . --lib "$ROOT/scene-kit" --lib "$ROOT/vendor/aether-ui" --lib "$ROOT/vendor/aether-ui/tests/lib" --lib "$ROOT/vendor/ae2d" --lib "$ROOT/vendor/aether")

shots() {  # shots part port
    if [ "${REBUILD:-1}" = 1 ] && ! (cd "$ROOT/$1" && ae build main.ae --units=auto "${LIBS[@]}" -DAETHER_UI_WITH_DRIVER -o "$OUT/$1" &&
          ae build tests/shots.ae --quick "${LIBS[@]}" -o "$OUT/$1-shots") >"$OUT/$1.build.log" 2>&1; then
        echo "FAIL $1 does not build"; grep -A4 '^error' "$OUT/$1.build.log" | head -20; return 1
    fi
    # Whisper's Base, for the transcript: where the app keeps it for whoever runs this.
    export GDK_SCALE=2 LONGEST=300 CONCAET_MODELS="${CONCAET_MODELS:-$HOME/.config/concaet/models}"
    in_window "$1" "$2" "$OUT/$1-files" 3200x2000x24 "$OUT/$1" "$OUT/$1-shots" || { echo "FAIL $1"; return 1; }
    mkdir -p "$ROOT/$1/screenshots"
    local png
    for png in "$OUT/$1-files"/shots/*.png; do cp "$png" "$ROOT/$1/screenshots/" && echo "$1/screenshots/$(basename "$png")"; done
}

parts=("$@"); [ ${#parts[@]} -gt 0 ] || parts=(daw-app concaet-app)
jobs=(); port=9361
for part in "${parts[@]}"; do port=$((port + 1)); shots "$part" $port & jobs+=($!); done
bad=0; for j in "${jobs[@]}"; do wait "$j" || bad=1; done
exit $bad
