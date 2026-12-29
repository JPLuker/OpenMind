# Handoff

**State (2026-12-29, v0.4.3 docs):** M0 to M3 built (0.4.0). App builds are paused by Joseph until the full-text research is done; research pass 2 is in docs/RESEARCH.md (0.4.1, docs only). The workout plays four real games: Sequence, Find it, Word of the day, and a lesson with trivia. The review engine brings missed items back. Daily streak with repair works. CI builds a signed APK (Joseph's key, installs over itself) and a Linux test build on every push.

**Install:** `gh run download -R JPLuker/OpenMind -n OpenMind-Android` (APK) or `-n OpenMind-Linux` (tar.gz).

**Next:** his go-ahead to build again. Then build 0.4.4 (DEV_ROADMAP.md): the first-launch "What do you want from OpenMind?" questions (ROADMAP.md 1b), plus the fixes below. Then the fun gate: Joseph plays 0.4.4 on his Pixel for a few days; nothing in M4 onward is built until he says it's fun. His notes go in GitHub Issues and get fixed first. Progress has a calendar, 30-day trends and personal bests.

**To build when he says go (from his 2026-12-29 answers):** the daily results screen's heading reads "Done for today", which says the opposite of "play as much as you want": change it and offer Practice from there (H2). Check the menu after a missed day shows no lost-streak wording (S8).

**Waiting on Joseph:** approve or rewrite the three draft lessons in `data/lessons.json` (set `approved` to true); rest days and a streak off switch (he chose repair only); memory palace game; pitch, feeling line and names (`data/names.json`).

**Not run yet:** nothing has run on a real phone. Hear it (text to speech) only shows where the device has an English voice; untested.

**Run locally:** `GODOT=/path/to/godot tools/run_tests.sh`. Screenshots: `xvfb-run -a godot --path . --resolution 720x1280 --script res://tools/screenshots.gd -- phone /tmp/shots`.
