#!/usr/bin/env bash
# Every test, or those of the parts named: ./run-tests.sh [scene-kit] [daw-app] [concat-app]
# Unit and component tests need no display; each app's one spec drives the real
# window under a display of its own. The parts run side by side.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
. "$ROOT/env.sh"
OUT="$ROOT/build/tests"; mkdir -p "$OUT"
LIBS=(--lib "$ROOT/scene-kit" --lib "$ROOT/vendor/aether-ui" --lib "$ROOT/vendor/aether-ui/tests/lib" --lib "$ROOT/vendor/aether")

unit() {   # unit part file
    local name; name="$1-$(basename "$2" .ae)"
    if ! (cd "$ROOT/$1" && ae build "$2" --quick --lib . "${LIBS[@]}" -o "$OUT/$name") >"$OUT/$name.log" 2>&1; then
        echo "FAIL $name does not build"; grep -A4 '^error' "$OUT/$name.log" | head -20; return 1
    fi
    if (cd "$ROOT/$1" && timeout 120 "$OUT/$name") >"$OUT/$name.log" 2>&1; then
        echo "ok   $name: $(grep passing "$OUT/$name.log" | tr -s ' ')"
    else
        echo "FAIL $name"; grep -E 'FAIL|✗|panic' "$OUT/$name.log" | cut -c1-300 | head -30; return 1
    fi
}

app() {    # app part port
    local name="$1-app" display rc=1
    if ! (cd "$ROOT/$1" && ae build main.ae --quick --lib . "${LIBS[@]}" -DAETHER_UI_WITH_DRIVER -o "$OUT/$name" &&
          ae build tests/spec_app.ae --quick --lib . "${LIBS[@]}" -o "$OUT/$1-spec") >"$OUT/$name.log" 2>&1; then
        echo "FAIL $name does not build"; grep -A4 '^error' "$OUT/$name.log" | head -20; return 1
    fi
    export AETHER_UI_TEST_PORT="$2" AETHER_UI_NO_ANIMATION=1 LIBGL_ALWAYS_SOFTWARE=1 GTK_A11Y=none
    export FONTCONFIG_FILE="$ROOT/$1/assets/fonts.conf" SPEC_OUT="$OUT/$1-files"
    export XDG_CONFIG_HOME="$OUT/$1-files/config"
    rm -rf "$SPEC_OUT"; mkdir -p "$SPEC_OUT"
    exec 9<> <(:)
    Xvfb -displayfd 9 -screen 0 1700x1100x24 >/dev/null 2>&1 & local xvfb=$!
    read -r -t 10 display <&9 || { echo "FAIL $name: no Xvfb"; return 1; }
    (cd "$ROOT/$1" && DISPLAY=":$display" exec "$OUT/$name") >"$OUT/$name.log" 2>&1 & local pid=$!
    if timeout 120 "$OUT/$1-spec" >"$OUT/$1-spec.log" 2>&1; then
        echo "ok   $1 in its window: $(grep passing "$OUT/$1-spec.log" | tr -s ' ')"; rc=0
    else
        echo "FAIL $1 in its window"; grep -E 'FAIL|✗|panic' "$OUT/$1-spec.log" | cut -c1-300 | head -30
    fi
    kill "$pid" "$xvfb" 2>/dev/null; wait "$pid" "$xvfb" 2>/dev/null
    return $rc
}

parts=("$@"); [ ${#parts[@]} -gt 0 ] || parts=(scene-kit daw-app concat-app)
jobs=(); port=9341
for part in "${parts[@]}"; do
    for t in "$ROOT/$part"/tests/test_*.ae; do unit "$part" "tests/$(basename "$t")" & jobs+=($!); done
    port=$((port + 1))
    if [ -f "$ROOT/$part/main.ae" ]; then app "$part" $port & jobs+=($!); fi
done
bad=0; for j in "${jobs[@]}"; do wait "$j" || bad=1; done
exit $bad
