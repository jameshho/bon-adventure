# Playing the game

[← Game guide](README.md)

How a player starts, learns, moves and gets around. The full key list is in the
[project README](../../README.md#controls-and-learning); details for developers are linked from
each section.

## Starting up

<img src="../evidence/character-cutouts-20261123/avatar.png" width="480" alt="Pick your character: eight plush tiles on a mint card">

*Screenshot 23 Nov (character grid; [large window](../evidence/character-cutouts-20261123/avatar_large.png)); also [title page](../evidence/ui-style-20261118/splash.png),
[saved players](../evidence/character-cutouts-20261123/profiles.png),
[languages](../evidence/ui-style-20261118/languages.png),
[loading](../evidence/ui-style-20261118/loading.png) and
[dialogue box](../evidence/ui-views-20261215/conversation-1280x800.jpg) (15 Dec; [phone](../evidence/ui-views-20261215/conversation-844x390.jpg)).*

A title screen with the **Bon Adventure: Little Town of Words** logo (16 Nov; it replaced
the text title) and Play, then a character screen with up to three profiles, each
with its own avatar (one of the house plushes) and its own saves. A new profile picks the
language it speaks and the one it wants to learn, then the town loads. Each profile remembers
where the player was (14 Nov) and since 25 Nov comes back at the same spot, inside a building
too (else at its entrance or on clear ground nearby); with no usable place it starts outside the
home (the supermarket until 25 Nov). **Save** in Settings keeps the spot at once ("Saved! You'll
start here next time."). Since 18 Nov the screens follow the user's mockups ([UI art style](../guides/UI_STYLE.md)):
a saved player is picked (green, check mark) and played with Next; the character grid shows eight
plushes (not Sunny), whose headshots are cut from the mockup since 23 Nov (the 22 Nov vtracer traces looked pixelated); the language page has round flags and **Just explore!**, which starts the new
player with "Show everything in my language" on. Since 24 Nov the "I want to learn" row is greyed
out while Just explore! is ticked; tapping one of its languages turns exploring off
([screenshot](../evidence/explore-greyed-20261124/languages_explore.png)).
[Project README](../../README.md) (startup flow) ·
[recorded checks](../guides/FINAL_VERIFICATION.md) (search `app_flow`). There is no separate startup guide yet.

## Welcome tutorial

<img src="../evidence/tutorial-review2-20261121/party-talk-leo.png" width="480" alt="BonBon, Sunny and Leo seated round the picnic blanket after the welcome tutorial">

*Screenshot 21 Nov (after the tour the friends stay at the picnic to chat).*

"Welcome to Bon Adventure" runs once for a new profile. Since 23 Dec it has four parts:

1. **Move around**: get up, look around and walk to the living room.
2. **Talk and use things**: find the two friends.
3. **Buy something**: buy fruit at the supermarket.
4. **Learn a word**: find a new word and see it in your journal.

A small list shows the parts, with a tick on the finished ones. It comes after each part: keep going,
or stop for now and play freely. Next time the game opens it asks whether to go on; Settings has the
same button. The "Part 1 of 4" button beside Skip opens the list too
([views and checks](../evidence/tutorial-parts-20261223/README.md)).

The tour can be skipped, and replayed from Settings. Since 25 Nov Skip asks first: Stay (green, left) carries
on where it was, Skip (coral, right) ends it
([views](../evidence/tutorial-progress-20261125/README.md)). No minigame offers appear while it runs. Since 16 Nov
the rest of the town loads behind the title card after the house tour (with a progress bar), so
the house tour itself no longer stutters. Since 17 Nov the tour also starts behind the loading screen: the characters,
rooms and close-ups of the house tour are drawn there first, so the first lines in the house no
longer freeze on the web, and the loading bar moves with the real work all the way to the end.
Since 17 Nov it follows the user's script "Little Town of Words": lines move on by themselves
(a click or tap skips), a strip at the top says what to do, the controls unlock one at a time,
the two friends can be found in either order (drag the shower curtain open; ask BonBon for
hints), the shopping list is paid in $1 bills and quarters,
the statue card reads "statue of George Washington", and the tour ends with a picnic in the park
(placeholder lines). The journal's book button is cuter, with a clearer J. Since the user's review of
17 Nov: BonBon is shown close up while she talks; "Ready for an adventure?" waits for "Yes!" and
each friend's hello for "Hi! Nice to meet you!"; the view and walking steps wait for a real drag
and a longer walk; the shower curtain opens with E; only doors and BonBon can be used, and other
buildings' doors say it is not the right place; the EN button (hold it to read any line in your
language, now the only language toggle) and the journal button appear and pulse when they are
introduced, and the ▶ games button and the Run button stay hidden; the tour starts at noon and BonBon walks at your
speed; the town card can be skipped only once the whole town is loaded, so the market and park
parts no longer stutter. Since the second review of 17 Nov: in the house only the door where
Leo hides opens (the others stay shut and the guide says her friends wouldn't hide there); the
guide is shown close up when the friends are found and for "There's so much more...", and Sunny
for "we need some food first"; a player who picked BonBon is guided by another character; no
house character sits on the couch or naps on a bed during the tour; the friends no longer box
you in at the supermarket; the list is just 1 apple and 2 bananas; and a replay starts with
the house doors shut. Since 18 Nov (user's polish list): tighter timings ("have a look around"
1.8 s, a bigger drag then 2 s to look, a 10 m walk then 1 s, shorter "meet my friends" lines),
the front door opens by itself after "There's so much more...", the dialogue box has no ✕, the
clock is hidden and the Skip button steps aside while a strip shows, BonBon's short remarks go
after 2 s ("not on our shopping list" 1.5 s), the camera cuts straight from one face to the
next, the friends wait behind you at the supermarket without walking, the clerk and cashier are
named in your language and the cashier's price shows no digits (hold EN if unsure), "Let's go
pay!" is one line, the basket has no gaps and its handles vanish when you inspect it, and
walking out of the store anywhere ends the shop. Since 20 Nov (user's review; not yet checked in
the game): 1 s after the drag and 0.5 s after the walk; BonBon says "join me in the living room"
close up, pauses, then walks there a little slower; one line "Let's go outside! There's so much
more I want to show you!"; close-ups are closer and lower and the dialogue box has no tail; at
the market the friend's "Let's pick up some fruit for our picnic!" leads straight to the clerk,
and walking up to the fruit table zooms in on the apple with "Click on the apple to put it in
your basket!" until you pick something. Since 21 Nov: the camera pans between speakers, the
clerk stays in one close-up, your character no longer blocks a friend's close-up, a right item
hops with gold sparks (as in the library game), and a pointer shows on the apple if you don't
click it. Long sleeves now fit every plush's arm (the pig's paw showed through). Second review of 21 Nov (checked from the
market on, [views](../evidence/tutorial-review2-20261121/README.md)): the fruit costs $1.25 (the
produce price tag too); the cashier asks close up with the shopping list hidden, then
BonBon says "Let's meet outside!" close up; outside only "Everyone ready? Let's go to the park!"
and Leo's "Yay! Picnic time!"; the camera pans from Sunny to BonBon at the statue and between
every picnic line; BonBon names the statue 0.2 s after its card closes; one journal line; the
last line is "The whole town is now yours to explore. Have fun!"; after each camera pan the
box shows a moment later; and after a tour played to the
end, BonBon, Sunny and Leo stay seated round the picnic blanket (now 2.5 times bigger), each with a few friendly lines
when you talk to them (until you reload or replay).
[Tutorial guide](../guides/ARCHITECTURE_REVIEW_PART1.md#welcome-tutorial)

## Languages

Three languages: **English**, **Spanish** and **Chinese (Hong Kong)**. A player has a native
language and a language being learned, chosen for each profile and changeable in Settings.
Chinese shows pinyin under the text.
- **Native mode** (Settings checkbox) shows everything in the player's own language.
- **Hold L** (or hold the language badge, top right) to see signs, building names, posters and
  the open word card in the native language for a moment. The word card has no button of its
  own for this (21 Nov).
- Holding the same badge also shows every dialogue box and minigame card in the native language
  (one language button for the whole game since 23 Nov; no panel has its own EN bubble).
- **Dialogue box** (15 Dec): a character's line is large enough to read on a phone (20 px there;
  it was under 16), and while the badge is held its translation appears under it in the **same
  size**, after a small EN / ES / 中 tag
  ([laptop](../evidence/ui-views-20261215/conversation-en-1280x800.jpg),
  [phone](../evidence/ui-views-20261215/conversation-en-844x390.jpg)). The box grows with the
  text; a line too long to show with its translation shows the translation alone while the
  badge is held, and a very long line turns pages (◀ ▶). A line that closes by itself waits
  while the badge is held. [Sizes](../guides/UI_STYLE.md#dialogue-box-sizes)

[Languages and words](../guides/ARCHITECTURE_REVIEW_PART1.md#vocabulary-data-procedure)

## Studying words and the journal

<img src="../evidence/ui-views-20261215/journal-chapter-1280x800.jpg" width="480" alt="Journal sticker album, the Supermarket chapter">

*Screenshot 15 Dec; also [contents](../evidence/ui-views-20261215/journal-contents-1280x800.jpg),
[word page](../evidence/ui-views-20261215/journal-word-page-1280x800.jpg),
[search](../evidence/ui-views-20261215/journal-search-1280x800.jpg),
[word card](../evidence/ui-views-20261215/word-card-1280x800.jpg) and the same on a
[phone](../evidence/ui-views-20261215/README.md).*

**Lessons (22 Dec 2026):** a button on the journal's first page, and in the games list, opens six short
lessons: one small idea with three examples, then easy questions ([Lessons](../guides/LESSONS.md)).

Click or tap almost any object to see a **word card** with the word in both languages; that
counts as studying it (also while walking or jumping, since 23 Nov). A word answers from up to
12 m away (since 16 Dec; was 8 m), a room door from 6 m; walls still block the click. A word on a **poster**
(school, airport, restaurants, warehouse, police, Mystery House) or a menu board opens a
**close-up of the whole poster** instead (24 Nov): tap a word on it for its card, tap beside it,
the ✕, Esc or E to go back ([view](../evidence/poster-closeup-20261124/restaurant-menu-board-closeup.png)). Some objects can be **picked up** (books, baskets) and inspected in
BonBon's hand. The **journal** (J, or the book button top right) is a **sticker album** since
25 Nov: a contents page of places (each with "12 of 28" found and a bar, plus Around town for
words found everywhere and the ★ Pocket of saved words) and, per place, spreads of 8 stickers.
A found word shows its picture and foreign word (tap: the native word; tap again: its page with
the speaker, ★, the places it is in and Details with the right and wrong answers from the
minigames); a word not found yet is a plain "?" slot (silhouettes removed 16 Dec 2026). A word counts as found when
its card is opened or when you first answer it in a minigame. ← → turn the pages. The header counts
"N of 758 words found" (words no player can find are left out) and has a search that never gives
away a word not found ([views](../evidence/ui-views-20261215/README.md); 25 Nov set: [first views](../evidence/journal-sticker-book-20261125/)). Since 23 Nov each
noun has a picture of its object (also on the results card after a game,
[results](../evidence/word-pictures-20261123/results.png)); the word card in town stays text only.
Since 22 Dec 15 fruits show the supermarket's round fruit
([before and after](../evidence/soft-furniture-20261222/journal.jpg), not yet reviewed).
Since 24 Nov a **speaker** on the word card and the journal's word page says the word in the
language you are learning.
Since 25 Nov a word you **know** (the [word memory](minigames.md#which-words-come-up) remembers it
well) has a small **daisy** on its sticker and its page says "You know this word".
Still to come: drawn icons, growth stages, a review round and a
Topics tab ([design](../guides/JOURNAL.md)).
[Journal](../guides/JOURNAL.md) ·
[word pictures](../guides/ARCHITECTURE_REVIEW_PART1.md#word-pictures) ·
[holding things](../guides/HAND_HOLD.md)

## Moving and controls

- **Laptop:** WASD to walk, Space to jump, Shift or the Run button to run, E to use things
  (doors, seats, vehicles, toilets, faucets), drag or right-mouse to look around, wheel to zoom,
  Esc for Settings or to close the top window; during Library Helper, Grocery Run or Feeding
  Time! Esc asks whether to stop the game instead (25 Nov); F9 during a game asks the same
  instead of opening the game picker (25 Nov). F1 shows every key. A door that would close on
  you swings open again (25 Nov).
- **Controls guide** (F1, or **Controls** in Settings; 25 Nov): grouped cards of every key, or,
  on a touch device, of the on-screen controls (joystick, Jump, E, Run, the HUD buttons and the
  gestures); the **Keyboard** / **Touch** tabs switch. It scales with the window and never
  scrolls: what does not fit goes on pages turned with the arrows or a swipe (one page on a
  laptop, three on a landscape phone).
  [Renders](../evidence/f1-guide-20261125/README.md)
- **Camera follows me** (on by default since 14 Nov): walking sideways slowly turns the view,
  so one hand can steer.
- **Climb** ladders with W and S (or the stick toward / away from the wall); at the top of a
  ladder, walk into the hatch or hold S to climb down; **sit** on chairs, sofas and swings; swivel chairs turn with
  A and D. Jump (Space or the touch Jump button) stands you up from a seat, swing or see-saw
  (25 Nov). If something blocks the space beside a seat or vehicle, you still get out: at the
  nearest clear spot, or (with no room at all) back outside the building, which ends a game
  in progress (25 Nov).
  Since 16 Dec almost every chair and bench in town can be sat on (restaurant, taquería and bakery chairs,
  school canteen and wall benches, police chairs and cell bench, the organ bench, sports benches;
  [town pass](../evidence/town-pass-a-20261216/NOTES.md)). Stools, pews, beds and the furniture
  showroom's ottomans are not, yet: a seat loses its word in the journal.

[All controls](../../README.md#controls-and-learning)

## Touch and the web app

<img src="../evidence/touch-controls-20261112/touch.png" width="480" alt="Touch controls">

*Screenshot 12 Nov; button layout changed 14 Nov. Current phone views (15 Dec):
[in the town](../evidence/ui-views-20261215/hud-town-844x390.jpg),
[inside the library](../evidence/ui-views-20261215/hud-indoors-844x390.jpg).*

The game also runs as an installable web app in landscape on phones and tablets. A big
joystick stands in one fixed spot bottom left (24 Dec; it used to follow the thumb), and in a car it is a
steering wheel that keeps going forward until you clearly pull back; buttons on the right jump, use (E) and run; drag
to look, pinch to zoom, tap to use; a tap on something too far away says "Walk closer", and the
HUD buttons show their names once you touch the screen (25 Nov, [view](../evidence/touch-fixes-20261125/README.md)).
Since 24 Dec one **Menu** button holds passport, map, games, journal and settings there ([view](../evidence/phone-menu-20261224/menu-before-after.jpg)). A phone held upright shows the landscape game turned 90°.
New builds load automatically (15 Nov). There is one graphics setting for every device since
23 Nov: the phone-friendly look (no sun shadows, a fogged 130 m view that reaches up to 330 m
when flying high). On the web, a returning player's town
starts with the buildings near where they come back, and the others appear in the fog as they come
within about 150 m (further when flying high); a game in the ▶ picker whose building is not there yet builds it first
(17 Nov, not yet tried on a phone:
[nearby loading](../guides/performance/README.md#built--17-november-2026)). Since 26 Nov buildings
more than about 220 m away are freed again (they come back as built: doors shut, carts and
characters at their places), and far plush characters drop their meshes until you come near
([freeing far buildings](../guides/performance/README.md#built--26-november-2026-freeing-far-buildings-and-far-plush-meshes)).
If a phone's browser closes the page itself (usually low memory; the game went back to the
title screen), the game now comes straight back to the same spot when reopened within 5 minutes
(25 Nov; tried in a desktop browser, not yet on a phone). The `?perf=1` readout counts these
restarts and shows the page's memory.
Since 14 Dec the clothing store, hospital, Alta Cocina, Mystery House, airport terminal, control
tower and school have shut doors: on the web their insides
load behind a loading screen when you go in, and their outsides are always there
([closed-door buildings](../guides/MODULAR_TOWN.md#closed-door-buildings--14-december-2026); the
first two felt better on the user's phone, the others are not yet tried there).
[Web app](../../README.md#web-app-pwa)

## Finding places

<img src="../evidence/wayfinding-20261118/map_picked.png" width="480" alt="Town map with the library picked">

*Screenshot 18 Nov; also [guide arrow](../evidence/wayfinding-20261118/guide.png),
[picker](../evidence/wayfinding-20261118/picker_go.png) and [phone](../evidence/wayfinding-20261118/map_phone.png).
Current (24 Dec, right-hand side): [map](../evidence/map-and-screens-20261223/map-before-after.jpg),
[game picker](../evidence/map-and-screens-20261223/picker-before-after.jpg).*

**M** or the map button (top right, left of ▶) opens a picture of the whole town, north up, with
every building's name and a coral "you are here" dot showing where you look. Tap a place: its
minigames are listed (tap one to be guided to that game) and **Go there** closes the map and shows
a small arrow card in the top left that points the way, with the metres left; it clears itself
when you arrive or with its ✕. The ▶ game picker has **Go there** next to Play, to walk to a game
instead of jumping to it. The picture is made once by a tool, not drawn live, so it costs nothing
while closed (18 Nov; [how it works](../guides/MINIGAMES.md#town-map-and-guide-arrow)).

## Passport: missions, stamps and achievements

<img src="../evidence/passport-missions-20261121/missions-one-done.png" width="480" alt="Passport missions page with one mission done">

*Screenshot 21 Nov; also [stamps](../evidence/stamps-page-20261122/stamps-1280x800.png) (22 Nov),
[exploration](../evidence/passport-missions-20261121/exploration.png),
[diary](../evidence/passport-missions-20261121/exploration-diary.png) and
[map stars](../evidence/passport-missions-20261121/map-mission-stars.png).
Current (15 Dec): [missions](../evidence/ui-views-20261215/passport-1280x800.jpg),
[on a phone](../evidence/ui-views-20261215/passport-844x390.jpg).*

The Passport button (top right, left of the map) opens three pages. **Missions**: three small jobs,
each a minigame asked for by its character ("Help Rosa return the missing books!") with its XP and
**Go there** (the guide arrow); a new player gets Grocery Run, Who's Who? and
Mystery Doors, each on its easiest level (since 23 Dec). A
finished one turns grey and a new mission comes 10 minutes later. Active missions have a gold star on
the town map. Missions are optional and each rewards on its own. **Town stamps**: floating gold coins
hidden in 18 buildings ([where](../guides/ACHIEVEMENTS.md#where-the-coins-are)): some need a little
work, like opening the bank's safe, finding the supermarket's storage room or climbing the ladder up the
chapel's bell tower, where the bell rings when used ([picture](../evidence/stamp-places-20261121/chapel-belfry.png)). **Exploration**: every activity, minigame and mission
with a tick when done, plus a diary of the latest ones (21 Nov;
[how it works](../guides/ACHIEVEMENTS.md)).

## Getting around

<img src="../evidence/vehicle-boarding-20261029/5-driven-out.png" width="480" alt="Driving a car">

*Screenshot 29 Oct.*

- **Cars and trucks:** walk up and press E to open the door and get in; W/S/A/D to drive,
  Space to brake, R to recover. Parked cars in most lots (seven cars; three lots are empty since 14 Dec); the police
  car and the warehouse box truck can be driven too. Since 21 Nov a held A/D keeps the car
  turning at any speed and the camera swings round behind it
  ([path steering](../guides/ZOO_VEHICLE_IMPLEMENTATION.md#path-steering-and-chase-camera--21-november-2026)).
- **Lights and sirens (21 Nov):** every car, truck, bus and bike has headlights (F or the
  Lights button; on by themselves when you get in at night). The police car, ambulance and
  fire truck also have a Siren button (Q): siren sound and flashing red and blue lights.
  [Vehicle lights](../guides/ZOO_VEHICLE_IMPLEMENTATION.md#headlights-siren-and-flashing-lights--21-november-2026) ·
  [night view](../evidence/vehicle-lights-20261121/night-red.png)
- **Scooter:** hop on and ride. [Scooter](../guides/ZOO_VEHICLE_IMPLEMENTATION.md#scooter-and-rider--9-november-2026)
- **Helicopter and plane:** one set of controls on every device (23 Nov): on-screen ▲ / ▼
  buttons (Space / Shift) go up and down, W/S faster and slower, A/D turn, let go and it flies
  level or hovers; on the runway W or ▲ takes off. The plane is a small, slow plane that flies
  steadily (rewritten 23 Nov). A Reset button returns either aircraft to its start.
  [Aircraft](../guides/aircraft.md#flying-controls)
- **Swan boats** on the pond and **swings** at the playground. The pond's fish swims under the
  water and the boats pass over it (23 Nov). [Evidence](../evidence/fish-under-water-20261123/boat_over_fish.png)

[Road vehicles](../guides/ZOO_VEHICLE_IMPLEMENTATION.md) ·
[helicopter](../guides/helicopter_inertia/README.md)

## Outfits

<img src="../evidence/fitting-room-20261109/picker.png" width="480" alt="Fitting room outfit picker">

*Screenshot 9 Nov; picker paged for touch 14 Nov.*

In the clothing store's fitting rooms BonBon tries on outfits (shopkeeper, police, doctor, waiter,
driver, teacher, gardener, pilot, businessman, chef) and keeps one.
[Fitting room](../guides/TOWN_DESIGN_BRIEF.md#fitting-room-outfit-picker--9-november-2026)

## Day and night

A day lasts 48 minutes (since 25 Nov; was 30), with sun, moon, sky, street lamps and indoor lights.
The clock at the top centre moves on every half hour, about once a minute, and can jump an hour
forward or back. Since 25 Nov the sun's light fades out indoors the
way the moon's does, so rooms look the same by day as at night, with a slightly warmer fill.
Since 25 Nov shop windows reflect the sky of the hour: warmer in the morning, rose at dusk and
deep blue at night ([views](../evidence/bonbon-life-20261125/glass.png)).
[Day-night cycle](../guides/performance/README.md#day-night-cycle--9-november-2026)

**Winter evening, all year for now** (built 22-23 Dec 2026 for 24 to 30 December; 24 Dec 2026, user: it doesn't have to expire): the town is in a violet dusk all day,
with snow on roofs, hedges and lawns, warm windows, three fir trees, strings of lights and a little falling
snow. It starts and stops by the date of the device, at the next start of the game, and saves nothing. The clock
stays at 18:42 meanwhile (the usual changes of light every 15 minutes pause). Look at any time with `?festival=winter` in the web address; `?festival=none` gives the plain town. Dates:
`data/festivals.json`. [Pictures and cost](../evidence/winter-festival-20261222/README.md)

Since 24 Dec your character is Santa in the winter town: a red coat with white fur, a black belt and the hat. A
fitting room can change it (the hat stays on); the choice for winter is kept apart, so the outfit saved before
comes back when winter is off. The townspeople's hats are made but switched off for now (`NPCS` in `scripts/characters/santa_hat.gd`).
[Pictures](../evidence/santa-hats-20261224/README.md)

## Characters

The town's people are plush animals: BonBon the pig (the player), the house friends, shop staff in
outfits, and the minigame hosts. They blink and make small gestures. Clicking a house friend
shows its name. Since 25 Nov whoever you talk to turns to face you while their line shows, and
BonBon's steps keep pace with her speed (quicker when running, slower when creeping).
Since 25 Nov BonBon blinks too, every blink closes softly in three steps instead of snapping,
and her arms ease up and down when she jumps instead of jumping to a pose
([blink](../evidence/bonbon-life-20261125/blink.png), [jump before](../evidence/bonbon-life-20261125/jump-before.png) / [after](../evidence/bonbon-life-20261125/jump-after.png)).
[Plush characters](../guides/COMPONENTS.md#plush-characters)

## Sound

- **Music** (25 Nov 2026): a dreamy music-box lofi loop plays on the loading screen, then fades
  into a gentle lofi loop in the town. Each minigame plays the music of its mood while it runs,
  then the town music comes back: upbeat for quiz games (Desk Dash, Who's Who?, Flight Finder,
  Next, Please!, On the Menu), cozy jazz for errands (Grocery Run, Stack & Pack, Library Helper),
  sneaky for the mysteries (police games, Mystery Doors), calm for puzzles (Mahjong Club,
  Wire It Up!, Radar Patrol) and playful at the zoo (Feeding Time!). The music dips while a word
  is spoken. All are demo placeholders made for the game, until licensed or commissioned music
  replaces them. The Music slider in Settings sets their volume (0 mutes them).
  [Tracks](../guides/VOICE.md#background-music-25-nov-2026)
- **Record player** (25 Nov 2026): next to the TV in the home's living room. E (or a tap) zooms
  onto the turntable; pick any of the seven songs, skip with ◀ / ▶ or stop the record, then ✕.
  The picked song stays the town's music, also after games, until you change it (not kept
  after closing the game). The record spins and its label shows the song's colour.
  [View](../evidence/record-player-20261125/closeup.png),
  [component](../guides/COMPONENTS.md#record-player)
- **Spoken words:** the speaker button on the word card and in the journal says the word.
- **Effects:** toilets, faucets and the emergency vehicles' sirens. Since 25 Nov 2026 also:
  a sparkly chime when you collect a stamp coin; doors, each kind with its own open and close
  sound (wooden room doors, sliding doors, the police cell and lockers, the warehouse cabinet,
  the bank's safe and heavy vault, whose thud comes when it shuts, and the Pizza and Burger shop
  bell); a ding-dong from the chapel bell, heard across the square; and in Library Helper a
  marimba chime for the right shelf and two soft falling notes for a wrong one. Engines:
  cars and other road vehicles hum and rise in pitch as they speed up, trucks, buses and the
  fire truck have a deeper diesel, the helicopter's rotor winds up and down, and the plane has
  a propeller drone. Buttons: green ones (Yes, Play, Next) pop upwards, Back and "Not now" pop
  downwards, Delete and Leave crumple like paper, other buttons make a tiny pop and picking a
  tile, tab or choice a bell glint. Mahjong: the tiles clack, the calls are spoken in Cantonese
  and a tune plays when you win. Drawers,
  curtains, the garage, gates and vehicle doors are still silent. The Sound effects slider sets
  them. [Effects](../guides/VOICE.md#sound-effects-25-nov-2026)

[Sound and spoken words guide](../guides/VOICE.md)
