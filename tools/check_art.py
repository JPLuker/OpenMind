#!/usr/bin/env python3
"""No AI art and no code-drawn stand-ins (AGENTS.md firm lines).

Every image file in the repo needs an entry in data/credits.json "art" with a
human creator (origin "human") or a licensed dataset (origin "data": flags and
map shapes are facts drawn from public data, not art). No script may draw with
_draw() except the ones listed in DRAW_ALLOWED, which render data.
"""
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
IMAGE = {".png", ".jpg", ".jpeg", ".webp", ".gif", ".svg", ".bmp", ".tga", ".psd", ".kra", ".aseprite"}
DRAW_ALLOWED = {"scripts/ui/map_view.gd"}  # draws Natural Earth outlines: data, not art
SKIP_DIRS = ("data/flags/", "assets/art/small-n-flat/")  # each flag file is covered by one dataset entry with "covers"


def tracked() -> list[str]:
    out = subprocess.check_output(["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard"], cwd=ROOT)
    return [p.decode() for p in out.split(b"\0") if p]


def main() -> int:
    credits = json.loads((ROOT / "data/credits.json").read_text(encoding="utf-8"))
    errors = []
    declared = {}
    for item in credits.get("art", []):
        path = item.get("path", "")
        if item.get("origin") not in ("human", "data"):
            errors.append(f"{path}: origin must be human or data")
        for key in ("creator", "source", "license"):
            if not str(item.get(key, "")).strip():
                errors.append(f"{path}: {key} is required")
        declared[path] = item
    files = tracked()
    for p in files:
        if Path(p).suffix.lower() not in IMAGE:
            continue
        covered = p in declared or any(p.startswith(d) and d.rstrip("/") in declared for d in SKIP_DIRS)
        if not covered:
            errors.append(f"{p}: image with no credits entry")
    for p in files:
        if p.endswith(".gd") and p not in DRAW_ALLOWED:
            text = (ROOT / p).read_text(encoding="utf-8")
            if "func _draw(" in text:
                errors.append(f"{p}: draws in code; art must be human-made")
    if errors:
        print("Art check failed:\n" + "\n".join(errors), file=sys.stderr)
        return 1
    print(f"Art check passed ({len(declared)} credited items).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
