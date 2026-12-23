#!/usr/bin/env bash
# Run VibecodeShell in place of serpantinum for one session, then restore serpantinum.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
restore=0

if pgrep -f 'quickshell.*serpantinum' >/dev/null 2>&1; then
    restore=1
    serpantinum kill >/dev/null 2>&1 || true
    sleep 0.3
fi

cleanup() {
    if [[ "$restore" -eq 1 ]]; then
        serpantinumd start >/dev/null 2>&1 || true
    fi
}
trap cleanup EXIT

qs -p "$ROOT/shell.qml"
