#!/usr/bin/env bash
# Build the apps, optimised, into build/: ./build.sh [daw-app] [concaet-app]
# then run build/daw-app.sh or build/concaet-app.sh, with a project if you like.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
. "$ROOT/env.sh"
mkdir -p "$ROOT/build"
parts=("$@"); [ ${#parts[@]} -gt 0 ] || parts=(daw-app concaet-app)

app() {
    local part="$1"
    if ! (cd "$ROOT/$part" && ae build main.ae --lib . --lib "$ROOT/scene-kit" --lib "$ROOT/vendor/aether-ui" --lib "$ROOT/vendor/ae2d" --lib "$ROOT/vendor/aether" \
          -o "$ROOT/build/$part") >"$ROOT/build/$part.log" 2>&1; then
        echo "$part does not build"; grep -A5 '^error' "$ROOT/build/$part.log" || tail -20 "$ROOT/build/$part.log"; return 1
    fi
    cat >"$ROOT/build/$part.sh" <<RUN
#!/usr/bin/env bash
export FONTCONFIG_FILE="$ROOT/$part/assets/fonts.conf" APP_ASSETS="$ROOT/$part/assets"
exec "$ROOT/build/$part" "\$@"
RUN
    chmod +x "$ROOT/build/$part.sh"
    echo "built build/$part.sh"
}

echo "Building ${parts[*]}…"
jobs=()
for part in "${parts[@]}"; do app "$part" & jobs+=($!); done
bad=0; for j in "${jobs[@]}"; do wait "$j" || bad=1; done
exit $bad
