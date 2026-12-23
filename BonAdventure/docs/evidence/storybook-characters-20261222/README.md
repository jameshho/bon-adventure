# The storybook look: one style for every plush character (22 Dec 2026)

User request: make the main characters and NPCs consistent (shape, light, colour), 2D art as the
reference, one character at a time with a review after each. Rules:
[Components, The storybook look](../../guides/COMPONENTS.md#the-storybook-look).

| Order | Character | Status |
| --- | --- | --- |
| 1 | Poppy (sheep; also Lana, Nico, the furniture clerk, the hospital receptionist) | Built, approved by the user 22 Dec 2026 |
| 2 | Cocodrilo (crocodile; also Agente Rocco, the taqueria cook, the bank manager) | Old shape, new colors and light; approved by the user 22 Dec 2026 |
| 3+ | The other seven | Not started |

- `cast-before.png`: all nine, front and side, in the game's daylight. `cast-1-poppy.png`: with the new Poppy.
- `poppy-art-before-after.png`: art, old, new; then old (upper row) and new turned round.
- `poppy-outfits.png`, `poppy-in-town.png`: outfits, and the four sheep NPCs in the town.
- `capture.gd`: renders the cast without the town, using `day_night.gd`'s light (usage in the file).

Checks on 22 Dec: `plush_life`, `npc_registry`, `outfit_fur`, `fitting_room`, `grammar_class`,
`zoo_feeding` pass. Build time 103 ms (was 96), 66,624 triangles (was 70,080). Not checked on the
web build or a phone.

## Cocodrilo

A rounder rebuild (domed head, wider snout, bigger bumps) was shown first; the user preferred the old
model ("the old one is cuter, maybe just change its color"). The model is the old one, unchanged;
only its colors and light are new, with the bumps in dark green as in the art.

- `cocodrilo-art-before-after.png`: art, old, new; then old (upper row) and new turned round.
- `cocodrilo-outfits.png`, `cocodrilo-in-town.png` (Rocco at 13:00 and 21:00, the cook, Nico);
  `cast-2-cocodrilo.png`: the cast with the new Poppy and Cocodrilo.
- Changes that also touch Poppy: the shared light's edge shade covered whole bodies instead of the
  rim (fixed; her colors compensated, within a few levels of the approved look), collars hug the
  neck, hip pockets stay on the coat.

Checks: `plush_life`, `npc_registry`, `outfit_fur`, `fitting_room`, `grammar_class`, `zoo_feeding`,
`police_detective`, `police_officer`, `bank_teller`, `bank_teller_levels` pass. Not checked on the web
build or a phone.
