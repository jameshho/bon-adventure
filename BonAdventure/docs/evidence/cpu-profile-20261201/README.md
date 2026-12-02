# CPU per script: 1 Dec 2026

This run answers the PERFORMANCE_BASELINE gap "CPU time per script" (PERF-01 follow-up). It
feeds [P3-01 and ANIM-06](../../guides/improvement-plan/TASK_TRACKER.md). The numbers are
summarised in [PERFORMANCE_BASELINE](../../guides/improvement-plan/PERFORMANCE_BASELINE.md#cpu-per-script-1-dec-2026-desktop).

## Method

- [`profile.gd`](profile.gd) loads `main.tscn` like the 25 Nov probe.
- It sets 2 pm with the clock paused and turns vsync and the frame cap off.
- For each view it settles for 240 frames. It then turns on Godot's own GDScript profiler (the local debugger's `scripts` profiler, so the run needs `-d`) for exactly 300 frames.
- [`parse.py`](parse.py) turns the printed `ACCUMULATED` blocks into [results.md](results.md).
- **Self time** is wall time inside a GDScript function. It excludes other GDScript functions the function calls, but includes the engine calls it makes (physics queries, node and theme setters).
- **Conditions:**
  - commit `4f6c3ad9`, Apple M5, Godot 4.7.2, GL Compatibility;
  - 1560×720, `VT_FOCUS=all`, isolated HOME, audio muted;
  - **desktop, not the web build or a phone.**
- **Other sessions were running Godot at the same time.** Read the shares, not the absolute milliseconds.
- **Profiler overhead** inflates functions that are called often.

## Run log

- **Run 1 hung.** This worktree had never been imported (no `.godot/`), so the fonts would not preload and `main.gd` did not compile. A runtime error then repeated every frame at the `-d` prompt until the run was stopped after about 3.5 hours (an 843 MB log).
- **Fixes for run 2:**
  - the main checkout's `.godot/` was cloned into the worktree, then `--headless --import` was run;
  - the probe now quits when Main did not load;
  - the log is capped with `head -c`.
- **Run 2 is the one recorded here.**

## Results (run 2)

| View | Mean frame | p50 / p95 ms | Draws | GDScript self time | Share of frame |
| --- | --- | --- | --- | --- | --- |
| Street at spawn | 8.50 ms | 7.93 / 11.45 | 1,105 | 0.64 ms | 8 % |
| Zoo (Central Park, 29 animals) | 7.17 ms | 6.54 / 11.51 | 935 | 0.54 ms | 8 % |
| Home bedroom | 7.56 ms | 7.08 / 10.72 | 619 | 0.53 ms | 7 % |

**Headline:** GDScript is only about 8 % of the desktop frame. The other 92 % is engine work: rendering, physics, skinning and the UI layout. Script trims are cheap wins, but they will not move the frame much. Rendering (draws, GFX-01/02) is still where most of the frame goes.

**Phones and the web:** GDScript in WebAssembly on a phone is several times slower than native on an M5, so 0.5–0.6 ms here could become a few ms there. That is still worth trimming, starting with the items below.

### Ranked script costs (self ms per frame: street / zoo / bedroom)

| # | Script and function | Street | Zoo | Bedroom | What it does every frame |
| --- | --- | --- | --- | --- | --- |
| 1 | `park_animals.gd` (`_process`, `_clear_step`, `_gait_step`, `_gait_pose`) | 0.151 | 0.104 | 0.119 | All 43 wandering animals walk, pose and probe every frame, **even from the street and indoors**. `_clear_step` (about 2–3 calls a frame) runs two physics shape queries and `get_nodes_in_group("wandering_animals")`, which allocates an array of every animal on each call. |
| 2 | `touch_controls.gd` `_update_hud_buttons` / `_apply_styles` | 0.086 | 0.079 | 0.084 | Places and restyles the Run/Reset buttons every frame, including on a laptop. `_apply_styles` builds a **new `StyleBoxEmpty` and re-sets the "focus" override every frame**. That triggers a theme change and relayout, which the engine pays for outside this number. |
| 3 | `player_controller.gd` `_physics_process` | 0.114 | 0.048 | 0.022 | About 0.2 ms per physics tick on the street (0.5 ticks per frame at about 120 fps). At 60 fps on a phone that is one tick per frame. Not yet read in detail. |
| 4 | `door_animator.gd` `animate` (from `main.gd`) | 0.036 | 0.033 | 0.034 | Loops over **every** door in `main.doors` each frame (`keys()` copy, `str(state["type"])`), although nearly all of them are at rest. |
| 5 | `clay_animator.gd` | 0.007 | 0.055 | 0.005 | Already skipped off screen. At the zoo it posed only about 5 animals a frame (see the limitation below). |
| 6 | `minigame_host.gd` `tick` (14 hosts), `activity_board.gd` `blocker`, `hospital_elevator.gd`, `crab.gd`, `library_book.gd`, `driveable_vehicle.gd` | 0.01–0.02 each | | | Small per-frame polls. They add up to about 0.1 ms. |
| — | `main.gd` (room lookup and others), `plush_life.gd`, `npc_presence.gd`, `npc_chatter.gd` | ≤ 0.005 each | | | **Negligible.** The room lookup the tracker suspected is not a cost. |

### Proposed fixes (not applied: game code waits for the user's yes)

1. **P3-01, far-animal skip (`park_animals.gd`):**
   - Skip `_process` (or run it every Nth frame) for animals that are far from the player or off screen, and whenever the player is indoors.
   - Cache each pen's peer list once instead of calling `get_nodes_in_group` in `_clear_step`.
   - Expected saving: most of 0.10–0.15 ms on desktop.
2. **Touch HUD buttons (`touch_controls.gd`), new; suggest adding to P3-01:**
   - Create the empty focus stylebox once and only set overrides when the value changes.
   - Recompute the Run/Reset placement only when the HUD state or the window size changes, or at most every few frames.
   - Expected saving: about 0.08 ms of script plus the hidden relayout.
3. **P3-01, door animator (`door_animator.gd` and `main.gd`):**
   - Keep a set of moving doors. A door is added when it is toggled (or pushed by the player) and removed when it reaches its target.
   - `animate` then walks only that set. Also cache the type (already on P3-01's list).
   - Expected saving: about 0.03 ms.
4. **Player `_physics_process`:**
   - Profile it at function level next. It is the largest single function on the street.
5. **ANIM-06 (clay animator at a reduced rate beyond about 25 m):**
   - On these numbers it is low priority: 0.055 ms with about 5 animals posed.
   - Re-measure with a full pen in view before building it.

## Limitations

- **The zoo view faced the lake.** The centre of the 29 animals lies there, so few animals are on screen (see [cpu_zoo.png](cpu_zoo.png)). The clay animator's cost with a full pen in view is not captured. Point the next run at a pen.
- **This is desktop only.** There is one run per view and no web or phone profile.
- **Engine time is not split out.** The script profiler does not show physics, skinning or the UI layout. The `servers` profiler, which needs a remote debugger, would show them.

## Files

- `profile.gd`: the probe.
- `parse.py`: the log parser.
- `results.md`: the top 40 scripts and functions per view.
- `cpu_street.png`, `cpu_zoo.png`, `cpu_bedroom.png`: the views, at half size.
