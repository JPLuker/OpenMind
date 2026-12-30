# OpenMind development roadmap

The build order, milestone by milestone. [ROADMAP.md](ROADMAP.md) says **what** each area must be at 1.0; this file says **in what order** it gets built and **how we know** each step is done.

Rules for this file:
- Milestones run in order. A milestone starts when the one before it is done, except where it says it can run alongside.
- Every "Done when" line is something a test, a CI run or Joseph's device can prove. Nothing is done because it compiled.
- Joseph's checks per milestone are capped at 15 and listed in the in-app test list for that build.
- Version numbers are the plan, not permission to take the number. 1.0 is Joseph's call.
- Settled 2026-12-29: Godot 4.7, GPL-3.0, a daily streak, lessons drafted by Claude for Joseph's approval.
- **Paused 2026-12-29 at 0.4.0** for the full-text research, and **resumed the same day** ("Start building"). The fun gate is next after 0.4.4.
- Every milestone follows the design rules in [RESEARCH.md](RESEARCH.md). Rule numbers (W1, S1 and so on) are cited where they shape the work.

## At a glance

| # | Milestone | Versions | Platforms | Ends with |
|---|---|---|---|---|
| 1 | Research | 0.0.4, 0.4.1 | None | Design rules from the learning science; pass 2 from full texts (0.4.1) |
| M0 | Foundations | 0.1.x | Android, Linux | An empty app installs on the Pixel and over itself |
| M1 | Workout spine | 0.2.x | Android, Linux | Four placeholder rounds play as one workout |
| M2 | One real game per area | 0.3.x | Android, Linux | First playable workout with real content |
| M3 | Streak and progress | 0.4.x | Android, Linux | Streak, log and results work; **fun gate** |
| M4 | Maps and flags, full | 0.5.x | Android, Linux | All map games at 1.0 scope |
| M5 | Memory and focus, full | 0.6.x | Android, Linux | All four memory games |
| M6 | Word of the day, full | 0.7.x | Android, Linux | 365 words and the review loop |
| M7 | Lessons and trivia, full | 0.8.x | Android, Linux | 30 lessons and 365 trivia questions |
| M8 | Accessibility and polish | 0.9.x | Android, Linux | Every option in section 8 of ROADMAP.md |
| M9 | Desktop packages | 0.10.x | + Windows, all Linux formats | Every 1.0 package builds and installs |
| M10 | 1.0 | 1.0.0 | Android, Linux, Windows | Joseph's release call |
| M11+ | After 1.0 | 1.x | + Web, iOS and macOS (untested) | See the end of this file |

---

## Step 1 Research (0.0.4, done)

**Goal:** build every area on what the evidence says actually works, before any code.

- [RESEARCH.md](RESEARCH.md): findings on brain training, quizzing, spacing, mixing, feedback, memory limits, streaks and motivation, each with its source; design rules for the workout, each area and the streak; a reading list.
- **Done when:** every design rule points at a source that was read, and the roadmap is updated to match. Done 2026-12-29.

**Joseph's part:** read Make It Stick when he can (borrowing it is fine). Nothing blocks on it.

---

## M0 Foundations (0.1.x)

**Goal:** prove the whole path from a commit to Joseph's Pixel before any gameplay exists (Game Design Philosophy Part 2: export problems are easiest to fix on an empty project).

**0.1.0 Project skeleton**
- Godot 4.7.2 project, Compatibility renderer, portrait phone layout plus its own desktop layout.
- `LICENSE` (GPL-3.0), `CREDITS.md`, `.gitignore`, folder layout (`scenes/`, `scripts/`, `data/`, `tools/`, `tests/`).
- Test harness and `tools/run_tests.sh`: any failed check or script error fails the run.
- Art check: the build fails if any image in the project has no entry in the credits file.
- Version in the corner of every screen, read from `VERSION`.
- **Done when:** the tests run headless in CI (GitHub-hosted, the repo is public) and pass.

**0.1.1 Android build**
- CI exports an arm64 APK on every push to `main`.
- Persistent signing key from repo secrets, created with one pasted line (`setup-signing.sh`, SECURITY-BASELINE.md 2.1). Version code rises every build.
- **Done when:** CI verifies the signature and that the APK's version matches `VERSION`, and Joseph installs 0.1.1, then 0.1.2 over it without uninstalling.

**0.1.2 Linux build**
- CI exports a Linux x64 build as a labeled UNTESTED tar.gz with `SHA256SUMS.txt`.
- **Done when:** CI launches the exported build headless, and Joseph runs it on Lappy.

**0.1.3 App shell**
- Main menu: Today's workout, Practice, Progress, Settings. Every button leads to a placeholder screen.
- Saves in `user://`, with export and import in Settings.
- In-app test list for the current build, with a button that opens a new GitHub issue in the browser.
- **Done when:** a test taps every menu path, and a save survives a restart and an export-import round trip.

**Joseph's part:** run the one-line signing setup; install 0.1.1 and 0.1.2 on the Pixel; run the Linux build on Lappy.

---

## M1 Workout spine (0.2.x)

**Goal:** the workout runs end to end with placeholder rounds, so every later game plugs into a working frame.

**0.2.0 Round frame**
- A shared round interface every game uses: start, difficulty in, score out, pause, resume.
- A placeholder round per area that scores a few taps.

**0.2.1 Today's workout**
- Picks one round per area from the date, in the order Memory, Maps, Words, Lessons.
- No game repeats two days in a row inside its area.
- **Done when:** a test runs 400 simulated days and finds the same picks for the same date every time and no back-to-back repeats.

**0.2.2 Resume and results**
- Leaving mid-workout resumes the same round until midnight.
- Results screen: one line per area, score next to your recent average.
- **Done when:** a test kills the app mid-round, restarts it, and lands in the same round with the same score.

**0.2.3 Practice**
- Every game playable on its own, any time.
- **Done when:** a test opens every game from Practice.

---

## M2 One real game per area (0.3.x)

**Goal:** one real game in each area, with real content, so the workout can be judged for fun.

**0.3.0 Content pipeline**
- `tools/` scripts download pinned versions of each source (checked by SHA-256) and build `data/*.json`, which is committed.
- Every item carries `source` and `license`. A test fails on any item without them.
- Credits screen built from the data.
- **Done when:** the pipeline rebuilds the data byte for byte from the pinned sources, and the credits test passes.

**0.3.1 Review engine** (RESEARCH.md W1 to W5)
- One shared queue for Maps, Words and Lessons. Missed items return the next day; correct ones after a growing gap (about 1, 3, 7, 14, 30 days). Three spaced correct recalls move an item to upkeep.
- Rounds draw about half review, half new. The right answer shows right after every question. A "sure or guessing" tap on some questions brings sure-but-wrong items back sooner.
- Every review result is logged on the device, so the gaps can be tuned later.
- **Done when:** a test runs 90 simulated days of answers and checks every item's next date against the schedule, and a missed item always returns the next day.

**0.3.2 Maps: Find it (world)**
- Natural Earth countries, pan and pinch zoom, tap to answer, wrong taps show the right place. Missed countries join the review queue.
- **Done when:** a test taps every UN member state's label point at phone size and gets the right country.

**0.3.3 Memory: Sequence**
- Tiles light in order, starting near four (RESEARCH.md F2); the sequence grows by one per success.
- **Done when:** a scripted player clears levels 1 to 10, and a wrong tap ends the round.

**0.3.4 Words: today's word and one review round**
- 30 words from Open English WordNet: word, part of speech, definition, example, device voice to hear it.
- The definition shows once; after that the word comes back as a question through the review engine (V1, V2).
- **Done when:** every word has a definition and example (test), and the wrong answers never include the right one.

**0.3.5 Lessons: one lesson and daily trivia**
- 3 lessons drafted from checked sources, waiting for Joseph's approval. Each opens with one question, asks one "why" or "how" question, and feeds the review queue (L1, L2, L4).
- 30 trivia questions from the Montessori fact library with their sources.
- **Done when:** every lesson line and question has a source (test), and Joseph has the 3 drafts to approve.

---

## M3 Streak and progress (0.4.x), then the fun gate

**Goal:** the reasons to come back, and the first real test of whether this is fun.

**0.4.0 Daily streak**
- Counts days in a row with a finished workout. Best streak kept forever.
- **Done when:** tests cover midnight, a time zone change, a clock moved backward, and a missed day (only the current count resets). Built in 0.2.0; midnight and time zone tests added in 0.4.0.

**0.4.1 Training log and personal bests**
- Calendar of trained days, personal best per game, 30-day trend per area.
- **Done when:** a test feeds 60 days of results and checks every number on the Progress screen. Done in 0.4.0 (tests/ui_test.gd).

**0.4.2 Streak options** (only if Joseph says yes to them in ROADMAP.md section 6; the research recommends them, RESEARCH.md S1 to S5)
- A way to repair a broken streak, rest days, an off switch, and neutral wording when a streak breaks.

**0.4.4 First launch, About buttons and Joseph's research answers** (built 2026-12-29; 0.4.1 to 0.4.3 were docs-only)
- The "What do you want from OpenMind?" questions (ROADMAP.md section 1b), rerunnable from Settings. Question 4 waits for the reminder (0.9.3).
- An About button on each game, in Practice and during a round: what it helps with and its sources (data/info.json). Joseph's ask, 2026-12-29.
- The daily results screen stops saying "Done for today" and offers Practice (H2 as changed by Joseph). The return after a missed day stays free of lost-streak wording (S8).
- **Done when:** the tests in section 1b's "Done when" pass, and a test checks the results and return screens' wording.

**Fun gate:** Joseph plays the 0.4 build for a few days on the Pixel. **Nothing in M4 onward is built until he says it's fun.** His notes go in GitHub Issues and get fixed first.

---

## M4 Maps and flags, full (0.5.x)

**Goal:** everything in ROADMAP.md section 2.

- 0.5.0 Whose flag (flag-icons SVGs). **Built early, in 0.4.20.**
- 0.5.1 Capitals. **Built early, in 0.4.20.**
- 0.5.2 US states: Find it, flags, capitals.
- 0.5.3 Tap assist for tiny places; the map fills in places you've got right three times.
- **Done when:** every country and state can be tapped at phone size (test), every flag and capital matches its place (data test), and difficulty bands are checked by a scripted player.

## M5 Memory and focus, full (0.6.x)

**Goal:** everything in ROADMAP.md section 3.

- 0.6.0 Quick math. **Built early, in 0.4.20,** with no clock on screen (PHILOSOPHY.md: calm, no pressure).
- ~~0.6.1 Color and word~~ Dropped 2026-12-30 (Joseph: "Do all five", on a list that dropped it for the weakest research).
- 0.6.2 Recall (words from the Words area). **Built early, in 0.4.20.**
- 0.6.3 Difficulty that moves with your results, and can be pinned in Settings.
- 0.6.4 Memory palace game (RESEARCH.md F3). **Joseph's yes 2026-12-30; built early, in 0.4.20.** No art needed: you picture your own home (B8).
- **Done when:** each game has a scripted easy-to-hard run, and the no-color version passes with color turned off.

## M6 Word of the day, full (0.7.x)

**Goal:** everything in ROADMAP.md section 4.

- 0.7.0 365 words in easy, medium and hard.
- 0.7.1 Fill-in-the-sentence review.
- 0.7.2 Your words, with missed words coming back sooner.
- **Done when:** a missed word returns within three days (test), and all 365 pass the content test.

## M7 Lessons and trivia, full (0.8.x)

**Goal:** everything in ROADMAP.md section 5.

- Lessons are drafted in batches of 5 and wait for Joseph's approval or rewrite. Approved lessons ship; drafts don't.
- Uncommon Sense Teaching is read in full before the first batch (RESEARCH.md section 5).
- 0.8.0 to 0.8.5: lessons 4 to 30, one batch per version, plus trivia up to 365 questions.
- **Done when:** 30 approved lessons and 365 questions ship, every line with a source (test).

**Can run alongside M4 to M6**, since drafting lessons doesn't touch code.

## M8 Accessibility and polish (0.9.x)

**Goal:** everything in ROADMAP.md section 8, and the app is ready for real people.

- 0.9.0 Text size, high contrast, reduced motion, no flashing.
- 0.9.1 Relaxed mode (no timers).
- 0.9.2 Screen reader labels, keyboard and controller play, left-handed layout.
- 0.9.3 Optional daily reminder (off by default).
- 0.9.4 Every user-facing string rewritten, not just proofread (WORKING-WITH-JOSEPH.md 7), and checked for health claims (RESEARCH.md F1).
- 0.9.5 Review gaps tuned from the logged results (RESEARCH.md section 5).
- **Done when:** each option has a test, and the whole workout finishes with timers off and the screen reader on.

## M9 Desktop packages (0.10.x)

**Goal:** every 1.0 package from RELEASES.md builds and installs.

- 0.10.0 Linux: AppImage, deb, Flatpak, rpm.
- 0.10.1 Windows: installer and standalone exe.
- **Done when:** CI builds each one, and Joseph installs Linux on Lappy and Windows on a Windows machine, each over the previous build with saves kept.

## M10 1.0 (1.0.0)

- VERSIONING.md's 1.0 checklist passes.
- Joseph's art replaces placeholders where it's ready; his names, pitch and feeling line are in.
- Landing page drafted for Joseph to rewrite (LANDING-PAGES.md).
- `THINGS-LEARNED.md` harvested into LESSONS.md.
- **Done when:** Joseph says ship it.

## M11+ After 1.0

In this order unless Joseph changes it:
1. **Web build** (1.1): plays in a browser from the landing page.
2. **iOS and macOS** (1.2): built and shipped as a separate release labeled untested.
3. **Map layers:** rivers, mountains, oceans, volcanoes.
4. **More games and lessons**, each through its own fun check.
5. **Custom workouts.**
6. **Store listings:** F-Droid and others, after checking each store's rules for Godot apps.

---

## Known risks

- **Tiny countries on a phone screen.** DistroNet couldn't make three small Virginia cities tappable at 1:10m. Tap assist (0.5.3) has to solve this for places like Vatican City and Monaco.
- **Example sentences.** Open English WordNet doesn't have an example for every word. The 365 are picked from words that do, with Wiktionary as the fallback.
- **Screen reader support** in Godot is still marked experimental. M8 tests it on the Pixel early, not at the end.
- **Godot updates.** The project stays on 4.7.x through 1.0 unless a fix it needs lands in a newer version.
