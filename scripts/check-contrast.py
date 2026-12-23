#!/usr/bin/env python3
"""Check semantic color pairs from a VibecodeShell palette against WCAG AA.

Usage: check-contrast.py [palette.json]
Exits non-zero when a required pair fails.
"""
import json
import os
import sys

REQUIRED_NORMAL = [
    ("on_surface", "surface", "body text on base surface"),
    ("on_surface", "surface_container_high", "body text on raised surface"),
    ("on_surface_variant", "surface", "secondary text on base surface"),
    ("on_surface_variant", "surface_container_high", "secondary text on raised surface"),
    ("primary", "surface", "accent text and icons on base surface"),
    ("primary", "surface_container_high", "accent text and icons on raised surface"),
    ("on_primary", "primary", "label on primary fill"),
    ("on_secondary", "secondary", "label on secondary fill"),
    ("on_tertiary", "tertiary", "label on tertiary fill"),
    ("on_error", "error", "label on error fill"),
    ("on_primary_container", "primary_container", "label on primary container"),
    ("on_secondary_container", "secondary_container", "label on secondary container"),
    ("on_tertiary_container", "tertiary_container", "label on tertiary container"),
    ("on_error_container", "error_container", "label on error container"),
    ("inverse_primary", "inverse_surface", "accent on inverse surface"),
    ("error", "surface", "error text on base surface"),
]


def channel(v):
    return v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4


def luminance(hex_color):
    h = hex_color.lstrip("#")
    r, g, b = (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
    return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b)


def contrast(a, b):
    la, lb = luminance(a), luminance(b)
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)


def main():
    path = sys.argv[1] if len(sys.argv) > 1 else os.path.join(
        os.environ.get("XDG_CACHE_HOME", os.path.expanduser("~/.cache")),
        "vibecodeshell", "palette.json",
    )
    roles = json.load(open(path)).get("roles", {})
    mode = "dark" if luminance(roles.get("surface", "#000000")) < 0.4 else "light"
    failures = 0
    print(f"{path} ({mode})")
    for fg, bg, label in REQUIRED_NORMAL:
        if fg not in roles or bg not in roles:
            print(f"  MISSING  {fg} on {bg} ({label})")
            failures += 1
            continue
        ratio = contrast(roles[fg], roles[bg])
        ok = ratio >= 4.5
        failures += 0 if ok else 1
        print(f"  {'PASS' if ok else 'FAIL'}  {ratio:5.2f}  {fg} on {bg}  ({label})")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
