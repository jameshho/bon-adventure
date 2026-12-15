# Closed-door buildings — 14 December 2026

First a trial on the clothing store and the hospital (committed in 5341179b), then, after the user's
phone test ("this feels better"), Alta Cocina, the Mystery House, the airport (terminal and tower)
and the school, which was also remodelled into one building round its playground.

How it works and how to convert another building:
[MODULAR_TOWN.md](../../guides/MODULAR_TOWN.md#closed-door-buildings--14-december-2026). The school's
design: [one school building](../../guides/TOWN_DESIGN_BRIEF.md#one-school-building--14-december-2026).

## Checks, all six buildings (on a Mac)

| Check | Result |
| --- | --- |
| `verify.gd`, phone settings (view 80 m, load 100 m, at most 4 units) | 163 checks, 0 failed (second run, after fixes) |
| `verify_native.gd`, every building loaded | 37 checks, 0 failed. Run before the last changes to how a door is found and to the words shown outside; not rerun |
| `run_checks.py`, 20 related checks | 15 PASS, 1 KNOWN (`map_facades`), 4 NEW, all four from checks that still expected the old school, see below |
| Local web build in the desktop app's browser, `?phone=1` | School and Alta Cocina: front, shut door, tap, loading screen, inside. Reloading the page while inside the school came back inside it. No console errors |

### The four NEW results

No game file was changed for these; the checks were corrected and rerun, and all four then PASS.

| Check | Why it failed | Correction |
| --- | --- | --- |
| `warehouse` | Merged school meshes now span the campus, and the counter's mesh is merged into its room | Measures the front block's floor and the desk top's own node |
| `grammar_class` | The months poster was moved on purpose | Expects the new place |
| `building_access` | Walk paths followed the old open school | New paths: front door, hall, corridor, both wings, both classrooms. Needed three reruns, because the first new paths clipped door frames and a wall corner |
| `seats_swan_boats` | Two airport café chairs were approached from 1.1 away, where the spot is blocked | Approaches from 0.8. A separate probe found every chair can be taken from several sides |

## Earlier run, the trial's two buildings

`verify.gd` 42 checks and `verify_native.gd` 9 checks, 0 failed. Going in took 0.9 s (clothing) and
1.5 s (hospital) **on this Mac**. On the local web build: the start, skipping the tutorial, the
clothing door, the loading screen and the complete store.

## Views

| | Outside, the inside not loaded | From afar | Inside |
| --- | --- | --- | --- |
| Clothing store | [front](clothing_2_front.jpg), [door and E](clothing_1b_prompt.jpg) | [far](clothing_3_far.jpg) | [inside](clothing_4_inside.jpg) |
| Hospital | [front](hospital_2_front.jpg), [Dr. Li](dr_li.jpg) | [far](hospital_3_far.jpg) | [inside](hospital_4_inside.jpg) |
| Alta Cocina | [front](restaurants_2_front.jpg) | [far](restaurants_3_far.jpg) | [inside](restaurants_4_inside.jpg) |
| Mystery House | [front](mystery_2_front.jpg) | [far](mystery_3_far.jpg) | [inside](mystery_4_inside.jpg) |
| Airport | [front](airport_2_front.jpg) | [far](airport_3_far.jpg) | [inside](airport_4_inside.jpg) |
| School | [front](school_2_front.jpg) | [far](school_3_far.jpg), [from above](school_l_aerial.jpg) | [inside](school_4_inside.jpg), [hall](school_d_hall.jpg), [classroom](school_e_class.jpg), [science room](school_g_science.jpg), [corridor](school_h_corr.jpg), [playground](school_j_yard.jpg) |

## Not checked

- **Any phone**, for the four new buildings: how long the loading screen lasts and whether the lag is better.
- The airport and Mystery House doors in a browser.
- The grammar class played to its end in the remodelled room.
- The tutorial played to its end on the web with the closed buildings still waiting.
- Flying the roof helicopter away and the roof coin at the hospital.
- The full suite.
