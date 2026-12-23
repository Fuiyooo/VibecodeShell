#!/usr/bin/env bash
# Run VibecodeShell alongside serpantinum. Use while testing bottom-only surfaces.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
exec qs -p "$ROOT/shell.qml" "$@"
