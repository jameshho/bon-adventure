# Smaller building meshes and baked room light — 13–14 December 2026

User request: "do 5,8" (of ten speed ideas): 5 = shrink the building files, 8 = bake the lighting
into the buildings. How it works: [Baked room light](../../guides/performance/README.md#baked-room-light-and-smaller-meshes--14-december-2026).

## Views

- [rooms_before_after.jpg](rooms_before_after.jpg): phone settings, pairs of committed version
  (eb28079a, left) and new (right).
- [outside_after.jpg](outside_after.jpg): every building from outside, phone settings. The last
  frame (from 90 m up) is blank; it was the same in the run before, cause not looked into.
- `rooms.gd` takes the room views (command in its header).

## Numbers

| | Before | After |
|---|---|---|
| Vertices in the saved town meshes (both with the rooms baked) | 1,987,059 | 664,371 |
| `scenes/town` on disk | about 45 MB | 36 MB |
| `index.pck` (live 55b2b521 / local export) | 53.58 MB | 53.50 MB |
| Units: load + instance, all 19, desktop headless | 82 + 80 ms | 89 + 86 ms |

- **The download did not shrink.** base.scn saves 0.8 MB, but the split, light-carrying room
  meshes add about 0.7 MB to the units. Animals (21.5 MB) are the largest part of the download.
- 147 lamps baked; 296 room meshes, 448,527 triangles.
- Load times were measured one bake before the last (that bake only made unused normals constant).

## Faults found

- The hospital committed in 33b31ff0 draws its merged pieces twice: nodes inside prefab instances
  lost their "no mesh" setting when saved. Read from the scene files, not measured in a running
  game. Fixed (`_retire()` sets an empty mesh) by baking it from the scene before 33b31ff0.
- Home floor stripes while working on this: its ceiling has no collision and is its own node, so
  half the floor counted as outdoors. Large drawn pieces overhead now count as a roof.

## Checks (14 Dec 2026, each once on the state named)

- Final scenes: bake with 0 errors, shader catalogue (115 variants, 110 saved), phone room views of
  all units, web export, and that export opened in a desktop browser up to the tutorial in the
  home with no script or shader errors.
- One bake earlier: outside views, load times, the clay `measure.gd` run. Two bakes earlier: desktop
  room views (home, bank, school, hospital).
- **Not done:** no phone test, no frame-time measurement, no full suite.
