# Soft chairs, desks and benches, round journal fruit (22 Dec 2026)

First art step: the furniture players see most now matches the round plush characters. Built, not yet
reviewed. Pictures: before on the left, after on the right.

- `rooms.jpg`: classroom, reading room, school nurse, bank, hospital waiting room, home study.
- `benches.jpg`: a street bench close up, on its street, and with BonBon sitting.
- `journal.jpg`: apple, orange, lemon and pear pages. `fruit.jpg`: all 15 fruits.

| What | Change | Stays the same |
| --- | --- | --- |
| Chair (46 in town) | Soft back and seat cushion, tapered legs, two sky blues | Word, click area, footprint, seat height and direction |
| Desk (12) | Rounded top, tapered legs, dark pull | Word, click area, footprint, size |
| Street bench (16) | Wooden slats on iron feet | The four word boxes of each bench, their colliders, the seat |
| 15 fruit words in the journal | Drawn from the supermarket's own fruit with a round outline | Fruit on the shelves, except that a restock will use the smoother pear |

How to reuse the parts: [Soft props](../../guides/COMPONENTS.md#soft-props).

## Cost

| | Before | After |
| --- | --- | --- |
| Chair / desk / bench, triangles | 72 / 84 / 48 | 476 / 324 / 524 |
| Different meshes, chairs / desks | 15 / 20 | 2 / 1 |
| Classroom, draws / triangles | 317 / 236,685 | 319 / 240,549 |
| Hospital waiting room | 1,467 / 1,524,927 | 1,474 / 1,528,395 |
| Bank | 133 / 176,236 | 134 / 176,880 |
| Home study | 97 / 105,277 | 103 / 106,445 |
| Street with a bench | 234 / 197,598 | 241 / 199,222 |

The game's files are 32 KB smaller in all: the new parts add about 55 KB and saving the five buildings
again removes 87 KB. No new textures. The one new file in `materials/palette/` is the
sheep's eye material from 21 Dec, which the base bake moved out of the scene. The shader catalogue
keeps the same 113 variants, so it was not replaced.

## The five buildings

School, hospital, furniture store, home and bank were loaded and saved again with `resave.gd`. They
held notes about chair and desk parts that no longer exist, which printed 372 warnings at load (12
before this change, 0 now). `compare_all.gd` finds 0 differences in about 630,000 stored values.
`tools/bake_unit.gd` was tried and not used: it also brought in newer character models.

## Checks

- `verify.gd`: 252 checks, 0 failures. Words, clicks and seats of every chair, desk and bench; BonBon
  sits and stands on a bench, a store chair and a school chair.
- Clicks that find their object are the same as before: chairs 136 of 138, desks 30 of 36, benches 64 of 64.
- `run_checks.py`, 16 checks, before and after: 14 pass and 2 fail, the same both times (`part2` 1
  label, `compact_layout` 4 labels).

**Not checked:** a phone or the web build, frame rate, the full suite.

`capture.gd` makes the views.
