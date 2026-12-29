# Handoff

**State (2026-12-29, v0.4.1):** M0 to M3 built (0.4.0). App builds are paused by Joseph until the full-text research is done; research pass 2 is in docs/RESEARCH.md (0.4.1, docs only). The workout plays four real games: Sequence, Find it, Word of the day, and a lesson with trivia. The review engine brings missed items back. Daily streak with repair works. CI builds a signed APK (Joseph's key, installs over itself) and a Linux test build on every push.

**Install:** `gh run download -R JPLuker/OpenMind -n OpenMind-Android` (APK) or `-n OpenMind-Linux` (tar.gz).

**Next:** Joseph's answers on the pass 2 proposals (ROADMAP.md decision 10) and his go-ahead to build again. Then the fun gate. Joseph plays 0.4.0 on his Pixel for a few days; nothing in M4 onward is built until he says it's fun. His notes go in GitHub Issues and get fixed first. Progress has a calendar, 30-day trends and personal bests.

**Waiting on Joseph:** approve or rewrite the three draft lessons in `data/lessons.json` (set `approved` to true); rest days and a streak off switch (he chose repair only); memory palace game; pitch, feeling line and names (`data/names.json`).

**Not run yet:** nothing has run on a real phone. Hear it (text to speech) only shows where the device has an English voice; untested.

**Run locally:** `GODOT=/path/to/godot tools/run_tests.sh`. Screenshots: `xvfb-run -a godot --path . --resolution 720x1280 --script res://tools/screenshots.gd -- phone /tmp/shots`.
