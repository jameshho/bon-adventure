# Clay turtle, snake, fish and crab (24 Dec 2026)

User: "build the model for the cat and also few other alien looking animals that hasn't been upgraded".
Designed in the project; nothing downloaded.

[Before (left) and after (right)](before-after.jpg), same camera and scale | [in the town](beside.jpg): lagoon, wild lawn, coast

| Animal | Drawn pieces, before to after | Triangles before | Triangles near | Far version | Files | Shown size (width × height × length) |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Turtle | 165 to 3 | 48,328 | 14,540 | 2,442 | 246 KB | 0.703 × 0.78 × 0.827 to 0.863 × 0.78 × 1.284 |
| Snake | 24 to 3 | 15,216 | 10,124 | 1,598 | 174 KB | 1.173 × 0.975 × 1.932 to 1.302 × 0.975 × 1.323 |
| Fish | 6 to 3 | 1,008 | 5,222 | 1,154 | 100 KB | 0.646 × 0.78 × 1.664 to 0.877 × 0.78 × 1.646 |
| Crab (each of ten) | 1 to 1 | 2,568 | 2,676 | 914 | 33 KB | 1.722 × 0.78 × 1.363 to 1.59 × 0.78 × 0.93 |

Whole view, same camera, before to after (`verify.gd -- views`):

| View | Draw calls | Triangles |
| --- | ---: | ---: |
| Turtle close / playing distance | 480 to 310 / 927 to 760 | 429,217 to 388,049 / 558,406 to 515,464 |
| Snake close / playing distance | 595 to 574 / 596 to 575 | 418,520 to 411,774 / 499,381 to 492,635 |
| Fish close / playing distance / above | 454 to 449 / 513 to 510 / 33 to 30 | 331,925 to 335,551 / 302,874 to 303,780 / 94,514 to 98,728 |
| Crab close / playing distance (first crab) | 21 to 21 / 26 to 26 | 25,015 to 21,815 / 25,207 to 22,007 |

Far version, seen where it takes over (`speed-2-20261224/swap_pictures.gd` limited to these four): turtle 3.7 %,
snake 5.0 %, fish 3.4 %, crab 12.1 % of the animal's points change at most, each less than a third of a point of
camera movement changes (10.7, 5.4, 7.6 and 27.4 %).

Check: `HOME=<scratch>/home VT_FOCUS=all godot --headless --path . --script
res://docs/evidence/clay-water-animals-20261224/verify.gd` (full town, 33 checks: words, homes, eyes, heights,
click boxes, fish under the surface, wandering, crabs only sideways). `-- views <folder>` (with a window) draws pictures.

Known limits: the lagoon water covers 55 to 94 % of what is under it, so from the bank the fish is a soft,
greyed orange with a cream belly (from above clearly orange). Its colours are stronger and lit 1.5 × for that reason,
so out of the water it would look brighter than its neighbours. The crab's outline is slightly angular very close up.
