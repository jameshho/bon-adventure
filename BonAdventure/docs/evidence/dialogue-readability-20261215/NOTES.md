# Dialogue box readability on a phone (15 Dec 2026)

User: "review the convo component, they are too short rn, make sure words are clear and big
enough for phone screen. feel like the words, especially after pressing en, are too small. both
the original text and the translated text."

The component is `scripts/ui/shop_order_panel.gd` (one box for every character's line: the
welcome tutorial, minigame hosts through `minigame_host.gd`, townspeople chatter, the leave
question, the web update prompt). Rule: [UI_STYLE.md](../../guides/UI_STYLE.md#dialogue-box-sizes).

## What was wrong

1. **A phone drew everything at 0.49 x, not the 0.6 x the test window showed.** The web build
   draws at the screen's device pixels, so an 844 x 390 CSS px phone gives Godot a 2532 x 1170
   viewport. The box's floor (`clamp(height / 800, 0.6, 3)`) is in viewport pixels, so it never
   applied on a phone: the line came out 15.7 CSS px, not the 19 px of the project's 844 x 390
   evidence renders. Every `BonStyle.factor()` floor had the same gap.
2. **The translation was a smaller, paler caption**: 26 against 32 design px in `INK_SOFT`
   (contrast about 3.5 : 1 on cream), 12.7 CSS px on a phone. In the compact box (Grammar
   Classroom, Mystery Doors) it was 9 CSS px, and the line itself 11.3.
3. Pinyin was 10.7 CSS px, the speaker's name 11.7, the ✕ 25 x 25 CSS px and the answer buttons
   31 px high. Gaps between parts were fixed pixels (10 px = 3 CSS px on a phone).
4. The box grew without a limit: a long line with EN held ran off the top of the screen
   (`before/window-844x390_es_pages_en.png`, 125 % of the height).
5. A timed line kept counting while EN was held.

## What changed

- `BonStyle.factor()` floors are per CSS pixel (`BonStyle.density()`, the browser's
  devicePixelRatio on the web, 1 on the desktop). A phone now gets what a window of its CSS size
  gets. This reaches every screen that uses `BonStyle.factor()`: the start screens, loading
  screen and tutorial strip (floor 0.6) are 23 % larger on a phone, the HUD (floor 0.5) 2.5 %.
  Nothing changes in a desktop window.
- The dialogue box scales with `BonStyle.text_factor()`: never under 0.64 per CSS pixel, so the
  line is 20 CSS px on a phone. The translation is the same size and colour as the line, under a
  thin rule, marked with the language badge (EN / ES / 中). Pinyin 24 design px (was 22). The
  compact box uses the same floor (and the normal box's width where the floor applies).
- Buttons are never under 44 CSS px (`BonStyle.TOUCH_PX`); gaps, rims and the cart's box scale
  with the window.
- The box grows with its text up to 84 % of the screen height. Past that, holding EN shows the
  translation alone (badge, same size); if one language alone is still too tall, the line is
  split into pages at sentence ends (◀ / ▶ "1/2"; answer buttons on the last page). Nothing in
  the data needs pages today (`after/*_pages_*.png` use four lines joined).
- A timed line waits while EN is held; letting go leaves at least 6 s (as before).

## Sizes, before → after (CSS px)

`capture.gd` draws the box alone at each size, including the phones' real device pixels
(`phone-*`: 3 x and 2 x, saved scaled to CSS px). `window-844x390` is the old test: a desktop
window of that size. Lines: short = `chatter.friend_2`, long = `mystery.greeting` with its two
answers and level badge (the longest spoken line in Spanish, 138 letters), compact =
`mystery.intro` in the compact box. Every case, all three languages: [before](before/sizes.md),
[after](after/sizes.md).

| Screen | Line | State | Line font | Translation font | Box height (share of screen) | Smallest button |
| --- | --- | --- | --- | --- | --- | --- |
| Phone 844 x 390 (3 x) | short | original | 15.7 → 20.3 | - | 83 (21 %) → 103 (26 %) | 25 → 44 |
| Phone 844 x 390 (3 x) | short | EN held | 15.7 → 20.3 | 12.7 → 20.3 | 91 (23 %) → 144 (37 %) | 25 → 44 |
| Phone 844 x 390 (3 x) | long | original | 15.7 → 20.3 | - | 119 (31 %) → 208 (53 %) | 25 → 44 |
| Phone 844 x 390 (3 x) | long | EN held | 15.7 → 20.3 | 12.7 → 20.3 | 172 (44 %) → 316 (81 %) | 25 → 44 |
| Phone 844 x 390 (3 x) | compact | original | 11.3 → 20.3 | - | 71 (18 %) → 120 (31 %) | 25 → 44 |
| Phone 844 x 390 (3 x) | compact | EN held | 11.3 → 20.3 | 9.0 → 20.3 | 88 (23 %) → 189 (48 %) | 25 → 44 |
| Phone 667 x 375 (2 x) | short | original | 15.0 → 20.5 | - | 80 (22 %) → 103 (28 %) | 24 → 44 |
| Phone 667 x 375 (2 x) | short | EN held | 15.0 → 20.5 | 12.0 → 20.5 | 92 (25 %) → 146 (39 %) | 24 → 44 |
| Phone 667 x 375 (2 x) | long | original | 15.0 → 20.5 | - | 138 (37 %) → 236 (63 %) | 24 → 44 |
| Phone 667 x 375 (2 x) | long | EN held | 15.0 → 20.5 | 12.0 → 20.5 | 191 (51 %) → 248 (66 %), translation alone | 24 → 44 |
| Window 844 x 390 (1 x) | long | original | 19.0 → 20.0 | - | 183 (47 %) → 206 (53 %) | 32 → 44 |
| Window 844 x 390 (1 x) | long | EN held | 19.0 → 20.0 | 16.0 → 20.0 | 260 (67 %) → 315 (81 %) | 32 → 44 |
| Laptop 1280 x 800 | short | original | 32 → 32 | - | 172 (22 %) → 172 (22 %) | 52 → 52 |
| Laptop 1280 x 800 | short | EN held | 32 → 32 | 26 → 32 | 197 (25 %) → 214 (27 %) | 52 → 52 |
| Laptop 1280 x 800 | long | original | 32 → 32 | - | 292 (37 %) → 308 (39 %) | 52 → 52 |
| Laptop 1280 x 800 | long | EN held | 32 → 32 | 26 → 32 | 409 (51 %) → 490 (61 %) | 52 → 52 |
| Laptop 1280 x 800 | compact | EN held | 23 → 23 | 19 → 23 | 222 (28 %) → 238 (30 %) | 52 → 52 |

Learning Chinese: the line is the same size as above, pinyin 10.7 → 15.3 CSS px on the phone
(22 → 24 on the laptop). The longest Chinese line with pinyin and EN held is over 84 % on a
phone, so EN shows the English alone there (`after/phone-844x390_zh_long_en.png`).

Best pairs: `before/phone-844x390_es_long_en.png` | `after/phone-844x390_es_long_en.png`;
`before/phone-844x390_zh_compact_en.png` | `after/phone-844x390_zh_compact_en.png`;
`before/laptop-1280x800_es_long_en.png` | `after/laptop-1280x800_es_long_en.png`. In the town,
with the HUD and touch controls: [ui-views-20261215](../ui-views-20261215/README.md)
(`conversation-844x390.jpg`, `conversation-en-844x390.jpg`).

## Timers (found, base times not changed)

| Line | Stays | Ends early by |
| --- | --- | --- |
| A question (answer buttons) | until answered | - |
| Townspeople chatter | 6 s | ✕, walking 3 m away |
| A minigame host's line without buttons | 9 s (Grammar Classroom, Mystery Doors 7 s) | ✕, walking away, the next line |
| Short beats set by a game (bank "start" 4 s, restaurant verdict 2 s and retry 2.5 s) | as set | the next step |
| Welcome tutorial line | 1.4 s + 0.055 s a letter, 2.2 to 8 s | a tap, E or Enter |
| Welcome tutorial remark | reading time + 1.5 s; three set by the user to 1.5 to 2 s | - |

Before, holding EN only made sure 6 s were left at the moment of the press. Now the timer
stands still while EN is held. The base times belong to each game and were left alone; 9 s is
short for a beginner reading a 100-letter Spanish line without EN, so tap-to-continue for host
lines is an open question for the user.

## Callers checked

On the shared box (fixed by this change): the welcome tutorial (`tutorial.gd`,
`tutorial_shop.gd`), every game built on `minigame_host.gd` (offers, talking, the leave
question; among them Next, Please!'s request line, On the Menu's customers and Flight Finder's
Bruno), townspeople (`npc_chatter.gd`) and the web update prompt (`web_resume.gd`).

Their own text, not on the shared box and not changed (each has its own copy of the scale
formula, so on a phone it is 0.49 x; sizes are design px → CSS px on an 844 x 390 phone):

| Panel | Text | Line | Translation |
| --- | --- | --- | --- |
| `flight_panel.gd` (Flight Finder) | the question | 32 → 15.6 | 23 → 11.2 |
| `family_panel.gd` (Family Tree) | the question | 34 → 16.6 | 24 → 11.7 |
| `restaurant_panel.gd` (On the Menu tablet) | the order bubble | 22 → 10.7 (x its bubble scale) | 18 → 8.8 |
| `money_panel.gd` (Pay Up!) | the request pill | scales with the panel | 24 → 11.7 |
| `grammar_card.gd`, `warehouse_task_card.gd`, `detective_card.gd`, `mystery_card.gd` | task and clue cards | 0.49 x their design size | smaller than the line |
| `instruction_strip.gd` (tutorial strip) | native-language instruction | 26 → 15.6 (was 12.7; it uses `BonStyle.factor()`) | - |

Moving these onto the shared box is not small (each is a game's own layout), so they are
listed, not edited.

No spoken line in the data was found cut short; chatter lines are one short sentence on purpose.

## Known trade-offs

- A taller box covers more of the speaker's face in the talk camera's close-up on a phone
  (`npc_presence.gd` frames the face 34 % down the screen; the box for a three-line question is
  now 53 % of a phone screen). Not changed here.
- The quit card's translation is the same size as its question, without a badge.
