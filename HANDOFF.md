# Handoff

**State (2026-12-29, v0.1.0):** M0 Foundations in progress. The app shell runs: menu, settings, saves, export and import, test list, credits. Pure logic for the daily picker, streak (with repair) and review engine is written and tested. CI builds Linux and Android on every push to main.

**Install:** `gh run download -R JPLuker/OpenMind -n OpenMind-Android` (APK) or `-n OpenMind-Linux` (tar.gz).

**Blocked on Joseph:** the Android job fails until he runs the one-time signing setup:
`gh repo clone JPLuker/OpenMind && cd OpenMind && bash android/setup-signing.sh`

**Next unblocked work:** M1 workout spine (0.2.x), then M2 (content pipeline, review engine in the rounds, one real game per area).

**Waiting on Joseph, not blocking:** rest days and a streak off switch (he chose repair only, 2026-12-29), memory palace game, pitch and feeling line, names.

**Run locally:** `GODOT=/path/to/godot tools/run_tests.sh`. Screenshots: `xvfb-run -a godot --path . --resolution 720x1280 --script res://tools/screenshots.gd -- phone /tmp/shots`.
