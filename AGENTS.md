# AGENTS.md: OpenMind

Read before any work:
1. Open GitHub Issues (the handoff from the last session).
2. [HANDOFF.md](HANDOFF.md), then [docs/DEV_ROADMAP.md](docs/DEV_ROADMAP.md) (build order), [docs/ROADMAP.md](docs/ROADMAP.md) (scope) and [docs/DECISIONS.md](docs/DECISIONS.md).
3. [docs/NO_LIST.md](docs/NO_LIST.md) before proposing anything, and [docs/RESEARCH.md](docs/RESEARCH.md) before designing any game, lesson or streak change.
4. Joseph's standards: [JPLuker/InternalDesignGuidelines](https://github.com/JPLuker/InternalDesignGuidelines) (SOP.md, WORKING-WITH-JOSEPH.md, CODING.md, VOICE.md, DESIGN.md Part A, RELEASES.md, PRIVACY.md).
5. Game Design Philosophy: DistroNet `docs/GAME_DESIGN_PHILOSOPHY.md`.

Firm lines for this project:
- No AI-generated art and no code-drawn stand-ins. Placeholders are marked `[Placeholder: art]`.
- Joseph writes names, the pitch and the feeling line. Working labels until he does.
- No network calls. Content is built by scripts in `tools/` from pinned sources and committed.
- Every content item carries its source and license.
- No health claims in any text.

## Deviations
- **Daily streak** (Game Design Philosophy Part 15 bans login streaks). Joseph, 2026-12-29: "We can have a daily streak system, purely since this is supposed to be good for people so I feel like it becomes an exception in the philosophy". See docs/ROADMAP.md section 6.
