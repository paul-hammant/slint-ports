#!/bin/sh
# ci.sh — everything that holds ae2d to account, on this machine.
#
#   ./ci.sh
#
# 1. ae2d stands by itself: no toolkit, no engine, nothing but Aether's own
#    library (and, in ae2d.gl alone, the OpenGL the host has current).
#    And vg, the drawing layer over it, names neither a toolkit nor an engine.
# 2. tests/test_*.ae, each linked with nothing but libaether; vg/test/test_*.ae
#    the same but for the functions vg asks of a host (vg/host.ae): a stub's
#    answers, and for test_alone the ones there are with no host.
# 3. The scenes of vg/test/scenes.ae, drawn to the same bytes as ever.
# 4. tests/gallery: the tiger drawn some fifty ways, checked, as one page.
# 5. ae2d.gl on this machine's OpenGL with no window (tests/gl), held to the
#    device in memory and to the CPU's pictures; SKIP where there is none.
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT" || exit 1
CC="${HOST_CC:-${CC:-cc}}"
FAIL=0
mkdir -p build

# A test by itself: its line for the page, and its last words when it failed.
one() {
    t="$1"; name="$(basename "$t" .ae)"; host=""
    case "$t" in
        vg/test/test_alone.ae) host="vg/host.c" ;;
        vg/*) host="vg/test/text_metrics_stub.c" ;;
    esac
    if aetherc --lib "$ROOT" "$t" "build/$name.c" > "build/$name.log" 2>&1 \
       && "$CC" -w "build/$name.c" $host $(ae cflags) -o "build/$name" >> "build/$name.log" 2>&1 \
       && "build/$name" > "build/$name.run" 2>&1; then
        echo "  OK   $name"
    else
        echo "  FAIL $name"; tail -15 "build/$name.log" "build/$name.run" 2>/dev/null | sed 's/^/       /'
    fi
}
if [ "${1:-}" = "--one" ]; then one "$2"; exit 0; fi

if grep -rnE "aether_ui_|^import (ui|vg|ae3d)( |\.|$)" ae2d --include='*.ae' | grep -v "^ae2d/[a-z_/]*\.ae:[0-9]*: *//"; then
    echo "  FAIL ae2d names a toolkit, an engine or vg (the lines above)"; FAIL=$((FAIL + 1))
else
    echo "  OK   ae2d stands by itself"
fi
if grep -rnE "^extern (aether_ui_|canvas_)|^import (ui|ae3d)( |\.|$)|^import vg\.(live|backend\.(canvas|gtk)|chart)" vg --include='*.ae'; then
    echo "  FAIL vg names a toolkit or an engine (the lines above)"; FAIL=$((FAIL + 1))
else
    echo "  OK   vg stands on ae2d alone"
fi

# Several at once: they share nothing but the machine.
JOBS="${JOBS:-$( (nproc || sysctl -n hw.ncpu) 2>/dev/null | head -1)}"
[ "${JOBS:-0}" -ge 1 ] 2>/dev/null || JOBS=2
[ "$JOBS" -gt 6 ] && JOBS=6
rm -f build/*.line
ls tests/test_*.ae vg/test/test_*.ae | HOST_CC="$CC" xargs -P "$JOBS" -I{} sh -c 'sh ci.sh --one "$1" > "build/$(basename "$1" .ae).line" 2>&1' _ {}
for t in tests/test_*.ae vg/test/test_*.ae; do
    line="build/$(basename "$t" .ae).line"
    cat "$line" 2>/dev/null || echo "  FAIL $t did not run"
    grep -q "^  OK" "$line" 2>/dev/null || FAIL=$((FAIL + 1))
done

# Not a warning from ae2d's or vg's own code (the tests' may): a program built
# on them may have a CI that takes any warning for a failure, as Ae3D's does.
if grep -hA1 '^warning\[' build/test_*.log | grep -E -- '--> (.*/)?(ae2d|vg)/[^ ]*\.ae:' | grep -v '/test/' | sort -u | grep .; then
    echo "  FAIL the compiler warns about the lines above"; FAIL=$((FAIL + 1))
else
    echo "  OK   no compiler warnings from ae2d or vg"
fi

# C's lrint returns a long, and an extern's long is an int64_t: on a Mac those
# are two types, and clang warns in every program that has the module.
if grep -rnE "^extern l?lrint\(" ae2d vg --include='*.ae'; then
    echo "  FAIL lrint is std.math's here, not an extern (the lines above)"; FAIL=$((FAIL + 1))
else
    echo "  OK   lrint is std.math's"
fi

# vg's rasteriser draws its reference scenes to the same bytes whatever the
# machine, the compiler or the optimisation level (trace_pixels.golden), and
# with no more work than it is known to need (budget_pixels.golden).
for flags in "-O2" "-O0"; do
    if ! CC="$CC" TRACE_CFLAGS="$flags" sh vg/test/trace_pixels.sh; then FAIL=$((FAIL + 1)); fi
done
if ! CC="$CC" sh vg/test/budget_pixels.sh; then FAIL=$((FAIL + 1)); fi

# ae2d.scenecode: a scene written out as Aether source, the source compiled,
# and the picture it builds held to the scene's own. Two programs, since the
# second has to import what the first wrote.
if aetherc --lib "$ROOT" tests/scenecode/bake.ae build/scenecode_bake.c > build/scenecode.log 2>&1 \
   && "$CC" -w build/scenecode_bake.c $(ae cflags) -o build/scenecode_bake >> build/scenecode.log 2>&1 \
   && build/scenecode_bake >> build/scenecode.log 2>&1 \
   && aetherc --lib "$ROOT" --lib "$ROOT/build/gen" tests/scenecode/check.ae build/scenecode_check.c >> build/scenecode.log 2>&1 \
   && "$CC" -w build/scenecode_check.c $(ae cflags) -o build/scenecode_check >> build/scenecode.log 2>&1 \
   && build/scenecode_check > build/scenecode.run 2>&1; then
    echo "  OK   scenecode (baked, compiled, the same picture)"
else
    echo "  FAIL scenecode"; tail -15 build/scenecode.log build/scenecode.run 2>/dev/null | sed 's/^/       /'
    FAIL=$((FAIL + 1))
fi

# The gallery: the tiger drawn some fifty ways, each with its checks, as one
# HTML page (build/gallery). Its 3D section is test code.
if gal="$(HOST_CC="$CC" sh tests/gallery/run.sh 2>&1)"; then
    echo "  OK   $(echo "$gal" | tail -1)"
else
    echo "  FAIL gallery"; echo "$gal" | grep -E "FAIL|did not build|error" | head -15 | sed 's/^/       /'
    FAIL=$((FAIL + 1))
fi

gl_line="$(HOST_CC="$CC" sh tests/gl/run.sh 2>&1)"
echo "  $gl_line"
case "$gl_line" in FAIL*) FAIL=$((FAIL + 1)) ;; esac

if [ "$FAIL" -eq 0 ]; then echo "=== ae2d: all passed ==="; else echo "=== ae2d: $FAIL failed ==="; exit 1; fi
