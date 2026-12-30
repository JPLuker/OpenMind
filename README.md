# OpenMind

A free, open-source daily mind workout for Android, then every other system. A few minutes a day: maps and flags, memory and focus games, a word of the day, and a short lesson with trivia.

No ads, no accounts, no tracking. Everything ships inside the app and works offline.

Built with Godot 4.7. Run the tests with `GODOT=/path/to/godot tools/run_tests.sh`.

**Status:** early development. Plan: [docs/DEV_ROADMAP.md](docs/DEV_ROADMAP.md). What it believes about learning: [docs/PHILOSOPHY.md](docs/PHILOSOPHY.md).

## Network connections

| Host | When | What's sent |
|---|---|---|
| github.com | Only when you tap Report a problem in Settings. It opens your browser on a new issue | The app version and platform in the issue title |
| github.com | Only when you tap All sources in a game's About panel. It opens your browser on the research notes | Nothing |

## License

The code is GPL-3.0 ([LICENSE](LICENSE)). Content keeps its own licenses, listed in [docs/CONTENT_SOURCES.md](docs/CONTENT_SOURCES.md).
