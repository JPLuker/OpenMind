#!/usr/bin/env python3
"""Versions agree everywhere, and every web address in the code is in the
README's network table (PRIVACY.md Part 3)."""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main() -> int:
    errors = []
    version = (ROOT / "VERSION").read_text().strip()
    godot = re.search(r'config/version="([^"]+)"', (ROOT / "project.godot").read_text())
    if not godot or godot.group(1) != version:
        errors.append(f"project.godot config/version is not {version}")
    if f"## {version} " not in (ROOT / "CHANGELOG.md").read_text():
        errors.append(f"CHANGELOG.md has no entry for {version}")
    readme = (ROOT / "README.md").read_text()
    table_hosts = set(re.findall(r"^\|\s*([a-z0-9.-]+\.[a-z]+)\s*\|", readme, re.M))
    for path in ROOT.rglob("*.gd"):
        if ".godot" in path.parts or "tests" in path.parts:
            continue
        for host in re.findall(r"https?://([a-z0-9.-]+)", path.read_text()):
            if host not in table_hosts:
                errors.append(f"{path.relative_to(ROOT)}: {host} is not in the README network table")
    if errors:
        print("Docs check failed:\n" + "\n".join(errors), file=sys.stderr)
        return 1
    print(f"Docs check passed (v{version}).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
