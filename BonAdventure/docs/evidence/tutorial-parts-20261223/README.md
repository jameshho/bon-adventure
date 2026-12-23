# The tutorial in four parts, and beginner missions — 23 December 2026

Both ideas approved by the user on 23 Dec 2026. How it works:
[the four parts](../../guides/ARCHITECTURE_REVIEW_PART1.md#the-four-parts).

- The welcome tutorial has four parts: Move around, Talk and use things, Buy something, Learn a word.
  A small list shows them with a tick on the finished ones; after each part you keep going or stop for now.
- A new player's first missions are Grocery Run, Who's Who? and Mystery Doors, each on level 1.

## Pictures

A made-up player who stopped after part 2 opens the game again (a local web build, not deployed):

- [Laptop, 1280 × 800](parts-1280x800.jpg)
- [Phone on its side, 844 × 390](parts-844x390.jpg)

The pictures showed one fault, fixed the same day: opened from "Part 1 of 4" during a talk line, the
list had that line's box and its "Yes!" button showing behind it. The box is now see-through while the
list is open.

## Checks (headless, 23 Dec 2026)

[`verify.gd`](verify.gd) runs as four checks side by side:

| Check | What it plays |
| --- | --- |
| `tutorial_parts_saves` | Three-act saves mapped (house → 1, market → 3, park → 4), new saves unchanged, finished stays finished |
| `tutorial_parts_home` | A new profile and its three missions; part 1; Stop; Settings; Esc; going on from the bed; the list over a playing part; part 2; Stop |
| `tutorial_parts_market` | A three-act save at the market opens part 3; Stop |
| `tutorial_parts_park` | The game opened again after a stop; part 4 to the end; a replay stays finished, also when stopped |

The `tutorial` check plays all four parts in one go, with every line and timing. `passport_missions`
checks the first three missions, their level, and that saved missions are kept.
