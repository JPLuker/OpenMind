# Handoff

**State (2026-12-30, v0.4.18):** M0 to M3 built, plus the first-launch questions, About buttons with sources, Practice after the workout, and visual passes with public domain pictures (0.4.18: text pass by DESIGN.md A2/A12 and VOICE.md; 0.4.17: the Daily block shows progress, today's word and lesson, and this week; 0.4.16: a list of the games, removed in 0.4.17; 0.4.15: the Bold shapes look across the app, Fredoka type, a colour per game, a big Daily block and a "Game N of 4" screen; 0.4.14: the Daily challenge card goes straight into today's games, no sub menu; 0.4.13: a main menu of modes, map help adapts per country (RESEARCH.md B10); 0.4.12: today's four games as a list instead of a path; 0.4.11: small-n-flat CC0 icons, no level question; 0.4.10 adds full-width answer bar, 2x2 answer grid, new first launch and labelled art frames; 0.4.9: first theme, cards, chunky buttons, green and red feedback, region map zoom; no AI or code-drawn art). The palette lives in scripts/ui/kit.gd; tools/check_contrast.py checks it. The workout plays four real games: Sequence, Find it, Word of the day, and a lesson with trivia. The review engine brings missed items back. Daily streak with repair works. CI builds a signed APK (Joseph's key, installs over itself) and a Linux test build on every push.

**Install:** `gh run download -R JPLuker/OpenMind -n OpenMind-Android` (APK) or `-n OpenMind-Linux` (tar.gz).

**Next:** Joseph looks at the 0.4.14 screenshots, then the fun gate. docs/PHILOSOPHY.md is settled (Joseph: "Looks right", 2026-12-30), and every new feature is checked against it. Joseph plays 0.4.14 on his Pixel for a few days; nothing in M4 onward is built until he says it's fun. His notes go in GitHub Issues and get fixed first.

**Waiting on Joseph:** the fun gate; approve or rewrite the 30 plain word definitions in `data/word_plain.json` (set `approved` to true); whether to swap any of the CC0 pictures for his own art; approve or rewrite the three draft lessons in `data/lessons.json` (set `approved` to true); rest days and a streak off switch (he chose repair only); memory palace game; pitch, feeling line and names (`data/names.json`).

**Not run yet:** nothing has run on a real phone. Screenshots are rendered at Pixel size (1080x2400) in a Linux build, not on a device. Hear it (text to speech) only shows where the device has an English voice; untested.

**Run locally:** `GODOT=/path/to/godot tools/run_tests.sh`. Screenshots: `xvfb-run -a godot --path . --resolution 720x1280 --script res://tools/screenshots.gd -- phone /tmp/shots`.
