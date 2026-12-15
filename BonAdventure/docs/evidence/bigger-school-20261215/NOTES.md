# Four closed shops, a bigger school with the library — 14–15 December 2026

User request (14 Dec): close the supermarket, electronics store, bakery and sports store like the
other [closed-door buildings](../../guides/MODULAR_TOWN.md#closed-door-buildings--14-december-2026);
open up the school's front block, raise its ceilings, make it 1.5–2× bigger with the library, the
pool and the basketball court inside, and move the hospital and warehouse to make room. The old
library lot is lawn. Design and what was built:
[bigger school with the library](../../guides/TOWN_DESIGN_BRIEF.md) (section "Bigger school with
the library").

## Checks (on a Mac, each run once)

| Check | Result |
| --- | --- |
| `tools/check_runtime_resources.gd` | 602 checked, 0 failures |
| NPC registry check | 29 checks, 0 failed (Rosa now in unit `school`) |
| [`views.gd`](views.gd), phone settings (`VT_PHONE=1`) | 5 checks, 0 failed: no `library` unit, the front door loads the school, Rosa in the library, Library Helper there |
| [`../closed-buildings-20261214/verify.gd`](../closed-buildings-20261214/verify.gd), phone settings | 197 checks, 0 failed (all ten closed buildings) |

The first run of the closed-buildings check failed 4 supermarket checks because the test still
forced the supermarket into the first load; the test was corrected (no must-load units), the game
was not changed.

## Sizes (saved scene files)

| | Before (d0e8a96e) | Now |
| --- | --- | --- |
| School | 1.72 MB, plus the library 1.22 MB | 3.22 MB (library, pool and court inside) |
| Hospital (the target) | 1.95 MB | 1.95 MB |
| Supermarket / electronics / bakery / sports | 2.77 / 1.42 / 1.04 / 0.83 MB | 2.62 / 1.35 / 0.92 / 0.83 MB |

The school is **not** yet down to the hospital's size (the user chose "trim to near the hospital");
what to cut is the user's call.

## Fixed during the work

- The sports hall's 8.5 m ceiling baked as jagged light and dark patches: its 3 m pieces each got
  their own corner shade. `tools/light_bake.gd` now leaves ceilings above 6 m evenly lit
  (`TALL_CEILING`); only the school was rebaked with it.

## Views (phone settings)

[1 front](1_front.jpg), [2 old library lot, now lawn](2_old_library_lawn.jpg),
[4 far side](4_far_side.jpg), [5 front hall](5_front_hall.jpg), [6 front block](6_front_block.jpg),
[7 classroom](7_classroom.jpg), [8 sports hall](8_sports_hall.jpg), [9 pool](9_pool.jpg),
[10 library from the hall](10_library_from_hall.jpg), [11 library inside](11_library_inside.jpg).
[3 aerial](3_aerial.jpg) is blank sky: the camera is above what the phone setting draws (the same
happened in earlier aerial views).

## Not checked

- **Any phone** or web build: the loading time of the bigger school and of the four shops.
- `run_checks.py` related checks (`building_access`, `warehouse`, library game checks) and the
  full suite.
- `nearby_units_data.gd` and `bake_town_map.gd` printed their results and then crashed while
  quitting (exit 134 and 137); the written files were checked.
