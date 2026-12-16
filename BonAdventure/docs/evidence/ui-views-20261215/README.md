# Current views of the in-game screens (15 Dec 2026)

The game guide's journal and in-game-screens views dated from 25 Nov 2026 (before the library
moved into the school, the closed doors and the larger dialogue box). `capture.gd` takes them
again at 1280 x 800 (laptop) and 844 x 390 (landscape phone, touch controls on); its header has
the two commands. English player learning Spanish, seven words found. The older folders
([ui-scale-20261125](../ui-scale-20261125/README.md),
[journal-sticker-book-20261125](../journal-sticker-book-20261125/)) are kept as they were.

| View | Laptop | Phone |
| --- | --- | --- |
| HUD in the town (front yard) | [hud-town](hud-town-1280x800.jpg) | [hud-town](hud-town-844x390.jpg) |
| HUD inside a building (the library in the school) | [hud-indoors](hud-indoors-1280x800.jpg) | [hud-indoors](hud-indoors-844x390.jpg) |
| Conversation (Rosa's offer) | [conversation](conversation-1280x800.jpg) | [conversation](conversation-844x390.jpg) |
| Conversation, EN held | [conversation-en](conversation-en-1280x800.jpg) | [conversation-en](conversation-en-844x390.jpg) |
| Word card | [word-card](word-card-1280x800.jpg) | [word-card](word-card-844x390.jpg) |
| Journal: contents | [journal-contents](journal-contents-1280x800.jpg) | [journal-contents](journal-contents-844x390.jpg) |
| Journal: a chapter spread (first sticker flipped) | [journal-chapter](journal-chapter-1280x800.jpg) | [journal-chapter](journal-chapter-844x390.jpg) |
| Journal: a word page | [journal-word-page](journal-word-page-1280x800.jpg) | [journal-word-page](journal-word-page-844x390.jpg) |
| Journal: search | [journal-search](journal-search-1280x800.jpg) | [journal-search](journal-search-844x390.jpg) |
| Settings | [settings](settings-1280x800.jpg) | [settings](settings-844x390.jpg) |
| Map | [map](map-1280x800.jpg) | [map](map-844x390.jpg) |
| Passport | [passport](passport-1280x800.jpg) | [passport](passport-844x390.jpg) |
| Game picker | [game-picker](game-picker-1280x800.jpg) | [game-picker](game-picker-844x390.jpg) |
| Results card | [results](results-1280x800.jpg) | [results](results-844x390.jpg) |

The phone views are a desktop window of 844 x 390 px. A real phone draws the HUD and the panels
that keep their own scale formula 2.5 % smaller than this (see
[UI_STYLE.md](../../guides/UI_STYLE.md#window-scale)); the dialogue box is the same.

## Seen while capturing (not fixed)

Phone (844 x 390):

1. **Place line** top left ("Library | 7 words found", "Front yard | ..."): about 8 px, not
   readable; it also shows through above the journal. The place named was right in both spots.
2. **Settings**: the card is taller than the screen, its title touches the top edge and the day
   clock sits on the first row, hiding part of "Show everything in my language"; check boxes
   and the ✕ are about 24 px.
3. **Passport**: the day clock covers the first tab (Missions); mission descriptions are about
   9 px; a quest toast is cut off behind the card's right edge.
4. **Game picker**: the bottom row (rounds, level, Go there, Play) runs off the bottom of the
   screen, and the game's description is cut ("Food, products a...").
5. **Journal contents**: a two-line place name runs into its count ("Electronics Store" over
   "0 of 24", "Pizza and Burger" over "0 of 7"). **Word page**: the "Found in" chips are cut at
   the bottom (the page scrolls), text about 12 px.
6. **Word card**: the Passport button's name tag and the card's ★ overlap at the card's top
   right corner; "Tap anywhere to close" and the category line are about 8 px.
7. **Map**: place names overlap in the north (Library, School, Hospital, Airport, Control Tower)
   and the "you are here" marker covers "Library"; the hint under the title is about 9 px.
8. **Results card**: the native words under each word are about 9 px; the card touches the top
   of the screen.
9. **Conversation**: with a three-line line or with EN held the box covers the speaker's face
   (the talk camera frames the face 34 % down the screen).

Both sizes:

10. **Journal stickers**: the pictures are small renders scaled up; edges are pixelated at
    1280 x 800 (banana, cheese, cake).
11. **Results card**: the sample shows "Quest updated!" twice (a toast line and a reward row).
12. **Passport, laptop**: the quest toast ("...wn map +5 XP") shows cut off beside the card, and
    the HUD buttons stay half visible behind it.
13. **Run button** shows on the laptop HUD beside no other touch control.
