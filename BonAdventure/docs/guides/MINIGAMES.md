# Minigame index

Every minigame in Vocabulary Town in one table. Game names (user, 10 Nov 2026) are the
`games.<activity id>` entries in `data/phrases.json`, one per language. The activity ids never
change (they key the practice log):

| Activity id | English | Chinese | Spanish |
| --- | --- | --- | --- |
| `shop_supermarket` | Grocery Run | 買餸啦！ | ¡Al súper! |
| `family_dr_li` | Who's Who? | 誰是誰？ | ¿Quién es quién? |
| `warehouse_ramon` | Stack & Pack | 搬搬抬抬 | Carga y descarga |
| `flight_bruno` | Flight Finder | 搵航班 | Busca tu vuelo |
| `restaurant_twinkle` | On the Menu | 今日餐牌 | Menú del día |
| `grammar_lana` | Desk Dash | 搶位答題 | ¡A tu pupitre! |
| `lineup_rocco` | Spot the Suspect | 搵疑犯 | ¿Quién fue? |
| `evidence_mimi` | Feel the Clues | 證物實驗室 | Pistas al tacto |
| `mystery_luna` | Mystery Doors | 神秘之門 | Puertas misteriosas |
| `mahjong_mei` | Mahjong Club | 雀友會 | Club de mahjong |
| `radar_patrol` | Radar Patrol | 天空保衛戰 | Guardianes del cielo |
| `electrical_box` | Wire It Up! | 駁電線 | Cable a cable |
| `library_rosa` | Library Helper (user, 17 Nov 2026) | 圖書館小幫手 | Ayudante de biblioteca |
| `teller_bank` | Next, Please! (user, 18 Nov 2026) | 下一位！ | ¡El siguiente! |
| `feeding_nico` | Feeding Time! (24 Nov 2026) | 餵食時間！ | ¡Hora de comer! |

The index below: This is an index: each game's design
record and ownership section hold the details, so update those first and keep only the
summary here. Each game's purpose and progression design is owned by its learning card in the
[game guide](../game/minigames.md) (user, 16 Nov 2026); its words are generated into
[game/words.md](../game/words.md). Add a row when a new minigame is approved. To try any game quickly, use the
[minigame picker](#minigame-picker) (F9 or the ▶ button).

| Minigame | NPC and place | Learning goals | Words and phrases | Status | Design / ownership |
| --- | --- | --- | --- | --- | --- |
| **Grocery Run** (customer order) | Beagle clerk (Twinkle's species), outside the supermarket door, left; paid at the samoyed cashier's till | Recognise product names and quantities; find the objects; understand the spoken total and count it out | Supermarket products (`sold_in`) with prices (`data/shops.json` `prices`), `shop.*`, `cashier.*`, `money.*` phrases | Built 3 Nov 2026; one round, no progress bar; 4 levels and stars since 18 Nov 2026 ([progression](#progression)); paid at the till, levels by price tier and free shopping with a basket since 21 Nov 2026 | [Design](TOWN_DESIGN_BRIEF.md#customer-order-minigame--3-november-2026), [ownership](ARCHITECTURE_REVIEW_PART1.md#customer-order-ownership--3-november-2026) |
| **Pay Up!** (cashier money) — *retired 21 Nov 2026, now Grocery Run's checkout ([record](TOWN_DESIGN_BRIEF.md#grocery-checkout-and-free-shopping--21-november-2026))* | Samoyed cashier at the supermarket till | Understand spoken amounts ($0.25–$300); count out bills and coins | Generated money amounts (`money_words()`), `cashier.*`, `money.*` | Built 4 Nov 2026; 5 rounds per session; 4 levels (amount range) and stars since 18 Nov 2026; on the shared host with the gold "!" since 9 Nov 2026 (it had none) | [Design](TOWN_DESIGN_BRIEF.md#cashier-money-minigame--4-november-2026), [ownership](ARCHITECTURE_REVIEW_PART1.md#cashier-money-minigame-ownership--4-november-2026) |
| **Who's Who?** (hospital family game) | Dr. Li (pig plush, doctor), outside the hospital, right of the entrance | Family relationships, ages, birthdays, months, older/younger, before/after | Family category, months, `family.*`; taught by four school posters | Built 4 Nov 2026; 20 questions per session | [Design](TOWN_DESIGN_BRIEF.md#hospital-family-game--4-november-2026), [ownership](ARCHITECTURE_REVIEW_PART1.md#hospital-family-game-ownership--4-november-2026) |
| **Flight Finder** (airport flight game) | Capitán Bruno (bear plush, pilot), information desk just right of the airport terminal door | Time expressions within two days of today (anteayer…pasado mañana, esta mañana / anoche, weekdays, a day with a clock time, hace / dentro de 1–3 horas), 4 countries by flag (from 8), past vs future, departures vs arrivals | 66 words (relative time, weekdays, clock, airport, salir/llegar/despegar, new Countries category), `flight.*`; taught by four terminal posters (countries with flags) | Built 5 Nov 2026; 5 questions per session, first-try progress; layout, flags and bilingual rows revised 6 Nov 2026; board-only redesign with near-miss flights 7 Nov 2026; calendar and digital clock, 12-hour times, one day column (weekdays, or dates for weekday questions), 3 of 8 countries × 4 flights, weekday tracking and a play-again question 8 Nov 2026; later that day arrivals (*llegar*) on separate *Salidas* / *Llegadas* tabs (4 countries, 8 flights each), no day names on the calendar, questions of at most 12 words, no flights 7–9 p.m., missed questions first in the summary; that night a board built for each question (6 departures and 6 arrivals, countries mixed, at most 3 a tab, the answer with near misses, country and verb traps) and no scroll bar | [Design](TOWN_DESIGN_BRIEF.md#airport-flight-game--5-november-2026), [ownership](ARCHITECTURE_REVIEW_PART1.md#airport-flight-game-ownership--5-november-2026) |
| **On the Menu** (Alta Cocina restaurant game) | Twinkle (beagle plush, waiter) at the Alta Cocina host stand; two seated house-character customers at two tables; a menu book on a table by the host stand | Taste, temperature, ingredients, intensity (*un poco*, *muy*); dish names; course names | Tastes, temperatures, ingredients and 23 dishes, `restaurant.*`; taught by three dining-room posters and the menu book | Built 6 Nov 2026; **walk-around flow since 11 Nov 2026**: Twinkle sends the player to a customer, who orders 2–3 courses; the dishes are chosen and sent from a tablet, the customer reacts, Twinkle reports back; the entrance asks before leaving mid-game; 4 fully right orders; textures and extras removed; negation built but off | [Design](TOWN_DESIGN_BRIEF.md#alta-cocina-restaurant-game--6-november-2026), [ownership](ARCHITECTURE_REVIEW_PART1.md#restaurant-game-ownership--6-november-2026) |
| **Spot the Suspect** (police lineup) | Officer Rocco (crocodile plush, police) in the station lobby by the holding cell | Describing people: tall/short (a medium height no clue names), hair length and colour, bald, beard, moustache, nose size, shirt colour, negation (*no tiene barba*) | 33 new words shared by both police games (appearance, properties, look/touch/listen, objects, suspect), `police.*`; "¿Cómo es?" poster | Built 6 Nov 2026; 4 rounds of 5 bear suspects, 2 clues each; a round counts once solved; word summary at the end (both police games). 15 Dec 2026: each clue's describing word is tracked ([practice tracker](ARCHITECTURE_REVIEW_PART1.md#practice-tracker)) | [Design](TOWN_DESIGN_BRIEF.md#police-station-enlargement-and-detective-games--6-november-2026), [ownership](ARCHITECTURE_REVIEW_PART1.md#police-detective-games-ownership--6-november-2026) |
| **Feel the Clues** (police evidence) | Officer Mimi (cat plush, police) behind the evidence counter | **Redesigned 8 Nov 2026:** object properties felt with three tools, one word deciding each round: *duro/blando* (Apretar), *áspero/liso* (Tocar), *pesado/ligero* (Levantar); the 10 object nouns in every answer line, with agreement (*la piedra es dura*) | 6 property words, 3 tool verbs (*apretar* new), 10 objects; `police.find`, `report`, `e_*`/`a_*` (+ `_f`); "Apretar · Tocar · Levantar" poster | Built 6 Nov 2026, redesigned 8 Nov 2026: 4 rounds alternating *find* (4 objects, "¿Qué objeto es blando?") and *report* (1 object, "¿Es la piedra dura o blanda?", two answer buttons); a tool examines every object and leaves a result icon; **tracked** (one word per round); summary marks first-try rounds. Sound waits for real audio. Second pass (8 Nov): objects stone, coconut, frying pan, dumbbell, key, pencil, ball, pillow, sponge, towel in the product art style; navy pin badges; buttons translated with the translate bubble | Same; [redesign](TOWN_DESIGN_BRIEF.md#police-evidence-game-redesign--8-november-2026) |
| **Stack & Pack** (warehouse worker) | Ramón (lion plush, the boss), outside the warehouse | Movement and placing verbs, positions (on, under, behind, left of, top shelf…), colours and sizes, through physical tasks | 22 verbs (new Actions category), 16 position expressions, A1–A2 nouns, colours and sizes; taught by three reception posters | Built 5 Nov 2026 (Phases 1–5): copy, fade, task card, leave question; physics goods, carrying, trolleys, generated tasks per session (10 since 8 Nov 2026, planned and checked before the game, with hints, a play-again question at the end; [task plan](WAREHOUSE.md#task-plan-8-nov-2026)) with checks and wrong-attempt help; refined after play-testing (wall bays for directions, bigger boxes, colour / what / comparison questions). Phase 6 full suite run 5 Nov 2026 (warehouse checks pass; suite not clean, see FINAL_VERIFICATION) | [Warehouse guide](WAREHOUSE.md), [design](TOWN_DESIGN_BRIEF.md#warehouse-and-warehouse-worker-minigame--5-november-2026) |
| **Desk Dash** (grammar classroom) | Lana (sheep plush teacher), by the board in the school's general classroom | Grammar by choosing: Spanish ser/estar, Chinese measure words (shared Mandarin / Hong Kong forms), English subject–verb agreement and prepositions; the player sits at the desk showing the answer | 46 fill-in-the-blank questions per language in four levels since 15 Dec 2026 (`data/grammar_class/<code>.json`), `grammar.*` phrases | Built 7 Nov 2026: 10 questions per class, 10 s each, on-screen Confirm, 2 s feedback with the right desk green, Replay / Finish, doorway leave question; points only. 8 Nov 2026: walked back to the start after every answer; large top-centre countdown with a hint | [Design](TOWN_DESIGN_BRIEF.md#grammar-classroom-remodel--6-november-2026), [guide](GRAMMAR_CLASS.md) |
| **Mystery Doors** (Madame Luna) | Madame Luna (cat plush fortune-teller) by the crystal ball in the Mystery House's mystery room | Colours and shapes (circle, square, triangle, star) in a clue sentence | 7 colours (`warehouse.color_f_*`), 4 shape words, `mystery.*` phrases | Built 9 Nov 2026: 6 doors per game (shape clues, colour clues, both), E or a click on a door; the game starts in place at the mystery room's doors (10 Nov 2026: no fade), and the first right door swaps the player invisibly into the hidden hall; the right door leads on through an endless hall of identical rooms, shutting behind the player; a wrong door: a 0.95 s change, a hopping toad for 3 s, a 0.95 s change back (10 Nov 2026) and the clue again, highlighted; first-try doors count; after the last door a treasure chest (E or click): the diamond flies back to Luna, an open door leads out of a mystery-room door, Luna thanks the player; doorway leave question | [Design](TOWN_DESIGN_BRIEF.md#mystery-house-and-mystery-doors--9-november-2026) |
| **Mahjong Club** (Hong Kong mahjong) | Mei (cat plush, the host) at the table in front of the home; Bao (bear), Awoo (samoyed) and Kiko (golden) play | Game play in the language being learned: calls, wind names, hand names, turn instructions (no tested word) | `mahjong.*` phrases (hand names, winds, calls) | Built 9 Nov 2026: player vs 3 NPCs, one hand per game, 136 tiles (no flowers), mode chosen when sitting down (at least 3 fan or any fan), 3D table with the hand as large tiles at the bottom, corner digits on tiles; not tracked | [Guide](MAHJONG.md) |
| **Radar Patrol** (control-tower arcade) | No NPC: either radar in the airport control tower (the scope in the hidden radar room, the wall display in the control room) | None (pastime: tap UFOs, protect planes) | None; English arcade text in every language | Built 9 Nov 2026: endless, a click or E on a radar opens the arcade screen; best score saved; not tracked | [Guide](RADAR_PATROL.md) |
| **Wire It Up!** (electrical box repair) | No NPC: any electrical box (first: outside the home's garage side wall, facing the entry path) | None (pastime: connect the wires by colour) | Interface text only (native language); the box is the word *electrical box* | Built 9 Nov 2026: E nearby or a click opens it, camera close-up, wires played in 3D; repaired until reload; not tracked | [Guide](ELECTRICAL_BOX.md) |
| **Library Helper** (library; named 17 Nov 2026, was Shelf Mission) | Rosa (samoyed plush librarian) by the NEW BOOKS display, return cart beside her | Book sorting (user design, 13 Nov 2026; reviewed 17 Nov 2026): 3–6 random books on the return cart; take one (E, the hand), put it in any gap of the bookcase for its category (right: slide, hop, sparks; wrong: a wobble, then back in the hand); picking a book up zooms in on its cover (a tap anywhere closes it); the game ends by itself when every book is home, with Rosa's thanks and a zoom on her (21 Nov 2026: no recap); the sorted books stay until the player walks away, then are borrowed and a new cart fills; talking mid-game says what is left (OK / I'll help later) | `library.*` phrases; the 18 display titles and shelf signs (`data/sign_translations.json`); `BOOK_WORDS` and the category words in `scripts/buildings/library.gd`; gaps as drop targets | Built 13 Nov 2026, reworked 17 Nov 2026, polished 21 Nov 2026 (`scripts/learning/library_session.gd`, shared host); check `docs/evidence/library-polish-20261121/verify.gd` (`library_sorting`); tracked: a book's first placement tests its topic and category words | [Design](TOWN_DESIGN_BRIEF.md#library-return-cart-and-book-sorting-game--13-november-2026) |
| **Next, Please!** (bank teller) | The bear banker at the bank's reception hosts; the player works behind teller window 2, plush customers (house characters) walk up from the queue ropes | Spanish amounts 100–500 in words (multiples of 5) against a balance in digits; counting out $5, $10, $50 and $100 bills; declining a short account; giving change without $100 bills (user, 18 Nov 2026) | Generated amounts (`money_words()`), `teller.*` phrases (8 customer personas in `data/bank_teller.json`), `money.*` | Built 18 Nov 2026 (`scripts/learning/teller_session.gd`; shared host and zone, `money_panel.gd` with `only`, a balance screen on window 2's monitor); 5 customers per session, first-try counts; amounts get harder within the session; 4 [levels](#progression) and stars since 15 Dec 2026 (ladder to confirm); checks `docs/evidence/bank-teller-20261118/verify.gd` (`bank_teller`) and `docs/evidence/bank-teller-levels-20261215/verify.gd` (`bank_teller_levels`); not tracked | [Design](TOWN_DESIGN_BRIEF.md#bank-teller-game--18-november-2026) |
| **Feeding Time!** (zoo feeding) | Nico (sheep plush zookeeper) at the food booth just inside the zoo gate; he also runs its till | Recognise the zoo animals' names when asked and find the animal (user design, 24 Nov 2026) | The 17 zoo animals (tested), five foods (shown; `data/zoo_feeding.json`), `zoo.*` phrases | Built 24 Nov 2026 (`scripts/learning/zoo_feeding_session.gd`, shared host borrowed by the booth's till; `animal_feeding.gd`, `park_animals.gd` `offer_food()`); free buying with a paper bag and free feeding; 4 levels by word tier; Nico hands over the food; tracked (the named animal); check `docs/evidence/zoo-feeding-20261124/verify.gd` (`zoo_feeding`) | [Design](TOWN_DESIGN_BRIEF.md#zoo-food-booth-and-feeding-time--24-november-2026), [learning card](../game/minigames.md#feeding-time) |

## Shared systems

Reuse these for any new minigame instead of building parallel ones.

| System | Owner | Used by |
| --- | --- | --- |
| **NPC host: the NPC, "!", talking, greeting, owning the dialogue box, walking away, leave question, abandoning practice** ([how](#building-a-minigame)) | `scripts/learning/minigame_host.gd` | all (shop, cashier and warehouse since 9 Nov 2026) |
| **In-world zone: fade, placing the player, doorway watch, door guard** ([how](#building-a-minigame)) | `scripts/learning/minigame_zone.gd` | grammar, mahjong (fade), warehouse (fade, station; since 9 Nov 2026), Mystery Doors (arch guard), restaurant (entrance guard; since 11 Nov 2026), bank teller (fade behind the counter; 18 Nov 2026) |
| **Seated at a table: the host gets up and steps aside, the player sits in its chair, fade into the game's own camera with the player's model and the HUD overlays hidden; leaving reverses it** — `MinigameTable.new()`, `setup(main, player, zone, chair, host_npc, spec)`, `await begin(open_screen)`, `await end(close_screen)`, `release()` | `scripts/learning/minigame_table.gd` (9 Nov 2026); uses `seating.sit_at(node, stand_back)` and `hud.hide_for_game()` (group `GAME_HIDDEN_GROUP`: put any new HUD part that would cover a game view in it) | mahjong |
| **HUD during any minigame** (user, 12 Nov 2026): while any game's `activity_running()` is true, the full map and minimap, the journal / map / games / help corner buttons, the day clock and the other `GAME_HIDDEN_GROUP` parts are off, and M, J and F1 do nothing; open map, journal, help or picker windows close. Only the Settings gear and the peek badge stay. Nothing to do per game: register on the activity board | `main.gd` `sync_minigame_hud()` (activity board `blocker("")`), `vocabulary_hud.gd` `in_minigame` and `hide_for_game(hide, reason)` (any reason also hides the corner buttons since 23 Nov 2026); check `docs/evidence/electrical-box-20261109/verify.gd` | all registered games |
| **A word popping up in the world** (grows in, stays, fades; same size on screen at any distance): `PopWord3D.new()`, add it, place it, `pop(text, outline_colour, seconds, camera)` | `scripts/ui/pop_word_3d.gd` (9 Nov 2026) | mahjong (call words) |
| **Lively NPC plushes** (a blink every 4-10 s each; one small hop, body shake, bow or lean every 10-20 s across the group; always back to rest; `blink_gap`, `gestures`, `gesture_gap` are settings): `PlushLife.new()`, add it, `setup([plushes], rng)`; one move on demand: `PlushLife.play(self, figure, kind)`. Moves turn the whole figure, never its `Head` node ([why](COMPONENTS.md#plush-characters)) | `scripts/characters/plush_life.gd` (9 Nov 2026; the one owner of plush eyes and gestures since 13 Nov 2026) | mahjong players, lineup suspects; every other plush NPC blinks through `main.plush_life` |
| **Levels and stars** ([progression](#progression), 18 Nov 2026): a level's settings from `data/activities.json` `"levels"`, 1–3 stars per finished session, unlocks, saved per profile; the picker's level pills and stepper, the greeting's level badge, the stars on the results card | `scripts/learning/game_progress.gd`, `Board.add_miss()`; UI: `game_launcher.gd`, `minigame_host.gd` `show_level()`, `shop_order_panel.gd` `show_level()`, `scripts/ui/star_card.gd`, `BonStyle.stars()` | Grocery Run (Pay Up! until 21 Nov), Feeding Time! (24 Nov), and since 25 Nov (LEARN-06) Who's Who?, Flight Finder, Stack & Pack, On the Menu, Spot the Suspect, Feel the Clues, Desk Dash, Mystery Doors, Library Helper, Wire It Up! |
| Offer chance, progress target, one activity at a time; `hold` keeps every game quiet while the welcome tutorial runs ([guide](ARCHITECTURE_REVIEW_PART1.md#welcome-tutorial)) | `scripts/learning/activity_board.gd`, `data/activities.json` (the host registers and rolls) | all |
| Started / ended signals (12 Nov 2026): `started(id)`, `ended(id, summary)` with `rounds`, `target`, `completed`; `running_id` | `activity_board.gd` `watch()`, called once a frame by Main; a game needs nothing extra (it only has to report `activity_running()`) | all |
| Hop, face camera (avoids walls, hides the player in the shot); the "!" since 12 Nov 2026 is drawn by the shared interaction icons from the NPC interactable's `calling` | `scripts/learning/npc_presence.gd` (made by the host), `scripts/ui/interact_badge.gd` | all |
| Dialogue box: speaker, foreign/native line, choices, translate bubble, ✕; a line without choices closes itself once the player walks 3 m away while no minigame runs (user, 8 Nov 2026: the goodbye needs no tap) | `scripts/ui/shop_order_panel.gd` (`WALK_OFF`, `walker`) | all |
| No word cards while any minigame runs (user, 8 Nov 2026): a click talks to an NPC or does the game's action, never opens a card. An interactable (the mystery doors, the chest) works on a click like E, game or not. Nor while the shared dialogue box shows any line (14 Nov 2026, user), unless a `word_filter` names the object the line asks for | `interaction_controller.gd` `minigame_running()` (activity board), `dialogue_open` (set by Main) | all |
| Progress bar | `scripts/ui/progress_bar.gd` | cashier, family, warehouse (task card), flight, police (detective card), grammar (class card) |
| Esc and ✕ order | `scripts/ui/popup_stack.gd` via `Main.make_popups()` and `scripts/core/minigame_wiring.gd` | all |
| Words, phrases, grammar, display mode | Lexicon (`scripts/language/`), `data/words.json`, `data/phrases.json`, `scripts/core/game_settings.gd` | all |
| **Anything used with E, a click or a tap** (NPCs, game objects, stations, a station's discovery dot; the "E" badge; input claims while a game holds E) — [interaction system](ARCHITECTURE_REVIEW_PART1.md#interaction-system), 12 Nov 2026 | `scripts/core/interactable.gd`, `interaction_controller.gd` | all |
| Player lock for full-screen panels; since 14 Nov 2026 (user) also while the dialogue box shows choices (`Main.talk_locked()`, re-checked every frame), so walking away no longer closes a question: its ✕ or a choice does | `Main.sync_player_controls()` | cashier, family, flight, police (card open: fixed camera); every question in the shared box |
| Shared "today" (random 2026–2027 date and time per launch) | `scripts/learning/game_clock.gd` | family, flight |
| Teleport to a built copy and back; map stand-in (`map_position` meta) | `scripts/learning/warehouse_session.gd` | warehouse |
| Leave question | the dialogue panel's quit card, through the host (`ask_leave()`, `leave_answered`) | all with a leave question, through the host (shop cart, cashier money panel and warehouse since 9 Nov 2026); Esc or ✕ on the question means "stay" |
| Physics goods (pushed by weight), carrying with E or a click, lane-bound trolleys (rolled by walking into them, faster when grabbed), hinged doors, readouts, green hint marker | `scripts/learning/warehouse_goods.gd` | warehouse |
| Practice tracking: one outcome (positive, negative, translated) per tested word per question, per learned language ([interface](ARCHITECTURE_REVIEW_PART1.md#practice-tracker)) | `scripts/learning/practice_log.gd` (`user://practice_log.json`) | shop, family (relation questions), restaurant, warehouse, flight (destination country), grammar (Chinese measure-word nouns; since 15 Dec 2026 also Spanish estar and ser, English to be and listed prepositions), police lineup (each clue's describing word, 15 Dec 2026) |
| Word memory: which words a game asks about (FSRS on question steps, new words gradually) ([how](#word-memory)) | `scripts/learning/word_memory.gd` (`user://word_memory.json`) | shop, library, restaurant, warehouse, grammar, police evidence and (15 Dec 2026) lineup, family, flight, mystery |
| Try again / tell me what went wrong | cashier (`cashier_session.gd`), warehouse (`warehouse_session.gd` `_wrong()`) | cashier, warehouse, flight (`flight_questions.gd` `explain()`) |

Not available yet: coins or rewards (none exist; stars and levels since 18 Nov 2026, [progression](#progression)). Physics goods exist only in the warehouse
copy (`warehouse_goods.gd`).

## Building a minigame

**Start here** when adding a minigame or changing how one starts, talks or ends (8 Nov 2026).
A minigame session is one script in `scripts/learning/<game>_session.gd` that keeps only its
own rules. Everything around the game comes from two shared helpers. **Do not copy talking,
"!", offer, leave or fade code into a session:** since 9 Nov 2026 every game uses the helpers
(the shop, cashier and warehouse were moved onto them; before that the cashier had no "!").

**1. The NPC host** (`minigame_host.gd`, every game with an NPC). Add it in `setup()`:

```gdscript
const Host := preload("res://scripts/learning/minigame_host.gd")
var host

func setup(lexicon, dialogue_panel, game_panel, interaction, player, world) -> void:
	var npc := world.find_child("MyNpc", true, false) as Node3D
	if npc == null:   # its building is left out by dev_focus.txt: stay inert
		return
	host = Host.new()
	add_child(host)
	host.setup(self, {"activity": "mygame_npc", "group": "mygame", "speaker": "mygame.npc_name"},
			lexicon, dialogue_panel, interaction, player, npc)
	host.play_chosen.connect(open_game)            # "Yes" on the greeting
	host.leave_answered.connect(_on_leave_answered)

func activity_running() -> bool: return _playing             # the activity board asks
func busy() -> bool: return (host != null and host.owns_dialogue()) or _playing
func _process(delta: float) -> void:
	if host != null: host.tick(delta)                # "!", offer roll, walking away
```

It then does, with no more code:
- the NPC's TALK [interactable](ARCHITECTURE_REVIEW_PART1.md#interaction-system) (E, a click
  or a tap talks; the "E" badge over the head), its name (`refresh_name()` after a language
  change), the gold "!" (the interactable's `calling`, drawn by the shared icons) and the face
  camera;
- the activity board (register, the offer roll when the player comes near, "finish the
  other task first");
- E on the NPC: `<group>.not_now`, or `<group>.greeting` with Yes (`<group>.play`) and
  Not now (`common.reply_no`, then `<group>.goodbye`);
- the box closing when the player walks away from a question.

What a session calls on it:

| Call | When |
| --- | --- |
| `host.say(id, choices, auto_close, values)` | any NPC line in the shared box (`choices` from `host.choice("replay", "mygame.replay", "retry")` arrive as `choice_made(id)`) |
| `host.close_dialogue()`, `host.zoom(on)` | closing this game's line; the face close-up by hand |
| `host.ask_leave()` → `leave_answered(leave)` | ✕ / Exit / Esc during a game (`<group>.leave_confirm`, `.leave_yes`, `.leave_no`; `ask_leave("<phrase id>")` asks a game's own question, e.g. `restaurant.leave_door`); `cancel_leave()` when the game ends otherwise. A room the player must not walk out of mid-game: an invisible player-only wall in the doorway plus a question zone in front of it (Mystery House arch `_arch_tick`, Alta Cocina entrance `_door_tick` in `restaurant_session.gd`) |
| `host.abandon_practice()` | leaving, finishing or a language change (the [practice tracker](ARCHITECTURE_REVIEW_PART1.md#practice-tracker)) |
| `host.offered` | read or set (the sessions keep an `offered` pass-through for checks) |

Hooks a session may define: `_host_talk(talker) -> bool` (say something else when the
player talks: a class in progress, a second talker; `host.gate()` and `host.offer()` help),
`_host_speaker()` (who speaks when not the NPC), `_host_walked_away(distance) -> bool`,
`_host_near(distance) -> bool` (when the player counts as near: the shop and cashier use the
store's zone), `_host_calling() -> bool` (the "!" whatever else holds: the grocery clerk waiting
after Done) and `_host_launch()` (how the [minigame picker](#minigame-picker) starts the game when
not as Yes on the greeting: mahjong asks the mode). `host.show_line(id, line, ...)` says a
line the session put together (joined phrases, a generated question).
Extra characters to talk to: `host.add_talker(node)` (each gets its own TALK interactable;
`remove_talker()` disables it). Text ids default to `<group>.<name>`;
override any of them in the spec (`"play": "grammar.join"`, `"greeting": ...`), as well as
`call_distance`, `walk_away` and `message_seconds`. Two NPCs may share the box: the host owns
it by the line on screen (the police officers). Examples: `family_session.gd` (simplest),
`flight_session.gd` (leave question), `restaurant_session.gd` (several talkers, customers with their own "!", a usable object),
`grammar_session.gd` (talking during the game).

**2. The in-world zone** (`minigame_zone.gd`, only for games played in the world rather
than in a panel). `zone.setup(player, main, "MyGameFade")`, then
`await zone.fade_through(func(): zone.place_player(building, START, START_LOOK))`,
`zone.make_doorway(building, position, size, title, on_enter)` for a "did they walk out?"
trigger, and `zone.fading` to ignore input during a fade. Example: `grammar_session.gd`.
**Door guard** (11 Nov 2026, user): `zone.make_door_guard(room, wall_at, wall_size, ask_at,
ask_size, title, {blocking, can_ask, ask, cancel, asking, layer})` keeps the player in the room
mid-game: an invisible wall in the doorway while `blocking()` is true, and a question zone just
inside it that calls `ask()` (usually `host.ask_leave("<group>.leave_...")`); stepping back out of
the zone calls `cancel()`. Clear `guard.asked` in `leave_answered`. Examples: the Mystery House
arch (`mystery_session.gd`, pauses the game while asked) and the Alta Cocina entrance
(`restaurant_session.gd`, `layer` FIGURE_LAYER so the pointer passes). With only `blocking`,
`ask` and `layer` it is a "not yet" door: the welcome tutorial's supermarket door stands while the
player is inside and has not paid, and its zone shows a toast (`tutorial_shop.gd`, 14 Nov 2026).
A line instead of a question: give `asking` (the line is still up) and a `cancel` that closes it a
moment later, as the supermarket door's "pay first" (`cashier_session.gd`, `DOOR_LINE_LINGER`
2 s; 23 Nov 2026, user: it stayed after the player walked away).

**3. The rest of the checklist** (each links to its rules):
- Can the player walk out of the game's room mid-game? For a game played by walking around a
  room with a clear exit, use the door guard (above) and a `<group>.leave_*` question; games at
  one spot or in one panel ask through ✕ / Esc instead (user, 11 Nov 2026: consider it for every
  game, not a rule). A game in a building with no doorway to guard may instead ask when the
  player walks out of its zone (`data/zones.json`): put them back at a spot just inside, facing
  the NPC, and `host.ask_leave()` (the grocery clerk `_ask_at_edge` in `shop_session.gd`,
  Library Helper `_check_zone` in `library_session.gd`, Feeding Time! `_ask_at_edge` in
  `zoo_feeding_session.gd`, 25 Nov 2026).
- **Required (25 Nov 2026): `request_leave() -> bool`.** Esc / back with no popup open calls it
  on the running game (`Main._request_leave()`, through `Board.shared().blocker("")` and
  `session(id)`) before Settings opens. While the game runs in the world, ask the leave question
  (`host.ask_leave()`, once) and return `true`; return `false` when nothing runs, so Settings
  opens. A game that is all in one panel gets Esc from the panel's `PANELS` entry instead.
  Built: `library_session.gd`, `shop_session.gd` (the basket in the world and on its way back),
  `zoo_feeding_session.gd` (Feeding Time!; walking out of the zoo also puts the player back inside
  first, GAME-03); since 25 Nov 2026 (wave 2b) also `restaurant_session.gd`, `teller_session.gd`
  (getting up from window 2's chair mid-game sits the player back down and asks, `_keep_seated`),
  `warehouse_session.gd`, `grammar_session.gd` and `mystery_session.gd` (these three call their
  own `ask_leave()`, the same as the card's Leave and the doorway). Panel games need none: Who's
  Who?, Flight Finder, the police games, Mahjong Club, Radar Patrol and Wire It Up! run only while
  their panel or card shows, and Esc reaches it first. Check: `game_exits`
  (`docs/evidence/game-exits-20261125/verify.gd`).
- **Required: `end_activity()`** ends the game at once with its NPC's goodbye, no question. Main calls
  it on a language change and, since 25 Nov 2026 (GAME-05), on any respawn (`Main.respawn()`: a fall
  below `FALL_RESPAWN_Y`, or the last-resort unstuck from a blocked seat or vehicle), so a respawn
  never leaves a half-open game.
- `data/activities.json`: offer chance and progress target ([activity board](ARCHITECTURE_REVIEW_PART1.md#shared-dialogue-popups-and-settings--4-november-2026));
  a `progress_bar.gd` in the game's panel or card. Since 25 Nov 2026 also `"music"`: the
  background track while the game runs (`quiz`, `errands`, `mystery`, `focus`, `outdoors` or
  Mahjong's own `mahjong`;
  none = the town track). Nothing else to do: `sound.gd` switches on the board's started /
  ended ([music](VOICE.md#background-music-25-nov-2026)).
- `data/phrases.json` group `<group>` in every language (es, en, zh), plus `games.<activity>`
  for the vocabulary book. No text in code.
- `scripts/core/minigame_wiring.gd` `build()`: create the panel and session; add the panel to
  `PANELS` (Esc), with a third value `true` if it locks the player.
- Practice tracking for one clear tested word per question: `PracticeLog` begin / first
  answer / complete ([practice tracker](ARCHITECTURE_REVIEW_PART1.md#practice-tracker)), and
  its source in `tools/vocabulary_report.gd` `_game_words()`. The full suite then refreshes
  `docs/guides/vocabulary-report/` ([report](ARCHITECTURE_REVIEW_PART1.md#vocabulary-usage-report));
  commit it when the `vocabulary_report` details say "updated".
- UI: reuse the shared dialogue box and quit card (`shop_order_panel.gd`); large buttons that
  scale with the window (`min(height/800, width/1100)`).
- A check under `docs/evidence/<game>-<date>/verify.gd`, registered in `tools/run_checks.py`, and a
  row in the table above.
- Rounds: read `Board.shared().target(id)` (progress bar) or `rounds(id)` (at least 1) rather
  than a constant, so the [minigame picker](#minigame-picker) can change them.
- Levels ([progression](#progression)): a `"levels"` list in `data/activities.json`, read once per
  session with `GameProgress.shared().params(id)`, and `Board.shared().add_miss(id)` for a round
  that went wrong. The design (what each level changes) goes on the game's learning card in
  [game/minigames.md](../game/minigames.md).

## Word memory

Which words a learning game asks about (24 Nov 2026; design and numbers owned by the
[game guide](../game/minigames.md#which-words-come-up)). `scripts/learning/word_memory.gd`,
`WordMemory.shared()`: FSRS-4.5 (default weights) on a clock of **steps**, one per question the
[practice tracker](ARCHITECTURE_REVIEW_PART1.md#practice-tracker) records (`recorded` signal),
`STEPS_PER_DAY` = 8, plus **time away** (25 Nov 2026, LEARN-03, user decision D8): the real days
since the word was last answered, 1 FSRS day each, capped at 7 (`AWAY_DAY_WEIGHT`,
`AWAY_DAYS_CAP`; `away_days(key)`). A word due only because of that term counts as due for at
most `AWAY_REVIEWS_PER_SESSION` (8) per session, most forgotten first (`away_budget()`; a session
starts after `SESSION_GAP_SECONDS`, 3 h, without a question); the others stay first among the
known. Checks set `now_for_test` (unix seconds). Grades: positive = Good, negative or translated = Again. New words are
allowed by a gap in steps that grows with the words being learned (`new_gap()`, `new_allowed()`).
"Being learned" (since 25 Nov 2026, improvement plan LEARN-01): stability under
`LEARNED_STABILITY`, a key the lexicon has, and either in the pool the game asks about
(`order(pool)`, `want(keys)`) or answered in the last `RECENT_STEPS` (16) steps; before, every
weak word ever logged counted, so 12 in one game stopped new words in all of them.

| Call | Use |
| --- | --- |
| `order(pool, rng)` | the pool best first: due, allowed new (by `words.json` `tier`), familiar (seen, not due), other new. For games that pick items from a list |
| `choose(pool, n, rng)` | the first n of `order()` |
| `want(keys)` | 2 due, 1 allowed new, 0 familiar only, -1 too many new: for comparing candidate questions |
| `pick_round(make, words_of, tries)` | for generators that build a whole round (`make` replaces the game's state each call): keeps the first round with `want() >= 1`, else the last. A round that tests no word is taken as it comes, but never replaces a turned-down round with words (25 Nov 2026: word-less rounds record no step, so the new-word gate could stay shut) |
| `is_known(key)`, `known_state(state)` (static), `known_count(keys)` | **the one meaning of "known"** (decision D9, 25 Nov 2026, improvement plan LEARN-04): stability at least `LEARNED_STABILITY` (4 FSRS days). The journal and the results card ask only this |
| `known_changed(game_id, key, known)` (signal) | a recorded answer moved a word across the threshold (runtime only); `session_words.gd` collects a session's newly known words from it |
| `state(key)`, `retrievability(key)`, `is_due`, `is_new`, `learning_count(pool)`, `step()` | inspection |

Wired in: `shop_order.gd` (`_generate_order`), `library_session.gd` (`_fill_cart`),
`restaurant_orders.gd` (`_by_memory`), `warehouse_tasks.gd` (`_pick_item`), `grammar_questions.gd`
(`pick`: within the class's level, and only the first question of each word moves up, so a word many
questions share, estar or to be, cannot fill a class; 15 Dec 2026), `detective_clues.gd` `generate_lineup` (`pick_round` on the clues' tested words, 15 Dec 2026), `detective_clues.gd` (evidence clue order), `family_session.gd` / `flight_session.gd`
(`next_question`, `pick_round`), `mystery_session.gd` (`make_rounds`, `pick_round`) and, since
25 Nov 2026, `zoo_feeding_session.gd` (`plan`: each refill of the animal bag in `order()`, still
never the same animal twice in a row). Pass the
game's own `rng` so seeded runs repeat. A new game that records practice should pick its words
with one of these.

**Save:** `word_memory.json` per profile (`PROFILE_FILES`; reset with the singletons), keyed by
learned language: `{"es": {"step", "last_new", "unix", "away_left", "words": {key: {s, d, last, reps, lapses, unix}}}}`
(`unix` and `away_left` since 25 Nov 2026: additive, an older build ignores them; a word without
`unix` uses its language's, and an old save adds no time away until its next question). A
language without memory is seeded once from the practice log; a word seeded Good starts at
`LEARNED_STABILITY` at least (25 Nov 2026; languages seeded earlier keep their memory). The activity board creates the
memory when a session begins, so it hears every recorded question.

**Check:** `docs/evidence/word-memory-20261124/verify.gd` (headless, no town): FSRS updates, the
new-word gap, order/want/pick_round, saving, seeding and reset, a 600-question simulated
learner, the Desk Dash, Mystery Doors and Feel the Clues pickers and (25 Nov 2026) a learner who
saturates one game and still meets new words in a second, plus Feeding Time!'s due animal first,
and (LEARN-03) 1-, 7- and 60-day gaps, the per-session cap and old saves without times.

## Minigame picker

The ▶ button in the HUD's top right (under the peek badge since 14 Nov 2026; it was in the bottom-right cluster), or **F9**, opens a window with every game in
`data/activities.json`. Built 9 Nov 2026 as a debug-only test launcher; since 10 Nov 2026
(user) it is a **player feature** in every build, the rounds stepper is part of it, and games
started from it **record practice** like any other (the practice log is no longer paused).

- Two tabs by `kind`: **Learning games** and **Just for fun** (pastimes: no tested word).
- A tile per game: who you play with (`assets/ui/games/<id>.webp`, drawn by `tools/bake_game_faces.gd`, run again for a
  new game or a changed character; since 24 Dec 2026), else its icon (`ICONS` in `game_launcher.gd`, drawn by `ui_icons.gd`), its short
  name (`games.<id>`, [names](#minigame-index)) and who and where (`games_host.<id>`). A tap
  selects it; tiles are at least 52 px tall, and the window fits and centres on the shown tab.
- Under the chosen game (24 Dec 2026): what its level holds and, in grey, what the next closed level adds
  (`games_level.<id>_<level>` in `data/phrases.json`: change the line together with the level in `data/activities.json`;
  [views and check](../evidence/level-brings-20261224/README.md)). While the game cannot start, the reason stands there instead.
- The detail bar under the tiles: the selected game's name, host line, what it practises
  (`games_learn.<id>`), the rounds stepper (1–30, starting at the data's number; "No rounds"
  for Radar Patrol, the electrical box, the library cart and, since 15 Nov 2026, mahjong:
  `ENDLESS`, which also sets no rounds on Play), for a game with levels a **Level** stepper over the
  unlocked levels (18 Nov 2026; it sets the current level, [progression](#progression)) and a large
  **Play**. A tile of a game with levels shows its level ("Lv 2") and best stars at it.

Play closes the window, stands a seated player up, puts them about 2 m in front of the game's
NPC and starts the game through `minigame_host.gd` `launch()` (no offer roll or greeting).
While that game runs its rounds are the chosen number (`activity_board.gd` `set_rounds()`),
undone once the game neither talks nor plays.

| Game | What a round is |
| --- | --- |
| Customer order | one order; with more than 1 the clerk asks for another after each (`shop.another_order`) |
| Cashier, family, flight, restaurant, police, warehouse, Mystery Doors | the progress bar's target (a level's `questions` / `doors` count applies while the picker's number is the data's own) |
| Feeding Time! | requests in the session (instead of the level's `requests`) |
| Grammar | questions in the class |
| Mahjong | not used since 15 Nov 2026 (user: keep playing): in `ENDLESS`, so no stepper and always "Play again" (before: hands, "Next hand" until the last, then only Leave) |
| Radar Patrol | not used: one endless game; Play opens the screen where the player stands (no NPC: the launcher calls the session's `launch()`) |
| Electrical box repair | not used: one puzzle; Play opens the box nearest the player (the camera flies there) |

The window scales like `money_panel.gd`, but its tiles, tabs, Play, −, + and close buttons
never go under 52 px (touch UI rule, 9 Nov 2026), and it fits a 1280 × 720 window with no
scroll bar.

A game whose building is left out by `dev_focus.txt` shows "Building not loaded"; Play is off
while any game runs or the player is in a vehicle. F9 during a running game (P3-05, 25 Nov 2026)
opens no picker: Main calls that game's `request_leave()` like Esc, so the leave question offers
the stop; a panel game ignores it (`toggle()` also refuses while `hud.in_minigame`). Owner: `scripts/ui/game_launcher.gd`
(built in `minigame_wiring.gd`, `PANELS`, locking the player; F9 in `main.gd`); text in the
`launcher`, `games`, `games_host` and `games_learn` groups of `data/phrases.json` (native
language). Check:
`docs/evidence/minigame-launcher-20261109/verify.gd` (`minigame_launcher` in `tools/run_checks.py`).

**Go there** (18 Nov 2026, user): next to Play, it closes the window and starts the
[guide arrow](#town-map-and-guide-arrow) to the selected game's NPC (or box) instead of starting
the game; off while a game runs and hidden for a building left out by `dev_focus.txt`.

## Town map and guide arrow

Wayfinding (user, 18 Nov 2026). The live minimap and full map were switched off on 14 Nov 2026
because they redrew the town from its meshes (8.4 → 64 ms a frame while turning,
[hidden features](../../README.md#hidden-features)); the user chose a baked map plus a guide arrow.

- **Drawn picture** (24 Dec 2026; before that a photo from straight above): `tools/bake_town_map.gd`
  (needs a window) reads the real town and draws it as an illustrated island into
  `assets/maps/town_map.png` (1400 × 932, imported lossy): ground, roads, park, water and beach
  from the town's own meshes in flat soft colours (`town_map_ground.gdshader`), drawn trees and
  waves, and each building photographed at an angle from its front with a pale outline
  (`town_map_sticker.gdshader`). The tool's `PICTURES` table holds each building's front side and
  its width on the map in metres; `THINGS` the animals, plane, boat and statue. North–south is
  drawn 0.78 as long as east–west; positions stay exact because the panel scales each axis itself.
  It writes `data/town_map.json`: the picture's frame in town coordinates (north up, +X west on the
  left), each building's entrance (`at`, `door`, from `Main.ENTRANCES`), each minigame's NPC (or
  box) spot and each building's picture (`pictures`, 0 to 1). **Run it again after a building, an
  entrance, a roof or ground colour or a minigame NPC changes** (last run 24 Dec 2026), then reimport
  (`godot --headless --path . --import`) so the game loads the new picture. A new building needs a
  row in `PICTURES`. Before and after, and checks: [evidence](../evidence/map-and-screens-20261223/README.md).
- **Map** (`scripts/ui/town_map_panel.gd`, in `hud.map_overlay`; M, the map button in the
  second top-right row left of ▶, its ✕, Esc or moving close it): the picture, a name pill per
  building (placed once on open, no overlaps), a "you are here" dot with the view direction
  (moved 5 times a second, only while open). A tap picks the place whose pill, picture or
  entrance is nearest; the side column lists its games (tap: guide to that game) and a green **Go there**;
  **Stop guiding** while a guide runs. The picture is loaded on open and let go on close.
  Hidden during minigames and the welcome tutorial (`tutorial_hidden.map`). Since 21 Nov 2026 a
  gold star marks each active mission's game spot, and that game's chip has a star icon
  ([Passport guide](ACHIEVEMENTS.md#missions)).
- **Guide arrow** (`scripts/ui/guide_arrow.gd`, under the place line in the top left, below every
  window): a green dial whose arrow points to the target relative to the camera, the name, the
  metres left, the way in the learned language (`map.way_*`: todo recto, a la derecha...; since 24 Dec 2026) and a ✕. It follows a live NPC node when its building is loaded, otherwise the baked
  spot; clears itself within 7 m (toast `map.arrived`) or when the target game starts; hidden,
  not cleared, while a minigame hides the HUD. Not processing while no target is set.
- Text: `map.*` and `help.map` in `data/phrases.json`; place names `places.*`.
- Check and views: `docs/evidence/wayfinding-20261118/verify.gd` (graphics; not in
  `run_checks.py`, it overwrites its PNGs) and its [README](../evidence/wayfinding-20261118/README.md).

## Results screen

The card after a minigame (user design, 21 Nov 2026): a sense of accomplishment, vocabulary
progress and, later, a small reward. **Not a score screen**: no percentages or grades (only a game
where accuracy is the point may add one), and a player who struggled still finishes on a good
note. Code: `scripts/ui/results_screen.gd` (`main.results_screen`, built by `minigame_wiring.gd`,
locks the player while it shows, Esc = Continue) and `scripts/learning/session_words.gd`.

- **Title specific to the game**, never "Minigame completed": `results.title_<activity id>`
  (`data/phrases.json` group `results`), else "Well done!", and one line of what the player did
  (`results.line_<activity id>`). The user's titles: Spot the Suspect *Case Closed!*, Stack & Pack
  *Delivery Complete!*, Library Helper *Books Sorted!*, Desk Dash *Lesson Complete!*, Radar Patrol
  *Skies Cleared!* (a pastime with no target: not shown today), a pizza game *Orders Delivered!*
  (no such game). Approved 22 Nov 2026: Grocery Run *Shopping Done!*, Who's Who? *Family
  Matched!*, Flight Finder *Flights Found!*, On the Menu *Orders Received!*, Feel the Clues *Clues
  Found!*, Mystery Doors *Treasure Found!*, Next, Please! *Customers Served!*.
- **Vocabulary progress**, from the practice tracker: the session's words are **new** (their first
  record ever in the learned language: a first meaningful encounter) or **practiced** (recorded
  before); **struggled** = a wrong answer or a translation shown this session. Stat bubbles show
  the counts (a zero is left out). At most **4** words are listed, new first, struggled before the
  rest; **See all** shows every word as small chips. **Known** (since 25 Nov 2026, decision D9):
  words whose word-memory stability crossed the learned threshold on this session's answers
  (`WordMemory.is_known()`, `session_words.gd` `"known"`; a word that drops back below is taken
  off) get a *Words you now know* bubble and a daisy *Known* tag on their row, and are listed after
  the new and struggled words. Still no scores ([view](../evidence/known-words-20261125/results-known-laptop.png)).
- **No new words** (a replay): the card becomes *Great Practice!* "You practiced 12 familiar
  words!" with one *Vocabulary practice* bubble, never "0 new words".
- **Rewards**: a town mission done by this game (`missions.gd`, the user's "quests") shows as a
  *Quest complete* bubble, *Quest updated!* with the mission's text, and its XP. Since 1 Dec 2026
  the design is decided but not built: pocket money will show as `coins`
  ([rewards](ACHIEVEMENTS.md#rewards-pocket-money-decided-1-dec-2026-not-built)). The card takes them when they exist:
  `rewards` = `[{"kind": "quest", "text"}, {"kind": "xp", "amount"}, {"kind": "coins", "amount"}, {"kind": "stars", "amount"}]`.
- A game that recorded no words (e.g. started from the picker, which pauses the practice tracker)
  shows no word stats or list, only the accomplishment and any reward.
- **Buttons**: *Continue exploring* (green) and *Play again* (blue): the same game again, as Yes on
  its greeting (the host's `launch()`).
- Word pictures: an optional `picture` callable (word key → Texture2D); without one (every game
  so far) each word row shows its town object's picture when it has one
  ([word pictures](ARCHITECTURE_REVIEW_PART1.md#word-pictures), 23 Nov 2026).

**When it shows (every game, no session code):** `scripts/learning/results_flow.gd`
(`main.results_flow`) follows the activity board. A game starting (any route) starts
`SessionWords`; a game ending with `completed` (`activity_board.gd`: all its rounds played, or the
game called `Board.complete(id)`) queues the card, which shows once the game has let go: no
dialogue box (the NPC's thanks closed), no locking panel, no close-up, then 0.6 s. A game ended
early (walked away, "later", quit, a language change) and pastimes show nothing. A new game must
only end `completed` (rounds via `add_success()`, or `Board.complete()` when its end is not a
count) and add `results.title_<id>` / `results.line_<id>`.

Since 21 Nov 2026 "completed" also covers games with no round target (Grocery Run plays one
order), and Library Helper (a cart of 3-6 books) and Desk Dash (its final question) call
`Board.complete()`; before, these three never completed, so their town missions could not be done
either. A pastime with no target completes only when it says so with `Board.complete()`: Wire It
Up! at a repaired box, and since 22 Dec 2026 Mahjong Club after a hand and Radar Patrol at a game
over (their two achievements could not be earned before). It still shows no card.

**Play again inside a session (22 Dec 2026).** Mystery Doors and Desk Dash offer Play again while
their session is still running, so the board saw no end and the finished game was lost or mixed
with the next. Such a game calls `Board.restart(id)` first: a finished game is reported at once
(`ended`, then `started`), so its stars, level and mission count even if the player leaves the
next one early. Then read the level's settings (the finished game may have opened the next
level) and call `begin()`. The first game's results card is skipped, as the player is already
playing again; its stars show on the small star card.

Fits a landscape phone (two columns, no scrolling; checked at 844 × 390). Check:
`docs/evidence/results-screen-20261121/verify.gd` (`results_screen`); renders `results-laptop`,
`results-see-all`, `results-practice`, `results-quest` (Spot the Suspect with its mission),
`results-phone` in the same folder; known words: `docs/evidence/known-words-20261125/verify.gd`
(journal and results card at 1280 × 800 and 844 × 390).

**Stars and level on the same card (22 Dec 2026, user: one card at the end of a game).** A game with
levels adds one row under the title: its stars, the level played and what comes next ("Level up!
Level 2 unlocked", "Top level!" or "Get 3 stars for level 2"). `results_flow.gd` takes them from
`game_progress.gd` `recorded` as a `stars` reward. With stars on the card a finished mission has only
its "Quest updated!" line (no extra bubble), and a phone shows three word rows instead of four when
the card would not fit. The small star card (`star_card.gd`) is left for the two endings without a
results card: Wire It Up! (a pastime) and a game played again without leaving.

## Progression

Levels and stars for the minigames (user approval, 18 Nov 2026). The player-facing design, the
star rule and each game's level ladder are owned by the [game guide](../game/minigames.md#how-games-get-harder);
this section is the code. Built for Grocery Run (and Pay Up! until it was retired into Grocery
Run's checkout on 21 Nov 2026) and Feeding Time! (24 Nov), and on 25 Nov 2026 (LEARN-06, decision
D11 "all designed levels") for every other game whose learning card has a ladder, Wire It Up! included.
Next, Please! got its levels on 15 Dec 2026 (a proposed ladder, to confirm on its learning card). Mahjong Club and Radar Patrol have no levels.

**Data.** `data/activities.json`, per game:
- `"levels"`: a list of settings dictionaries, level 1 first. The keys belong to the game:
  Grocery Run's are its `data/shops.json` order rules, merged over the store's (`unique_items`,
  `quantity_each`, `order_words`, where `[]` means every product sold in the store, and since
  21 Nov 2026 `order_tiers` n, the products of the store's first n price tiers; `retries` is gone).
  Pay Up! read `max_cents` and `step` until it was retired. An empty `{}`
  is the game as it is in the data.
- The other games' keys (25 Nov 2026; what each level holds is on the game's learning card):

  | Game (id) | Keys | Read in |
  | --- | --- | --- |
  | Who's Who? (`family_dr_li`) | `questions` (the session's count), `kinds` (weights replacing `family_game.json`'s) | `family_session.gd` `open_game()`, `family_questions.gd` `pick_kind()` |
  | Flight Finder (`flight_bruno`) | `kinds`, `days` [first, last] (day and clock questions), `near_miss` (false: rule 3 off), `target_rows`, `min_decoys`, `named_chance` (0: no country, the verb decides) | `flight_questions.gd` `level` |
  | Stack & Pack (`warehouse_ramon`) | `positions` (task kinds), `hints_after_miss` | `warehouse_session.gd` `level`, `warehouse_tasks.gd` `positions`, `place_limit()` |
  | On the Menu (`restaurant_twinkle`) | `courses` [min, max], `difficulty` (merged over `restaurant_game.json`'s) | `restaurant_session.gd` `open_game()` |
  | Spot the Suspect / Feel the Clues (`lineup_rocco`, `evidence_mimi`) | `suspects`, `clue_count`, `negation` / `objects_on_table`, `rounds` (merged over `detective_game.json`) | `detective_clues.gd` `set_level()`; three clues use `police.lineup_three` |
  | Desk Dash (`grammar_lana`) | `seconds`, `bank_level` (since 15 Dec 2026 a class draws only the bank questions of that `level`; it was `min_level`, harder questions first) | `grammar_session.gd` `_begin_questions()`, `grammar_questions.gd` `pick()` |
  | Next, Please! (`teller_bank`, 15 Dec 2026) | `stages` (the amount stages of the in-session ramp, in order: `hundreds`, `fifties`, `mixed`; the ramp stops at the last one listed), `max_dollars` (over `bank_teller.json`'s), `short`, `change`, `impostor` (false: no such customer); `{}` is the whole game | `teller_session.gd` `_plan()`, `stage_of()`, `_new_customer()` |
  | Mystery Doors (`mystery_luna`) | `doors`, `kinds` (clue kinds in order), `colors` | `mystery_session.gd` `make_rounds()` |
  | Library Helper (`library_rosa`) | `books` [min, max], `plain_spines` | `library_session.gd` `_fill_cart()` (a cart of another level is refilled at the start) |
  | Wire It Up! (`electrical_box`) | `wires` | `electrical_box_session.gd` `open_box()` |

  A level's round count goes to `Board.begin(id, level_rounds)`: it replaces the data's
  `progress` (and is the stars' `needed`) unless the picker chose another number. A pastime with
  no target counts as completed only through `Board.complete(id)` (Wire It Up!'s repaired box).
  Every one of these games calls `add_miss()` once per round that went wrong; Mystery Doors also
  calls `complete()` after its last door since 25 Nov, so a game with misses scores too.
- `"fixed_rounds"` (optional, 22 Dec 2026): `true` for a game that always plays the same number of
  rounds, so a miss adds no extra one: Stack & Pack, Spot the Suspect, Feel the Clues, Desk Dash,
  Mystery Doors, Library Helper and Feeding Time!. It chooses how the share is worked out (below).
- `"stars_at"` (optional, default `[1.0, 0.6]`): the share of rounds right first time for ★★★ and ★★.
  Grocery Run uses `[1.0, 0.5]` so one retry is ★★.

A game without `"levels"` has no progression and nothing changes for it.

**API** (`scripts/learning/game_progress.gd`, `GameProgress.shared()`):

| Call | Use |
| --- | --- |
| `params(id)` | the current level's settings, read when a session starts (`{}` without levels) |
| `level(id)`, `unlocked(id)`, `count(id)`, `has_levels(id)`, `best(id, level)` | for UI |
| `set_level(id, n)` | the picker's stepper (capped at `unlocked`) |
| `recorded(id, result)` signal | a scored session: `stars`, `level`, `best`, `level_up`, `new_level`, `count` |
| `record(id, needed, misses, custom)` | scores a session by hand (checks); the game never calls it |

A game itself only calls `params()` and, once per round that went wrong (or per retry),
`Board.shared().add_miss(id)`. Scoring is automatic: the activity board's `ended(id, summary)`
now carries `misses`, `needed` (the rounds the session needed when `begin()` ran, at least 1) and
`custom` (the picker changed the rounds). A session with at least `needed` rounds done scores
its share against `stars_at`; ★★★ at the highest unlocked level unlocks the next and
makes it current, except for `custom` sessions. Unfinished sessions record nothing. The share is:
- `needed / (needed + misses)` where a missed round is replaced by another (Who's Who?, Flight
  Finder, On the Menu, Next, Please!, and Grocery Run's one order);
- `(needed - misses) / needed` with `"fixed_rounds"` (22 Dec 2026; until then these games used the
  first sum, so 3 wrong of 5 was still ★★). Mistakes that still give ★★: 1 of 3, 1 of 4, 2 of 5,
  2 of 6, 3 of 8. Stars saved before stay as they are.

**Shown in:** the picker (tile pill and stars, Level stepper), the greeting (`minigame_host.gd`
`offer()` calls `show_level()`; a game with no greeting calls `host.show_level()` on its first
line, as the cashier does), and the results card after each scored session (without one, the small
star card at the top centre: `scripts/ui/star_card.gd`, 4.5 s or a tap). Text: the `progress`
group and `launcher.level` in `data/phrases.json` (native language). Stars are `BonStyle.stars()`
(`star_on` / `star_off` SVGs).

**Save:** `game_progress.json` per profile (`save_store.gd` `PROFILE_FILES`; reset with the other
singletons on a profile switch), keyed by learned language then activity id:
`{"es": {"shop_supermarket": {"level", "unlocked", "best": {"1": 3}, "plays"}}}` (an old
`cashier_supermarket` record from Pay Up! stays in the file, unused). Saves without
the file start at level 1; nothing to migrate.

**Check:** `docs/evidence/minigame-progression-20261118/verify.gd` (`minigame_progression`, full suite;
since 25 Nov also every LEARN-06 game's levels, Stack & Pack's plans in `warehouse_game`).
With graphics it saves `picker.png`, `greeting.png` and `star-card.png` there.

**Rolling it out to another game:** add its `"levels"` from its learning card, read `params()` in
its session's start, call `add_miss()` where a round goes wrong (the restaurant, police and
warehouse games count a round "when done", so they need it most), add checks to the progression
check, and mark the card's Progression row as built.
