# Minigames

[← Game guide](README.md)

Fifteen minigames, each run by a plush character (or an object) somewhere in town. A gold "!"
over a character means it has a game to offer; talk to it with E, a click or a tap. Every game
can also be started straight away from the **minigame picker** (▶ button top right, or F9).

The game names come in all three languages (English · Chinese · Spanish). Game rules and
history live in each game's design record; the developer index with shared systems is
[MINIGAMES.md](../guides/MINIGAMES.md). Screenshot dates are in each caption.

**What this page owns** (user decision, 16 Nov 2026): each game's purpose and its **progression**
design (how it gets harder or changes as the player learns). Record new decisions on those here,
in the game's learning card, and keep the details of rules and code in the linked design record.
Word lists are **not** written here: [words.md](words.md) is generated from the game data by
`tools/vocabulary_report.gd -- --write`, and `data/words.json` stays the only word source.

## After a game

*Since 21 Nov 2026 (user design).* When a learning game is finished (not left early), a results
card follows the character's thanks: a title for that game (*Case Closed!*, *Books Sorted!*…), one
line of what you did, the words you **practiced** and **discovered for the first time** (up to
four, new and tricky ones first, "See all" for the rest), the words you **now know** (since 25 Nov:
a daisy *Known* tag and a *Words you now know* bubble when the word memory counts a word as known
for the first time; [view](../evidence/known-words-20261125/results-known-laptop.png)), and a town
mission it completed with its XP. No scores or percentages; a replay with no new words says *Great Practice!* instead of "0 new
words". Buttons: **Continue exploring** and **Play again**. Details:
[MINIGAMES.md → Results screen](../guides/MINIGAMES.md#results-screen).

<img src="../evidence/results-screen-20261121/results-laptop.png" width="480" alt="Results card">

*Screenshot 21 Nov (a test card with every part shown).*

## How games get harder

*Approved by the user on 18 Nov 2026; built for Grocery Run (and Pay Up! until it became Grocery
Run's checkout on 21 Nov) and Feeding Time! (24 Nov), and for every other game with a designed
ladder on 25 Nov (decision D11, "all designed levels").* Desk Dash's levels have their own questions since 15 Dec. Next, Please! has four levels since 15 Dec too (a ladder **to confirm**, on
[its card](#next-please)); Mahjong Club and Radar Patrol are pastimes with none. One shared system for every learning game; the code and data are
described in [MINIGAMES.md → Progression](../guides/MINIGAMES.md#progression).

- **Levels.** Each learning game has up to four levels. Level 1 is the easiest, often today's
  game. Each card's Progression row lists what changes from level to level.
- **Stars.** A finished session earns 1–3 stars from the share of rounds right the first time:
  every round right gives ★★★, at least 60% gives ★★, anything else ★. In the seven games with
  a fixed number of rounds (Stack & Pack, Spot the Suspect, Feel the Clues, Desk Dash, Mystery
  Doors, Library Helper, Feeding Time!) ★★ allows 1 mistake in 3 or 4 rounds, 2 in 5 or 6 and 3
  in 8; until 22 Dec 2026 they gave ★★ for less, and stars you already have stay. The other
  games add a round for each miss, so the share is of all the rounds you played. Grocery Run (one order)
  counts mistakes instead (since 21 Nov: a basket the till turns down or a wrong payment): none
  ★★★, one ★★, two or more ★. A session
  left before the end earns nothing. A finished one keeps its stars when you press Play again and
  then leave early (22 Dec: Desk Dash and Mystery Doors lost them).
- **Unlocks.** ★★★ at your highest level unlocks the next one, and the next session uses it. You can
  go back to any unlocked level in the ▶ picker. A level never goes down by itself. A session
  with rounds changed in the picker still earns stars but unlocks nothing.
- **Where you see it.** The picker's tiles show the level and best stars at it, and its detail bar
  has a Level stepper. The NPC's greeting shows "Level 2 ☆☆☆" beside the speaker's name. A short star
  card at the top of the screen ends each session ("Level up! Level 3 unlocked").
- **Saved** per profile and per learned language; older saves start at level 1.
- **Not yet decided:** bringing weak words from the journal back more often; showing stars in the
  journal.

<img src="../evidence/minigame-progression-20261118/star-card.png" width="420" alt="Star card after a Pay Up! session">
<img src="../evidence/minigame-progression-20261118/greeting.png" width="420" alt="Level badge on the grocery clerk's greeting">

*Screenshots 18 Nov: the star card after a clean Pay Up! session; the level badge on a greeting.*

## Which words come up

*Built 24 Nov 2026 (user: "apply FSRS to each game … focus on the interval in gradually
increasing the new words … not on time").* One shared **word memory** decides which words every
learning game asks about, so a player keeps meeting new words as they play more rounds, and
reviews the ones they are about to forget. The code is in
[MINIGAMES.md → Word memory](../guides/MINIGAMES.md#word-memory).

- **Counted in questions, not days.** Every question answered in any game is one step. The
  memory uses the FSRS spaced-repetition model on those steps: each word has a stability (how
  long it is remembered) and a difficulty, and its recall chance drops as other questions pass.
  A right first answer makes the word last longer; a wrong one or a shown translation makes it
  come back soon.
- **Time away counts too, up to a week** *(25 Nov 2026, user decision D8)*. Each real day since
  a word was last answered counts as one more memory day, but a break longer than a week counts
  as a week. So a word learned last week can come back after a few days away, while words known
  well are not asked again. After a long break at most 8 such words come back per session
  (a session starts after 3 hours without a question), most forgotten first; the rest wait for
  later sessions and new words keep coming.
- **New words come in gradually.** At most 3 at a time. After a new word, the next one waits 3
  questions, plus 1 for every 3 words still being learned; with 12 words still being learned no
  new word comes until some are known. A player who keeps getting words right meets new ones
  often; one who struggles reviews first.
- **Order of words in a round:** words about to be forgotten first, then the new words allowed
  now (lowest [word tier](#word-tiers) first), then other words you have met, least well remembered first,
  then the other new words (so a game always has enough).
- **Per game:** Grocery Run, Library Helper and On the Menu order their items by it; Stack & Pack
  picks the box; Desk Dash puts one question of each wanted word first (within its level, 15 Dec); Feel the Clues picks the clue;
  Who's Who?, Flight Finder, Mystery Doors and, since 15 Dec, Spot the Suspect make a few rounds and keep the first whose words
  are wanted. Games without tracked words (pastimes, Next, Please!) are unchanged.
- **Saved** per profile and per learned language. A save from before starts from its practice
  record (each word once).
- Simulated learner (check, 24 Nov): about 21 new words per 100 questions, all 120 met by 600,
  86% right.
- **Known words** (25 Nov, user decision D9): a word is *known* when the memory says it is
  remembered well (stability of at least 4 FSRS days, usually two right answers some questions
  apart). The journal marks it with a daisy and counts it; the results card names the words that
  became known in that game.
- **Not yet:** tuning the numbers by play.

## Word tiers

*Draft 24 Nov 2026, for the user's review.* Since 24 Nov the [word memory](#which-words-come-up)
reads it for the order of new words; the per-game levels do not yet. Every word in
`data/words.json` has a `tier`: how early a learner meets it. It is the shared order behind the
planned per-game levels (each game's higher levels add higher-tier words) and the town-wide
vocabulary progress ("Tier 1: 48 of 164 known"). One number per word, or a map with a
`default` and per-language numbers when a word is clearly easier or harder in one language (an
English look-alike in Spanish); the draft has no per-language tiers yet.

| Tier | Meaning | Words (draft) | Examples |
| ---: | --- | ---: | --- |
| 1 | **Starter**: first-week words, very common, easy to picture | 164 | apple, dog, mother, red, today, door, hand, to go |
| 2 | **Everyday**: common words most learners know within a few months | 332 | cookie, rabbit, jacket, the months, next to, passport, to carry |
| 3 | **Wider**: less frequent, still general | 244 | avocado, nephew, thermometer, arrival, wheelbarrow, rough |
| 4 | **Specialist**: technical or place-specific | 59 | defibrillator, lectern, conveyor belt, metal detector, gazpacho |

Ranked by how common and useful the word is, how easily it is pictured, and how basic its
category is. Each game's word list ([words.md](words.md)) is sorted by tier and gives its
count per tier (for example Grocery Run 27 · 24 · 10 · 0, On the Menu 6 · 13 · 16 · 3).

**Decided 24 Nov (user):** Grocery Run's prices follow the word tiers, and tier 3 products get
any-cents prices ([Grocery Run](#grocery-run), Prices). 31 products moved by one price tier.

**To decide (user):**
- Whether to add per-language tiers now (Spanish look-alikes such as *chocolate*, *piano*, *hospital*).

## Grocery Run

*買餸啦！ · ¡Al súper!* — **Beagle clerk, outside the supermarket door; paid at the samoyed cashier's till**

<img src="../evidence/grocery-checkout-20261121/order-cart.png" width="480" alt="Grocery Run order list with prices">
<img src="../evidence/grocery-checkout-20261121/till-check.png" width="480" alt="The cashier turns down a basket that is not the list">

*Screenshots 21 Nov: the order with prices; the till turning down a wrong basket.*

The clerk asks for help, lists what he needs and hands you a basket. Find the products, pay for
them at the till, then bring the basket back to him. The cashier checks the basket against the
list first: a wrong basket is not charged ("please check your list"; the second time the cashier
says what is missing and what is not on the list). Then the cashier says the total in the language you are
learning and you count out exactly that. The shop door won't let you out with an unpaid basket
(the cashier's "pay first" line goes away a couple of seconds after you step back from the door; 23 Nov).
Walking off during an order, after paying too, puts you back and asks whether to quit; the
money screen leaves the top-right EN visible and clickable (23 Nov,
[screenshots](../evidence/ui-fixes-20261123/)).
Give the basket back to the cashier, or put it back empty on the stack by the door, to stop.
Teaches product names, quantities and prices. Tracked.
[Design](../guides/TOWN_DESIGN_BRIEF.md#customer-order-minigame--3-november-2026) ·
[14 Nov update](../guides/TOWN_DESIGN_BRIEF.md#quicker-orders--14-november-2026) ·
[21 Nov checkout](../guides/TOWN_DESIGN_BRIEF.md#grocery-checkout-and-free-shopping--21-november-2026)

**Free shopping** (21 Nov, not a game: no stars, nothing saved). Take a basket from the stack by the
door, click any product into it, and pay at the till. Same rules for the door and for stopping.

<img src="../evidence/grocery-checkout-20261121/free-basket.png" width="480" alt="Free shopping basket with prices">

| Learning card | |
| --- | --- |
| Purpose | Recognise product names and simple quantities when someone asks for them, find the real thing, and pay for it: understand a spoken total and count it out (Pay Up!'s purpose, merged in on 21 Nov). |
| Words | [Generated list](words.md#grocery-run) |
| Tracked in the journal | Yes: each item ordered (right when the first basket at the till had none of it missing or extra) |
| Session | One order, paid and brought back; no progress bar |
| Prices | One price per product, by how hard its word is (user, 21 Nov). Since 24 Nov (user) a product's price follows its [word tier](#word-tiers): tier 1 whole dollars (27 products), tier 2 .25/.50/.75 (24), tier 3 any cents such as $0.79 (10); the quarters-with-dimes prices are gone. The list is in [data/shops.json](../../data/shops.json) `prices` |
| Progression | **Built 18 Nov; levels follow the price tiers since 21 Nov.** L1 two basic fruit or vegetables, 1–2 each (whole dollars) · L2 three items, 1–3 each, from tiers 1–2 · L3 three items from all products (tiers 1–3 since 24 Nov) · L4 four items, 1–3 each, from all products. Stars count mistakes at the till |

## Pay Up!

*找數高手 · Cuentas claras* — **Retired 21 Nov 2026 (user): it became Grocery Run's checkout.**

The cashier used to ask for random amounts (up to $300) to count out. Now the cashier charges what your
basket costs, with the same money screen, "Try again" and "What went wrong?". Its levels and stars
went with it. [Old design](../guides/TOWN_DESIGN_BRIEF.md#cashier-money-minigame--4-november-2026)

## Who's Who?

*誰是誰？ · ¿Quién es quién?* — **Dr. Li (pig plush doctor), right of the hospital entrance**

<img src="../evidence/family-game-20261104/question.png" width="480" alt="Who's Who? family tree question">

*Screenshot 4 Nov.*

A family tree with names, ages and birthdays; answer 20 questions about relationships, months,
older and younger, before and after. The school's posters teach the words first. Tracked.
[Design](../guides/TOWN_DESIGN_BRIEF.md#hospital-family-game--4-november-2026)

| Learning card | |
| --- | --- |
| Purpose | Family relationships, ages, birthdays and months, by reading a family tree. |
| Words | [Generated list](words.md#whos-who) |
| Tracked in the journal | Yes: the relative in each relation question |
| Session | 20 questions (10 at levels 1–2), first try counts |
| Progression | **Built 25 Nov (LEARN-06, D11).** L1 relation questions only, 10 questions · L2 + ages, oldest and youngest, older and younger, still 10 · L3 + birthdays, months, years, before and after, 20 questions (the game before levels) · L4 the same with about twice as many yes/no traps. Stars from first-try answers |

## Flight Finder

*搵航班 · Busca tu vuelo* — **Capitán Bruno (bear pilot), airport information desk**

<img src="../evidence/flight-board-20261108/es-start.png" width="480" alt="Flight Finder departures board">

*Screenshot 8 Nov.*

Bruno describes a flight by its day, time, country and whether it leaves or arrives; find it on the departures or arrivals board, with near-miss flights as traps. Five questions.
Teaches time words (yesterday, the day after tomorrow, this morning, in two hours), weekdays,
clock times and countries. Tracked.
[Design](../guides/TOWN_DESIGN_BRIEF.md#airport-flight-game--5-november-2026)

| Learning card | |
| --- | --- |
| Purpose | Time expressions around today, weekdays, clock times and country names, by finding flights. |
| Words | [Generated list](words.md#flight-finder) |
| Tracked in the journal | Yes: the time word and the destination country |
| Session | 5 flights, first try counts |
| Progression | **Built 25 Nov (LEARN-06, D11).** L1 yesterday, today, tomorrow and weekdays, no near miss (one flight of the question's kind) · L2 + clock times and parts of the day (*esta mañana*, *anoche*), with a near miss · L3 + *anteayer*, *pasado mañana*, *hace* / *dentro de* (the game before levels) · L4 departures and arrivals mixed: no country named, so the verb (*salir* / *llegar*) decides, and at least three decoys. Stars from first-tap finds |

## Stack & Pack

*搬搬抬抬 · Carga y descarga* — **Ramón (lion boss), at the warehouse**

<img src="../evidence/warehouse-shelf-20261121/carry-ghost-top.png" width="480" alt="Stack & Pack: carrying a box to the top shelf">

*Screenshot 21 Nov.*

Five placing tasks in the warehouse hall: "Put the blue box on the table", "next to the green
box", "to the right of", "on the top shelf". Pick up the right coloured box and put it in the
right place; hints and "tell me" help when stuck. Teaches positions, colours and placing verbs.
Tracked: colours and positions (25 Nov). Simplified on 14 Nov (it used to have trolleys, weighing and measuring). 21 Nov: four
coloured boxes (no cardboard box), a shelf with two clear levels, and a tap anywhere on a level
puts the box there ([details](../guides/WAREHOUSE.md#shelf-and-placing-21-nov-2026)).
[Warehouse guide](../guides/WAREHOUSE.md#minigame-14-nov-2026)

| Learning card | |
| --- | --- |
| Purpose | Follow placing instructions: positions, colours, placing verbs. |
| Words | [Generated list](words.md#stack--pack) |
| Tracked in the journal | Yes: the colour of the box and the position word of each task (on, next to, right, up), judged apart. A wrong box, or the hint that marks the box, misses the colour; the right box put down in a wrong place (the table, a shelf, the wrong side of the green box), or the hint that marks the place, misses the position word (25 Nov) |
| Session | 5 tasks, a task counts when done |
| Progression | **Built 25 Nov (LEARN-06, D11).** L1 *on* (the table) and the top shelf · L2 + next to · L3 + to the right of (the game before levels) · L4 hints only after a wrong try: the card's "?" and "Can you give me a hint?" appear once the task has gone wrong. Stars: a task that went wrong (a wrong box or place, or a hint that marked it) is a miss |

## On the Menu

*今日餐牌 · Menú del día* — **Twinkle (beagle waiter), Alta Cocina host stand**

<img src="../evidence/restaurant-flow-20261111/customer-1.png" width="480" alt="On the Menu customer order">

*Screenshot 11 Nov.*

Twinkle sends you to a seated customer, who orders two or three courses by taste, temperature,
intensity (*un poco*, *muy*) and ingredients. Choose the dishes on a tablet and send
them; the customer reacts and Twinkle reports back. A menu book on a table shows every dish.
Four orders right at the first send win. Tracked. Since 23 Nov the tablet sits below the HUD's EN badge
(hold it, or L, for the translation) and keeps "Choose this dish" under every dish shown
([record](../guides/TOWN_DESIGN_BRIEF.md#restaurant-fixes--23-november-2026)). Since 24 Nov a
wrong order is sent back at once ("Can you try again?"): the tablet reopens with the right dishes
kept and each wrong dish marked ✗ and blocked; a fixed order does not count
([record](../guides/TOWN_DESIGN_BRIEF.md#on-the-menu-sent-back-orders--24-november-2026)).
Since 25 Nov Esc mid-game asks whether to stop, as the entrance does, instead of opening Settings.
[Design](../guides/TOWN_DESIGN_BRIEF.md#alta-cocina-restaurant-game--6-november-2026) ·
[11 Nov flow](../guides/TOWN_DESIGN_BRIEF.md#restaurant-game-reception-tables-and-order-tablet--11-november-2026)

| Learning card | |
| --- | --- |
| Purpose | Dish names, courses and describing food (taste, temperature, intensity, ingredients). |
| Words | [Generated list](words.md#on-the-menu) |
| Tracked in the journal | Yes: the dish served |
| Session | 4 orders of 2-3 courses (2 at level 1, 3 at levels 3–4); an order counts when every dish is right at the first send; a wrong order is sent back and retried (wrong dishes blocked) but does not count; only the first send is tracked |
| Progression | **Built 25 Nov (LEARN-06, D11).** L1 two courses, one need each · L2 2–3 courses, 1–2 needs, + *un poco* / *muy* (the game before levels) · L3 three courses; about one order in three adds a *no* / *sin* · L4 three needs per course (fewer only when the menu cannot tell the dishes apart with three). Stars: an order sent back is a miss |

## Spot the Suspect

*搵疑犯 · ¿Quién fue?* — **Officer Rocco (crocodile), police station lobby**

<img src="../evidence/police-detective-20261106/lineup-game.png" width="480" alt="Spot the Suspect lineup">

*Screenshot 6 Nov.*

Five bear suspects in a lineup; two clues (*no tiene bigote y lleva una camisa rosa*: no moustache, a pink shirt) point to
one. Four rounds. Teaches describing people: height, hair, beard, nose, clothes, and negation.
Tracked since 15 Dec: each clue's describing word (*rojo*, *largo*, *la barba*), right when the first
suspect you choose fits that clue ([results card](../evidence/minigame-tracking-20261215/lineup-results.png)).
[Design](../guides/TOWN_DESIGN_BRIEF.md#police-station-enlargement-and-detective-games--6-november-2026)

| Learning card | |
| --- | --- |
| Purpose | Describe people: height, hair, beard, nose, clothes and negation. |
| Words | [Generated list](words.md#spot-the-suspect) |
| Tracked in the journal | Yes, since 15 Dec 2026 (**to confirm**: it replaces the 7 Nov decision "no single tested word"): the word of each clue that tells suspects apart (*alto*, *calvo*, *rojo* in "a red shirt", *largo* in "long hair", *la barba* in "no beard"). The first suspect chosen decides: a word is right when that suspect fits its clue. Every wrong suspect fits all the clues but one, so a wrong choice counts against the one word that was misread and for the others. The nouns every suspect shares (shirt, hair, nose) are shown, not tracked. Leaving a round records nothing. Play is unchanged; the word memory now prefers rounds whose words are due or new |
| Session | 4 rounds, a round counts when solved |
| Progression | **Built 25 Nov (LEARN-06, D11).** L1 four suspects, two clues, no negation · L2 five suspects · L3 + negation (*no tiene barba*; the game before levels) · L4 five suspects and three clues (user, 25 Nov: the lineup room has five numbered spots, so not the six first designed). Stars: a wrong suspect is a miss |

## Feel the Clues

*證物實驗室 · Pistas al tacto* — **Officer Mimi (cat), police evidence counter**

<img src="../evidence/police-evidence-20261108/find-tool.png" width="480" alt="Feel the Clues evidence table">

*Screenshot 8 Nov.*

Examine objects with three tools (squeeze, touch, lift) to find which is soft, rough or heavy,
or answer "is the stone hard or soft?". Four rounds. Teaches hard/soft, rough/smooth,
heavy/light with ten everyday objects. Tracked.
[Redesign](../guides/TOWN_DESIGN_BRIEF.md#police-evidence-game-redesign--8-november-2026)

| Learning card | |
| --- | --- |
| Purpose | Object properties and the ten object nouns, with agreement. |
| Words | [Generated list](words.md#feel-the-clues) |
| Tracked in the journal | Yes: the property word deciding each round |
| Session | 4 rounds, a round counts when solved |
| Progression | **Built 25 Nov (LEARN-06, D11).** L1 *find* rounds with three objects · L2 four objects · L3 + *report* rounds with agreement (*¿Es la piedra dura o blanda?*), alternating with *find* (the game before levels) · L4 the same mix with five objects. Stars: a wrong answer is a miss |

## Desk Dash

*搶位答題 · ¡A tu pupitre!* — **Lana (sheep teacher), school grammar classroom**

<img src="../evidence/grammar-class-20261106/class-es-question.png" width="480" alt="Desk Dash question on the board">

*Screenshot 6 Nov; board enlarged 14 Nov.*

A fill-in-the-blank sentence is on the board and the four answers lie on four desks: sit at the
right one within 10 seconds. Five questions, and each one missed comes back once at the end.
Grammar depends on the language: Spanish *ser*/*estar*, Chinese measure words, English
agreement and prepositions. Lana can also teach first (22 Dec 2026): her third answer, *A lesson first*, opens the next [short lesson](../guides/LESSONS.md). Points only. Since 15 Dec each of the four levels has its own questions
(46 per language) and the tested word is tracked in all three languages where there is one
([level 4 in Spanish](../evidence/minigame-tracking-20261215/desk-dash-l4-es.png),
[Chinese](../evidence/minigame-tracking-20261215/desk-dash-l4-zh.png),
[English](../evidence/minigame-tracking-20261215/desk-dash-l4-en.png)). Hold the top-right
EN button to translate the card and see the question's meaning (23 Nov; the card's own EN bubble is gone).
[Guide](../guides/GRAMMAR_CLASS.md)

| Learning card | |
| --- | --- |
| Purpose | Grammar of the language being learned (ser/estar, measure words, agreement and prepositions). |
| Words | [Generated list](words.md#desk-dash) |
| Tracked in the journal | Since 15 Dec 2026, the word a question tests, where the word list has one. **Chinese:** the noun of every question (the noun decides the measure word). **Spanish:** every question: *estar* (the word `to be`: where or how) when the answer is a form of estar, and *ser* (the word `to be (identity)`, added 15 Dec: who or what) when it is a form of ser. **English:** am / is / are questions use one of those two words by the sentence's meaning (*We are students* is identity; *Everyone is here today*, *I am hungry* and *there is / are* are place or state), and the place word or time expression the answer completes (*on*, *under*, *behind*, *in front of*, *next to*, *inside*, *outside*, *on top of*, *near*, *at night*, *at noon*, *in the morning*). **Not tracked, no word to hold them:** English -s endings, *do / does*, *have / has*, and *in / on / at* before months, seasons and dates (rules, not words). A class's results card lists the tracked words ([view](../evidence/minigame-tracking-20261215/desk-dash-results.png)) |
| Session | 5 questions plus each miss once more (at most 10) |
| Progression | **Built 25 Nov (LEARN-06, D11); own questions per level 15 Dec 2026.** Each level asks only its own questions (16 at level 1, 10 at each of levels 2 to 4, per language) and the seconds are as before: L1 15 s · L2 10 s · L3 10 s · L4 7 s. Lana's intro says the level's seconds. One small step per level, one clear thing per question, never a trick answer. **Spanish (ser / estar only):** L1 who you are, jobs, where from, where, feelings (*Yo ___ cansado ahora.*) · L2 what a thing is, whose it is, the time, *estoy bien*, where things are (*___ las tres.*) · L3 what is happening now (*está leyendo*), questions (*¿Dónde ___ ustedes?* / *¿De dónde ___ ustedes?*), what a thing is made of, full, sick today · L4 two ideas in one sentence (*Ana es de España, pero ahora ___ en México.*), where an event is, *estar de viaje*, *estar de acuerdo*. **Chinese (measure words only):** L1 一 ___ 貓 with ten measure words · L2 the same measure words with new nouns · L3 new measure words (輛 雙 片 朵 架 頂 座 位) · L4 in a short sentence, after a number, 這 or 那 or before an adjective (這 ___ 書是我的。). **English (agreement and prepositions only):** L1 am / is / are, he plays, at / in / on, a few place words · L2 noun subjects (*My sister ___ tea*), *at night*, *in winter*, on / under / inside · L3 *Does she…?*, *They do not…*, *there is / are*, in front of / behind / on top of / outside / next to · L4 *everyone is*, *the boy with the two dogs is*, *one of my friends lives*, *at noon*, *in the morning*, *on the 5th of May*, near. A class longer than a level (the picker's rounds) fills up from the easier levels. **Open:** the new Spanish and Chinese text and all explanations are Claude's draft, awaiting review by a speaker; whether L2 should keep 15 s now that it also has new questions. Stars: a question missed the first time is a miss |

## Mystery Doors

*神秘之門 · Puertas misteriosas* — **Madame Luna (cat fortune-teller), Mystery House**

*No screenshot in the docs yet.*

A clue names a colour, a shape or both; open the door that matches. A right door leads on through an endless hall of rooms; a wrong one turns you into a toad
for three seconds. Six doors, then a treasure chest. Teaches colours and shapes. Tracked.
A player who falls out of the hall is put back on its floor; one who ends up outside the house
mid-game ends the game and its card (23 Nov fix: a web player was respawned at the supermarket
with "Door 5 of 6" still showing; [evidence](../evidence/ui-fixes-20261123/verify.gd)).
[Design](../guides/TOWN_DESIGN_BRIEF.md#mystery-house-and-mystery-doors--9-november-2026)

| Learning card | |
| --- | --- |
| Purpose | Colours and shapes in a clue sentence. |
| Words | [Generated list](words.md#mystery-doors) |
| Tracked in the journal | Yes: the colour or shape a door's clue names |
| Session | 6 doors (4 at level 1, 8 at level 4), first try counts |
| Progression | **Built 25 Nov (LEARN-06, D11).** L1 colour clues only, 4 doors, four basic colours (red, blue, green, yellow) · L2 shape, colour and both, 6 doors, the same four colours · L3 all seven colours (+ purple, orange, pink; the game before levels) · L4 8 doors, combined clues only. Stars: a door missed at the first try is a miss; since 25 Nov a game with misses also completes |

## Mahjong Club

*雀友會 · Club de mahjong* — **Mei (cat host), table in front of the home**

<img src="../evidence/mahjong-20261109/game.png" width="480" alt="Mahjong Club table">

*Screenshot 16 Nov: camera across to Awoo, larger discards in a pinwheel (status bar split to keep his face clear).*

One hand of Hong Kong mahjong against three plush players, with the calls, winds and hand names
in the language being learned. Two short lessons (Basics, Scoring) explain the rules. Not
tracked. Mahjong! is still offered after punging the winning tile (23 Nov), and the only
language button is the HUD's EN, top right (23 Nov). Holding EN shows only the native text and
changes no button size; the journal and ▶ buttons hide under the lesson card (23 Nov,
[screenshots](../evidence/ui-fixes-20261123/)). Mei remembers an unfinished game: next time she
first asks whether to carry on, with the same hand and points (23 Nov,
[screenshots](../evidence/mahjong-memory-20261123/)). A pull tab on the hand tray slides it away to
see your own tiles on the table (24 Nov, [screenshots](../evidence/mahjong-hand-toggle-20261124/)).
UI polish (24 Nov): a smaller status card and soft call buttons with their tiles apart
([screenshots](../evidence/mahjong-ui-polish-20261124/); the nameplates and cream counter shown
there were removed again on 25 Nov). Sound (25 Nov): tiles clack, calls are spoken in Cantonese
(碰 / 上 / 槓 / 食) in every language, a tune plays when you win, and the music is a livelier
tea-house groove; the hand tray tucks away by itself when anyone calls Mahjong.
[Guide](../guides/MAHJONG.md)

| Learning card | |
| --- | --- |
| Purpose | Hear and use game language (calls, winds, hand names) while playing; a pastime. |
| Words | [Generated list](words.md#mahjong-club) |
| Tracked in the journal | No |
| Session | One hand; an unfinished game and its points are kept to carry on later (user, 23 Nov) |
| Progression | None (pastime; user approval 18 Nov) |

## Radar Patrol

*天空保衛戰 · Guardianes del cielo* — **No character: the radars in the airport control tower**

<img src="../evidence/radar-patrol-20261109/play.png" width="480" alt="Radar Patrol arcade screen">

*Screenshot 9 Nov; taps made easier 15 Nov.*

An endless arcade game: tap UFOs before they reach the planes. Best score saved. A pastime with
no words to learn.
[Guide](../guides/RADAR_PATROL.md)

| Learning card | |
| --- | --- |
| Purpose | Fun only; no learning goal. |
| Words | [Generated list](words.md#radar-patrol) |
| Tracked in the journal | No |
| Session | Endless; best score saved |
| Progression | None (pastime; it keeps its best score) |

## Wire It Up!

*駁電線 · Cable a cable* — **No character: the electrical box on the home's garage wall**

<img src="../evidence/electrical-box-20261109/4-dragging.png" width="480" alt="Wire It Up! wires in the box">

*Screenshot 9 Nov.*

Open the box and connect the wires by colour. A pastime; the box itself teaches *electrical box*.
[Guide](../guides/ELECTRICAL_BOX.md)

| Learning card | |
| --- | --- |
| Purpose | Fun only; the box teaches *electrical box*. |
| Words | [Generated list](words.md#wire-it-up) |
| Tracked in the journal | No |
| Session | One puzzle per opening (3, 4 or 6 wires by level) |
| Progression | **Built 25 Nov (LEARN-06, D11).** L1 3 wires · L2 4 wires (the game before levels) · L3 6 wires (the most a box holds). A repaired box finishes the opening; a wire dropped on a wrong socket is a miss, so a clean repair unlocks the next level |

## Library Helper

*圖書館小幫手 · Ayudante de biblioteca* (named by the user 17 Nov; was Shelf Mission) — **Rosa (samoyed librarian), by
the NEW BOOKS display**

<img src="../evidence/library-refresh-20261117/cart-new-titles.png" width="480" alt="Library Helper return cart">

*Screenshot 17 Nov.*

Three to six books wait on the return cart. Take each one to a gap in the shelf for its category
(animals, sports, music, food, vehicles, plants): the right shelf sparkles with a marimba chime, a
wrong one wobbles the book back into your hand with two soft falling notes (sounds 25 Nov). Picking a book up zooms in on its cover (tap anywhere to close). When
every book is home the camera turns to Rosa, who thanks you, then the results card shows the words
practiced and discovered; once you have
walked away the books are borrowed and a new cart of 3–6 arrives. Tracked: each book's first try.
[Design](../guides/TOWN_DESIGN_BRIEF.md#library-return-cart-and-book-sorting-game--13-november-2026)

| Learning card | |
| --- | --- |
| Purpose | Book topics (dogs, pizza, guitar…) and the six category words (animal, sport, music, food, vehicle, plant; 3 books each) by sorting returned books. |
| Words | [Generated list](words.md#library-helper) |
| Tracked in the journal | Yes (17 Nov): a book's first placement in a cart tests its topic word and its category word |
| Session | One cart of 3–6 books (by level); the next cart once the player has walked away from a perfect one (21 Nov) |
| Progression | **Built 25 Nov (LEARN-06, D11).** L1 3 books · L2 4–5 books · L3 6 books · L4 6 books with plain kraft-paper spines, so the colours no longer match the shelves (user idea, 17 Nov 2026). A waiting cart of another level is refilled when a game starts. Stars: a book's first placement on a wrong shelf is a miss |

## Next, Please!

*下一位！ · ¡El siguiente!* (name approved by the user, 18 Nov) — **Bear banker,
bank reception; played at teller window 2**

<img src="../evidence/bank-teller-20261118/customer-asks.png" width="480" alt="Next, Please! customer at the teller window">

*Screenshot 18 Nov.*

The regular teller is on a break, so the banker asks you to cover window 2. Plush customers walk
up from the queue, each with a story (a new bike, cakes for the grandchildren, a telescope…), and
ask once for an amount in words while their account shows on the teller monitor; count out the
cash with $5, $10, $50 and $100 bills, or tell them politely that there is not enough money.
You sit on window 2's chair for the whole game, and a customer's thanks moves on to the next one
by itself (24 Nov; [screenshots](../evidence/bank-teller-polish-20261124/)); since 25 Nov getting
up (Space or Jump) sits you back down and asks whether to stop, and so does Esc. One
customer a session only wants change and must get no $100 bills back. Since 21 Nov the monitor
shows the account's name, balance and the owner's photo (its words follow EN); since 23 Nov it
stands beside the window, so one view shows the photo and the customer's face together
([screenshot](../evidence/bank-rework-20261123/teller-account-view.png)). Now and then an
impostor claims someone else's account (the photo is another animal): the **red alarm button** on
the counter, left of the keyboard (a hidden surprise since 24 Nov, no longer a reply button;
the banker's and the manager's warnings name it) brings a police officer ("Disculpe. Venga conmigo, por favor." "¿Qué pasa?" "Venga conmigo ahora, por
favor.") who escorts them out of the bank. Pay an impostor instead and the money is gone: the bank
manager (La jefa, a crocodile in a suit) walks out of her office to warn you
([screenshot](../evidence/bank-rework-20261123/manager-warns-2.png)); pay a second one in the same
session and she lets you go, with a "You've Been Let Go" card (23 Nov).
Saying "not enough" shows you telling them ("Lo siento, no tiene fondos suficientes."), and they
answer "¿Qué? ¡Eso es imposible!". About 70% of customers give a reason; the rest just ask and
say thanks. Mistakes get an in-character answer (what they received, in words) and a retry.
Lines are short and simple (21 Nov). Not tracked (looked at again 15 Dec; the card says why).
[Design](../guides/TOWN_DESIGN_BRIEF.md#bank-teller-game--18-november-2026)

| Learning card | |
| --- | --- |
| Purpose | Understand spoken amounts from 100 to 500 (cien … quinientos, ciento cincuenta, trescientos sesenta y cinco), compare them with a balance written in digits, and count them out in bills of 5, 10, 50 and 100. Check who is asking: the photo on the account must be the customer at the window (user, 21 Nov 2026); paying an impostor has a consequence: the manager's warning, then being let go (user, 23 Nov 2026). |
| Words | [Generated list](words.md#next-please) (amounts are generated language, not word-list words) |
| Tracked in the journal | No. Looked at again 15 Dec 2026: what decides a customer is the amount (*trescientos sesenta y cinco*), and amounts are generated language made by the number rules, not words in the word list, so the journal and the word memory have nothing to hold them (the same as Pay Up!). The story words (bike, cakes, telescope) and *sacar* / *billetes pequeños* are heard but never decide whether the answer is right, so crediting them would be a guess. The impostor is a picture check (the photo and the face), not a word. To track it, numbers would first need journal entries of their own (for example one per hundred); not designed |
| Session | 5 customers (`data/activities.json`); a customer counts when served right the first time (the exact cash, a correct "not enough", or the alarm for an impostor). A paid impostor does not count; a second one in a session ends it early (`payouts_to_fire`, `data/bank_teller.json`; no Play again, nothing saved) |
| Progression | Within a session (user, 18 Nov 2026): first whole hundreds (cien … quinientos), then hundreds and fifty, then any multiple of 5 that needs the $10 and $5 bills; one customer is short of money (a balance a little under the request) and one wants change for whole hundreds; in most sessions (`impostor_chance` 0.75, `data/bank_teller.json`) another withdrawal customer is an impostor whose account photo is a different animal (user, 21 Nov 2026); after a paid impostor and the manager's warning, another impostor comes later in the session (`impostor_again`, user 23 Nov 2026). **Levels built 15 Dec 2026; the ladder is Claude's proposal, to confirm** (not a user decision). Each level adds one thing and keeps the ramp above inside its own limits: L1 whole hundreds only, $100 to $300; every account has enough, so every customer is counted out (no "not enough", no change customer, no impostor) · L2 + hundreds and fifty, up to $500, and one customer short of money (the "not enough" answer) · L3 + amounts that need the $10 and $5 bills and the customer who wants change without $100 bills · L4 + the impostor, the alarm button and the manager (the game before levels). Stars: a customer with any mistake (a wrong count, a wrong "not enough", a $100 bill to the change customer, an impostor not caught at once) is a miss and one more customer comes; no miss ★★★, up to three ★★, more ★. Being let go by the manager finishes nothing: no stars. A profile from before starts at level 1 (the picker's stepper moves between unlocked levels). No level changes the time or the hints: the game has no timer. [Check and screenshots](../evidence/bank-teller-levels-20261215/). **Open:** whether a returning player should start at level 4 (the game they knew) instead of level 1; whether L4 should be harder than the old game (for example up to $1,000) |

## Feeding Time!

*餵食時間！ · ¡Hora de comer!* — **Nico (sheep zookeeper), at the food booth just inside the zoo gate**

*Designed 24 Nov 2026 with the user and built the same day.* Screenshots: [booth](../evidence/zoo-feeding-20261124/booth.png), [bag](../evidence/zoo-feeding-20261124/bag.png), [an elephant eating](../evidence/zoo-feeding-20261124/eating.png), [a lion refusing an apple](../evidence/zoo-feeding-20261124/refusing.png).

Nico runs a small food booth on the grass inside the ZOO arch, beside the path, in front of the
Wildlife Plains. He sells five animal foods: **meat, apple, fish, carrot and bamboo** (bamboo is a
new word). Every zoo animal eats at least one of them; the table is data
([zoo feeding data](../../data/zoo_feeding.json)):

| Food | Who eats it |
| --- | --- |
| meat | lion, tiger, snake, bear, bear cub |
| fish | flamingo, bear, bear cub |
| apple | elephant, giraffe, monkey, gorilla, zebra, deer, kangaroo, rhinoceros, capybara, bear, bear cub |
| carrot | elephant, giraffe, zebra, deer, kangaroo, rhinoceros, capybara |
| bamboo | panda, red panda |

**Free feeding** (not a game: no stars, nothing saved). Take a paper bag from the stack on the
counter, click the foods into it and pay Nico, the same way as free shopping at the supermarket
(the bag works like the shopping basket). Carry the bag into a zone and press E (or tap) on an
animal: it walks over to the food, eats it with its head down and a little hop, and the bag gets
lighter. An animal offered a food it does not eat sniffs it, shakes its head and walks off. The
bag goes away when it is empty or when you leave the zoo.

**The game.** Nico asks for help: "Can you feed the apple to the elephant?" in the language you
are learning, and hands you a bag with the food for the whole session (user, 24 Nov: the keeper
always hands the food over, so the game is only about the animal names). Find the named animal and
feed it; the next request follows at once. Feeding a different animal is a miss: it comes over and
sniffs, Nico says which animal that was and asks again. Walking out of the zoo on foot during
the game puts you back just inside, facing Nico, and asks whether to stop; Esc asks the same
(25 Nov).

| Learning card | |
| --- | --- |
| Purpose | Recognise the names of the zoo animals when someone asks for one, and find that animal in its zone. |
| Words | The 17 zoo animals ([generated list](words.md#feeding-time)); the five foods are shown, not tested |
| Tracked in the journal | Yes: the animal named in each request (right when the first animal fed was the named one) |
| Session | A number of requests per level; a request counts when the first animal fed is the right one |
| Progression | Built 24 Nov (user design). Animals by [word tier](#word-tiers): L1 3 requests, tier-2 animals (bear, elephant, giraffe, lion, monkey, panda, snake, tiger, zebra) · L2 5 requests, tier-2 animals · L3 5 requests, tiers 2–3 (adds bear cub, deer, flamingo, gorilla, kangaroo, red panda, rhinoceros) · L4 6 requests, every zoo animal (adds the tier-4 capybara). Nico always hands the food over. Stars from first-try requests, out of the level's own number (since 22 Dec; it was always 5) |
| Results card | *Animals Fed!* "You helped Nico feed the hungry animals!" |
| Town mission | "Help Nico feed the hungry animals at the zoo!" |

## Ears Up!

*豎起耳仔 · ¡Para la oreja!* — **Sunny (golden retriever), at home** — *designed 1 Dec 2026 with
the user (option A of three: home, showroom, anywhere in town); not built yet*

The first listening-first game. Sunny says a word aloud (its [spoken clip](../guides/VOICE.md),
no text shown) and the player finds that object in BonBon's house and taps it (E, a click or a
tap). A wrong tap says that object's own word aloud and pops its name over it, then Sunny asks
again. A big speaker button plays the word again as often as wanted. Leaving the house mid-game
puts the player back inside and asks whether to stop, as in Grocery Run and Feeding Time!.

| Learning card | |
| --- | --- |
| Purpose | Recognise a word by ear alone and connect it to the real object in the home. |
| Words | Home objects that have a spoken clip; rooms, walls, floors and outdoor words are left out by category (generated list once built) |
| Tracked in the journal | Yes, in the shared word memory like every other game (user, 1 Dec 2026): the word heard. Right when the first object tapped is the one asked; a wrong first tap is a miss; holding EN or "Show me" (the written word) counts as translated. Replays are free |
| Session | 4–6 requests by level; a request counts when its first tap is right |
| Missing clips | Only words with a clip are asked. No "!" and a greyed picker tile while spoken words are off, still downloading on the web, or too few home words have clips. With the Spoken words volume at 0, Sunny's greeting asks to turn it up |
| Progression | L1 4 requests in one room (kitchen or living room), tiers 1–2, the written word shown after one wrong tap · L2 6 requests in one room, tiers 1–2 · L3 6 requests anywhere in the house, all tiers · L4 two objects said back to back, found in that order (no phrase clips needed). Stars from first-tap finds |
| Results card | *Sharp Ears!* "You found everything Sunny asked for!" |
| Town mission | "Play Ears Up! with Sunny at home" |
| Reuse | `minigame_host.gd` (Sunny), the leave-at-the-edge check, the interaction controller's `word_filter`, `sound.gd` `say_word()` / `has_voice()`, `WordMemory.order()`, `PracticeLog`, `GameProgress` levels, `PopWord3D`, the results card and `bon_style.gd`; no new 3D assets |
