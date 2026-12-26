#!/usr/bin/env bash
# Every test, or those of the parts named: ./run-tests.sh [scene-kit] [daw-app] [concat-app]
# Unit and component tests need no display; each app's one spec drives the real
# window under a display of its own. The parts run side by side.
set -uo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
. "$ROOT/env.sh"
. "$ROOT/window.sh"
OUT="$ROOT/build/tests"; mkdir -p "$OUT"
LIBS=(--lib "$ROOT/scene-kit" --lib "$ROOT/vendor/aether-ui" --lib "$ROOT/vendor/aether-ui/tests/lib" --lib "$ROOT/vendor/aether")

# As many at once as there are processors and one: with all of them at once the longest ran out
# of time.
mkfifo "$OUT/slots.$$" && exec 9<>"$OUT/slots.$$" && rm "$OUT/slots.$$"
for ((i = 0; i <= $(getconf _NPROCESSORS_ONLN); i++)); do echo >&9; done
turn() { local rc; read -r -u 9; "$@"; rc=$?; echo >&9; return $rc; }

unit() {   # unit part file
    local name; name="$1-$(basename "$2" .ae)"
    if ! (cd "$ROOT/$1" && ae build "$2" --quick --lib . "${LIBS[@]}" -o "$OUT/$name") >"$OUT/$name.log" 2>&1; then
        echo "FAIL $name does not build"; grep -A4 '^error' "$OUT/$name.log" | head -20; return 1
    fi
    if (cd "$ROOT/$1" && timeout 120 "$OUT/$name") >"$OUT/$name.log" 2>&1; then
        echo "ok   $name: $(grep passing "$OUT/$name.log" | tr -s ' ')"
    else
        [ $? = 124 ] && echo "FAIL $name ran out of time" || echo "FAIL $name"
        grep -E 'FAIL|✗|panic' "$OUT/$name.log" | cut -c1-300 | head -30; return 1
    fi
}

# A test that has threads, again with ThreadSanitizer watching for what the lock
# should have covered. Not where the compiler has none.
races() {  # races part file
    local name aether="$ROOT/vendor/aether"; name="$1-$(basename "$2" .ae)-races"
    echo 'int main(void) { return 0; }' >"$OUT/$name.c"
    if ! { cc -fsanitize=thread "$OUT/$name.c" -o "$OUT/$name" && "$OUT/$name"; } >/dev/null 2>&1; then
        echo "skip $name: no ThreadSanitizer here"; return 0
    fi
    if ! (cd "$ROOT/$1" && aetherc --lib . "${LIBS[@]}" "$2" "$OUT/$name.c" &&
          cc -fsanitize=thread -O1 -g -fwrapv -w -I"$aether/include" -idirafter "$aether/runtime" -idirafter "$aether/runtime/actors" \
              -idirafter "$aether/std/collections" -I"$aether/std/math" -I"$aether/std/string" -I"$aether/std/fs" -I"$aether/std/os" "$OUT/$name.c" "$aether/contrib/midi/aether_midi.c" \
              -L"$aether/build" -laether -o "$OUT/$name" -pthread -lm -ldl) >"$OUT/$name.log" 2>&1; then
        echo "FAIL $name does not build"; grep -A4 -E 'error|undefined' "$OUT/$name.log" | head -20; return 1
    fi
    if (cd "$ROOT/$1" && timeout 120 "$OUT/$name") >"$OUT/$name.log" 2>&1; then
        echo "ok   $name: none"
    else
        echo "FAIL $name"; grep -A8 -E 'WARNING: Thread|FAIL|FATAL' "$OUT/$name.log" | cut -c1-200 | head -30; return 1
    fi
}

# A fault of Aether's that a test need not meet: see GAPS.md.
addresses() {  # addresses part
    local c="$OUT/$1-main.c"
    if ! (cd "$ROOT/$1" && aetherc --lib . "${LIBS[@]}" main.ae "$c") >"$OUT/$1-main.log" 2>&1; then echo "FAIL $1: no C is made of it"; return 1; fi
    if awk -f "$ROOT/addresses.awk" "$c" >"$OUT/$1-main.log"; then
        echo "ok   $1 compares no string by its address"
    else
        echo "FAIL $1 compares a string by its address"; cut -c1-200 "$OUT/$1-main.log" | head -10; return 1
    fi
}

app() {    # app part port
    local name="$1-app"
    if ! (cd "$ROOT/$1" && ae build main.ae --quick --lib . "${LIBS[@]}" -DAETHER_UI_WITH_DRIVER -o "$OUT/$name" &&
          ae build tests/spec_app.ae --quick --lib . "${LIBS[@]}" -o "$OUT/$1-spec") >"$OUT/$name.log" 2>&1; then
        echo "FAIL $name does not build"; grep -A4 '^error' "$OUT/$name.log" | head -20; return 1
    fi
    if in_window "$1" "$2" "$OUT/$1-files" 1700x1100x24 "$OUT/$name" "$OUT/$1-spec" >"$OUT/$1-spec.log" 2>&1; then
        echo "ok   $1 in its window: $(grep passing "$OUT/$1-spec.log" | tr -s ' ')"
    else
        echo "FAIL $1 in its window"; grep -E 'FAIL|✗|panic|no Xvfb' "$OUT/$1-spec.log" | cut -c1-300 | head -30; return 1
    fi
}

parts=("$@"); [ ${#parts[@]} -gt 0 ] || parts=(scene-kit daw-app concat-app)
jobs=(); port=9341
for part in "${parts[@]}"; do
    for t in "$ROOT/$part"/tests/test_*.ae; do turn unit "$part" "tests/$(basename "$t")" & jobs+=($!); done
    if [ "$part" = daw-app ]; then for t in desk errand; do turn races "$part" "tests/test_$t.ae" & jobs+=($!); done; fi
    port=$((port + 1))
    if [ -f "$ROOT/$part/main.ae" ]; then turn app "$part" $port & jobs+=($!); turn addresses "$part" & jobs+=($!); fi
done
[ $# -gt 0 ] || { "$ROOT/check-docs.sh" --offline & jobs+=($!); }
bad=0; for j in "${jobs[@]}"; do wait "$j" || bad=1; done
exit $bad
