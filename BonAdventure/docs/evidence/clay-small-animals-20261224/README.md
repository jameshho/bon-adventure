# Clay cat, rabbit and field mouse (24 Dec 2026)

User: "build the model for the cat and also few other alien looking animals that hasn't been upgraded".

[Before and after](before-after.jpg) (same camera in the town) | [beside their clay neighbours](beside.jpg) |
[all round](turnaround.jpg) | [walking, blinking, eating](walking.jpg)

| Animal | Triangles near | Far version | Before | Pieces drawn, before to after | Files |
| --- | ---: | ---: | ---: | ---: | ---: |
| Cat | 14,298 | 2,282 | 2,016 | 12 to 3 | 260 KB |
| Rabbit | 9,302 | 1,308 | 2,016 | 12 to 3 | 167 KB |
| Field mouse | 9,962 | 1,442 | 2,016 | 12 to 3 | 171 KB |

Whole view, phone mode, same camera, before to after:

| View | Draw calls | Triangles |
| --- | ---: | ---: |
| Cat close / 8 m | 427 to 418 / 509 to 500 | 476,560 to 488,842 / 524,897 to 537,179 |
| Rabbit close / 8 m | 802 to 791 / 864 to 853 | 655,709 to 664,507 / 672,959 to 681,757 |
| Field mouse close / 8 m | 669 to 659 / 735 to 725 | 631,128 to 640,598 / 639,185 to 649,795 |

Check: `verify.gd -- check` compares with `before.json` (written from the old scene). `studio.gd` and `motion.gd` draw the pictures.
