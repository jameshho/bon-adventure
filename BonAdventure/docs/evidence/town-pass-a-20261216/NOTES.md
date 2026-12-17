# Town pass, group a (16 Dec 2026): home, school, hospital, chapel, playground

Starting point: commit 5f6ac62d. Runs used an isolated HOME and `VT_FOCUS=home,school,hospital,chapel,playground`
with `VT_SPAWN=none`, so they are **not full-town runs**. `dev_focus.txt` was not changed.
Scripts in this folder:
- `verify.gd` (headless) prints the seats, the sit tests, the word targets and the journal zones.
- `views.gd` renders the walkthrough contact sheets and the single named views.

How to run each one is written at the top of its file.

## What was looked at

- **Walkthrough.** Every unit was rendered from BonBon's eye height: grid points inside, each one looking 4 ways, plus each facade and two far views (23 contact sheets).
  - Five are kept here: `walkthrough-chapel-00`, `-playground-00`, `-home-00`, `-school-01` and `-hospital-01`.
  - I found no clear geometry bug in the reviewed sheets. Many grid cells land on roofs or inside walls; that comes from the grid, not the town.
  - Not reviewed: home 01/03/05, school 00/02/03/05/06, hospital 00/02/03 and playground 01.
  - Catch for views: when BonBon is far from a unit, the unit shows its far stand-in (simple shapes, grass). A view of a unit needs the player inside that unit. My first lab render broke because the player was still at home.
- **Seats.** Every node that `seating_controller.gd add_seats()` offers was tested: BonBon walked to it, sat, then stood up. Seat-like nodes that are *not* offered are listed too (`SEATNODE ... seats=0`).
- **Words.** For every word target I checked whether it is visible, can be clicked and which zone it falls in. I also compared each journal chapter's index (`data/journal_places.json`) with the live targets.

## Fixes

| Unit | Step / file | What changed |
|---|---|---|
| school | `high_seats` (scripts/buildings/school.gd) | The 8 canteen bench seats (0.6 m blocks with no word) now sit, each facing its table. The 3 "Interior finish" wall benches now sit too, facing away from the wall. Their mesh is baked into the room mesh, so each one gets `sit_position` (0, .47, 0). |
| chapel | `pew_seats` (scripts/buildings/chapel.gd) | The Organ bench (one 0.62 m block with no word) now sits, facing the organ. The pews are not changed (see "Seats that lose their word" below). |
| shared | `scripts/player/seating_controller.gd` | See the next section. |

Bakes: `tools/bake_unit.gd -- chapel` and `-- school` printed `CHAPEL pew_seats: organ bench faces (1.0, 0.0, 0.0)` and
`SCHOOL high_seats: sit_enabled on { "canteen bench": 8, "wall bench": 3 }`.

Before/after: before, none of these 12 seats was offered (`SEATNODE ... seats=0`). After, all sit:
- `school-canteen-bench-seated.jpg`
- `school-wall-bench-seated.jpg`
- `chapel-organ-bench-seated.jpg`
- `home-linen-sofa-seated.jpg`

### seating_controller.gd changes (for COMPONENTS.md)

1. **High stools and bar stools.** A `sit_enabled` node can have no flat top 0.55 m thick or less, for example a stool drawn as one mesh with its legs and top together. Such a node now sits on top of all its meshes, through the new `high_seat_top()`, when two things hold:
   - the merged bounds are at most `HIGH_SEAT_HEIGHT` (1.1 m) high;
   - they are at least 0.3 m deep and at most `HIGH_SEAT_WIDTH` (3.6 m) long, so a bench drawn as one mesh also qualifies.

   This is opt-in: only nodes with `sit_enabled` are affected, so existing seats keep their tops.
2. **Seats baked into the room mesh.** A `sit_enabled` node with no mesh of its own left sits at its `sit_position`, if it has one. Before, it was skipped.
3. **Sofa cushions drawn as `SeatCushion/Visual`** now count as cushions by their parent's name.
   - Before: the home "Linen sofa" got one seat on its frame, and BonBon faced the backrest.
   - After: it has 3 cushion seats, and the middle cushion reports `faces_away_from_back`.

Tested on the school lab and art stools (0.69 m single meshes). All 7 sat correctly: `seat_y=0.76 above_floor=0.77`, `off=0.00 turn=0deg stood=true`. They are not enabled in the shipped school; see below.

## Seats that lose their word (reverted; design question)

A seat is an Interactable, and `area_vocabulary.gd drop_interactables()` removes every word target on the Interactable's node *or under it* ("an interactable is not a word", user, 12 Nov 2026). I first enabled the stools, the pews, the home bed benches and the hospital beds. Verify run 2 then showed these chapters' indexed words with **no live target**, so those chapters could not be completed:

| Seat | Words lost | Chapter |
|---|---|---|
| School lab stools (3) and art stools (4) | stool (all 7 school targets) | School, Library |
| Chapel pews (8) | pew (only targets) | Church |
| Home "Bed bench" and @Node3D@3001 | bench (only home targets) | Home |
| Hospital beds (6) and stretcher (`bed_enabled`) | bed rail, blanket, examination bed, hospital bed, mattress, pillow, sheet, stretcher, treatment table, 24 of 28 wheels: 63 targets | Hospital |

So I removed those parts again:
- `bed_bench_seats` (home) and `bed_seats` (hospital) were dropped, and those scenes are back to 5f6ac62d;
- `high_seats` and `pew_seats` no longer touch stools or pews.

Verify run 3 matches the baseline again: every zone indexed = live, as in run 1.

**Question for the user:** should these stay unsittable, or should a seat keep its word?
- One way to keep the word: a `seat_keeps_word` meta in `area_vocabulary.gd`, like `talk_keeps_word` for NPCs, with the word counting as studied when BonBon sits. That needs `scripts/learning/area_vocabulary.gd` (shared), so I did not change it.
- Once that is decided, each re-enable is one line: `sit_enabled` on word "stool" / "pew" / the bed benches, and `bed_enabled` on the HospitalBed nodes.

## Seats table (verify run 3, focus run)

| Unit | Seat points | Sat | Not sat |
|---|---|---|---|
| home | 38 | 31 | 7 occupied by figures: Linen sofa cushion 3, @Node3D@1494, @Node3D@1508, Mahjong chairs 1 to 4 |
| school | 48 | 48 | 0 |
| hospital | 48 | 48 | 0 |
| chapel | 1 | 1 | 0 |
| playground | 4 | 4 | 0 |

- Every sit was `off=0.00 turn=0deg` and every stand-up was `stood=true`.
- `FACES_BACK(dot=-0.15..-0.19)` on the **side** cushions of 3-seat sofas is a false positive of the check. The armrests pull the averaged back centre sideways, so the check misreads the side cushions. The middle cushions report `faces_away_from_back`.
- The Linen sofa is tall: its cushion top is 1.05 m, the same as the home island stools. BonBon sits on its front edge with her feet hanging (`home-linen-sofa-seated.jpg`). That is a size matter, not a bug.

Still not seats:
- Design or word reasons: pews (8), stools (7), the home bed benches (2), the hospital beds and stretcher (above).
- The school courtyard Seesaw and both swing sets: no seat parts. These are play equipment, so they are a design question, not a bug.
- Correctly not seats: toilet seats, bed curtains, bedside cabinets, LabBench, workbench, car and helicopter door swings, flower beds, the slide bed, the "Music chairs rug", and the "Lounger cushion" (no mesh).

## Words and journal

| Finding | Where | Cause | Status |
|---|---|---|---|
| Church chapter showed 0 stickers | journal check | The check opened chapter id `chapel`. The chapel's zone and chapter id is `church` (name "Church"), and that chapter has 13 stickers; 22 words are indexed and all are live. | Not a bug in the game. Naming question: the building and its sign say Chapel / CAPILLA, but the chapter says "Church". |
| School chapter: 39 indexed words have no live target | `data/zones.json` | The `library` polygon (x 12.1..37.5, z 221.2..257.5, listed before `school`) covers the east part of the school. That part holds Wing B Room 1 (computer lab), the family poster, the merry-go-round, the water fountain and RetainedLearningObjects. These words resolve live to "library", while `journal_places.json` still lists them under School. | Proposal (shared data): trim the library polygon to the library, or regenerate `journal_places.json`. |
| Library chapter: "cushion" has no live target | library unit | The reading cushions are seats (Interactables), so their word is dropped. | Proposal: same question as "Seats that lose their word". |
| School shrubs (2) never clickable | `Map facades/SCHOOL/School planting` | Word "shrub" on empty Node3Ds with no pick body. | Proposal: give them a pick shape, or drop the word key if they are drawn elsewhere. |
| Chapel "Tower roof" not clickable | `RelocatedSites/Chapel/Bell tower/Tower roof` | Word "roof" on a MeshInstance3D with no pick body. "roof" is still learnable on the chapel roof. | Low priority: a pick area could be added in a chapel step. |
| Chapel front stained glass windows (2) | `Map facades/CHAPEL/Chapel front/Front wall` | 13 pick bodies but not word targets; the cause is unknown. "window" is learnable on the 11 other chapel windows. | Low priority, look into later. |
| Hospital targets report `visible=false` | Floor1 FacadeGlass/Body, Planter, MonitorStand, ImagingDoorPlaquePanel | Nothing hidden in the scene file, so something hides them at runtime (possibly closed-room visibility). | Not resolved; it could be a quirk of the headless check. |

No new words are proposed. I found no visible object in these units that clearly lacks a word and has an obvious word.

## Checks (exact)

- `verify.gd` run 1, before changes: `TOWN PASS A VERIFY: 0 failures`, `SIT SUMMARY: 125 seat points, 119 sat`.
- `verify.gd` run 2, with all seats enabled: `TOWN PASS A VERIFY: 0 failures`, `SIT SUMMARY: 160 seat points, 153 sat`. The ZONE lines showed the word losses above, which led to the revert.
- `verify.gd` run 3, final: `TOWN PASS A VERIFY: 0 failures`, `SIT SUMMARY: 139 seat points, 132 sat (others occupied or unreachable)`, `WORD TARGETS per unit { "hospital": 291, "school": 337, "chapel": 58, "playground": 19, "home": 233 }`. These are the same totals as run 1. Godot aborted at exit (134) after the summary.
- `tools/run_checks.py --only runtime_resources,building_access,seats_swan_boats`: all PASS (full town; the runner sets `VT_FOCUS=all`). The exact lines were:
  - `Runtime resources: 612 checked; 0 failures`
  - `BUILDING ACCESS: 501 checks, 0 failures`
  - `SEATS AND SWAN BOATS: 0 failures`

  building_access and seats_swan_boats exited 134 after the summary and were judged by it. Godot was run through the shared two-copy queue (`--godot <scratch>/godot-run.sh --jobs 1`). The known airport 40/41 seat failure did not appear in this run.
