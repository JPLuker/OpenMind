# Changelog

## 0.4.20 (2026-12-30)
- Five more games (Joseph: "Do all five"). Memory now has four games and Maps three, so the daily workout changes from day to day: each day picks one game per area, and no game repeats until the others in its area have had a turn.
- **Whose flag (Maps):** a flag shows; tap its country on the map. 194 flags from flag-icons (MIT).
- **Capitals (Maps):** a capital shows; tap its country. Capitals named like their country (Monaco, Singapore and three more) are left out.
- Whose flag and Capitals keep their own review items, and start on a wider view than Find it so the map doesn't give the answer away.
- **Recall (Memory):** a list of words from Words shows; tap Ready, then tap them back in order from a mix. Starts at four; one more after a perfect list, one fewer after a miss.
- **Memory palace (Memory):** places along a walk through your own home, with a thing to picture at each, then walk it back. Starts at four places; one more after a perfect walk. No art: the pictures are yours (RESEARCH.md F3, B8).
- **Quick math (Memory):** sums from four answers, with no clock on screen. Gets a step harder for each round at 80% or more.
- Color and word is dropped from the plan. Each area's games share its colour. Five more small-n-flat pictures (CC0) for the new games. Each new game has an About panel with its sources.

## 0.4.19 (2026-12-30)
- Game and area names show plainly, with no [Placeholder] tag (Joseph: "Plain names for now"). They're still working names for Joseph to replace; `data/names.json` marks each with `"final": false` until he does. Draft lessons still show [Draft].

## 0.4.18 (2026-12-30)
- Text pass by DESIGN.md A2 ("say less") and A12 (No Slop) and VOICE.md (Joseph: "Deslop run for the text please"). On screen, text now only labels, reports state or helps you act.
- Daily block: the DAILY CHALLENGE label over the heading is gone; the heading is "Daily challenge" (or "Welcome back"). The line under it is the state: "4 games, about 5 minutes", "1 of 4 played" or "All 4 played". "Four short games, one after another" and "Tap to see today's results" are gone; the button already says Start, Carry on or See results.
- Free play and Progress tiles and the Settings row lost their descriptions. Free play no longer repeats each area's name over its one game.
- The "Game 1 of 4" screen no longer explains the game; each game still teaches itself in its first round.
- Lessons: the Lesson, Question and Trivia labels are gone (Take a guess, New word and Review stay, because they tell you something). "The lesson explains it." after a guess is gone. "You were sure, so this one comes back tomorrow." is now "This one comes back tomorrow."
- Export save error says what to do: "Couldn't save there. Try another folder."
- Names stay [Placeholder] and draft lessons stay [Draft]; those are Joseph's.

## 0.4.17 (2026-12-30)
- The Daily block no longer lists the four games (Joseph: "If it's the same every day they don't need listed"). It shows how far through today you are as a bar in four parts, today's word and today's lesson on white cards (the lesson until it's played), and this week Sunday to Saturday with a tick on each day trained and a ring on today.

## 0.4.16 (2026-12-30)
- The Daily block's empty middle is filled: today's four games as a list, each with its picture, its name, and Played or Next. The title stays "Today's four games" part way through; the line under it says how many are played.

## 0.4.15 (2026-12-30)
- The Bold shapes look, across the whole app (Joseph picked it from three prototypes: "Def the #1"). Fredoka replaces Nunito as the typeface (SIL Open Font License 1.1). A warm paper background, and each game has its own colour: Sequence purple, Find it teal, Word of the day coral, Lessons amber.
- The main menu is a big blue Daily block with today's four games on white circles (a yellow ring on the next one, a green tick on each one played) and a Start, Carry on or See results button. It turns green once all four are played. Free play and Progress are shorter colour tiles with a picture and a line each; Settings is a white row.
- Before each daily game, a "Game 1 of 4" screen in the game's colour shows its picture, its name, one line on what to do, and Start. Free play goes straight in.
- Questions: long answers show A, B, C, D in circles; the answer you picked turns green with a tick or red with a cross. The answer bar is solid green or red with white words and a white Next.
- Each game's progress bar uses its colour. Results are colour cards with the game's picture. Progress shows Streak, Best and Days on yellow, purple and teal, and each area's 30-day bar in its game's colour. Free play lists each game as a colour tile.
- Contrast check covers the game colours (28 pairs, all 4.5:1 or better).

## 0.4.14 (2026-12-30)
- Daily challenge starts straight away (Joseph: "Don't really like the daily challenge sub menu, like shouldn't it just throw into the daily challenge"). Its own screen is gone: tapping the card starts today's games, carries on where you stopped, or opens today's results once all four are played. The card says which, and turns green when all four are played.
- The repair button moved to the main menu, under the mode cards, when yesterday can be repaired. Stop and Back from a daily round or its results return to the main menu.

## 0.4.13 (2026-12-30)
- A real main menu (Joseph: "I feel like daily challenge should be in a mode sub menu"). The home screen now shows four big mode cards with pictures: Daily challenge, Free play (any game, as much as you like; this was Practice), Progress and Settings. "Welcome back" shows above them after a gap.
- Daily challenge has its own screen: back, the streak tag, today's four games as cards, then Start, Carry on or Today's results, and the repair button when yesterday can be repaired. Stop and Back from a daily round or its results return here; from Free play they return to Free play.
- Where games start is measured by play, not asked (docs/RESEARCH.md B10, from the four books): Find it's map now starts close up on a new or missed country and widens with each spaced right answer, to the whole world once the country is learned. No age question for now.
- Four more small-n-flat pictures (calendar, game controller, gauge, cog) for the mode cards, CC0 like the others.

## 0.4.12 (2026-12-30)
- Home: the winding path of round steps is gone (Joseph: "You don't need the level selector", meaning that path). Today's four games now sit in a full-width list: one big card each with its picture, name and where you are ("Up next", "2 of 4", or "✓ Played. Tap to play again").
- 0.4.11 took out the "How much do you know?" question after misreading that message. It stays out for now; it can come back if Joseph wants it.

## 0.4.11 (2026-12-30)
- No more "How much do you know?" question (Joseph: "You don't need the level selector"). First launch asks two things. Every game starts at the same default and adapts from play: Sequence starts one tile below your last best (4 the first time). An old saved answer is ignored.
- Pictures, asked for by Joseph ("Figure out some sort of public domain assets to fill in what's needed"): eight icons from small-n-flat by paomedia, drawn by hand in 2014 and released as CC0 (public domain). They fill the path steps (puzzle, globe, book, light bulb), the welcome screen, today's word card, the lesson cards (sun, cloud) and the results (finish flag). Listed in assets/art/small-n-flat/SOURCE.md and on the Credits screen.
- The top progress bar shows on every round, Practice included, and fills question by question.
- Played steps on the home path show ✓ next to their name, so colour isn't the only sign.

## 0.4.10 (2026-12-30)
- A second visual pass from Joseph's reference screenshots ("Here is some more influence"). The layout and feel only: no mascot, no Duolingo colours or logo, no XP, gems, hearts, leagues, quests or chests.
- Home: a blue header ("Today's workout", or "Welcome back" after a gap), the streak tag at the top, and today's four games as a winding path of big round steps. Played steps turn green with ✓ and replay as practice; the next one is blue.
- Questions: a ✕ and a thicker progress bar at the top, a small tag naming the kind of question (New word, Review, Lesson, Trivia), and the right-or-wrong bar now runs the full width of the screen at the bottom.
- Four short answers sit in a big two-by-two grid.
- First launch: a progress bar with back and Skip at the top, big left-aligned answer rows, and one Continue button. Picking a length or level no longer jumps ahead; Continue does.
- Labelled empty frames mark where Joseph's art goes: the welcome screen, today's word, each lesson card and the workout's results. Nothing is drawn in them.
- Find it starts closer to the country (about 25 degrees across for "Just starting", 35 for "Some"), placed off centre so the middle isn't always the answer.
- Word definitions: plain-English drafts for all 30 words (data/word_plain.json), waiting for Joseph's approval. The word card says they're drafts. The dictionary meaning stays in words.json as the source.

## 0.4.9 (2026-12-30)
- A full visual pass, asked for by Joseph: "Full visual pass" and "think Duolingo, no ai generated assets". Bright, friendly and calm, made only of colour, shapes and type. No mascot, no gems or prizes, and no art drawn by AI or by code.
- New look: the Nunito typeface (SIL Open Font License), a warm off-white background, white cards, and chunky rounded buttons with a darker bottom edge that press down when tapped. Every text colour pair is 4.5:1 or better (tools/check_contrast.py runs in the tests).
- Right and wrong are clear: the answer turns green with ✓ or red with ✗, and a green or red panel at the bottom says "Right" or "Not quite" with the Next button.
- Sequence: big tiles; a lit tile is yellow with a dot, a wrong tap is red with ✗, and the screen says when to watch and when it's your turn.
- Find it: the map fills the screen inside a rounded frame and starts zoomed on the country's region ("Just starting" and "Some"); "A lot" starts on the whole world. The marked country gets a ring so small ones show up.
- Home: a "Today" card lists the four games and ticks them off; the streak is a yellow tag; after a missed day it says "Welcome back". Workouts have a progress bar at the top with Stop and About.
- Results and Progress use cards: one per game with its score, and three number cards for streak, best and days.
- No focus ring on buttons on a phone after answering.

## 0.4.8 (2026-12-30)
- Docs only: Joseph approved the design philosophy ("Looks right"), so docs/PHILOSOPHY.md is marked settled. 0.4.4 is the build to test.

## 0.4.7 (2026-12-30)
- Docs only, no app changes; 0.4.4 stays the build to test. Read all four books cover to cover and wrote OpenMind's design philosophy (docs/PHILOSOPHY.md) for Joseph's review. RESEARCH.md gains the rest of the books' findings and one new proposal, B9 (a recap question at the end of each lesson).

## 0.4.6 (2026-12-30)
- Docs only: ROADMAP.md decision 10 now shows the first-launch questions as answered.

## 0.4.5 (2026-12-30)
- Docs only, no app changes; no new build, so 0.4.4 stays the one to test. Research pass 3: what Make It Stick, How We Learn, Uncommon Sense Teaching and Moonwalking with Einstein add (RESEARCH.md), with eight proposals (B1 to B8) for Joseph in ROADMAP.md decision 11.

## 0.4.4 (2026-12-29)
- First launch asks "What do you want from OpenMind?": which areas you care about, how long a workout (about 3, 5 or 10 minutes) and how much you know already. Every screen can be skipped, and Settings can rerun it. Areas you pick get a full round and the rest a short one; every workout still has all four.
- Each game has an About button, in Practice and during a round, that says what it helps with and lists its sources. Memory games say plainly that the gains stay mostly on the game.
- The workout's results screen offers Practice and no longer says "Done for today": play as much as you like.
- Sequence now starts at 4 tiles by default (3 for "just starting", 5 for "a lot"). In a long workout it gives a second try.
- The "When will you play?" question waits for the reminder, which needs an Android notification plugin.

## 0.4.3 (2026-12-29)
- Docs only, no app changes. Designed the first-launch "What do you want from OpenMind?" questions Joseph asked for (ROADMAP.md section 1b): which areas you care about, workout length, how much you know, and when you'll play, all optional. Planned as the next build, 0.4.4.

## 0.4.2 (2026-12-29)
- Docs only, no app changes. Joseph's answers to the research proposals: play as much as you like after the workout (no done-for-today ending), no fresh-start line, and a kind return after a missed day. The "When will you play?" question is still open.

## 0.4.1 (2026-12-29)
- Docs only, no app changes. Research pass 2: 24 open-access sources read in full or in large part, and 3 in abstract only, on doomscrolling, brain training, habits, streaks and rewards (docs/RESEARCH.md). New design rules F4, S6 to S8 and H1 to H6; new entries in NO_LIST.md; five proposals for Joseph in ROADMAP.md.
- App builds are paused until Joseph says the research is done.

## 0.4.0 (2026-12-29)
- Progress shows a calendar of the month: a check for each day you trained and a ring for a repaired day. Earlier and Later move between months.
- Progress shows how each area went over the last 30 days (share right, with a bar) and your personal best per game. Practice rounds don't count toward the trend.
- Tests: the streak across midnight and a time zone change, and 60 days of saved results checked against every number on Progress.
- The phone layout's bottom gap now comes only from the phone's own safe area.
- The daily streak with repair (roadmap 0.4.0) already shipped in 0.2.0. With this, M3 is built and the fun gate is next.

## 0.3.0 (2026-12-29)
- Content pipeline: tools/build_content.py builds the world map, words and trivia from pinned, checksum-verified sources, and every item names its source. CI fails if the committed data differs from a rebuild.
- Find it (Maps): tap the named country on a world map you can drag and pinch. Wrong taps mark the right country. Tiny countries can be tapped once zoomed in. New countries start with the best-known ones and widen as you learn them.
- Word of the day (Words): the word once with its meaning, an example and Hear it, then questions: pick the meaning, or fill the word into a sentence. 30 words from Open English WordNet.
- Lessons: a guess first, cards with their sources, then a "what" and a "why" question, then the day's trivia. Three lessons drafted for Joseph's approval (marked [Draft]); 39 trivia questions from the Montessori starter quiz.
- Review engine in every round: missed items come back the next day, right answers after longer gaps. Every third question asks "sure or guessing" first.
- Long answers wrap onto two lines instead of running off the screen.

## 0.2.1 (2026-12-29)
- CI: reads the APK's signer in a way that works with every apksigner version, and prints the signer so a mismatch is easy to see. No app changes.

## 0.2.0 (2026-12-29)
- Today's workout plays four rounds, one per area, picked from the date so every phone gets the same workout. No game repeats two days in a row.
- First real game: Sequence (Memory). Tiles light up in order and you tap it back; it starts at three and grows by one.
- Maps, Words and Lessons rounds are marked placeholders until M2.
- Close the app mid-round and Carry on picks up in the same round with the same score, until midnight.
- Results: one line per area with your recent average, and your streak.
- Daily streak with repair: miss one day and the menu offers a two-round catch-up that mends it (your call, 2026-12-29).
- Practice plays any game on its own and doesn't count toward the streak. Progress shows streak, best streak, days trained and best scores.
- Names show [Placeholder] until Joseph writes them (data/names.json).

## 0.1.0 (2026-12-29)
- First code: Godot 4.7.2 project under GPL-3.0, with the menu (Today's workout, Practice, Progress, Settings), saves that survive a crash mid-write, export and import of the save, this build's test list with a Report a problem link, and credits.
- Version in the top corner. Phone and desktop each get their own layout; the phone layout keeps clear of the camera cutout and gesture bar.
- Logic for later milestones, with tests: the daily workout picker, the daily streak with repair, and the spaced review engine.
- CI: tests on every push, then an untested Linux build and a signed Android APK. Android needs the one-time signing setup (android/setup-signing.sh).

## 0.0.4 (2026-12-29)
- Step 1, research: docs/RESEARCH.md with findings on learning, memory, brain training and streaks, each sourced, design rules per area, and a reading list.
- Roadmaps updated to match: a shared review engine (0.3.1), lesson structure, streak repair and rest days recommended, honest framing for the memory games, and a proposed memory palace game.

## 0.0.3 (2026-12-29)
- Development roadmap: milestones M0 to M11 in build order, each version with a goal and a testable "done when". Engine, license and lesson decisions recorded.

## 0.0.2 (2026-12-29)
- Progress now has a daily streak, Joseph's exception to the no-streaks rule, recorded in DECISIONS.md, NO_LIST.md and AGENTS.md Deviations.

## 0.0.1 (2026-12-29)
- Roadmap with goals and scope for each area, content sources with their licenses, no list, decisions, and handoff. No code yet.
