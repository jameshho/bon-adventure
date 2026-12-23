# Every game, and how they fit together

Written 22 Dec 2026 from the code and data at commit fdd6f252. Everything here was read, not played: Godot was not run. Paths are inside `BonAdventure/`.

## In short

- There are **15 activities**: 12 that teach Spanish and 3 pastimes. Each of the 12 has 4 levels and gives 1 to 3 stars.
- The games themselves are finished and varied. What is thin is everything **between** them: stars open the next level of the same game and nothing else, XP buys nothing, and nothing tells you what to do next.
- The town has 810 words. The games test **212** of them in Spanish.
- Fixed the same day: seven games gave two stars too easily, and a finished game could lose its stars after Play again in two of them (points 1 to 3 below).

## The 12 learning games

"Words" is how many different Spanish words the game can test, with how many of those are starter words (tier 1).

| Game, who and where | What you do | Spanish it teaches | Words (starter) | Levels 1 → 4 | A session, and what a mistake does |
|---|---|---|---|---|---|
| **Grocery Run**: the clerk at the supermarket door, then the cashier | Fetch what is on the list, pay the exact amount, bring the basket back | Food, quantities, spoken prices | 61 (27) | 2 basic fruits or vegetables → 3 items → 3 harder items → 4 items | One order. Fix a wrong basket or payment and carry on |
| **Who's Who?**: Dr. Li, hospital entrance | Answer questions about a family tree | Family, ages, older/younger, birthdays | 19 (4) | 10 relation questions → 10 with ages → 20 with birthdays → 20 with more yes/no traps | A missed question is replaced by an extra one |
| **Flight Finder**: Capitán Bruno, airport desk | Find the flight he describes on the board | Days, clock times, yesterday/tomorrow, arrive/leave | 26 (13) | Days → clock and parts of the day → "two days ago", "in an hour" → only the verb tells you which board | 5 flights. A missed one is replaced |
| **On the Menu**: Twinkle, Alta Cocina | Hear what a customer wants and pick dishes that fit | Food, tastes, with/without, a little/very | 38 (6) | 2 courses, 1 wish → "a little", "very" → 3 courses, "no", "without" → 3 wishes | 4 orders. A wrong dish is sent back, and that order does not count |
| **Next, Please!**: the banker, bank window 2 | Serve customers: count out money, spot short accounts and an impostor | Hearing amounts, 100–500 | none counted | Whole hundreds → plus fifties → mixed amounts and change → plus the impostor | 5 customers. A miss is replaced. Pay two impostors and you are let go with nothing |
| **Stack & Pack**: Ramón, warehouse | Put the right box in the right place | On, top/bottom shelf, next to, right of | 8 (7) | On and top shelf → next to → right of → hints only after a miss | 5 boxes, always 5 |
| **Spot the Suspect**: Officer Rocco, police lobby | Pick the suspect who fits the clues | Colours, hair, size and height, "is not" | 20 (12) | 4 suspects → 5 → "is not / has no" → 3 clues at once | 4 rounds, always 4 |
| **Feel the Clues**: Officer Mimi, police counter | Pick the object that is described | Textures and weight | 6 (0) | 3 objects → 4 → plus a report → 5 objects | 4 rounds, always 4 |
| **Desk Dash**: Lana, school | Read a sentence with a gap, run to the right desk | *Ser* and *estar* only (46 questions) | 2 | 15 s → 10 s → 10 s → 7 s, each with its own questions | 5 questions. A missed one comes back once at the end |
| **Mystery Doors**: Madame Luna, Mystery House | Open the door the clue describes. Wrong turns you into a toad | Colours, shapes | 11 (7) | 4 doors, 4 colours → 6 doors with shapes → 7 colours → 8 doors, colour and shape together | 4, 6, 6 or 8 rounds, always the same number |
| **Library Helper**: Rosa, school library | Shelve books under the right subject | Subjects and the things in them | 24 (11) | 3 books → 4–5 → 6 → 6 with plain spines | One cart |
| **Feeding Time!**: Nico, zoo booth | Take food to the animal he names | Animals, some food | 17 (0) | 3 requests → 5 → 5 rarer animals → 6, all animals | All requests, always the same number |

**Winning.** Every learning game counts as won when you reach its end, however many mistakes you made. The one exception is being let go at the bank.

**What every learning game gives you**, all the same way:
1. **Stars**, on a small card for 4.5 seconds.
2. A **results card** with the words you practised.
3. **10 XP** the first time you ever finish it.
4. **30 XP** each time it was one of your three missions.

**What every learning game remembers:** your current level, the highest one open, your best stars at each level, and how often you played. This is kept separately for each profile and each language you learn. Each answer also updates that word's memory.

## The 3 pastimes

| Pastime | What you do | Levels and stars | What it remembers |
|---|---|---|---|
| **Mahjong Club**: Mei, outside the home | Play a hand against three plushes | None | An unfinished game and its scores |
| **Radar Patrol**: control tower radars | Shoot UFOs, spare the planes, until one slips through | None | Best score, best combo, most UFOs |
| **Wire It Up!**: broken electrical boxes | Connect 3, 4 or 6 coloured wires | 3 levels with stars. One or more wrong sockets costs you straight down to one star | Level and stars |

**Ears Up!** (listening, with Sunny at home) was designed on 1 Dec and is not built. **Pay Up!** became the checkout part of Grocery Run on 21 Nov.

## How the pieces connect today

**Words and memory.** This is the strongest part. The game remembers every word you were asked, estimates when you are about to forget it, and asks it again around then. It adds at most 3 new words at a time. A word counts as "known" after about two right answers some time apart. If you held EN, the word does not count as known. But it learns only from questions in games. Looking at a word in town adds it to your journal, not to this memory. And a word comes back only if you happen to choose a game that contains it.

**Levels.** Each game has its own. Three stars at your highest level opens the next one. Levels never go down, and you can always play an easier one.

**Stars.** Your rule of 18 Nov: all right first time is ★★★, at least 60% is ★★, finishing is ★. Grocery Run counts mistakes instead: none ★★★, one ★★, more ★. Two stars open nothing that one star does not.

**Missions.** Three slots. "Finish this game" gives 30 XP, and a new one arrives after 10 minutes. Three times in four the new game is one you have not played for a while; otherwise it is a favourite. Your level and your due words play no part.

**XP.** A total in the Passport. About 620 XP can be earned once; after that only missions add any. It opens nothing.

**Stamps and achievements.** 18 town stamps are hidden around town, 15 XP each. There is one achievement per activity, 14 for exploring (sit, drive, fly, ring a bell...) and 3 for missions. They are finds; they open nothing.

**Money.** Prices are play money. You chose on 1 Dec to add real pocket money, earned by stars and spent in the shops. None of it is built. Until then all 20 outfits and 7 records are free, and collecting eggs gives nothing.

**Learning path.** There is none in the game. The course proposal of 22 Dec (`docs/guides/SPANISH_COURSE.md`) is the plan for it and is waiting for your answer.

## What is missing or doesn't add up

### Mistakes in what was built (points 1 to 3 fixed on 22 Dec 2026; the text describes them as found)

1. **Two stars are too easy in seven games.** Stack & Pack, both police games, Desk Dash, Mystery Doors, Library Helper and Feeding Time! play a fixed number of rounds, but are scored with a sum meant for games that add an extra round after a miss.

   | Rounds | Wrong | Really right | Stars today | By your rule |
   |---|---|---|---|---|
   | 5 | 3 | 40% | ★★ | ★ |
   | 4 | 2 | 50% | ★★ | ★ |
   | 3 books | 2 | 33% | ★★ | ★ |
   | 8 doors | 5 | 37% | ★★ | ★ |
   | 3 animals | 3 | 0% | ★★ | ★ |

   `scripts/learning/game_progress.gd:134`. The last row is worse because Feeding Time! always reports 5 rounds, also at level 1 (3) and level 4 (6): `zoo_feeding_session.gd:145`.

2. **Play again can lose your stars** in Desk Dash and Mystery Doors. Both offer Play again before the finished game has been scored.
   - *Mystery Doors* starts counting afresh, so the first game is thrown away. A perfect game followed by leaving the second one early records nothing: no stars, no level, no mission (`mystery_session.gd:503-505`, `1022`).
   - *Desk Dash* does not start counting afresh, so the second class's mistakes are added to the first. A perfect class followed by one with a mistake becomes ★★, and the next level stays shut (`grammar_session.gd:329-331`, `354`).

   The cause: a result is only sent when the player stops playing altogether (`activity_board.gd:135-146`).

3. **Two achievements can never be earned.** "Finish Mahjong Club" and "Finish Radar Patrol" are on the list (`achievements.gd:75-76`), but neither game ever reports that it was finished (`activity_board.gd:168-169`). The Games page stops at 13 of 15.

4. **Feeding Time! has no picture of its own** in the games list and shows a plain play icon (`scripts/ui/game_launcher.gd:46-51`).

### Gaps in the design

5. **Only a perfect game moves you up**, and perfect is far harder in some games than others (`game_progress.gd:160`). For a player who gets 85% of questions right (my example), a perfect game happens this often:

   | Rounds | 3 | 5 | 8 | 10 | 20 |
   |---|---|---|---|---|---|
   | Chance | 61% | 44% | 27% | 20% | 4% |

   For that player Library Helper opens level 2 within a try or two, while Who's Who? level 3 takes about 25 tries.

6. **Reading the English costs nothing.** You can hold EN on every question, or play in your own language, and still get ★★★ and the next level. Only the word memory notices (`practice_log.gd:96`, `121-126`); the stars do not check.

7. **The result is one card (since 22 Dec 2026).** Stars, the level and what comes next share the results card with the words (`scripts/learning/results_flow.gd`, `scripts/ui/results_screen.gd`). It does not yet suggest what to play next.

8. **Playing on earns nothing.** A better star result, a new level or newly known words give no XP or anything else. XP is only added at `achievements.gd:147` and `missions.gd:149`.

9. **Nobody points the way.** The tutorial ends with "The whole town is now yours to explore." Since 23 Dec 2026 a new player's first three missions are ones a beginner can do: Grocery Run, Who's Who? and Mystery Doors, each on level 1 (`missions.gd` `START`; the course proposal's milestones 2, 1 and 1). Before, they were Spot the Suspect, Library Helper and Desk Dash (milestones 6, 4 and 4). After those three, nothing chooses the next step yet.

10. **598 of the 810 words are never tested in Spanish.** That includes 91 of the 164 starter words, among them *door, hand, eye, chair, table, bed, school, kitchen, left, morning, night, hot, cold, to go* and *to open*. No game tests clothes, furniture, places or building parts.

11. **Due words are invisible.** No screen says how many words are ready for review, and the short review round you approved on 25 Nov is not built.

12. **Very little grammar.** *Ser* and *estar*, 46 questions, explained only after you answer. No greetings, no other verbs in their forms. Numbers and prices are heard but not remembered.

13. **In most games a higher level changes the task, not the words.** Only Grocery Run and Feeding Time! bring in harder words level by level (`data/activities.json`).

### Where the documents are out of date

- `docs/guides/MINIGAMES.md` says games started from the list are not tracked. They are, like any other.
- The "at least 60%" star rule was not true for the seven games in point 1 until 22 Dec 2026.
- `docs/game/minigames.md` counts 332 and 244 words in tiers 2 and 3. The data has 333 and 254.
- `docs/guides/JOURNAL.md` says 203 of 800 words are tested. It is now 249 of 810 counting all three languages, 212 for Spanish.
- `docs/guides/ACHIEVEMENTS.md` says 13 activities; the data has 15. It also says the fitting room has 10 outfits; the picker offers all 20 (`plush_costume.gd:66-71`).
