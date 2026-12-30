# OpenMind's design philosophy

**Status: settled.** Joseph approved it on 2026-12-30: "Looks right". Changing a principle needs his yes.

This page says what OpenMind believes about learning and about people's time, and what that means for how the app is built. It comes from reading four books cover to cover (Make It Stick, How We Learn, Uncommon Sense Teaching and Moonwalking with Einstein) on top of the papers in [RESEARCH.md](RESEARCH.md). Everything is in my own words; the few quotes are a sentence or less. Chapter numbers are the books' own. The book files themselves are not in this repo.

RESEARCH.md holds the detailed rules and the numbers. This page is the short list every new feature gets checked against.

---

## In one sentence

OpenMind is a few minutes a day of honest practice on things worth knowing, built the way learning actually works, and it never tries to keep you there.

---

## What OpenMind believes

### 1. Practice makes you better at what you practised, and not much else

All four books land in the same place. Make It Stick puts it as "the brain is not a muscle" (ch. 7): the 2008 brain-training study that started an industry failed to replicate, and people in the replication still believed they had improved. A century earlier, William James found that memorizing a lot of poetry didn't make him faster at memorizing new poetry, and Thorndike called the idea of general "mental discipline" a myth (Moonwalking ch. 9). Joshua Foer won the US memory championship and then forgot he had driven to dinner; his memory for anything outside his trained systems stayed ordinary (Moonwalking, epilogue). Uncommon Sense Teaching (ch. 2) finds no good evidence that working memory itself can be trained.

**In OpenMind:** no claims about IQ, health, ageing or "brain power", anywhere. The memory and focus games are fun warm-ups and say so in their About panels. What you get better at is what you practised: these maps, these words, these facts.

### 2. What you know is what you learn with

This is the strongest reason OpenMind teaches real content instead of abstract puzzles. Chess masters remember real game positions at a glance but random boards no better than beginners, because knowledge is what turns noise into chunks (Moonwalking ch. 3). Baseball fans reading the same game summary remembered the plays; less keen readers remembered the weather (ch. 9). Foer walked around Shanghai unable to take much in because he had no facts to fasten new ones to. Uncommon Sense Teaching (ch. 3) makes the same case: you need enough facts in your head to absorb new ones. And a bare label is fragile: told a man's surname is Baker, people forget it; told he is a baker, they remember, because the word comes with a web of meaning (Moonwalking ch. 2).

**In OpenMind:** Maps, Words and Lessons are the heart of the app. Every item comes with meaning and connections (a place's neighbours and region, a word's use in a sentence, a fact's "why"), never just a name to memorize. This is the books' argument, not a measured promise, so the app doesn't claim it.

### 3. Pull it out, don't pour it in

Recalling something strengthens it far more than reading it again, and it shows you what you actually don't know. Even a wrong guess before you learn something helps, if the right answer follows straight away (How We Learn ch. 5; Make It Stick ch. 2 and 4). Learners badly misjudge what they know: they drop flashcards after one or two right answers (Make It Stick ch. 5), and saying "yes, I understand" means little (Uncommon Sense Teaching ch. 10).

**In OpenMind:** every round asks you something. Reading is kept to a short card before a question. There is no "I already know this" button: the app checks by asking. The app, not the player, decides when an item comes back.

### 4. A little, spread out, with forgetting in between

Spacing is the most reliable finding in learning science (How We Learn ch. 4). Some forgetting between sessions is what makes the next recall strengthen the memory (How We Learn ch. 2; Make It Stick ch. 4). Uncommon Sense Teaching (ch. 5) says plainly that 5 to 10 minute sessions spread over days and weeks beat an hour of the same. Sleep between sessions helps the day's learning settle (How We Learn ch. 10), and so does a quiet moment straight after learning (Uncommon Sense Teaching ch. 3 and 4).

**In OpenMind:** a short daily workout is the right shape, not a compromise. Reviews come back after growing gaps (1, 3, 7, 14, 30 days), which matches the schedules the books describe. An item counts as learned after three spaced right answers, then gets a check about once a month, which is Make It Stick's own flashcard advice (ch. 8).

### 5. Mix the things people mix up

Mixed practice feels worse and works better, and people keep preferring blocked practice even after they see the results (How We Learn ch. 8; Make It Stick ch. 3). The mixing that helps is between look-alikes: neighbouring countries, flags with the same colours, words with close meanings. Mixing obvious opposites does nothing (Uncommon Sense Teaching ch. 6). Fast drills on many look-alike examples, with a quick right-or-wrong signal, train the eye to tell them apart (How We Learn ch. 9). Something new should be explained once before it is mixed in (Uncommon Sense Teaching ch. 6).

**In OpenMind:** wrong options are chosen to be confusable, not random. New items appear among older ones. A new item gets one plain introduction, then goes into the mix.

### 6. Hard in the right way, never stressful

Effort is part of how learning works, so a round that feels a little hard is usually a good round (Make It Stick ch. 4). But the difficulty has to be one you can overcome, and panic shuts thinking down: a little challenge helps, fear of failing takes up the room that thinking needs (Make It Stick ch. 4; Uncommon Sense Teaching ch. 8). Skills stall once they run on autopilot, and practising just past your comfortable level gets them moving again (Moonwalking ch. 8).

**In OpenMind:** no clock on learning. A wrong answer is shown as information, with the right answer, never as failure. Games start near the edge of what you can do. Where a game does use speed, it's a memory game, and the pace follows you.

### 7. One thing at a time, in small steps

Working memory holds about four things (Uncommon Sense Teaching ch. 1 and 2). New material for adults, like geography, is learned best with a short explanation, then guided practice, then practice on your own, in small steps (Uncommon Sense Teaching ch. 5). Good lessons open with a question, give short chunks each followed by recall, and end with the learner recalling what it was about (Uncommon Sense Teaching ch. 10; Make It Stick ch. 6).

**In OpenMind:** one instruction per screen, kept visible. Lessons open with a question, put a question after every couple of cards, and close by asking what the lesson was about. Grey boxes are fine: a plain course with good questions beat a polished one with poor ones (Uncommon Sense Teaching ch. 9).

### 8. Honest feedback, no prizes

Prizes you expect for doing something lower your wish to do it later; specific, informational feedback doesn't (Deci, Koestner and Ryan, in RESEARCH.md). A surprise reward helps learning (Uncommon Sense Teaching ch. 7), but a reward you can't predict is also how slot machines and feeds keep people hooked. Praise for effort and strategy helps more than praise for being smart (Make It Stick ch. 7, though later studies find the effect smaller). Comparing yourself to others turned Foer's hobby into an obsession with a rival's scores (Moonwalking ch. 9).

**In OpenMind:** feedback says what happened ("Moldova was the one you missed"). Acknowledgements are rare, specific and true ("You've learned all of South America's flags"). No points, coins, loot, random rewards or leaderboards.

### 9. Notice, then stop

A feed is endless reading you forget: Moonwalking (ch. 7) describes how we moved from reading a few things over and over to reading everything once, and remembering little of it. Remembering only happens when you decide to take notice (epilogue). Days without anything memorable blur together ("Monotony collapses time; novelty unfolds it", ch. 4). The pull of an unfinished thing is real, and it is exactly what cliffhangers use (How We Learn ch. 7). Even good practice can become compulsive: Foer felt the memory circuit pulling him in, and stopped because his time was better spent elsewhere (epilogue).

**In OpenMind:** the daily workout is small and finished, and you can play more for as long as you like, but nothing pulls you on: no rounds that start themselves, no cliffhangers, no endless scroll, no notifications except one reminder you turn on yourself. The results screen is a calm place to stop. OpenMind can be a good thing to open instead of a feed, but it doesn't claim to cure doomscrolling; no study read here tests that.

### 10. Be kind and tell the truth

The memory-improvement business has a long history of overselling: Renaissance memory theatres, a 19th-century "Professor" exposed as a fraud whose endorsement Mark Twain came to regret, and modern gurus with made-up statistics about the brain (Moonwalking ch. 7, 9 and 10). People want very much to believe their memory can be transformed, which makes the honest version matter more. Learners also cope better when someone explains why learning feels hard (Make It Stick ch. 8) and when mistakes are treated as a normal part of learning (Make It Stick ch. 4; Uncommon Sense Teaching ch. 7).

**In OpenMind:** every About panel says what the evidence shows and links its sources. When the evidence is thin, the app says so or says nothing. Coming back after a gap gets the warmest screen in the app. Missing things is described as forgetting doing its job, not as a failing.

---

## What OpenMind is not

- Not brain training that raises intelligence or protects your brain.
- Not a cure for doomscrolling or a mental-health tool.
- Not a feed: it has an end, and it doesn't refill itself.
- Not a competition: nothing ranks you against other people.
- Not a memory trick show: memory techniques are taught as useful tools for lists, with their limits stated (Moonwalking epilogue; Make It Stick ch. 7 warns they organize knowledge you already understand, they don't replace it).

---

## Where the books are weaker

- **Some book claims haven't held up well.** Make It Stick's hard-to-read fonts result (ch. 4) and the size of the growth-mindset effect (ch. 7) have weaker support in later studies. OpenMind doesn't rely on either.
- **Some are the authors' reading, not a measured effect.** Uncommon Sense Teaching's suggestion that grabbing your phone right after learning can push out what you just learned (ch. 4) fits the sleep and rest findings but isn't directly tested there. It supports a calm ending; it isn't a claim the app makes.
- **The books are written for classrooms and study.** OpenMind adapts them to a few minutes a day, solo, on a phone. No study read here tests that exact shape.

---

## Does this change 0.4.4?

No. Nothing in 0.4.4 goes against these principles, so it's the build to test. The full read adds weight to changes already proposed in RESEARCH.md, and adds one new one. All of them wait for Joseph's yes and none blocks testing:

- **B3, look-alike wrong answers** (principle 5). Words currently picks its wrong answers at random.
- **B1, guess before the word card** (principle 3). Words currently shows the card first.
- **B5, a question after every two lesson cards** (principle 7).
- **B9, new: lessons end with a recap question** (principle 7), asking which sentence sums up the lesson.

---

## Using this page

Before a feature is built, it should pass these questions:

1. Does it ask the player something, rather than show them something? (3)
2. Does it teach something worth knowing, with meaning attached? (2)
3. Does it make any claim the evidence doesn't support? (1, 10)
4. Does it pull the player to keep going, or let them stop? (9)
5. Does it reward with prizes, or with honest information? (8)
