#!/usr/bin/env python3
"""Check that every text colour pair the theme uses is readable.

Reads the palette from scripts/ui/kit.gd and checks each pair against the
WCAG 2 contrast ratio: 4.5:1 or better (DESIGN.md Part A).
"""
import re
import sys
from pathlib import Path

KIT = Path(__file__).resolve().parent.parent / "scripts" / "ui" / "kit.gd"
FLOOR = 4.5

# (text, background) as the theme pairs them.
PAIRS = [
    ("INK", "BG"), ("INK", "SURFACE"), ("MUTED", "BG"), ("MUTED", "SURFACE"),
    ("WHITE", "PRIMARY"), ("WHITE", "GOOD"), ("WHITE", "BAD"),
    ("INK", "SUN"), ("INK", "SUN_SOFT"), ("INK", "PRIMARY_SOFT"),
    ("PRIMARY_EDGE", "SURFACE"), ("PRIMARY_EDGE", "PRIMARY_SOFT"),
    ("GOOD_TEXT", "GOOD_SOFT"), ("GOOD_TEXT", "SURFACE"),
    ("BAD_TEXT", "BAD_SOFT"), ("BAD_TEXT", "SURFACE"),
    ("MUTED", "LINE"), ("PRIMARY_EDGE", "BG"), ("WHITE", "PRIMARY_EDGE"),
    # Bold shapes (0.4.15): text on each game's colour, and game colours as text.
    ("WHITE", "PURPLE"), ("WHITE", "TEAL"), ("WHITE", "CORAL"), ("INK", "AMBER"),
    ("PURPLE", "BG"), ("TEAL", "BG"), ("CORAL", "BG"), ("PRIMARY", "SURFACE"),
    ("GOOD", "SURFACE"),
]


def luminance(hexcode: str) -> float:
    def channel(c: float) -> float:
        c /= 255
        return c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4
    r, g, b = (int(hexcode[i:i + 2], 16) for i in (0, 2, 4))
    return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b)


def ratio(a: str, b: str) -> float:
    la, lb = sorted((luminance(a), luminance(b)), reverse=True)
    return (la + 0.05) / (lb + 0.05)


def main() -> int:
    colors = dict(re.findall(r'^const (\w+) := Color\("([0-9a-fA-F]{6})"\)', KIT.read_text(), re.M))
    colors["WHITE"] = "ffffff"
    failed = 0
    for text, back in PAIRS:
        if text not in colors or back not in colors:
            print(f"FAIL: {text} on {back}: colour missing from kit.gd")
            failed += 1
            continue
        r = ratio(colors[text], colors[back])
        if r < FLOOR:
            print(f"FAIL: {text} on {back}: {r:.2f}:1, needs {FLOOR}:1")
            failed += 1
    if failed:
        return 1
    print(f"Contrast check passed ({len(PAIRS)} pairs, all {FLOOR}:1 or better).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
