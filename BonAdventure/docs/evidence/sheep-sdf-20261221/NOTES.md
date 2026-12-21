# Sheep, sculpted as distance fields (21 Dec 2026)

A fresh attempt at the user's sheep blueprint (`reference.png`), in the game since the same day
([in-game notes](../sheep-in-game-20261221/NOTES.md)).

- **Method:** `sculpt.py` builds every part from signed distance fields. Each wool puff's position and
  size was measured on the blueprint's front, side and back views; the head is one blended form with a
  flat facet for each eye. `render.py` (Blender, Cycles) draws the five blueprint views, `sheet.py` puts
  them under the blueprint (`comparison.png`), `export_glb.py` writes `viewer/sheep.glb`
  (50,700 triangles, colours in the vertices, one 512 px eye texture).
- **Rebuild:** `python sculpt.py m.npz .025`, `python eye_texture.py eye.png`, then Blender with
  `-b -P export_glb.py -- m.npz eye.png viewer/sheep.glb` (Python needs numpy, scikit-image, pillow).
- **Second round, same day:** puffs vary more in size and depth, the tail has a soft shadow behind it, the
  ears show mostly skin with a sliver of pink from the side, and the rear 3/4 picture turns the head 26°
  toward the viewer, as the drawing does (`python sculpt.py t.npz .018 -26`). `three_rows.png` (`sheet3.py`)
  shows the design, the 30 November sheep (`../sheep-blender-20261125/sheep.blend`) and this one, both models
  with the same camera and lights. Render one Blender at a time: three at once ran out of GPU memory.
- **Known differences from the blueprint:** the puff layout is not identical, the wool is slightly creamier,
  the side view's middle puffs are flatter, and the face is a little narrower at the jaw.
- **Game version:** `export_glb.py` with a 4th argument `game` writes `sheep_game.glb` (about 15,700 triangles,
  separate eyes, deeper colours); `tools/build_sheep_clay.gd` makes the game's scenes and the rig from it.
