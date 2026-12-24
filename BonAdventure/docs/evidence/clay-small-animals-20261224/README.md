# Clay cat, rabbit and field mouse, and all seven new animals in the town (24 Dec 2026)

User: "build the model for the cat and also few other alien looking animals that hasn't been upgraded".

[Before and after](before-after.jpg) (same camera in the town) | [beside their clay neighbours](beside.jpg) |
[all round](turnaround.jpg) | [walking, blinking, eating](walking.jpg)

| Animal | Triangles near | Far version | Before | Pieces drawn, before to after | Files |
| --- | ---: | ---: | ---: | ---: | ---: |
| Cat | 14,298 | 2,282 | 2,016 | 12 to 3 | 260 KB |
| Rabbit | 9,302 | 1,308 | 2,016 | 12 to 3 | 167 KB |
| Field mouse | 9,962 | 1,442 | 2,016 | 12 to 3 | 171 KB |

The turtle, snake, fish and crab have [their own page](../clay-water-animals-20261224/README.md) with these numbers.

Whole view, phone mode, same camera, before to after:

| View | Draw calls | Triangles |
| --- | ---: | ---: |
| Cat close / 8 m | 427 to 415 / 509 to 497 | 476,560 to 485,680 / 524,897 to 534,017 |
| Rabbit close / 8 m | 802 to 773 / 864 to 835 | 655,709 to 640,901 / 672,959 to 658,151 |
| Field mouse close / 8 m | 669 to 655 / 735 to 721 | 631,128 to 630,018 / 639,185 to 639,215 |
| Turtle close / 8 m | 819 to 651 / 843 to 678 | 500,254 to 456,378 / 504,276 to 461,348 |
| Snake close / 9 m | 285 to 263 / 362 to 339 | 375,330 to 370,094 / 425,680 to 420,432 |
| Crab close / 7 m | 19 to 19 / 20 to 20 | 19,879 to 19,987 / 22,447 to 22,663 |
| Fish close | 273 to 271 | 263,622 to 263,686 |

`base.scn`: 12,254,282 to 12,123,812 bytes for all seven.

Check: `verify.gd -- check` compares with `before.json` (written from the old scene). `studio.gd` and `motion.gd` draw the pictures.
Two differences are meant: the turtle lies 0.235 lower, in the lagoon up to its belly, and is longer at the same height.
