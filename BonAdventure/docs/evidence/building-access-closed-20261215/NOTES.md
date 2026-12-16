# building_access after closed doors and the open-plan school (15 December 2026)

Only `docs/evidence/town-checks/check_building_access.gd` changed (not committed). This follows up
the four failures recorded as P3 in `docs/guides/FINAL_VERIFICATION.md`, "School open plan —
15 December 2026"; that guide was not edited here.

## Cause

Natively every unit is loaded at start, so the insides were already there. The failures came from:

- shut entrance door leaves (`Entrance_bakery_0`, `Entrance_supermarket_0`) across the café and
  market lines;
- the rebuilt school: `MainRoof` is now empty, and the old corridor line at z 222.8 crosses walls
  and furniture.

## Change

- `ensure_unit` + `Entrance_<key>_0.open(true)` for school, bakery and supermarket before the
  dimension and walk checks; `shut()` before the word checks, which run as before.
- "school 4.6 clear height" → ray checks of the roof underside: "school 6.1 clear height" (hall,
  corridor, classroom, library, canteen) and "school 8.6 sports and pool hall height".
- The old +x wing line → a walk from the front door to the playground and the +x wing (library),
  which is entered from the playground side. New lines: "school through the front door",
  "school corridor to the playground door", "school corridor out to the playground",
  "school playground to the +x wing", "school corridor into the +x wing" (label kept).
- All other checks are unchanged.

## Result

`python3 tools/run_checks.py --only building_access`, run once, `dev_focus.txt` = `all`:
**PASS, 501 checks, 0 failures** (36 saved doors, 36 school words, 89 market words).
Godot crashed on exit after the summary (exit -6); the runner judges by the summary.

| Former failure | Now |
| --- | --- |
| school 4.6 clear height | pass, as the 6.1 and 8.6 height checks |
| walk path clear: school corridor into the +x wing | pass (new route) |
| walk path clear: cafe approach and interior | pass (door open) |
| walk path clear: market entrance spine | pass (door open) |

Route coordinates were first tried with throwaway probe scripts outside the repository.

## Left as is

- "school -x link", "school -x link into its wing" and "school hall into the classroom x=…" still
  pass, but their names describe the 14 December layout.
- "school 24 x 18 floor" still measures `ApprovedShell/Floor`, the old front block, not the whole
  open-plan school.
