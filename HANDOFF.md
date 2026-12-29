# Handoff

**State (2026-12-29, v0.3.0):** M0, M1 and M2 built. The workout plays four real games: Sequence, Find it, Word of the day, and a lesson with trivia. The review engine brings missed items back. Daily streak with repair works. CI builds a signed APK (Joseph's key, installs over itself) and a Linux test build on every push.

**Install:** `gh run download -R JPLuker/OpenMind -n OpenMind-Android` (APK) or `-n OpenMind-Linux` (tar.gz).

**Next unblocked work:** M3 (0.4.x): training log calendar, 30-day trends per area, personal bests on Progress. Then the fun gate: Joseph plays for a few days.

**Waiting on Joseph:** approve or rewrite the three draft lessons in `data/lessons.json` (set `approved` to true); rest days and a streak off switch (he chose repair only); memory palace game; pitch, feeling line and names (`data/names.json`).

**Not run yet:** nothing has run on a real phone. Hear it (text to speech) only shows where the device has an English voice; untested.

**Run locally:** `GODOT=/path/to/godot tools/run_tests.sh`. Screenshots: `xvfb-run -a godot --path . --resolution 720x1280 --script res://tools/screenshots.gd -- phone /tmp/shots`.
