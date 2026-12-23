#!/usr/bin/env bash
# Render the VibecodeShell palette from a wallpaper image with matugen.
# Usage: scripts/update-palette.sh IMAGE [dark|light] [scheme]
# Output: ${VIBECODESHELL_PALETTE:-$XDG_CACHE_HOME/vibecodeshell/palette.json}
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
image="${1:?usage: update-palette.sh IMAGE [dark|light] [scheme]}"
mode="${2:-dark}"
scheme="${3:-scheme-tonal-spot}"

cache="${XDG_CACHE_HOME:-$HOME/.cache}/vibecodeshell"
out="${VIBECODESHELL_PALETTE:-$cache/palette.json}"
mkdir -p "$(dirname "$out")"

cfg="$(mktemp "${TMPDIR:-/tmp}/vibeshell-matugen.XXXXXX.toml")"
trap 'rm -f "$cfg"' EXIT
cat > "$cfg" <<EOF
[config]

[templates.vibeshell_palette]
input_path = "$ROOT/theme/matugen-palette.json.template"
output_path = "$out"
EOF

matugen image "$image" -c "$cfg" -m "$mode" -t "$scheme" --source-color-index 0 -j hex >/dev/null
python3 - "$out" <<'PY'
import json, sys
data = json.load(open(sys.argv[1]))
roles = data.get("roles", {})
if len(roles) < 20:
    sys.exit("palette looks incomplete: %d roles" % len(roles))
print("palette written: %s (%d roles)" % (sys.argv[1], len(roles)))
PY
