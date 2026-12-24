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
    export XDG_DATA_HOME="$OUT/$1-files/data"
    # A keyboard for it to hear: ALSA's place taken by a stand-in fed from a fifo.
    local midi="$ROOT/vendor/aether/contrib/midi/fake_seq.c" pulse=""
    if cc -shared -fPIC "$midi" -o "$SPEC_OUT/fake_seq.so" 2>/dev/null && mkfifo "$SPEC_OUT/keys"; then
        export AETHER_MIDI_LIB="$SPEC_OUT/fake_seq.so" FAKE_MIDI="$SPEC_OUT/keys"
    fi
    # And where there is PulseAudio, speakers of its own that its microphone hears.
    if command -v pulseaudio >/dev/null && command -v pactl >/dev/null; then
        local run; run="$(mktemp -d)"
        env XDG_RUNTIME_DIR="$run" PULSE_RUNTIME_PATH="$run" HOME="$run" pulseaudio -n --daemonize=no --exit-idle-time=-1 --use-pid-file=no \
            -L "module-native-protocol-unix socket=$run/native auth-anonymous=1" -L "module-null-sink sink_name=out" >/dev/null 2>&1 & pulse=$!
        for _ in $(seq 50); do [ -S "$run/native" ] && break; sleep 0.1; done
        if [ -S "$run/native" ]; then
            export PULSE_SERVER="unix:$run/native"
            pactl set-default-sink out && pactl set-default-source out.monitor
            # Silence, always: a null sink nobody plays to takes two seconds to wake.
            pacat --raw --latency-msec=20 /dev/zero >/dev/null 2>&1 & pulse="$pulse $!"
            sleep 2
        fi
    fi
    exec 9<> <(:)
    Xvfb -displayfd 9 -screen 0 1700x1100x24 >/dev/null 2>&1 & local xvfb=$!
    read -r -t 10 display <&9 || { echo "FAIL $name: no Xvfb"; return 1; }
    (cd "$ROOT/$1" && DISPLAY=":$display" exec "$OUT/$name") >"$OUT/$name.log" 2>&1 & local pid=$!
    if timeout 120 "$OUT/$1-spec" >"$OUT/$1-spec.log" 2>&1; then
        echo "ok   $1 in its window: $(grep passing "$OUT/$1-spec.log" | tr -s ' ')"; rc=0
    else
        echo "FAIL $1 in its window"; grep -E 'FAIL|✗|panic' "$OUT/$1-spec.log" | cut -c1-300 | head -30
    fi
    kill "$pid" "$xvfb" $pulse 2>/dev/null; wait "$pid" "$xvfb" $pulse 2>/dev/null
    return $rc
}

parts=("$@"); [ ${#parts[@]} -gt 0 ] || parts=(scene-kit daw-app concat-app)
jobs=(); port=9341
for part in "${parts[@]}"; do
    for t in "$ROOT/$part"/tests/test_*.ae; do unit "$part" "tests/$(basename "$t")" & jobs+=($!); done
    if [ "$part" = daw-app ]; then races "$part" tests/test_desk.ae & jobs+=($!); fi
    port=$((port + 1))
    if [ -f "$ROOT/$part/main.ae" ]; then app "$part" $port & jobs+=($!); fi
done
bad=0; for j in "${jobs[@]}"; do wait "$j" || bad=1; done
exit $bad
