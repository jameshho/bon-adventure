# The storybook look: one style for every plush character (22 Dec 2026)

User request: make the main characters and NPCs consistent (shape, light, colour), 2D art as the
reference, one character at a time with a review after each. Rules:
[Components, The storybook look](../../guides/COMPONENTS.md#the-storybook-look).

| Order | Character | Status |
| --- | --- | --- |
| 1 | Poppy (sheep; also Lana, Nico, the furniture clerk, the hospital receptionist) | Built, approved by the user 22 Dec 2026 |
| 2+ | The other eight | Not started |

- `cast-before.png`: all nine, front and side, in the game's daylight. `cast-1-poppy.png`: with the new Poppy.
- `poppy-art-before-after.png`: art, old, new; then old (upper row) and new turned round.
- `poppy-outfits.png`, `poppy-in-town.png`: outfits, and the four sheep NPCs in the town.
- `capture.gd`: renders the cast without the town, using `day_night.gd`'s light (usage in the file).

Checks on 22 Dec: `plush_life`, `npc_registry`, `outfit_fur`, `fitting_room`, `grammar_class`,
`zoo_feeding` pass. Build time 103 ms (was 96), 66,624 triangles (was 70,080). Not checked on the
web build or a phone.
