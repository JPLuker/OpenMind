# Handoff

**State (2026-12-30, v0.4.8 docs; last app build 0.4.4):** M0 to M3 built, plus the first-launch questions, About buttons with sources, and Practice after the workout. The workout plays four real games: Sequence, Find it, Word of the day, and a lesson with trivia. The review engine brings missed items back. Daily streak with repair works. CI builds a signed APK (Joseph's key, installs over itself) and a Linux test build on every push.

**Install:** `gh run download -R JPLuker/OpenMind -n OpenMind-Android` (APK) or `-n OpenMind-Linux` (tar.gz).

**Next:** the fun gate. docs/PHILOSOPHY.md is settled (Joseph: "Looks right", 2026-12-30), and every new feature is checked against it. No builds until Joseph reports back from playing 0.4.4. Joseph plays 0.4.4 on his Pixel for a few days; nothing in M4 onward is built until he says it's fun. His notes go in GitHub Issues and get fixed first.

**Waiting on Joseph:** the fun gate; approve or rewrite the three draft lessons in `data/lessons.json` (set `approved` to true); rest days and a streak off switch (he chose repair only); memory palace game; pitch, feeling line and names (`data/names.json`).

**Not run yet:** nothing has run on a real phone. Hear it (text to speech) only shows where the device has an English voice; untested.

**Run locally:** `GODOT=/path/to/godot tools/run_tests.sh`. Screenshots: `xvfb-run -a godot --path . --resolution 720x1280 --script res://tools/screenshots.gd -- phone /tmp/shots`.
