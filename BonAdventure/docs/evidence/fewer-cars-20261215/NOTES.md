# Phone lag cuts: fewer cars, smaller flock, closed chapel and taquería, tutorial skip — 15 December 2026

Design record: [phone lag cuts](../../guides/TOWN_DESIGN_BRIEF.md#phone-lag-cuts-closed-chapel-and-taquería--15-december-2026).
Not reviewed by the user yet; no phone or web build tested.

## Cars and buses (base step `fewer_cars`)

[`verify.gd`](verify.gd), full town, window 1280×720: 6 checks, 0 failures. 16 regular cars became 8
(the player's car and the parked cars at the hospital, school, east delivery, sports, bakery,
clothing and restaurant lots); `SchoolBus` is the only bus; the warehouse pickup stays.
`base.scn` 14.96 MB → 14.75 MB.

| Warehouse front | School bus stop | Road by the warehouse |
| --- | --- | --- |
| ![](cars_warehouse.jpg) | ![](cars_bus_stop.jpg) | ![](cars_road.jpg) |

## Flock (barn step `smaller_flock`)

[`smaller-flock-20261215/verify.gd`](../smaller-flock-20261215/verify.gd): headless 9 checks, 0
failures (birds move, chicks follow Hen 1, eggs game parts kept); windowed 5 checks, 0 failures.
`barn.scn` 435 KB → 382 KB. [Yard](../smaller-flock-20261215/yard.jpg),
[chicks](../smaller-flock-20261215/chicks.jpg).

## Chapel and taquería closed

`closed` blocks in `data/buildings.json`; chapel steps `closed_entrance` and `closed_entrance_2`
(the second leaf had an auto-generated name, so the first step removed only one). Outside scenes:
chapel 19,142 triangles, taquería 1,877. Checked by
[closed-buildings `verify.gd`](../closed-buildings-20261214/verify.gd) (now twelve buildings);
results below.

## Tutorial skip

[`tutorial-skip-20261215/verify.gd`](../tutorial-skip-20261215/verify.gd): Skip pressed as the first
line shows; the player must stand, move and the loading screen must appear only while the fade is
black. Results below.

## Results
All on 15 December 2026, desktop Godot 4.7.2, `dev_focus.txt` = `all` except where named.

| Check | Result |
| --- | --- |
| fewer-cars `verify.gd` (full town, windowed) | 6 checks, 0 failures |
| smaller-flock `verify.gd` | headless 9/0, windowed 5/0 |
| closed-buildings `verify.gd` (12 buildings, phone settings, nearby loading) | 231 checks, 0 failures; chapel and taquería door, front, far, inside and way-out pictures looked at |
| `tools/run_checks.py --only runtime_resources,npc_registry` | 2 PASS (npc_registry crashed on exit after its summary, judged by the summary) |
| tutorial-skip `verify.gd` | first run 10 checks, 1 failure: the check counted the first loading screen, still fading out when Skip was pressed. The check now ignores screens already up, and app.gd also holds the dark screen (`hold_dark`) while its loading screen comes and goes. Re-run: 10 checks, 0 failures; loading screen came at darkness 1.00 |

Not run: the full suite, a web build, a phone.

## School floor plan (for the user's redraw)

[`school-floor-plan-20261215/plan.gd`](../school-floor-plan-20261215/plan.gd) (`VT_FOCUS=school`):
everything above 1.8 m hidden or cut away, walls traced dark where they cross the cut (gaps are
doorways), room names in English placed by hand. [Top-down](../school-floor-plan-20261215/plan_top.jpg),
[leaning from the front](../school-floor-plan-20261215/plan_tilt.jpg).
