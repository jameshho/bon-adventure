# Spanish course: what the town teaches, in what order (proposal, 16 Dec 2026)

**Status: proposed, not approved.** Written 16 Dec 2026 at the user's request ("a concrete plan with
milestones on how you are teaching Spanish, fit into the game with existing mechanisms; maybe a
quest system or a storyline"). Nothing here is built. The decisions the user still has to make are
listed under [Decisions needed](#decisions-needed). When approved, record each decision in the
[master design reference](TOWN_DESIGN_BRIEF.md#start-here-current-approved-design). Each minigame's own
purpose and levels stay owned by its card in [minigames](../game/minigames.md).

## Why a course

Today the town is a **word museum with games**. It has:
- 810 words, almost all concrete nouns;
- 12 minigames, each with up to 4 levels, all open from the start;
- FSRS word memory inside each game;
- XP that buys nothing;
- missions that only say "play game X";
- no story.

The one piece of grammar taught anywhere is ser vs. estar, and its explanation comes *after* the answer.
A true beginner can click 700 objects and still not be able to say "I want two apples, please".
See the survey of 16 Dec for the numbers: [learning systems survey](#appendix-what-exists-today).

The user's own learning profile, from the LEVEL UP! Spanish course
(`~/Documents/Projects/apps/level-up/docs/spanish/course.md`):
- true beginner;
- **teach first, then ask:** a lesson of under a minute, tiny steps, English shown, no grammar terms;
- learns by answering many quick multiple-choice questions;
- the level rises only when the answers show it.

The town course follows the same idea order as LEVEL UP!'s Stage 0 and Stage 1, so the two apps
reinforce each other. The town adds what a question app can't: **using the language somewhere**. You
buy things, ask for directions, describe a suspect and tell a friend about your day.

## The principles

1. **One idea at a time, taught before it is tested.** Every new idea opens with a **lesson card**
   of under a minute: one rule, three examples with English, and no grammar terms. Then come easy
   questions. Mahjong's rule lessons and the tutorial cut-ins are the precedent.
2. **Words first, then words in sentences, then sentences you choose.** Each milestone moves from
   recognising (tap the object), to filling a gap (pick the word), to choosing what to say (pick
   your reply in a conversation).
3. **Every milestone ends in a real task in the town.** The milestone is not done when a quiz is
   passed. It is done when BonBon has *used* it: ordered lunch, found the library, told the police
   what the thief wore.
4. **Review is woven in.** FSRS already orders words inside games. The course adds a daily
   **review round**, which was approved for the journal on 25 Nov and is not built yet. It also
   adds review questions inside quests. Every 4th question of a lesson reviews an earlier idea, as
   in LEVEL UP!.
5. **Soft gates.** Every game stays open, so nothing the player has today is taken away. The story
   and the quest log *point* to the next milestone, and its quests unlock in order.
6. **Data, not code, for the language.** Lessons, verb tables, phrases and quests go in data files
   per language. Rules go in `rules_es.gd`. This keeps the "languages are swappable" goal.

## Milestones

**A1 = milestones 1–7. A2 = milestones 8–10 (sketch).** Each milestone has:
- **can-do goals** (what the player can do after it);
- the **new ideas** (each one a lesson card plus questions);
- the **word sets** it uses (words.json categories and tiers; new entries are marked *new*);
- the **town task** (its quest chain);
- **existing games** at the suggested level;
- a **checkpoint**: a mixed review round of about 20 questions, with 16 of 20 needed to pass.

Rough size: each milestone is 4–7 lessons. At the user's pace (about 100 questions a day, plus play),
each takes about 2–4 days.

### 0. Arrival (the welcome tutorial, extended)
- **Can do:** greet, thank, say yes/no; know el/la; count 1–10.
- **Ideas:**
  - hola / adiós / gracias / por favor;
  - sí / no;
  - el / la, un / una;
  - numbers 1–10.
- **Words:**
  - *new* greetings and courtesy entries (tier 1);
  - fruit from the tutorial shop.
- **Town task:** the existing tutorial (house → market → park), with three lesson cards added at
  points it already pauses: before the market, before paying, and at the picnic.
- **Games:** none required. Grocery Run L1 is the first suggestion afterwards.

### 1. Me and my home (home, family)
- **Can do:**
  - say your name and where you are from;
  - name family members;
  - say what someone has;
  - describe colours.
- **Ideas:**
  - yo / tú / él / ella;
  - ser for who and what (soy, eres, es);
  - mi / tu;
  - tener (tengo, tienes, tiene);
  - colour after the noun ("la casa roja").
- **Words:**
  - Family (21);
  - People (15);
  - Colors & Descriptions, tier 1;
  - Around the House, tier 1.
- **Town task:** "Meet the neighbours". Sunny and Leo introduce their families. BonBon finds four
  family photos in the house, then answers "¿Quién es?" with reply choices.
- **Games:**
  - Who's Who? L1–2;
  - Mystery Doors L1.
- **Checkpoint:** introduce yourself in a conversation with three reply choices per line.

### 2. Food and shopping (supermarket, bakery)
- **Can do:**
  - ask for things;
  - say how many;
  - understand and pay prices up to $100.
- **Ideas:**
  - quiero / ¿quieres?;
  - plurals (manzana → manzanas, el → los);
  - numbers 11–100;
  - ¿cuánto cuesta?;
  - hay.
- **Words:**
  - Food & Drink, tiers 1–2;
  - Shopping & Money;
  - Kitchen & Dining, tier 1.
- **Town task:** "Picnic supplies". Read a shopping list from a friend (in Spanish), buy it, pay
  exactly, and tell the cashier "quiero dos…" through reply choices.
- **Games:**
  - Grocery Run L1–3;
  - Next, Please! L1.

### 3. At the restaurant (restaurants, taquería, burger)
- **Can do:**
  - order a meal;
  - say what you like;
  - ask for something without an ingredient.
- **Ideas:**
  - me gusta / me gustan / no me gusta;
  - para mí…;
  - con / sin;
  - muy / un poco;
  - hot / cold / tastes.
- **Words:**
  - Food & Drink, tier 3;
  - descriptive adjectives (the 16 currently placed nowhere get a home here).
- **Town task:** "Dinner for three". Order for yourself and two friends with different likes
  (given as a short note), then hear the bill.
- **Games:** On the Menu L1–3.

### 4. Around town (streets, school, library, bank)
- **Can do:**
  - ask where something is;
  - follow simple directions;
  - say where things are.
- **Ideas:**
  - ¿dónde está…?;
  - estar for place (está en…);
  - a la derecha / izquierda / al lado de / encima de;
  - ir a + place (voy al banco, a la escuela);
  - question words qué / dónde / quién.
- **Words:**
  - Places & Rooms;
  - Streets & Town;
  - Building Parts;
  - School & Arts, tier 2.
- **Town task:** "Lost in town". An NPC asks the way, or BonBon asks one. BonBon follows spoken or
  written directions to three places in turn; the guide arrow is off for this quest.
- **Games:**
  - Stack & Pack L1–3;
  - Library Helper L1–2;
  - Desk Dash L1 (ser/estar).

### 5. My day (airport, clock, home)
- **Can do:**
  - tell the time and the day;
  - say what you do every day;
  - talk about plans.
- **Ideas:**
  - present tense of regular -ar / -er / -ir verbs, one person at a time;
  - days and times (a las tres);
  - ir a + verb (voy a comer);
  - hoy / mañana / ayer as words.
- **Words:**
  - Time & Directions;
  - Actions (the 30 infinitives become verbs in use);
  - *new* the core verbs comer, beber, hablar, vivir, trabajar, estudiar.
- **Town task:** "Catch the flight". Plan a trip with a friend, find the right departure on the
  board, and be at the gate on time. The town clock matters here for the first time.
- **Games:** Flight Finder L1–2.

### 6. Describing people and things (police, hospital)
- **Can do:**
  - describe what someone looks like and wears;
  - say how someone feels;
  - say where it hurts.
- **Ideas:**
  - adjective agreement (alto / alta / altos);
  - tiene / lleva / es;
  - no + verb;
  - estar for feelings (está cansado);
  - me duele.
- **Words:**
  - People;
  - Clothing;
  - Health & Body, tiers 1–2;
  - Colors & Descriptions.
- **Town task:** "The stolen cake", a short mystery. A cake disappears from the bakery. Interview
  witnesses (reply choices), describe the thief to Rocco and pick them from the line-up.
- **Games:**
  - Spot the Suspect L1–3;
  - Feel the Clues L1–2;
  - Desk Dash L2.

### 7. Yesterday (A1 finale: the Fiesta)
- **Can do:**
  - say what you did yesterday, in simple sentences;
  - understand a short story told in the past.
- **Ideas:**
  - a first look at the preterite: fui, comí, compré, hablé (-ar / -er first);
  - ayer / anoche / el sábado.
- **Town task:** "La Fiesta". The town festival. BonBon helps prepare it (one errand per earlier
  milestone, mixed), then tells friends at the party what they did. This is the end of the A1
  story and gets a big stamp.
- **Games:**
  - Flight Finder L3–4 (the verb decides);
  - any game at L3+.

### 8–10. A2 (sketch, to plan after A1 is built)
- 8: the past continued: imperfect vs preterite, "when I was little".
- 9: object pronouns and por/para: shopping and helping, "lo compro", "es para ti".
- 10: future and commands: giving directions, recipes in the bakery, the airport announcements.

These follow LEVEL UP! Stages 2–4.

## Fitting it into the game

### Reused as it is
- **Per-game levels, stars and unlocks** (`game_progress.gd`). Each milestone *recommends* game
  levels. A game played at a level above the player's milestone still works.
- **FSRS word memory** (`word_memory.gd`). A milestone's word sets become the "allowed new words"
  for games played during it, so new words follow the course instead of tier alone.
- **The tutorial engine** (`tutorial.gd`, `data/tutorial.json`). It already does place, say (with
  face cuts), wait near, wait study, shop, lock and confine. Quests are mostly the same steps, so
  the quest system grows out of it instead of being written again.
- **The missions slot and the Go there arrow** (`missions.gd`). The three mission slots become the
  quest log's "Next up". The arrow points to the next quest step.
- **Passport stamps and achievements.** Each milestone gets a stamp, and the Fiesta a big one.
- **The grammar bank format** (4 choices + `explain` + `meaning`, one file per language). Lesson
  questions use it, with `explain` shown after a miss *and* the lesson card before.
- **The minigame host reply buttons** (`common.reply_yes` / `reply_no`). These grow into **reply
  choices** in conversations.
- **The results card and the journal.** The journal gets the approved review round and a
  "Course" tab that shows milestones and can-do goals.
- **The Polly voice pipeline.** It voices lesson examples and quest lines, not only single words.

### New systems (in build order)
1. **Lesson cards + lesson rounds** (`data/lessons/es.json`). Each idea has:
   - a card: title, rule, three examples;
   - 20–40 questions;
   - completion: 5 right in a row or 8 of 10, as in LEVEL UP!.

   It is shown with bon_style as one card plus the existing question UI. Lessons open from the quest
   log, from a "Learn" button on a game's card, and from the checkpoint after a miss.
2. **Player level = milestone.** One level for the player (Milestone 0–7 for A1), saved per
   language next to `game_progress.json`. A milestone is reached by:
   - all its lessons done;
   - its town task done;
   - its checkpoint passed.

   It replaces "XP has no use": XP stays as a running total, and the milestone is the level the
   HUD and Passport show.
3. **Quest system** (`data/quests.json`, one chain per milestone; side quests later). It reuses the
   tutorial's step kinds and adds:
   - `lesson` (do lesson X);
   - `play` (game X at level ≥ n);
   - `talk` (a conversation with reply choices);
   - `find` (study words of a set);
   - `deliver` (hold an item and bring it to an NPC; `hand_hold.gd` exists).

   It also needs a quest log screen (bon_style) and a quest marker on NPCs (the existing "!").
4. **Conversations with reply choices.** An NPC says a line, and BonBon picks one of 3 replies; a
   wrong one gets a gentle "¿Cómo?" and a retry. This is the main way the course practises
   *choosing what to say*. It is data in `data/conversations/es.json` and is shown in the existing
   dialogue box with reply pills.
5. **Survival words and verbs in `words.json`:**
   - a new "Phrases & Greetings" category: hola, gracias, por favor, sí, no, ¿dónde está?, etc.;
   - core verbs, plus a small **verb table** (`data/verbs/es.json`: present and preterite for the
     verbs the course uses) read by `rules_es.gd`, so phrase slots can conjugate.

   Never hand-write word lists in docs: the words page regenerates.
6. **Storyline frame.** BonBon arrives in town (tutorial) and is invited to help prepare **La
   Fiesta**. Each milestone is one part of getting the town ready, told through 3–5 short quest
   scenes with the existing cast (Sunny, Leo, the shopkeepers, Rocco, Rosa). Optional later:
   townspeople remember you (chatter changes after their quest).
7. **Rewards.** Pocket money (decided 1 Dec, not built) pays for quests and stars and is spent at the
   shops. That closes the loop with Grocery Run's money skills.

### Tightening the existing level system
- **Recommended level per milestone.** Each game card shows "Suggested for you: Level n". The
  ▶ picker sorts the games for the current milestone first.
- **Game levels follow word sets, not only tiers.** For example, Grocery Run L1 uses milestone 2's
  tier 1 food words.
- **Small word pools** (Stack & Pack 8, Feel the Clues 6) grow with milestones 4 and 6 (decision
  D10).
- **Next, Please! gets practice tracking** (its words are untracked today).
- **The tutorial's full-Spanish lines get support:** every line shows the English underneath at
  milestone 0, fading by milestone 2. Hold EN stays.
- **Desk Dash grows past ser/estar:** a topic per milestone (articles, plurals, gustar, the present
  tense, adjective agreement, the preterite), each with its lesson card.

## Build plan (phases)

| Phase | What | Mostly reuses | Size |
| --- | --- | --- | --- |
| P1 | Lesson cards + lesson rounds for milestones 0–2; the verb table and survival words; course tab in the journal | grammar bank format, bon_style, word memory | large |
| P2 | Quest system on the tutorial engine; quest log; milestone 1–2 quest chains; player level = milestone | tutorial.gd, missions slot, Go there, stamps | large |
| P3 | Conversations with reply choices; milestone 3–4 content; review round in the journal | dialogue box, minigame host replies, FSRS | large |
| P4 | Milestones 5–7 content, the stolen-cake mystery, the Fiesta; pocket money | games at their levels, hand_hold, money panel | large |
| P5 | Voiced lesson examples and quest lines; Ears Up! (designed 1 Dec) | Polly pipeline | medium |
| Later | A2 milestones 8–10 | everything above | large |

Each phase ends with its own checks (a `docs/evidence/<topic>-<date>/verify.gd`) and a playthrough
of the milestones it adds.

## Decisions needed

1. **The story:** La Fiesta as the A1 frame, the stolen cake as the milestone 6 mystery (or another
   idea).
2. **Gates:** soft (all games open, quests unlock in order; proposed) or hard (games unlock by
   milestone).
3. **Support language:** English under Spanish at the start, fading out (proposed); or Spanish only
   with hold EN, as now.
4. **Pace:** about 100 questions a day across lessons and games (as LEVEL UP!), or slower and more
   play.
5. **Content review:** the lessons and questions are written from standard Spanish (Mexican, as
   words.json). Should a Spanish speaker review them, as the Desk Dash draft is still waiting for?
6. **Where to start building:** P1 (lessons, which teaches the most soonest) is proposed.

## Appendix: what exists today

Survey, 16 Dec 2026, from the code and data:
- **Words:**
  - 810 words in 23 categories, tiers 1–4 = 164 / 333 / 254 / 59;
  - no example sentences, no frequency or CEFR field;
  - 30 verbs, infinitives only;
  - no greetings or courtesy words as entries.
- **Games:**
  - 12 games with 4 levels each, plus 3 pastimes;
  - stars at 100% / 60%; 3 stars unlocks the next level;
  - nothing gates across games.
- **Word memory:** FSRS on a question clock, 8 questions = 1 day, retention 0.9, at most 12 words
  learning at once, new words ordered by tier.
- **Grammar:** Desk Dash, ser/estar only, 46 questions; the explanation comes after the answer.
- **Phrases:** 1,614 lines with `{slot:form}` slots; no verb conjugation.
- **Talking:** 38 NPCs with 72 one-way chatter lines.
- **Voice:** words only (Polly); phrases and dialogue are not voiced.
- **Missions and rewards:**
  - 3 rotating "play game X" missions;
  - XP has no use;
  - pocket money decided but not built;
  - no story.
- **Tutorial:** 4 parts (3 acts until 23 Dec 2026), all in Spanish from the first line, teaching controls, not Spanish.
