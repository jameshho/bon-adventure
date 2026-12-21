# The sculpted sheep on the farm (21 Dec 2026)

User: "add it to the game". The sheep of [sheep-sdf-20261221](../sheep-sdf-20261221/NOTES.md) replaces
the clay sheep on the farm (word **sheep**, same home and height, 1.313).

- **Build:** `tools/build_sheep_clay.gd` reads `sheep_game.glb` and writes `scenes/animals/sheep_clay.tscn`
  (15,736 triangles) and `sheep_clay_rigged.scn` (13,498 skinned triangles plus the head's own parts).
- **Town:** base step `sheep_sculpted_walks`. It has the shared clay rig: legs that step, a head that
  turns, blinking, bowing to food.
- **Changed behaviour:** the old sheep dipped its whole body now and then as if grazing. This one does not.
- **Pictures:** `farm.jpg` (in the town). `sheep_clay-*.png` (studio, `capture.gd`) show the rig with the first, paler colours.
- **Check:** `farm.gd`, 5 passed, 0 failed: word, rig, height, home, walking (0.53 m, legs fully in step).
- **Known:** the tail bends slightly at the ends of a stride. Not tried on a phone.
