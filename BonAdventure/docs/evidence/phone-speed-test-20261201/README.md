# Phone speed test: 1 Dec 2026

PERF-01 follow-up. `?perf=tour` runs the desktop probe's six views inside the game
(`scripts/ui/perf_tour.gd`). The procedure and results table are in
[PERFORMANCE_BASELINE](../../guides/improvement-plan/PERFORMANCE_BASELINE.md#phone-speed-test-1-dec-2026).

- `verify.gd`: one native run with nearby loading on.
  1 Dec, Apple M5, `dev_focus` = all: **PASS** player back at the start (0.00 m), **PASS** out of the
  plane, **PASS** six views measured. Godot exited 137 after `quit()`, the known exit kill.
- [results-card-mac.png](results-card-mac.png): the results card from that run.
- **Also changed:** the `?perf=1` readout now reads draws and triangles from `RenderingServer`. The
  `Performance` monitors it used before gave a stale count, the probe's 25 Nov finding.
- **Not done:** the web build and a real phone. Both need a published build.
- **Rerun on merged main (1 Dec, evening)**, after the memory trims, the flight cuts and UI-05 were
  merged: the tour finished every stage (street 9.2 / 13.4, bedroom 8.6 / 12.1, mahjong 9.7 / 15.6,
  zoo 9.6 / 11.9, flight 40 m 13.0 / 16.8 at 3,644 draws, flight 100 m 7.0 / 8.3 at 3,480 draws;
  GPU 383 MB, static 664 MB), but `verify.gd` then hung before its screenshot and PASS lines
  (likely `frame_post_draw` with the window not drawn) and was stopped. Its three checks were
  **not judged** on this run, and it was not run again (verification budget).
