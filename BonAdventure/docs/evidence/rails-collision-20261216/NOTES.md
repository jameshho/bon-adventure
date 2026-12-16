# Rails collision (16 Dec 2026)

User report: the player walks through rails (railings, handrails, rope barriers, the school bus
stop's "Shelter back rail"). User decision: "Walk through them" is a bug, so rails at walking
height get collision. This folder is the survey, the fix for the free units (bank, hospital,
school; clothing, electronics and taqueria needed nothing) and the list still to fix in units
other helpers owned on 16 Dec.

Files:

- `scan.gd`: survey. Lists every mesh named like a rail (rail, fence, guard, balust, banister,
  barrier, parapet, queue, stanchion, rope) in the whole town, including the pieces the shell
  bake merged away (read from the pre-merge scenes of commit 26361a99, `VT_OLD_SCENES`), and
  probes 6 cm boxes along each piece's own long axis against layer 1 | figures (256) to see
  whether a body covers it. Writes a TSV (`VT_SCAN_OUT`).
- `inspect.gd`: prints the target nodes (class, world position, basis, children, mesh AABB).
- `verify.gd`: capsule walks (0.3 m radius, 1.6 m, as library-shelves-20261111) across each
  fixed rail, plus open-lane checks and a body check for the bus stop rail. Writes nothing.

Run them like any check: `HOME=<scratch> VT_FOCUS=all VT_SPAWN=none godot --headless --path .
--script res://docs/evidence/rails-collision-20261216/<script>.gd` (scan also needs
`VT_OLD_SCENES=<folder of old .scn>` and `VT_SCAN_OUT=<file>`).

## Survey (scan of 1243 rail-like pieces, whole town, dev_focus `all`)

"Height" is above the floor found below the piece. "Covered" is probe boxes that touch a body.
Only pieces that matter or that a reader might expect to be fixed are listed; covered rails
(hospital stair handrails and parapets, base bridge railings and fence rails, clothing rails,
airport deck rails, school bus bottom rail, door leaf rails) are left out.

| Unit | Rail (node) | World position | Height | Before | After | Matters? |
|---|---|---|---|---|---|---|
| bank | Queue rope, Queue rope2 (word "queue") | x 172.2-175.0, z 142.35 / 137.80 | 1.29-1.40 m | 0/11 | body "Queue rail solid" | yes: rope barrier at chest height |
| bank | Queue post..post4 | x 172.25 / 174.98 | 0-1.43 m | 0/5 (Area3D only) | "Queue post solid" | yes |
| bank | Glass top rail | on the teller counter, 1.8 m | - | 0 | - | no: on the counter, behind it |
| hospital | Floor3/Room3 TherapyRail1, TherapyRail-1 (parallel bars) | x 76.05 / 78.65, z 322.1-326.0, floor 14.56 | 1.37-1.50 m | 0/15 | "Therapy bar solid" | yes |
| hospital | TherapyPost..Post4 | ends of the bars | 0-1.43 m | none | "Therapy bar post solid" | yes |
| hospital | Elevator CabinHandrail, helicopter door rails, bed/stretcher rails, pharmacy door rail | - | - | - | - | no: against walls, on vehicles or furniture parts |
| school | Bus stop / Shelter back rail (merged into "Bus stop merged boxes") | (-13.0, 0.26, 268.84) | 0.22-0.30 m | none (the back glass above it is solid) | "Shelter back rail solid" | yes (named by the user) |
| school | Front lot bike rack (Bike rack rail, legs, tops) | x 43.65-47.35, z 283.66 | 0-1.07 m | none; four hoops behind parked bicycles | "Bike rack solid" (one box) | yes |
| school | Slide ladder rails, chute rails; swing ropes; monkey bars | courtyard | - | - | - | no: parts of play equipment (ladder you climb, ropes that move, bars 2.9 m up) |
| school | Pool ladder rail | (26.26, 0.97, 362.24) | 0.07-1.89 m | 0/7 | - | no: pool exit ladder; a body would block getting out of the pool |
| police | Interior/Viewing rail + Rail post | rail x -202.41, z 94.1-100.2; post z 100.07 | rail 1.26-1.34 m | 0/24, 0/5 | "Viewing rail solid", "Viewing rail post solid" | yes |
| supermarket | MarketInterior/Queue (word "queue"), one prefab mesh "Queue model": two posts at world x -182.52 +/- 1.04, z 153.01, rope between | 0.13-1.39 m | 0/9 | not fixed (held, see below) | yes, but it stands across the approved market cross aisle |
| clothing | Clothes rail, Rail shelf | - | - | covered | - | nothing to do |
| electronics | Display parapet, coping | facade 7-10 m up | - | - | - | no: high trim |
| taqueria | (none found) | - | - | - | - | - |

## What changed

- `scripts/buildings/roof_solids.gd`: new `add_box(parent, title, world_box)`; reuses
  `body_for()` (StaticBody3D, layer 1, BoxShape3D) and converts a world-metre box explicitly into
  the parent's frame (town scale 1.3, quarter turns). Additive: no existing step changes.
- `scripts/buildings/bank.gd`: step `queue_solids` (after `facade_cleanup`): 6 boxes, each under
  its own rope or post root.
- `scripts/buildings/hospital.gd`: step `therapy_bar_solids` (after `side_windows`): 2 rails +
  4 posts under their own MeshInstance3D nodes.
- `scripts/buildings/school.gd`: step `rail_solids` (after `reading_seats`, `bus_stop_merge`):
  the shelter back rail (under its own empty root, inside the "bus stop" word root) and one box
  for the bike rack (under "Bike rack rail").
- `scripts/buildings/police.gd` (unit freed later on 16 Dec): step `rail_solids` (after
  `exterior_sides`): the viewing rail and its post.
- Baked: `scenes/town/police.scn`, `scenes/town/bank.scn`, `hospital.scn`, `outside/hospital.scn`, `school.scn`,
  `outside/school.scn`. Bank and hospital scenes were unmodified in git before the bake; the
  school scenes already held the school helper's uncommitted bake (16 Dec) and were baked on top,
  not restored. Each bake ran exactly its one new step.

The boxes match the visible pieces (rope 0.10 m, bars 0.10 x 0.13 m, posts 0.10-0.17 m); the
bank's queue lane (4.5 m) and the 2.6 m walk between the therapy bars stay open.

## Checks (16 Dec 2026, dev_focus `all`)

Second round (police; supermarket tried and reverted): `RAILS VERIFY: 22 checks, 1 failures`
(the same hospital Footprint failure; both police walks "stopped by Viewing rail solid"; the
supermarket walks, since removed from verify.gd, were "stopped by Queue barrier solid").
run_checks `--only runtime_resources,building_access,police_interior,police_detective,police_officer,grocery_checkout,shop_basket`:
all PASS except building_access NEW 1: "walk path clear: market cross aisle z=42 [(-41.75, 0.1, 42.0),
(-41.5, 0.1, 42.0), (-41.25, 0.1, 42.0)]" (supermarket-local), caused by the supermarket queue box.
The supermarket step and its bake were reverted (`git checkout` of supermarket.gd and its two
scenes, which were clean before); building_access then PASS again.

**Held, needs a decision:** the supermarket queue barrier (posts and rope) stands across the
approved "market cross aisle z=42" (check_building_access.gd; compact layout 18 Nov 2026). A solid
barrier closes that aisle. Options: (a) move the Queue word root out of the aisle (a layout change:
user's call), then add the one box (`add_box(Queue, "Queue barrier", AABB(Vector3(-183.62, .13,
152.96), Vector3(2.20, 1.26, .10)))` in world metres, as a last step "rail_solids" in
supermarket.gd); (b) collision on the two posts only (the rope stays walk-through).

First round, `verify.gd` before the fix: `RAILS VERIFY: 18 checks, 10 failures` (every rail walk passed
through; lanes clear). After: `RAILS VERIFY: 18 checks, 1 failures`:

- ok: all four bank rope walks "stopped by Queue rail solid"; bank lane clear.
- ok: three of four therapy bar walks "stopped by Therapy bar solid"; walk between bars clear.
- FAIL `hospital therapy bar west, south half: stopped by Footprint at (77.8, 15.38, 323.0)`:
  an existing body ("Footprint", something standing between the bars at z 323) stops the
  capsule before it reaches the bar. Not a rail problem; the same bar stops the north-half walk.
- ok: bike rack hoops 1-4 stopped by the parked bicycles' "Footprint" (before and after),
  hoop 5 by "Bike rack solid".
- ok: "school Shelter back rail has a body at its centre: [Shelter back rail solid]". The two
  "walking in from behind" capsule walks start against the loop road kerb
  ("Loop road sidewalks_col"), so they prove nothing about the shelter; the back glass already
  stopped walkers there.

run_checks (`--only runtime_resources,building_access,hospital_remodel,hospital_departments,bank_rework,bank_teller,grammar_class,rooftops`):
PASS runtime_resources, building_access, hospital_departments, bank_rework, bank_teller,
grammar_class, rooftops; hospital_remodel "NEW" with 114 "Walk blocked toward (...)" failures, the
known 114 "Walk blocked" failures the coordinator listed (same count; not caused by the therapy
bars, which are on floor 3 away from those walks). rooftops also reported "FIXED: Walkable normal
above (Barn roof lining Barn interior|MainRoof Barn)" (barn work by another helper, not this
change). Godot exited 134 after each summary; judged by the summary labels.

## Round 3 (16 Dec 2026): airport, home, playground, swan boats

Freed after the grey-ground helper: base, warehouse, airport, barn, playground, home.

What changed:

- `scripts/buildings/roof_solids.gd`: new additive `add_bar(parent, title, from, to, width,
  thickness)`, a tilted box along a world centre line (for sloped handrails). `add_box()` and
  `body_for()` are unchanged, so no other unit's bake changes.
- `scripts/buildings/airport.gd`: new last step `rail_solids` (after "remove_travel_hub"):
  "Queue tape solid" (2.86 x 0.08 x 0.04 at the tape) and "Stanchion post solid" in
  Terminal/Interior, and 14 "Stair balustrade solid" bars under ControlTower/Interior/"Stair
  balustrades". These follow `tower_stair_rails`' own runs (same STAIR_* constants): each sloped
  flight and each landing flat is a band from the nosing line up to the handrail top (0.88 m),
  0.075 m (room) thick, in the 0.4 m gap between flights A and B. The empty top level keeps its
  existing invisible "Opening guard". Baked airport.scn and outside/airport.scn. The bake printed
  "airport rail_solids: queue tape, stanchion and 14 stair balustrade bars".
- `scripts/buildings/home.gd`: new last step `rail_solids` (after "shared_doors"): "Pool handrail
  solid" (a sloped bar along the rail, (22.35, -0.13) to (24.57, 1.23) at z 21.38, 0.09 m) and
  "Pool handrail post solid". The pool steps stay open, and the pool exit ladder was not changed.
  Baked home.scn.
- `scripts/buildings/base.gd`: comment only. The zoo note now says animals are studied "from within
  12 m (interaction_controller.gd INTERACT_DISTANCE)" (was 8 m). There is no new base step and no
  base bake, so base.scn keeps the grey-ground helper's bake untouched.
- Playground: nothing changed. The play towers' long (z) edges already have bodies: the "Deck
  panel" bodies stop a 0.2 m ball 0.5 m above the deck (verify walks below). The short (x) edges
  are open, but the deck is 2.2 m up with no ladder, slide or steps. The tower base body is 1.94 m
  tall and the player's jump is 8.3^2 / (2 x 22) = 1.57 m, so a walking player cannot reach the
  deck (only with the debug infinite jump). The deck edge is not open to the player in play, so it
  was skipped.
- Swan boats: nothing changed, but a decision is needed. Players can be on the deck (the "Swan boat
  collision" AnimatableBody has Deck, Swan and Bench shapes; a bench's stand_position leaves you
  on the deck). The side rails ("Swan boat side rail", about 0.65 m above the deck, from the bow
  to the swan) have no shape. The rail's world x is about -46.76 (Swan boat) at z 160.35..168.8.
  Not applied, because:
  1. That body is built in `swan_boat.gd` `setup()` and saved in base.scn, so the fix is a base
     bake (a new base step adding shapes to both boats' "Swan boat collision").
  2. It changes how you leave a boat. With solid sides you can only step off over the bow, or
     jump the rail (1.57 m jump), and a boat moored side-on to the dock would be fenced off from
     the dock. The saddle's "sit_reach" boarding from the dock still works.

  If wanted, the exact fix is a base step after "drive_stems". For each `Swan boat*` root, add two
  `CollisionShape3D` "Side rail" boxes to its `Swan boat collision` body at local
  `(+-1.03, .98, -.6)`, size `(.07, .55, 6.5)`. Measure each against its side rail mesh before
  baking. Then refresh the boat's `exclusions` (the shapes join the same body, so its RID is
  already excluded from the hull sweeps).

Round 3 `verify.gd` (adds walks for the queue tape (2), tower stair flights 1 and 2 (balls at the
rail), pool handrail (ball) and the playground decks' panel edges (3)): `RAILS VERIFY: 28 checks,
1 failures`:

- ok `airport queue tape, west: stopped by Queue tape solid at (-143.6, 0.92, 323.9)`, and the
  same for east.
- ok `airport tower stair balustrade, ground flight (ball): stopped by Stair balustrade solid at
  (-95.65, 2.54, 322.92)`; second flight stopped by "Stair balustrade solid6" at y 9.69.
- ok `home pool handrail (ball at the rail): stopped by Pool handrail solid at (23.46, 0.55,
  21.24)`.
- ok, before any change: the playground west tower north and south edges and the east tower south
  edge were all stopped by the existing Deck panel bodies.
- The only FAIL is the known hospital "Footprint" walk from round 1.

run_checks (`--only runtime_resources,building_access,rooftops,park_terrain,seats_swan_boats,aircraft,elevator_call_button,bath_fixtures`):

- PASS: runtime_resources, building_access, rooftops, park_terrain, aircraft,
  elevator_call_button.
- rooftops still reports "FIXED: Walkable normal above (Barn roof lining Barn interior|MainRoof
  Barn)". This comes from the barn work; data/expected_check_failures.json needs that entry
  removed, which I left alone.
- NEW `bath_fixtures`, 4 failures, not caused by this change: "E at the bowl sits on the toilet
  without flushing", "seated over the bowl (toilet-local (0.0, 0.05, 1.400002))", "seated, a
  click on the lever does nothing", "E stands up again, clear of the toilet". It fails the same
  way with all three of this round's scenes stripped of the new bodies (A/B run, then restored
  byte for byte). This is the home house toilet's E-to-sit, probably from the concurrent
  interaction/door work (interaction_controller.gd, interactable.gd, door_animator.gd are
  modified by other helpers).
- NEW `seats_swan_boats`, 1 failure: "airport seats sat on intended seat: 40/41" (the seat at
  terminal-local (11.6, 0.58, 5.82), world (-109.72, 0.75, 326.07); focus went to a neighbouring
  chair). The check's start point for that seat overlaps the "Gate desk" body, so the player is
  pushed 0.84 m in x before focusing, and which chair wins then depends on the scene. A/B:
  - all new bodies removed (airport + home): PASS, twice;
  - only the queue tape and stanchion removed: still 40/41;
  - only the 14 stair bars removed: still 40/41;
  - only the home bodies removed: still 40/41.
  No new body is within 6 m of that seat (nearest: the stair bars, 14 m away), so this is the
  check's start point inside the Gate desk, not a blocked seat. Suggested fix, not applied
  (shared check): start that row's approach at `s.forward*1.1` plus a capsule_clear() nudge, or
  move the start out of the Gate desk. If the coordinator prefers, removing the stair bars and
  queue bodies again is a clean revert (`airport.gd` step plus airport rebake).
- Godot exited 134 after each summary; judged by the summary labels.

## Still to fix (as of round 3)

Done: bank, hospital, school, police (rounds 1 and 2); airport and home (round 3); playground and
clothing/electronics/taqueria needed nothing. Waiting for the user: supermarket (see "Held") and
swan boats (see round 3). Wall trims and other skips below still apply.

### Original list (16 Dec, before rounds 2 and 3)

Freed later on 16 Dec: supermarket, restaurants, burger, sports, furniture, bakery, police,
chapel, mystery. Of these only police (fixed) and supermarket (held) had rails that matter;
restaurants (Pizza wainscot rail), chapel (chair rails), bakery (dado rail) are wall trims, and
burger, sports, furniture and mystery had no uncovered rail at walking height (sports "Jump rope"
handles are shop stock on a shelf).

Each fix is the same pattern: a new last step in the unit's script calling
`preload("res://scripts/buildings/roof_solids.gd").add_box(<rail's own root>, "<title>",
AABB(<world min>, <world size>))`, then `tools/bake_unit.gd -- <unit>`. World boxes below are
from `scan.gd` (centre, size).

| Priority | Unit | Rail (node) | World centre / size | Fix |
|---|---|---|---|---|
| P1 | supermarket | MarketInterior/Queue | see "Held" above | decision first: it blocks the market cross aisle |
| P1 | airport | Terminal/Interior/Queue tape + Stanchion post(s) | tape (-142.87, 1.34, 324.22) / 2.86 x 0.08 x 0.04; post (-144.30, 0.73, 324.22) / 0.09 x 1.23 x 0.09 | like the bank: one box per tape and post |
| P1 | airport | ControlTower/Interior/Stair balustrades (Stair handrail, Stair base rail, balusters, newel2) | handrail (-95.51, 3.08, 322.92) / 0.10 x 3.48 x 5.19 (sloped) | one sloped box under "Stair balustrades": a box rotated to the stair pitch (`add_box` is axis-aligned; add a rotated variant or a thin panel from the base rail to the handrail), 0/24 covered |
| P2 | home | Pool handrail + Pool handrail post | (23.46, 0.55, 21.38) / 2.26 x 1.44 x 0.09; post (24.57, 0.61, 21.38) | boxes on the pool deck side only; keep the pool steps open |
| P2 | playground | West / East play tower Deck rail | (82.20, 3.06, 242.15) and (71.20, 3.06, 244.65), 2/10 covered | check in a render whether the deck edge is open; if so a rail box along it |
| P3 | base | Swan boat / Swan boat2 side rails and rail posts | e.g. (-46.76, 0.98, 164.58) / 0.07 x 0.07 x 8.45 | only if players walk on the swan boat dock; posts stand in water (floor 2.3 m below) |
| skip | chapel, restaurants (Pizza), barn coop, bakery | Chair rail, Wainscot rail, Coop wainscot rail, Dado rail | on walls | wall trims, already against solid walls |
| skip | chapel, barn, school, playground | ladder rails, bell rope, roost rail, swing ropes | - | climbing/moving parts or out of reach |
| skip | home | SubaruOutback roof rails | on the car roof | vehicle |
| skip | warehouse | parapet (high), work table rail (furniture), truck side guards (vehicle) | - | - |

No shared mechanism (Main helpers, prop scripts) was changed. The only shared edits are the
additive `roof_solids.add_box()` and `roof_solids.add_bar()`.
