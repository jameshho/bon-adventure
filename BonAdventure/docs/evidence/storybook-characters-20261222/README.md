# The storybook look: one style for every plush character (22 Dec 2026)

User request: make the main characters and NPCs consistent (shape, light, colour), 2D art as the
reference, one character at a time with a review after each. Rules:
[Components, The storybook look](../../guides/COMPONENTS.md#the-storybook-look).

| Order | Character | Status |
| --- | --- | --- |
| 1 | Poppy (sheep; also Lana, Nico, the furniture clerk, the hospital receptionist) | Built, approved by the user 22 Dec 2026 |
| 2 | Cocodrilo (crocodile; also Agente Rocco, the taqueria cook, the bank manager) | Old shape, new colors and light; approved by the user 22 Dec 2026 |
| 3 | Sam (samoyed; also Rosa, the supermarket cashier, the bakery cook, the mahjong player) | Old shape, new colors and light, smoother crown; approved by the user 22 Dec 2026 |
| 4 | Sunny (golden; also Paty, Kiko, the burger cashier, the electronics and sports clerks) | Old shape, new colors and light, rounder crown; approved by the user 22 Dec 2026 |
| 5-9 | Miso, Twinkle, Leo, Bruno, BonBon and every NPC with their models | Old shapes, new colors and light; done together (user); waiting for the user's review |

**`all-nine-before-after.png`: all nine, front and side, before and after** (`four_rows.gd` puts the rows together).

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

## Sam and Sunny

- `sam-art-before-after.png`, `sunny-art-before-after.png`, `sam-sunny-outfits.png`,
  `sam-sunny-in-town.png` (burger, supermarket, library, bakery), `cast-3-sam-sunny.png`.
- Shapes kept. Sam's fur no longer crumples on the crown and has soft shade between the tufts; Sunny's
  crown is round instead of pointed and the bib's edge is smooth.
- The stethoscope no longer shows through the collar (it did since the closer collars of 22 Dec).

Checks: `plush_life`, `npc_registry`, `outfit_fur`, `fitting_room`, `grocery_checkout`,
`library_sorting`, `mahjong_table` pass. `warehouse_game` fails two labels ("copy is the lift above
the real warehouse", "map shows the real warehouse") with and without these changes. Triangles: Sam 79,504 (same), Sunny 94,480 (was
73,520). Not checked on the web build or a phone.

## Miso, Twinkle, Leo, Bruno and BonBon

- `last-five-art-and-after.png` (art, then the new model turned round), `last-five-outfits.png`,
  `last-five-in-town.png` (Ramón, Tomás and the second Dra. Li at 21:00, the others at 13:00).
- Shapes kept. Small fixes only: rounder crowns on Bruno, Twinkle and Miso, soft shade between Leo's
  mane puffs, and Twinkle's dark saddle is one soft patch on the back (the old band read as a belt).
- BonBon keeps her outline; only her colors and light changed. The shared light moved from
  `plush_sculpt.gd` to `pig_sculpt.gd`, the base script of all nine, so she uses the same one.
- The detective's suspects use Bruno's model with their own colors: hair and shirts still read apart, but the strands in the hair show less.
- Seen with and without these changes, not fixed: BonBon's ears come through the straw hat's brim.

Checks: `runtime_resources`, `plush_life`, `npc_registry`, `outfit_fur`, `fitting_room`, `mahjong_table`,
`police_detective`, `police_officer`, `mystery_house`, `tutorial`, `bank_teller`, `vehicle_boarding`,
`grammar_class`, `passport_missions`, `hospital_departments` pass. `app_flow` fails four labels (which
buildings load first for a new profile) with and without these changes. Not checked on the web build or a phone.
