# Content sources

Everything OpenMind teaches comes from data it's allowed to ship for free, inside an open-source app. Each license below was read at the source on 2026-12-29 unless it says otherwise.

Every item in the app's data carries its source and license id. The credits screen is built from that.

| Area | Source | What it gives | License | What it asks |
|---|---|---|---|---|
| Maps | [Natural Earth](https://www.naturalearthdata.com/about/terms-of-use/) | Country and state outlines, later rivers, mountains, oceans | Public domain | Nothing. Credit is optional ("Made with Natural Earth") |
| Maps | [flag-icons](https://github.com/lipis/flag-icons) | SVG flags for Whose flag: the 194 UN countries' 4x3 flags, unchanged, in `data/flags/` (commit 800b69b, read 2026-12-30) | MIT | Keep the license notice (`data/flags/LICENSE.txt`) |
| Maps, trivia | [Wikidata](https://www.wikidata.org/wiki/Wikidata:Licensing) | Capitals and other structured facts | CC0 | Nothing |
| Words | [Open English WordNet](https://datahub.io/commons/open-english-wordnet/LICENSE) | Definitions, parts of speech, example sentences | CC BY 4.0 (built from Princeton WordNet, which has its own permissive license) | Credit |
| Words (only where needed) | [Wiktionary](https://en.wiktionary.com/wiki/Wiktionary:COPY) | Better example sentences | CC BY-SA 4.0 and GFDL | Credit, a link back, and the same license on that data file |
| Lessons, trivia | Montessori fun-fact library ([JPLuker/Montessori](https://github.com/JPLuker/Montessori), `docs/FACT_SOURCES.md`) | 1,477 facts, each checked against a source | Joseph's own work; the underlying data is credited per row (mledoze/countries ODbL 1.0, Periodic-Table-JSON CC BY-SA 3.0, python-us BSD 3-Clause, NASA, World Bank CC BY 4.0, and hand-written facts checked against NASA Science and Wikipedia) | Keep each row's credit |
| Lessons | [NASA Space Place](https://spaceplace.nasa.gov/) and [NASA Science](https://science.nasa.gov/) | Pages the first three draft lessons are checked against | NASA content, free to use with credit (not rechecked today) | Credit; each card names its page |
| Lessons | Wikipedia | Pages each lesson line is checked against | CC BY-SA 4.0 (not rechecked today) | Credit if text is reused. Lessons are new writing, so the page is a citation, not copied text |
| Words | Plain-English definitions (`data/word_plain.json`) | Everyday wording and a fresh example for each word | Drafted by Claude for Joseph's approval, like the lessons; each follows the Open English WordNet sense in words.json | Joseph approves or rewrites them |
| Look | [Fredoka font](https://github.com/google/fonts/tree/main/ofl/fredoka) | The app's typeface (from 0.4.15; Nunito before) | SIL Open Font License 1.1 (read at the source on 2026-12-30) | Keep the license with the font (`assets/fonts/OFL.txt`); don't sell the font alone |
| Look | [small-n-flat](https://github.com/paomedia/small-n-flat) by paomedia | Seventeen icons: the mode cards, every game's picture, and the pictures on the welcome, word, lesson and results screens | CC0 1.0, public domain (read at the source on 2026-12-30). Drawn by hand in May 2014 | Nothing; credited anyway (assets/art/small-n-flat/SOURCE.md) |

## How it's built

`python3 tools/build_content.py` downloads each pinned source, checks its SHA-256, and writes `data/world.json`, `data/words.json` and `data/trivia.json`. The word list is `tools/word_list.txt` (picked by Claude for Joseph to edit). Lessons are written by hand in `data/lessons.json`. `--check` fails if the committed data differs from a rebuild; CI runs it.

## Rules

- **Facts aren't owned; wording is.** Lessons and questions are written fresh and checked against a page, never copied.
- **Share-alike stays with its file.** Data under CC BY-SA or ODbL lives in its own file with its license next to it, separate from the code.
- **Pinned versions.** Each source is downloaded at a fixed version by a script in `tools/`, and the built data is committed, so builds don't need the network.
- **Nothing from the reference apps.** Seterra, Elevate, Vocabulary, Kinnu and Nerdish inspired which kinds of games to make. Their names, looks, text and content stay out.
- **Not used:** AI-generated text or images as content, and any source whose license wasn't read at the source.
