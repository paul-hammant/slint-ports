# Sourced by the scripts here: the vendored Aether, built on first use.
ROOT="${ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
if [ ! -x "$ROOT/vendor/aether/build/ae" ]; then
    echo "Building the vendored Aether (once)…"
    make -C "$ROOT/vendor/aether" -j"$(getconf _NPROCESSORS_ONLN)" compiler ae stdlib >"$ROOT/vendor/aether/build.log" 2>&1 ||
        { tail -20 "$ROOT/vendor/aether/build.log"; exit 1; }
fi
export PATH="$ROOT/vendor/aether/build:$PATH"
