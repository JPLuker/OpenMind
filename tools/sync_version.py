#!/usr/bin/env python3
"""VERSION is the one source of truth. This writes it into project.godot and the
Android preset (version name and a rising version code), or checks with --check.
Code = major * 1,000,000 + minor * 1000 + patch, so every bump installs over the last."""
import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    version = (ROOT / "VERSION").read_text().strip()
    m = re.fullmatch(r"(\d+)\.(\d+)\.(\d+)", version)
    if not m or int(m.group(2)) > 999 or int(m.group(3)) > 999:
        print(f"Bad VERSION: {version!r}", file=sys.stderr)
        return 1
    major, minor, patch = map(int, m.groups())
    code = major * 1_000_000 + minor * 1000 + patch
    changes = {
        ROOT / "export_presets.cfg": [(r'(?m)^version/code=.*$', f"version/code={code}"), (r'(?m)^version/name=.*$', f'version/name="{version}"')],
        ROOT / "project.godot": [(r'(?m)^config/version=.*$', f'config/version="{version}"')],
    }
    drift = False
    for path, rules in changes.items():
        text = path.read_text()
        new = text
        for pattern, repl in rules:
            new, n = re.subn(pattern, repl, new)
            if n != 1:
                print(f"{path.name}: expected one match for {pattern}", file=sys.stderr)
                return 1
        if new != text:
            drift = True
            if not args.check:
                path.write_text(new)
    if args.check and drift:
        print(f"Version drift: run tools/sync_version.py to write {version} ({code})", file=sys.stderr)
        return 1
    print(f"Version {version} (Android code {code})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
