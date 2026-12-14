# Closed-door buildings, trial on the clothing store and hospital — 14 December 2026

How it works and how to convert another building:
[MODULAR_TOWN.md](../../guides/MODULAR_TOWN.md#closed-door-buildings--14-december-2026).

## Checks (all on a Mac)

| Check | Result |
| --- | --- |
| `verify.gd`, phone settings (view 80 m, load 100 m, at most 4 units) | 42 checks, 0 failed. Going in took 0.9 s (clothing) and 1.5 s (hospital) **on this Mac** |
| `verify_native.gd`, every building loaded | 9 checks, 0 failed. Godot printed "recursive_mutex lock failed" while quitting, after the checks |
| Local web build in the desktop app's browser, `?phone=1` | start, skipping the tutorial, tapping the clothing door, the loading screen and the complete store; no console errors |

## Views

Pictures are from the `verify.gd` run, except `clothing_3_far.jpg`: that run's camera missed the
store, so it was taken again from a better place. `verify.gd` now uses that place but was not rerun.

| | Clothing store | Hospital |
| --- | --- | --- |
| Outside, the inside not loaded | [front](clothing_2_front.jpg), [door and E](clothing_1b_prompt.jpg) | [front](hospital_2_front.jpg), [Dr. Li](dr_li.jpg) |
| From afar | [about 45 town units](clothing_3_far.jpg) | [about 50 town units](hospital_3_far.jpg) |
| Inside | [inside](clothing_4_inside.jpg) | [inside](hospital_4_inside.jpg) |

## Not checked

- **Any phone.** How long the loading screen lasts there, and whether the lag is better, is unknown.
- The hospital door in a browser; a saved place inside the hospital after a page reload.
- The tutorial played to its end on the web with the closed buildings still waiting (only its start
  and skipping it).
- Flying the roof helicopter away, the roof coin, and the hospital beds seen in the running game
  (the saved scene was checked: each bed is drawn once).
- The loading screen's text was changed to "Getting everything ready…" after these runs.
