# Bon Adventure: five looks from the real game (22 Dec 2026)

Same two cameras in every picture (top: Taquería and Alta Cocina with Sunny and BonBon; bottom: Home front with
Miso), taken in the running town at commit fdd6f252. Recoloured while running; nothing in the project was changed.
Character shapes and base colours are untouched; only the town's light tints them, as it already does today.

**Pick: B, Seaside.** Details at the end.

| Picture | Draw calls, street / home | Triangles, street / home |
| --- | --- | --- |
| `a-today.jpg` | 678 / 621 | 303k / 243k |
| `b-seaside.jpg` | 927 / 907 | 364k / 314k |
| `c-fiesta.jpg` | 745 / 658 | 319k / 252k |
| `d-storybook.jpg` | 729 / 776 | 331k / 289k |
| `e-winter.jpg` | 958 / 867 | 345k / 274k |

Desktop, one frame each. The extra draws come almost entirely from mockup props built from loose balls (each flower
or snowflake is its own draw). In a real build each prop is one mesh, so expect about 5-15 extra draws a view (estimate).
**No theme was tested on a phone.** Phones draw without the desktop colour grading and with a shorter, foggier view, so
colours there will be softer; check there before deciding on exact values.

Hex values are the colours set on the materials. The game's grading makes them brighter and stronger on screen.
Effort: S = one file or prop, M = several, L = a step in most of the 20 building scripts.

## A. Today
The current look at 13:00: cream walls, one accent per shop, green lawns, slate road.
Friendly and clear, but the big cream walls and grey car parks look empty.

- Walls `f2e6cf`, trim `fbf5ea`, rose `b44a6a`, home roof `b8463a` / `e0614f`, road `586b6e`, paving `d2cbb7`, grass `8cbf6a`
- Cost: none.

## B. Spanish seaside village
Whitewashed walls, terracotta roofs, cobalt doors and base bands, sandy streets, bougainvillea and lemon trees.
The most clearly Spanish of the five. Signs are the easiest to read; characters stand out against the white.

- Walls `fcfaf4`, trim `fffdf8`, cobalt `2c62b0` / `2459a8` / `1d4a9c`, terracotta `b5654a` / `cb8263` / `c4704a`
- Road `c6b89f`, paving `efe2c8`, grass `b3bf6c` / `93ad57` / `dccf8e`, sea `18a7b0`, shallows `5fd6cf`
- Sky `1f78cf` to `a9e2ee`, fog `bfe9ee`, sun `fff0cf`; bougainvillea `d6337c`, lemon `ffd62e`, geranium `f04f6a`
- To make it real: `scripts/core/game_palette.gd`; `shaders/grass|road|paving|sand.tres`; daytime keyframes in
  `data/day_night.json`; door colours in `data/buildings.json`; one recolour step per building script (like
  `palette_snap.gd`) and a bake of each; three props (vine, lemon tree, pot); a new town map picture.
  **Effort L**, but it can ship street by street. Each shop needs its own accent (cobalt, lemon, coral, teal), or
  all shops look alike and children lose the colour landmark.
- Phone: light, colours and roads cost nothing extra. Props about 300-900 triangles each if modelled properly.

## C. Papel picado fiesta
Turquoise, marigold and pink walls, strings of cut-paper flags, late-afternoon light.
The happiest and loudest. It competes with the characters, so it suits an event more than every day.

- Turquoise `1fa6c4`, marigold `ffb23a` / `ffc21f`, magenta `d81e78`, pink `f98ba2`, purple `7a3fc0` / `7a2a6e`, teal `13a19b`
- Roof `e0702a` / `ff9638`, road `958894`, paving `f0cfa4`, grass `a9bd52` / `86a83f` / `d9c763`
- Sky `6a7fdc` to `ffb27e`, fog `ffc795`, sun `ffc070`
- Flags `ff3f8e` `19b8b2` `ffb21f` `8a4fd0` `ff6a3d` `62c04a` `fff3da`
- To make it real: as a full theme, the same work as B (**L**). As a **festival week** over any other look: only
  flags, poles and marigold pots plus one light setting (**S-M**).
- Phone: very light. All flags in both views are one mesh, 438 triangles with ropes, and one 576 x 192 mask.
- Hang flags clear of signs: here one hides the accent on TAQUERÍA, which matters in a Spanish game.

## D. Storybook morning
Cream light, sage grass, peach and powder-blue shops, soft haze, a painted sky and paper-like hills.
Closest to the storybook characters and the calmest. Pale colours can look washed out on a phone in sunlight.

- Walls `fbf1df` / `f8dcc4`, powder blue `b5cfe0`, peach `dd8f78` / `f3b79f`, sage `86a58c` / `8aa890`, slate blue `566c84`
- Roof `d58f78` / `e8ab92`, road `a9a4a6`, paving `f1e3cd`, grass `bccb9c` / `a9bf8e` / `dfdcae`
- Painted sky `80b3d9`, `d6e3e6`, `fbddbf`, fog `f4e6d4`, sun `ffe9cf`, hills `c6d3cf` / `bccfd6` / `cad6b8`
- To make it real: the B list with softer colours (**L**), plus a sky picture and hill shapes (**S**).
  Light, sky, grass and road alone, without repainting buildings, is **S** and gives perhaps half of the effect.
- Phone: replace the mockup's calculated sky with one small picture. Hills: 7 simple shapes, one mesh.
  They sit beyond the phone's view distance, so they are best painted into the sky picture.

## E. Winter evening
Dusk violet, warm lit windows, snow on roofs and hedges, string lights, lamp glow, slow snow.
The cosiest, and the strongest reason to come back in December. Too dark as the all-day look.

- Sky `2b3a74` to `d3a4b8`, fog `b79dbd`, fill light `c2c6e6`, moon `b4c0f0`
- Snow `edf2ff`, lawn `e3eafb` / `d3def6` / `f4f6ff`, road `84879a`, paving `c9cfe6`
- Windows `ffb95a`, bulbs `ffd58a` / `ffc56e`, lamp glow `ffcf85` / `ffb765`, fir `4f8a72`
- To make it real: a seasonal switch: snow colour for upward faces in the shared materials, snowy ground values, warm
  glass, one light setting, string lights, fir tree. Buildings are not repainted (**M**). The snow rule must reach the
  shared vertex-coloured materials without adding a shader per building.
- Phone: no real lights, only glowing materials and soft discs. The glow discs and falling snow are see-through layers,
  the one real risk here: keep to about 8 discs and 60 flakes in view, and measure.

## Pick and why
**B as the everyday town.** It says "Spanish" before a word is read, keeps signs clear, separates the characters from
the background, and fixes the weakest thing today: large blank walls and grey car parks. Use D's soft light for the 07:30 look,
and C and E later as short festivals on top. Smallest useful first step: B's sky, sea, road, grass, paving and Home
only (**M**), then look at it on the phone.

## What is not right in the pictures
- C: a flag covers the accent of TAQUERÍA, and the garage wing of the home stayed cream.
- B, C, D: part of the home's lower wood band and the garage window kept today's brown.
- D: the upper window bars of Alta Cocina stayed black, and a strip of the burger roof (far left) stayed red.
- E: red tile lines show through the snow on the home roof.
- B: a red strip is left on the garage roof edge. The sea is only a thin band; at walking height the home hides it.
- All: the parked car and the mahjong table keep their own colours on purpose. A piece of blossom tree enters at the left
  edge of the home view.
- Today's picture shows no contact shadow under the characters, so they float slightly. This is true in every theme.

The mockup scripts were not kept.
