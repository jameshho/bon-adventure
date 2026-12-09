# Lag fixes: building arrival without GPU readbacks — 9 December 2026

User request (9 Dec 2026): "make all the improvement you can think of to remove the lag". The
phone black-screen investigation of the speed-test link was set aside for this. Guide entry:
[performance guide, arrival without readbacks](../../guides/performance/README.md#building-arrival-without-gpu-readbacks--9-december-2026).

## What the profiles showed

Chrome CPU profiles of the old build (round 11c) were taken while walking from the home front yard
and during the speed tour (`?perf=tour&part=ground`). Each long frame came from one of three causes:

1. **GPU readbacks.** `glGetBufferSubData` comes from `surface_get_arrays` /
   `get_mesh_arrays`. WebGL runs it synchronously and waits for the GPU. It ran when a building
   unit arrived, in `render_culling.gd` (leftover merging, `_collect_leaf`), and
   `house_characters.gd` (`_vertices`) used it too.
2. **Merging vertex by vertex in GDScript.** In `_collect_leaf`, each vertex, normal, UV, colour
   and index was appended one at a time.
3. **Shader links** (`getProgramParameter` / `getShaderParameter`). They recurred each time a
   freed unit came back, because freeing the unit also freed the last user of its shaders.

## Changes

- `render_culling.gd`
  - The mesh arrays are cached by `surface_arrays()`. Primitive meshes are keyed by their
    settings, so a box of a given size is read only once. Other meshes are kept per mesh, held
    weakly.
  - `meshes_to_prefetch()` lists the light meshes a unit will merge. These are:
    - the meshes used once;
    - repeated meshes, if they are primitives or have at most 600 vertices.
  - The cache is emptied after the startup build and after each `add_parts`. Meshes still
    needed by another prepared unit are kept.
  - `_collect_leaf` now appends whole arrays. It transforms the vertices with `pose * array`
    and the normals with the rotation, when the pose has no shear. It fills the tint colour
    in one step, and it writes the indices into an array resized in advance. Mirrored poses
    still flip the winding.
- `nearby_units.gd`
  - `prepare()` (40 m before a unit is needed) starts `_prefetch()`. It reads those arrays at
    most 3 ms per frame, so the arrival frame only merges.
- `unit_warmup.gd`
  - The web warms 1 material per frame, not 4.
  - Each warmed shader keeps a keeper (`_keep()`):
    - for a ShaderMaterial, its Shader;
    - otherwise, a copy of the material with a shared 1×1 white texture in place of every
      texture.
  - Because of the keeper, a unit that returns does not link its shaders again, and its
    pictures are still freed. `forget()` now forgets only the signatures that have no keeper.
- `house_characters.gd`
  - `_vertices()` reads through the same cache.

## Results

Native arrival (`far-unit-freeing-20261126/time_arrival.gd --prepare restaurants hospital home
police`, this Mac). The table gives the worst frame while `add_unit` runs, before → after.
The log before is in `arrival_before.log`. The log after was not kept; the numbers below are
copied from the run's output.

| unit | round 1 | round 2 (it returns) |
|---|---|---|
| restaurants | 204 → 139 ms | 169 → 95 ms |
| hospital | 261 → 169 ms | 195 → 118 ms |
| home | 107 → 79 ms | 91 → 64 ms |
| police | 58 → 51 ms | 42 → 38 ms |

- During the prefetch, the 60 frames of "walk" have a worst frame of 8–20 ms.
- The frame where `prepare()` loads the scene is unchanged at 37–158 ms. That is the scene load
  itself, and the web build has no threads to move it to.

Web, desktop Chrome on this Mac, speed tour ground half (`?perf=tour&part=ground`). The frame
gaps were measured with requestAnimationFrame from "starting" to "RESULTS", over about 2,440
frames each. Each build ran three full times. The logs of the last runs are
`tour_web_old_r11c.log` and `tour_web_new.log`.

| build | worst frame | frames > 50 ms | frames > 250 ms | time in frames > 50 ms |
|---|---|---|---|---|
| old (round 11c) | 417, 417, 400 ms | 18, 19, 15 | 2, 2, 2 | 2.7, 2.5, 1.7 s |
| new | 199, 184, 184 ms | 16, 20, 16 | 0, 0, 0 | 1.9, 2.0, 1.6 s |

- The steady views do not change: 60 fps, with the same draws and triangles.
- Page memory is 495 MB for both builds, and GPU memory is 322–336 MB for both.
- The views are identical. `view_old_vs_new_*.jpg` shows the old build with its TEST bar on the
  left and the new build on the right.

## What is left

The long frames that remain in the new tour profile are:

- **Shader links on first sight.** A view the player has never seen still costs up to about
  150 ms of `getProgramParameter`. Godot asks for the link status straight away, so WebGL cannot
  compile in the background.
- **Scene loading.** Emscripten file lookups and the instancing in `prepare()`.
- **Some readbacks.** A few remain, and their GDScript caller is not named in the web profile.
  The candidates are the plush code that runs when characters arrive: `npc_registry.gd`
  `_lowest`, `plush_costume.gd` `_vertices`, the LOD step in `sculpt_cache.gd` and the clay
  `_fit` steps. The sculpt cache stores the results of most of these.

## Limits

- Not measured on a phone. The tour teleports between views, which is harder than walking.
- The 9 Dec walking test was run on the old build only, from the front yard, three 25 s sprints:
  - worst frame 118, 83 and 0 frames over 50 ms;
  - 235 ms in frames over 50 ms in the first sprint.
  The new build was not walked.
- On this Mac, Chrome's tab sometimes died after several tours one after another. This
  happened to both builds, and a fresh Chrome fixed it.
- The quick checks (`tools/run_checks.py`) ran once on the finished code: PASS 11, KNOWN 1
  (`voice_backbone`).
