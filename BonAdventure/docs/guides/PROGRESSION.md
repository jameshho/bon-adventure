# Bon Adventure: one system for stars, levels, rewards and the learning path

Design, 22 Dec 2026. Companion to the [overview](../game/overview.md), which describes what exists. It builds on the [course proposal](SPANISH_COURSE.md) and on what you have already decided; places that would change one of your decisions are marked **needs your OK**. Step 1 is built (22 Dec 2026); the rest is not. Paths are inside `BonAdventure/`.

## The whole idea

| Thing | Its one job |
|---|---|
| **Stars** | How well you did in this session |
| **Game level** | How hard this game is for you |
| **Milestone** | How far your Spanish is. This is *the* player level |
| **Word memory** | Which words are due |
| **Pocket money** | What you get for playing, and what you spend in the shops |
| **Stamps** | Finds in the town |
| **XP** | A total in the Passport, nothing more |

The loop: *Next up* names one thing to do → you play → one card shows stars, money, words and the new *Next up*.

**Merged or dropped, to keep it small:**
- The star card goes into the results card. One card per game, not two.
- Missions become the way *Next up* is shown, instead of a separate random list (**needs your OK**).
- No new currency, no XP levels, no daily streaks, no spendable stars. You already turned down the last one.
- XP keeps counting but gets no new uses.

## 1. Stars

**The rule, the same in every game** (your rule of 18 Nov):

| Stars | Meaning |
|---|---|
| ★★★ | Every round right the first time |
| ★★ | At least 60% right the first time |
| ★ | You finished |

Grocery Run is one long order, so it keeps its own version: no mistakes, one, two or more.

**How the share is worked out**
- Games that *replace* a missed round (Who's Who?, Flight Finder, On the Menu, Next, Please!, and Grocery Run): `needed / (needed + misses)`, as now.
- Games with a *fixed* number of rounds (Stack & Pack, Spot the Suspect, Feel the Clues, Desk Dash, Mystery Doors, Library Helper, Feeding Time!): `(needed − misses) / needed`.

Mistakes that still give ★★ in the fixed games:

| Rounds | 3 | 4 | 5 | 6 | 8 |
|---|---|---|---|---|---|
| Mistakes allowed | 1 | 1 | 2 | 2 | 3 |

**Looking at the English** (needs your decision, D2). My pick: at levels 1 and 2 it is free, because that is how you learn. From level 3 a round where you showed the English counts as not right the first time. Playing in your own language gives no stars.

## 2. Levels inside a game

- **Opening the next level** (needs your OK, D1): ★★★ once, **or ★★ twice**, at the highest level you have open. A session with ★★ is good enough to move on; needing 20 perfect answers in a row is not a useful wall.
- The two ★★ sessions need not be in a row. ★★★ still means something: it moves you up at once and pays most.
- Unchanged: levels never go down, you can play any open level, and a round count you chose yourself in the list opens nothing.
- Game levels are never locked by the milestone. The path suggests; it does not forbid.

## 3. Milestones: the learning path

The course's milestones 0 to 7 become the player's level, shown as "Level 2: Food and shopping". The words come from the categories and tiers already in `data/words.json`; this table holds only the rule, never word lists.

| Milestone and place | New grammar (from the course) | Words, by category and tier | Words | Tested by games today | Game levels to do at ★★ |
|---|---|---|---|---|---|
| **0 Arrival**, home and park | hola, gracias, sí/no, el/la, 1–10 | Greetings (new category) | about 20 to add | 0 | none |
| **1 Me and my home**, home and hospital | ser, tener, mi/tu, colours | Family 1–2; People, Colours, Furniture, Around the House, Electronics, Building Parts 1 | 50 | 26 | Who's Who? 1–2, Mystery Doors 1 |
| **2 Food and shopping**, supermarket and bank | quiero, plurals, 11–100, hay, cuánto cuesta | Food 1, Shopping & Money 1–2, Kitchen 1 | 55 | 32 | Grocery Run 1–3, Next, Please! 1 |
| **3 At the restaurant** | me gusta, con/sin, muy/un poco | Food 2, Kitchen 2 | 47 | 27 | On the Menu 1–3 |
| **4 Around town**, streets, school, library, zoo | dónde está, *estar* + place, left/right, ir a | Places, Streets, School, Animals, Nature 1–2; Building Parts 2 | 95 | 20 | Stack & Pack 1–3, Library Helper 1–2, Desk Dash 1, *Feeding Time! 1–2* |
| **5 My day and travel**, airport | -ar/-er/-ir present, times, days, ir a + verb | Time, Actions, Vehicles, Travel, Countries 1–2 | 116 | 32 | Flight Finder 1–2, *Who's Who? 3* |
| **6 Describing people**, police and clothing store | agreement, tiene/lleva, feelings, me duele | Clothing, Health, Sports 1–2; Colours & Descriptions, People 2 | 91 | 21 | Spot the Suspect 1–3, Feel the Clues 1–2, Desk Dash 2, *Mystery Doors 2–3* |
| **7 The Fiesta** | first past tense | Time 3; Around the House, Furniture, Electronics 2 | 61 | 5 | Flight Finder 3–4, *Desk Dash 3, Next, Please! 2–3* |

*Italic* = my additions to the course; it does not place Feeding Time! or these higher levels. The seven milestones use all 497 tier 1 and tier 2 words plus 18 time words of tier 3. The other 295 words, and every level 4, are extras: always welcome, never required.

**A milestone is done when:**
1. its game levels each have ★★ or better;
2. 70% of its words that a game can test are known (18, 22, 19, 14, 22, 15 and 4 words for milestones 1 to 7);
3. once lessons exist: its lessons are done, and its checkpoint is passed with 16 of 20.

Rule 2 counts only testable words on purpose; otherwise the path would wait for words nothing ever asks. When the review round exists it can test any word found in town, and the count can grow with it.

"**I know this already**": once checkpoints exist, you can take the next one at any time and skip ahead by passing.

**Teach before testing.** Each grammar idea gets a short lesson card before its first question, as in LEVEL UP!: the rule, three examples, then easy questions until 5 right in a row or 8 of 10. LEVEL UP! already has 34 beginner lessons and 809 questions, so the text can start from those instead of from nothing.

## 4. Next up: always one clear thing to do

One line, the same everywhere: on the results card, at the top of the games list, and as the first card in the Passport. It has a **Go there** button that uses the arrow you already have.

The first rule that fits wins:

1. **Review**: 8 or more words are due, and the last thing suggested was not a review → the review round. Until that is built: the game that holds the most due words, if it holds at least 3.
2. **Finish what you started**: a game level of this milestone with one ★★ session that needs one more (only with D1).
3. **The next game level** of the current milestone, in the table's order, that has less than ★★.
4. **Find words**: the building with the most words of this milestone you have not found yet.
5. **Milestone done** → the celebration, a stamp, then the first step of the next one.

**How old words are mixed in**
- Inside a game nothing changes: due words already come first, with at most 3 new ones at a time.
- Between games, rule 1 above brings review in without ever giving two reviews in a row.
- In lessons, every fourth question is about an earlier idea.
- In the review round of 8: up to 6 due words, the rest newly found ones.

**Missions** (needs your OK, D4). Keep three cards, 30 XP and the 10-minute wait, but choose them with a reason:
- Card 1, *Next step*: rule 3.
- Card 2, *Refresh*: the game with the most due words.
- Card 3, *Something different*: today's rotation, unchanged.

Since 23 Dec 2026 a new player's first three missions are Grocery Run, Who's Who? and Mystery Doors, each on level 1: milestones 2, 1 and 1 (before: 6, 4 and 4). The three reasons above are not built; later missions still come from the rotation.

## 5. Rewards: pocket money

You decided the shape on 1 Dec. These are starting amounts to try.

| What | Pays |
|---|---|
| ★ / ★★ / ★★★ | $1 / $2 / $3 |
| First ★★★ at a level | $5 extra, once |
| Mission | $3 |
| Milestone done | $20 |
| Egg / golden egg in the crate | $0.25 / $2 |

Only the first 3 sessions of each game per day pay. Later ones still give stars and train words.

**What it buys**

| Where | What | Price |
|---|---|---|
| Clothing store | 16 of the 20 outfits | $12 to $30 |
| Electronics store | 4 of the 7 records | $8 |
| Furniture store, later | Pieces for BonBon's room | $15 to $60 |

Five sessions at ★★ plus three missions is $19, so about one outfit for a good day of practice. Everything in the first two rows costs roughly $370: around three weeks. Prices follow the shops' existing rule (easy items whole dollars, harder ones quarters, then any cents), so paying is practice too.

- **Free from the start** (D3): 4 outfits, 3 records, and whatever BonBon is wearing when this arrives.
- **Grocery Run keeps its play money.** Paying for the clerk's order from your own wallet would punish practising.
- Stamps stay finds. A milestone gives one too. They open nothing.

## 6. What is saved, and how old saves carry over

Nothing is deleted or lowered. Every new field has a safe default, so an old save simply opens.

| File (per profile) | Change | For an existing player |
|---|---|---|
| `game_progress.json` | Each game gets `"good": {"2": 1}`: ★★ sessions at a level | Missing = 0. If the best at the top level is already ★★, count it as 1 |
| `course.json` (new) | Per language: `milestone`, `lessons`, `checkpoints`, `last_kind` | Starts at the first milestone whose game levels are not all ★★. It never goes down |
| `wallet.json` (new) | `cents`, `owned`, `paid` (day and count per game), `bonus` (★★★ already paid), `log` (last 50) | Starts at $10. Starter items and the worn outfit owned. Old ★★★ results pay no bonus |
| `achievements.json`, `missions.json`, `word_memory.json`, `practice_log.json` | None | – |

Stars earned under the easier sum stay. They are "best ever", and taking them back would feel like a bug.

New files go in `save_store.gd:25-44`; the objects that read them are reset in `profile_manager.gd:201-210`. Missing either one leaks one profile's money into another.

**Rules live in data, not code:** `data/activities.json` (levels, which games are fixed), `data/course.json` (milestones: categories and tiers, game levels, lessons, building), `data/rewards.json` (amounts, items, prices), `data/lessons/es.json` (lesson cards).

## 7. Build order

Each step is worth having on its own. All tests run without a window through `python3 tools/run_checks.py --only <ids>`.

### Step 1. Honest stars — built 22 Dec 2026

| File | Change |
|---|---|
| `data/activities.json` | `"fixed_rounds": true` on `warehouse_ramon`, `lineup_rocco`, `evidence_mimi`, `grammar_lana`, `mystery_luna`, `library_rosa`, `feeding_nico` |
| `scripts/learning/game_progress.gd:130-139` | With the flag, share = `max(0, needed − misses) / needed` |
| `scripts/learning/zoo_feeding_session.gd:137-145` | `board.begin(ACTIVITY, int(settings.get("requests", 0)))` **first**, then `count = board.rounds(ACTIVITY)`. Drop the `custom` guess |
| `scripts/learning/activity_board.gd` | New `restart(id)`: if `id` is running and its session is complete, send `ended` for it, then `started`. Split the sending out of `watch()` (l.141-146) |
| `mystery_session.gd:503-505` | On Play again: `restart()` before `_play()`, so the new level's settings are read afterwards |
| `grammar_session.gd:329-331` | On Replay: `restart()`, then `begin()`, then `_begin_questions()` |
| `mahjong_session.gd:746-747` | When there is no target: `board.complete(ACTIVITY)` before returning "Play again". Only there: with a chosen number of hands it would hide "Next hand" |
| `radar_patrol_session.gd:32-38`, `scripts/ui/radar_patrol_panel.gd:147-157` | `begin()` on opening, `complete()` at game over |

Watch out: a repeated `complete()` in Mahjong is harmless, because one visit sends one result. Without `begin()` in Radar, the finished mark from an earlier visit would count for the next one.

*Test:* existing `minigame_progression`, `bank_teller_levels`, `zoo_feeding`, `grammar_class`, `mystery_house`, `activity_lifecycle`, `passport_missions`, `results_screen`. New lines: every row of the ★★ table in section 1; Feeding Time! level 1 with 3 of 3 wrong is ★; a perfect Mystery Doors or Desk Dash session followed by Play again and leaving keeps ★★★ and the new level; Mahjong and Radar achievements unlock.

### Step 2. One results card — small to medium, no decision needed

**Built 22 Dec 2026** ([MINIGAMES.md](MINIGAMES.md#results-screen)): stars, level and next step in one row on the results card. The small star card is left for Wire It Up! and for a game played again without leaving.

You left this waiting "for the stars and coins design". The card already draws stars.
- `scripts/learning/results_flow.gd:33-64`: listen to `game_progress.recorded`, pass a `stars` reward plus level and "Level 3 is open!".
- `scripts/ui/results_screen.gd:212-236`: show the level line beside the stars.
- `scripts/ui/star_card.gd`: keep it only for Wire It Up!, which has no results card.

*Test:* `results_screen` and `minigame_progression` (its star card lines move to the results card); a rendered look at laptop and landscape phone size.

### Step 3. Fairer level-ups — small, needs D1

- `game_progress.gd:151-171`: count ★★ sessions at the top level in `good`; `level_up` when ★★★ or `good` reaches 2.
- The star card's hint text in `data/phrases.json` (`progress.next_hint`) in three languages.

*Test:* `minigame_progression`: ★★ twice opens, ★★ once does not, own round counts never do, an old save loads with nothing lost.

### Step 4. Next up — medium, missions part needs D4

- New `data/course.json` and `scripts/learning/course.gd` (one shared object: `milestone()`, `next_up()`).
- `tools/vocabulary_report.gd` also writes `data/game_words.json`, so the game can tell which game holds which due words. It already works these lists out for the words page.
- Shown in `results_screen.gd`, `game_launcher.gd:327-338` (a "Suggested" mark, those games first) and `passport_panel.gd:185-244`.
- `missions.gd` `START` (already the beginner set, 23 Dec 2026) and `pick()`: the three reasons.
- End of the tutorial: one more line and the arrow to the first step.

*Test:* a new check with made-up saves: a new player gets Who's Who? 1; with 8 due words, a review; never two reviews in a row; an old save with high levels lands on the right milestone; every game level and category named in `course.json` exists.

### Step 5. The review round — medium to large, already approved

As designed in `docs/guides/JOURNAL.md` ("The review round"): 8 questions, hear a word, tap the right picture of 3 or 4. It is the only thing that can test the 598 untested words without building new games. It needs your choice of name.

*Test:* a new check: due words first, at most 3 new, answers reach `word_memory.json`, no word without a picture.

### Step 6. Earning pocket money — medium, needs D3

New `scripts/learning/wallet.gd` listening to `game_progress.recorded` and `missions.completed`; a `coins` reward on the results card (already drawn, `results_screen.gd:221`, but it shows whole numbers: it needs dollars and cents); eggs in `scripts/world/hen_house.gd:192`; the total in the Passport.

*Test:* a new check: amounts, the 3-a-day limit, the once-only bonus, a profile switch, a damaged file.

### Step 7. Spending it — large

Buying through the existing money panel at the clothing and electronics stores. `scripts/world/fitting_booth.gd:94,145` offers owned outfits and shows the rest with a price. Do not ship step 6 long before this: money with nothing to buy is the present XP problem again.

*Test:* a new check plus `fitting_room` and `outfit_fur`.

### Step 8. Lesson cards — large, needs D5 and D6

**First set built 22 Dec 2026** ([LESSONS.md](LESSONS.md)): six short lessons; milestones and checkpoints are not built.

Phase P1 of the course: cards and questions for milestones 0 to 2, greetings and the first verbs. Reuses the Desk Dash question format.

*Test:* a check on the data (one right answer, an explanation for each miss, each word known to `words.json`), plus finishing a lesson.

### Step 9. Milestones with checkpoints and town tasks — large

Phase P2 of the course: the 16 of 20 checkpoint, the task chain, the celebration and stamp. Then the course's own later phases: conversations with replies, the stolen cake, the Fiesta, Ears Up!.

## 8. Decisions only you can make

**D1. When does the next level open?**
- a) Only after ★★★, as now
- **b) ★★★ once or ★★ twice (my pick)**
- c) ★★ once

**D2. What if you looked at the English?**
- a) Nothing, as now
- **b) Free at levels 1 and 2; from level 3 it counts as a miss (my pick)**
- c) Always a miss

This can only be checked in rounds that test tracked words, so not for amounts in Next, Please!.

**D3. Pocket money: how much, and what stays free?**
- **a) The amounts above; 4 outfits, 3 records and the one you wear are free (my pick)**
- b) Same amounts, half of everything free
- c) Everything stays free, and money buys only new things (furniture, accessories). This would change your answer of 1 Dec

**D4. Do missions follow the learning path?**
- **a) One next step, one refresher, one surprise (my pick)**
- b) All three follow the path
- c) Stay as they are; *Next up* is shown separately

**D5. The course proposal: may it become the plan?** It asks six things of its own. My picks:

| Question | My pick |
|---|---|
| Story | La Fiesta, as proposed |
| Locked or open | Open: suggest, never lock |
| English help | Shown at the start, fading by milestone 2 |
| Pace | No daily number in the game. LEVEL UP! already has one |
| Who checks the Spanish | See D6 |
| Start with | Steps 1 to 5 here, then lessons |

This order differs from the proposal, which starts with lessons. The first five steps are smaller, and lessons need *Next up* to be found at all.

**D6. Who checks new Spanish text before it goes in?**
- **a) Start from LEVEL UP!'s lessons and questions, and have a Spanish speaker read what is new (my pick)**
- b) A speaker reads everything first
- c) No review; fix what you notice

**D7. The bank game's levels** are still marked "to confirm": whole hundreds, then fifties, then change, then the impostor. My pick: keep them.
