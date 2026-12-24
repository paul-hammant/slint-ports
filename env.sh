# Sourced by the scripts here: the vendored Aether, built on first use and when it has changed.
ROOT="${ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)}"
_ae="$ROOT/vendor/aether"
if [ ! -x "$_ae/build/ae" ] || [ -n "$(find "$_ae/VERSION" "$_ae/compiler" "$_ae/runtime" "$_ae/std" "$_ae/tools" -newer "$_ae/build/ae" -name "*[VENch]" -type f -print -quit)" ]; then
    echo "Building the vendored Aether (once)…"
    make -C "$ROOT/vendor/aether" -j"$(getconf _NPROCESSORS_ONLN)" compiler ae stdlib >"$ROOT/vendor/aether/build.log" 2>&1 ||
        { tail -20 "$ROOT/vendor/aether/build.log"; exit 1; }
fi
export PATH="$ROOT/vendor/aether/build:$PATH"
