# Winter evening, a festival week (23 December 2026)

User: "only build it if it doesn't cost too much lag on phone. remember i want no lag." The look follows
[theme E](../themes-20261222/README.md). Dates, colours and places are in `data/festivals.json`: **24 to 30 December** (since 24 Dec 2026, user: all year for now),
every year, by the date of the device, read when the game starts. Try it with `?festival=winter`; `?festival=none` is the plain town.

- [phone-graphics.jpg](phone-graphics.jpg): plain day and winter evening with `?phone=1`; [desktop.jpg](desktop.jpg): computer graphics.
- `verify.gd`: dates (also across New Year), what is added, nothing left on other days. Run it with `VT_FESTIVAL=winter` and with `none`.

## Cost, web build with `?phone=1` (draw calls / triangles)

Limit set before building: at most +10 draws and +3 % triangles at the start, in the shop street and at the plaza.

| View | Plain | Winter evening | Draws | Triangles |
| --- | --- | --- | --- | --- |
| Start, front of the home | 563 / 316,083 | 566 / 319,587 | +3 | +1.1 % |
| Shop street, taqueria | 232 / 177,308 | 235 / 180,812 | +3 | +2.0 % |
| Shop street, further left | 179 / 129,435 | 182 / 132,939 | +3 | +2.7 % |
| Statue plaza | 195 / 713,042 | 198 / 716,546 | +3 | +0.5 % |
| Statue plaza, second side, dog in both | 184 / 753,478 | 187 / 756,982 | +3 | +0.5 % |
| Bank | 142 / 106,857 | 144 / 109,281 | +2 | +2.3 % |
| Hospital | 271 / 151,843 | 273 / 154,267 | +2 | +1.6 % |
| Airport (almost empty view) | 65 / 37,265 | 67 / 39,689 | +2 | +6.5 % |
| Living room | 264 / 191,678 | 265 / 193,622 | +1 | +1.0 % |

- Added: 3 fir trees, 243 bulbs, 60 flakes = 3 draws and 3,504 triangles, wherever you stand. No real lights, shadows, see-through
  layers or collision. No script runs per frame: the shader moves the snow.
- The snow on roofs and hedges is a material swapped one for one. It adds a little work per vertex and no draws.
- Dressing the town at the start took 66 ms in the web build on the Mac; a building that loads later is dressed in a frame of its own.
- With `VT_FESTIVAL=winter`, 9 of 10 game checks pass. `day_night` fails by design: it expects the usual noon, evening and night light.
- Other days: one small file is read at the start. Nothing is made, nothing is drawn.

**Not tested on a phone.** Counts are not smoothness: walk the shop street with `?festival=winter` on the phone before the week, and set
`"on": false` if it stutters. The pizza place's car park, dark in the pictures, was fixed on 23 Dec (burger step `seaside_parking`); it was not pictured again.
