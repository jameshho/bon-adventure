# Lighter hen, chick, rooster and monkey (22 Dec 2026)

Same look, about 70-80% fewer triangles. **It counts as done only when the user has compared the pictures.**
Left original, right lighter, same camera: [hen](hen.png), [chick](chick.png), [rooster](rooster.png),
[monkey](monkey.png).

| Animal | Triangles | Mesh files (bytes) |
| --- | ---: | ---: |
| Hen | 116,476 to 36,446 | 1,275,698 to 399,301 |
| Chick | 141,684 to 23,362 | 1,518,946 to 253,489 |
| Rooster | 137,632 to 43,714 | 1,509,385 to 480,191 |
| Monkey | 91,897 to 28,471 | 995,798 to 327,357 |

Made by `tools/lighten_clay.gd`: it joins neighbouring triangles only where shape, colour and shading stay
the same, so painted edges, eyes and outlines keep their place. Parts, names, colours and sizes are unchanged.
The originals are the committed files in git and can be rebuilt with `tools/build_<animal>_clay.gd`.
Checked: `hen_house`, `farm_flock`, `zoo_feeding`, `barn` pass.
