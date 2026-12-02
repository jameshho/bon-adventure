# Indoor spikes: 1 Dec 2026

Follow-up to the 1 Dec phone speed test, run natively on the Mac. It measured the home bedroom at p50 8.9 ms
and p95 16.2 ms (max 22 ms), while the outdoor views had p95 of about 11 ms. Question: what causes
periodic slow frames indoors?

`diagnose.gd` (diagnostic only; it changes no gameplay code and writes nothing into the project):

- **Probe mode** (default): the PERF-01 bedroom spot at 2 pm, with the clock paused.
  - It logs 600 frames and flags each frame in which one of these ran:
    - indoor visibility's 0.25 s check
    - day/night's 0.25 s indoor probe
    - Main's 0.25 s HUD tick
    - nearby loading's 0.25 s check
    - a step of the indoor-fill measure
    - a visibility apply step
    - an indoor-visibility scan
  - It prints the slow frames (over 1.5 × p50) and the gaps between them.
  - It logs the same frames again with each timer held off.
  - It calls each suspect 40 times on its own, timed with `Time.get_ticks_usec()`.
- **Tour mode** (`VT_PERF_TOUR=1`): needs the phone speed test's `scripts/ui/perf_tour.gd`. On 1 Dec
  that script was uncommitted in the main checkout, so for this run it was copied in for the run
  and then removed. The mode logs the same frames that the tour measures, in each on-foot view.

```bash
HOME=<scratch>/home VT_FOCUS=all VT_SPAWN=none [VT_PERF_TOUR=1] \
  /Applications/Godot.app/Contents/MacOS/Godot --audio-driver Dummy --path . --resolution 1560x720 \
  --script res://docs/evidence/indoor-spikes-20261201/diagnose.gd
```

## Results (Apple M5, `dev_focus` = all, other sessions running Godot at the same time)

| Run | Bedroom p50 / p95 / max ms | Slow frames | Notes |
| --- | --- | --- | --- |
| 1, probe, vsync off | 6.97 / 7.82 / 8.63 | 0 of 600 | each held-off timer: no change |
| 2, probe, vsync off then on | 6.96 / 7.83 / 8.41, then 6.97 / 7.91 / 9.04 | 0, then 0 | the last phases fell to machine load (load average 57–81): max 849 ms |
| 3, tour (perf_tour.gd only) | 8.3 / 10.3 / 42 | 1 frame > 33 ms | this time the high p95 was the **street** (21.5) and the **zoo** (17.4), not the bedroom |
| 4, tour + frame log | 6.96 / 7.74 / 8.65 | 0 of 300 | street, mahjong yard and zoo were also clean (p95 7.9–8.2) |

- **No period:** none of the logs had a slow frame that repeated. The frames in which a 0.25 s timer
  ran were no slower than the rest (6.6–7.1 ms against 6.9 ms).
- **The floor:** in every run the frame time does not go below about 6.9 ms (about 145 Hz), so
  the pace is set by the display, not by the game's work.
- **The 1 Dec p95:** it moves from view to view between runs (bedroom on 1 Dec, street and zoo in
  run 3, nowhere in run 4). It looks like interference from the other Godot processes, not
  something the bedroom causes.

Cost of each suspect when called on its own (median, max of 40 calls; runs 1 and 2):

| Suspect | ms |
| --- | --- |
| `indoor_visibility._check()` (every 0.25 s) | 0.65–1.45, max 2.5 |
| … of which `_building_at()` (loops over all 7,575 chunks for the few unit parts) | 0.44–0.54, max 1.8 |
| … `_indoors()`, `_near_exit()`, `_opening_near()`, movers loop | 0.02 / 0.02 / 0.05 / 0.05 |
| `day_night._probe_indoor()`, `in_room_fill()`, `_apply_fill()` | 0.02–0.04 / 0.002 / 0.004 |
| `main.current_room()`, `update_home()`, `achievement_hooks.tick()` | ≤ 0.015 each |

(The max values of 170–290 ms in run 2 came from the machine-load phase and are noise.)

## Conclusion

On this Mac, nothing in the bedroom causes periodic slow frames, and the 1 Dec bedroom p95 did not
come back in three later runs. The only periodic cost worth noting is indoor visibility's
`_building_at()`: about 0.5 ms every 0.25 s here, which may be several milliseconds on a phone. The
narrow fix proposed for it is to keep a list of the unit-part chunks, so the loop covers those
parts instead of all 7,575 chunks. It is not applied yet; it waits for the user's decision.
