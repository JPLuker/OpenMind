# OpenMind roadmap

A free, open-source daily mind workout. A few minutes a day that does a bit of everything: maps and flags, memory and focus, a word of the day, and a short lesson with trivia. Android first, then every system the engine can reach.

Status: **plan, waiting on Joseph's review.** No code yet. Open decisions are in [Decisions for Joseph](#decisions-for-joseph) at the bottom.

Order follows Joseph's rules: who can do the work (Claude first), and the order the player meets things. Every section has a **goal**, what's **in scope** for 1.0, what's **out**, and when it's **done**. Version numbers here are the plan, not permission to take the number (VERSIONING.md).

---

## Contents

1. [The workout (the spine)](#1-the-workout-the-spine)
2. [Maps and flags](#2-maps-and-flags)
3. [Memory and focus](#3-memory-and-focus)
4. [Word of the day](#4-word-of-the-day)
5. [Lessons and trivia](#5-lessons-and-trivia)
6. [Progress and the daily streak](#6-progress-and-the-daily-streak)
7. [Platforms and tech](#7-platforms-and-tech)
8. [Accessibility](#8-accessibility)
9. [Milestones](#9-milestones)
10. [Decisions for Joseph](#decisions-for-joseph)

Working labels: **Maps**, **Memory**, **Words**, **Lessons**. These are plain labels for the plan. The app's name for each area and each game is Joseph's to write, and stays `[Placeholder]` in the app until he does.

---

## 1. The workout (the spine)

**Goal:** one tap starts today's workout. About five minutes later you've done one thing from each area and seen how you did against yourself.

**In scope for 1.0**
- **Today's workout:** four rounds, one per area, about 60 to 90 seconds each. Order: Memory (warm-up), Maps, Words, Lessons (the calm one last).
- **Same workout everywhere, offline:** the day's picks come from the date, so two phones get the same workout with no server.
- **Variety:** a game doesn't repeat two days in a row inside its area.
- **Stopping costs nothing:** leave mid-workout and it picks up where you were, until midnight. A finished workout is what counts toward the streak (section 6).
- **Results:** one line per area, your score next to your own recent average. No single overall "mind score".
- **Practice:** every game is open from day one, any time, as often as you like. Nothing is locked behind the workout.
- **Difficulty per game:** moves up after strong rounds and down after weak ones. You can pin it in Settings.
- **Reminder:** off by default. If you turn it on, you pick the time. It invites, it doesn't nag.

**Out of 1.0:** custom workouts (pick your own four), longer "deep" workouts, timed challenge modes.

**Done when:** on Joseph's Pixel, a fresh install goes from launch to the results screen in under six minutes with no explanation screens, and leaving and reopening mid-round resumes the same round.

---

## 2. Maps and flags

**Goal:** know where places are and what their flags look like, learned by tapping the map, never by picking from a list.

**In scope for 1.0**
- **Find it:** a country name shows, you tap it on the world map. Wrong taps show where it really is.
- **Whose flag:** a flag shows, you tap the country.
- **Capitals:** a capital shows, you tap its country.
- **US states:** the same three games on the US map.
- Pinch to zoom and pan on phones, with a tap assist for tiny places (DistroNet found three Virginia cities too small to tap at 1:10m; tiny countries like Vatican City need the same care).
- Places you've got right three times fill in on your map, so the map itself shows what you know.

**Out of 1.0:** rivers, mountains, oceans and volcanoes (Natural Earth has these layers, so they're the first post-1.0 add), provinces of other countries, historical borders.

**Content:** Natural Earth countries and states, flag-icons SVGs, capitals from the Montessori fact data or Wikidata. See [CONTENT_SOURCES.md](CONTENT_SOURCES.md).

**Done when:** every UN member state and all 50 states plus DC can be tapped on a Pixel screen (a test taps each one's label point), and each flag and capital matches its country in a data test.

---

## 3. Memory and focus

**Goal:** short, sharp games that train holding things in your head and paying attention, with nothing to read first.

**In scope for 1.0: four games** (original mechanics and looks; nothing copied from any app)
- **Sequence:** tiles light up in order, you repeat it. Grows by one each time you get it right.
- **Quick math:** simple sums against the clock. Difficulty sets the numbers and the operations.
- **Color and word:** a color word shows in a different ink color; tap the ink. A version with direction words and arrows works without color.
- **Recall:** a short list of numbers or words (from the Words area) shows, then hides, and you rebuild it.

Each game teaches itself in its first round with one line, then never again.

**Out of 1.0:** more games (pairs, counting, spot the change, reaction games). Each new game needs its own fun check.

**Done when:** all four games run in the workout and in Practice, each has an easy-to-hard range tested by a script, and Joseph says they're fun on the Pixel (the fun gate, section 9).

---

## 4. Word of the day

**Goal:** one useful word a day that you actually remember a week later.

**In scope for 1.0**
- **Today's word:** the word, part of speech, a plain definition and one example sentence. Tap to hear it, using the phone's own voice (no recorded or generated audio).
- **Review round in the workout:** a past word comes back. Pick its meaning from four, or fill it into a sentence.
- **Your words:** every word you've met, with how often you got it right. Words you miss come back sooner.
- 365 words at launch, sorted into easy, medium and hard.

**Out of 1.0:** word origins, themed packs, typing practice.

**Content:** Open English WordNet (definitions and examples, CC BY 4.0). Wiktionary only if a word needs a better example (CC BY-SA, so its credit and share-alike travel with that file).

**Done when:** all 365 words have a definition and example that a test checks for, and a word missed in review comes back within three days.

---

## 5. Lessons and trivia

**Goal:** learn one real thing a day in about two minutes, and check it stuck.

**In scope for 1.0**
- **Lesson:** four to six short cards on one topic, then two questions on what you just read.
- **Daily trivia:** one question a day, drawn from data, with the answer's source shown after.
- **Every line is checked against a source** that shows on screen, the same method Montessori used for its fact library.
- 30 lessons at launch, spread over geography, space, science, history, the human body and animals.

**Out of 1.0:** audio versions, topics you pick, long multi-part courses.

**Content:** Montessori's 1,477 checked facts seed the trivia. They're written for kids (grades 0 to 12) and lean on geography (834) and chemistry (289), so adult-level questions need new writing. Lessons are new writing either way. Who writes them is decision 4 below.

**Done when:** 30 lessons and at least 365 trivia questions ship, every one with a source that a test checks for.

---

## 6. Progress and the daily streak

**Goal:** you can see yourself getting better, and a daily streak gives you a reason to come back tomorrow.

**A deliberate exception.** Joseph's Game Design Philosophy rules out login streaks. OpenMind has one anyway, by his decision: "We can have a daily streak system, purely since this is supposed to be good for people so I feel like it becomes an exception in the philosophy" (2026-12-29). The rest of that rule still stands: no energy timers, no rewards for being away, no leaderboards.

**In scope for 1.0**
- **Daily streak:** the number of days in a row you've finished the workout. Practice alone doesn't count; the workout does.
- **Best streak** is kept forever, next to the current one.
- **Training log:** a calendar with the days you trained marked.
- **Personal bests** per game.
- **Collections that grow from playing:** the map fills in, Your words grows, finished lessons stack up.
- **Your trend per area** over the last 30 days, as a simple bar line.
- The streak never unlocks or locks anything. Every game and setting stays open whatever the count.

**Proposed, to confirm with Joseph** (each softens the streak without removing it)
- **Rest days:** one or two days a week that don't break the streak if you skip them.
- **Streak off switch** in Settings, for people who find it stressful.
- **Missing a day** resets the current count only. The best streak, the log and every collection stay.

**Out of 1.0:** achievements, any online comparison.

**Done when:** tests prove the streak counts finished workouts across midnight and time zone changes, and that missing a day touches nothing except the current count.

---

## 7. Platforms and tech

**Goal:** one codebase that runs on as many systems as possible, Android first.

**Recommended stack** (decision 1): **Godot 4.7** (current stable is 4.7.2), GDScript, the Compatibility renderer.
- One project exports to Android, Linux, Windows, the web, iOS and macOS.
- MIT licensed, so the whole app stays free and open source.
- DistroNet already runs on Godot, so the tap-tested map pipeline, the screenshot driver under xvfb, and Android signing that installs over itself all carry over.
- Screen reader support for standard controls has been built in since Godot 4.5 (marked experimental).
- The Compatibility renderer runs on older and cheaper Android phones and is the one the web export uses.

Considered and not picked: Flutter (strong UI, but no reuse from DistroNet and weaker for game feel), a web app like Montessori (runs anywhere, but a weaker Android app and the browser can clear saved progress).

**Platform order**
1. **Android** (Joseph's Pixel): signed APK that installs over the last build.
2. **Linux** (Lappy): AppImage, deb, tar.gz first; Flatpak and rpm with 1.0.
3. **Windows:** installer and standalone exe.
4. **Web:** plays in a browser, after 1.0.
5. **iOS and macOS:** built, shipped as a separate release labeled untested (no Mac to test on).

**Rules that shape the build**
- **No network at all.** Every map, word, lesson and question ships inside the app. The README's network table stays empty. No accounts, no analytics (PRIVACY.md).
- **Content is built, not typed in:** scripts in `tools/` turn pinned source files into the app's data, and the result is committed, so the app and CI need no network (DistroNet's GEO_DATA.md method).
- **Every item carries its source and license,** and the credits screen is built from that.
- **No AI art and no code-drawn stand-ins for art.** Flags and map shapes are real data. Everything else visual is grey boxes or `[Placeholder: art]` until Joseph's art lands, and a test enforces it.
- **No health claims.** The app says practice, never "improves memory" or "prevents decline". The FTC fined Lumosity $2 million in 2016 over claims like that.
- Saves are local, with export and import in Settings.

**Done when:** the same commit builds Android and Linux in CI, and both install over the previous build with saves kept.

---

## 8. Accessibility

**Goal:** anyone can do the daily workout. The Last of Us Part I is the bar.

**In scope for 1.0**
- Text size, high contrast, reduced motion, and no flashing.
- **Relaxed mode:** turns off every timer, per game or for all.
- Color is never the only signal: the map uses patterns as well as fills, and Color and word has its no-color version.
- Left-handed layout and full keyboard and controller play on desktop.
- Screen reader labels on every control.
- All of it in Settings from the first launch, never unlocked by progress.

**Done when:** each option has a test, and the whole workout can be finished with timers off and the screen reader on.

---

## 9. Milestones

| Milestone | Versions | What it delivers | Joseph's part |
|---|---|---|---|
| **M0 Foundations** | 0.1.x | Godot project, CI building Android and Linux, signed APK that installs over itself, version in the corner, in-app test list with a report button, content pipeline with sources on every item, art test, `THINGS-LEARNED.md` | Run the one-line signing key script; install the first APK |
| **M1 Grey-box workout** | 0.2 to 0.4 | The workout spine and one game per area with small content: Find it (world), Sequence, today's word with review, one lesson plus trivia | **Fun gate:** play a few days on the Pixel. Nothing else is built until he says it's fun |
| **M2 Each area to scope** | 0.5 to 0.8 | Everything in sections 2 to 6, full content counts | Device tests at the end of each version, 15 checks at most |
| **M3 Finish** | 0.9 | Accessibility (section 8), Windows build, every string rewritten before release, credits screen | His art replaces placeholders, and he rewrites the landing page draft |
| **1.0** | 1.0.0 | Released when VERSIONING.md's 1.0 checklist passes | His call on the number |
| **After 1.0** | | Web build, iOS and macOS (untested label), map layers (rivers, mountains), more games and lessons, custom workouts | |

---

## Decisions for Joseph

Everything else in this plan can move without him. These can't. Each has a recommendation.

1. **Engine:** Godot 4.7 (recommended, section 7), Flutter, or a web app.
2. **Code license:** GPL-3.0 (recommended, so any copy or fork stays free and open) or MIT. Content files keep their own licenses either way (CONTENT_SOURCES.md).
3. **Progress:** decided 2026-12-29: a daily streak, as an exception to his no-streaks rule (section 6). Still open: the three softening options in section 6.
4. **Who writes lessons:** Claude drafts each lesson from checked sources in his voice and he approves or rewrites it (recommended), or he writes them.
5. **The pitch and the feeling line:** his to write (Game Design Philosophy Part 1). `[Placeholder]` until then.
6. **Names** for the app's four areas and each game: his. Working labels until then.
7. **Look:** grey boxes until the fun gate. Visual style (his own, or Quiet Precision from DESIGN.md Part B) is asked after M1, not before.
