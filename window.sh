# Sourced by run-tests.sh and screenshots.sh: an app in a window of its own, on a display
# nobody sees, with a keyboard and speakers that are not there, and a program to drive it.
# in_window part port files screen app program: the app's own words go to app.log, the
# program's to standard output, and how it ended is how this does. A subshell, for what it
# exports and starts.
in_window() (
    local app="$5" program="$6" display rc xvfb pid
    export AETHER_UI_TEST_PORT="$2" AETHER_UI_NO_ANIMATION=1 LIBGL_ALWAYS_SOFTWARE=1 GTK_A11Y=none
    export FONTCONFIG_FILE="$ROOT/$1/assets/fonts.conf" SPEC_OUT="$3"
    export XDG_CONFIG_HOME="$SPEC_OUT/config" FIXTURES="$ROOT/$1/tests/fixtures"
    rm -rf "$SPEC_OUT"; mkdir -p "$SPEC_OUT"
    # Concaet's effects by whatever OpenGL there is, beside the toolkit's own use of it.
    export CONCAET_GPU="${CONCAET_GPU:-on}"
    export XDG_DATA_HOME="$SPEC_OUT/data" XDG_CACHE_HOME="$SPEC_OUT/cache"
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
    Xvfb -displayfd 9 -screen 0 "$4" >/dev/null 2>&1 & local xvfb=$!
    read -r -t 10 display <&9 || { echo "no Xvfb"; return 1; }
    export DISPLAY=":$display"
    (cd "$ROOT/$1" && exec "$app") >"$app.log" 2>&1 & pid=$!
    timeout "${LONGEST:-120}" "$program"; rc=$?
    kill "$pid" "$xvfb" $pulse 2>/dev/null; wait "$pid" "$xvfb" $pulse 2>/dev/null
    return $rc
)
