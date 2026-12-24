# Doors — shared door components

User request, 13 November 2026: make doors a reusable component, update every door to it, and
leave no gap between the frame and the door. The user chose (13 Nov 2026): **mainly one uniform
door** (same design everywhere, colours may differ), three separate reusable components
(**door**, **sliding door**, **double door**), and the scope **walk-through doors plus static
(non-opening) doors**.

**Status (15 Dec 2026): migrated except the items listed under [what is left](#inventory-and-plan-what-is-left).**
Each unit has a step `shared_doors` in `scripts/buildings/<unit>.gd`, built with the helpers in
`scripts/buildings/shared_doors.gd` (`remove`, `remove_inside`, `place`, `wall`):
bank (18 Nov, [record](TOWN_DESIGN_BRIEF.md#bank-interior-refresh--18-november-2026)), the Pizza
and Burger entrance (23 Nov), and on 15 Dec the **police station (3), airport and tower (4),
hospital (2), warehouse (2) and home (11)**. The entrances of the closed-door buildings are
[loading entrances](#loading-entrance--14-december-2026), which wrap the same components.
The supermarket, sports, clothing and electronics doors have their own drawing since 24 Dec
(`"look": "shop"` in `data/buildings.json`, `scripts/world/shop_door.gd`).
Checks, per-unit views and results of the 15 Dec pass:
[docs/evidence/shared-doors-20261215/NOTES.md](../evidence/shared-doors-20261215/NOTES.md);
all doors before and after: `docs/evidence/doors-20261113/before.png`, `after.png`.

**Baking a door step on a merged shell.** Since 9 Dec the old frames and jambs are merged into
the unit's shell meshes, so a step can only remove them from the scene as it was before the
merge: `git checkout 33b31ff0^ -- BonAdventure/scenes/town/<unit>.scn`, then bake; the steps
recorded after that commit run again by themselves (the 15 Dec exterior pass did the same).
Restaurants, burger and taquería cannot be restored this way (they were split and edited inside
the merged shell).

## Files

| Piece | File | State |
| --- | --- | --- |
| Hinged door (shared builder: frame, leaf, panels, handles, sign, collision, registration) | `scenes/props/door.tscn`, `scripts/world/door.gd` | done |
| Double door (two leaves from the jambs, open together) | `scenes/props/double_door.tscn`, `scripts/world/double_door.gd` | done |
| Sliding door (pocket door, or hung on a wall face with a track) | `scenes/props/sliding_door.tscn`, `scripts/world/sliding_door.gd` | done |
| Double-door leaves open together | `scripts/core/door_animator.gd` `toggle()`: `door_partners` meta | done |
| Bake strips the built parts | `tools/bake_unit.gd` `strip_generated()`, "door parts" | done; stripped in every bake since 23 Nov 2026 |
| Standalone views | `docs/evidence/doors-20261113/components.gd` → `components.png`, `components-open.png` | done |
| Measurement of the old doors | `docs/evidence/doors-20261113/measure.gd` → `measure.json` (world units) | done |
| Before/after views of every door (56 views, both sides) | `docs/evidence/doors-20261113/capture.gd` + `views.json` → `before.png` (13 Nov), `after.png` (15 Dec; `views.json` now holds the doors' present places) | done |
| Migration steps | `scripts/buildings/<unit>.gd`, step `shared_doors`; helpers `scripts/buildings/shared_doors.gd` | done for bank, police, airport, hospital, warehouse, home |
| Open-and-walk-through check of every migrated door | `docs/evidence/shared-doors-20261215/verify.gd` + `doors.json` (`-- <unit>` for one unit), views `capture.gd` | done |

## Using the components

Instance a scene in the wall opening. Origin: the floor at the middle of the opening; the wall
lies in the local XY plane, its thickness along Z; +Z is the front. Sizes are in the parent's units.
Set `width` and `height` to the **clear opening**: the frame lines the opening from outside
(jambs and head overlap the wall, `wall_thickness + 0.03` deep so they never share a face with
it) and the leaf fills the opening exactly. That is how the zero gap is guaranteed.

| Export | Default | Meaning |
| --- | --- | --- |
| `width`, `height`, `wall_thickness` | 0.9, 2.1, 0.2 | clear opening, wall depth |
| `interactive` | true | false = a closed door that never opens (still the word "door", solid) |
| `leaf_name` | "Leaf" | leaf node name (double doors add " left" / " right") |
| `leaf_color`, `leaf_thickness`, `handle_color` | warm white, 0.05, steel | the uniform design: slab, two raised panels per face, lever handles both faces |
| `vision_glass` | false | upper panel becomes the shared window glass (`window.tscn`) |
| `sign` | NONE | WOMEN / MEN restroom figure on both faces (do not combine with `vision_glass`) |
| `hinge`, `swing_to_front`, `open_angle` | LEFT, true, 1.6 | hinged and double doors (double ignores `hinge`) |
| `swing_seconds` | 0 | 0 = the usual quick swing; above 0 a heavy door that takes this long, starting slowly and settling softly (`door_state` `seconds`, `door_animator.gd` `_heavy_swing`; the bank vault, 3.2 s, 23 Nov 2026) |
| `frame_visible`, `frame_width`, `frame_color` | true, 0.07, warm white | the frame |
| sliding only: `slide`, `slide_distance`, `face_offset` | TO_LEFT, 0 (= width + 0.05), 0 (pocket) | bar pulls instead of levers; `safe_slide` re-opens on the player |

Built at load (like `glass_window.gd`): parts carry the `door_part` meta and are not saved. An
interactive leaf gets a `door_state` meta; Main collects it at load
(`DoorAnimator.restore_editor_door_states`), so it becomes an interactable (E, click, tap) and
render culling leaves it unbatched. One shared unit box mesh and one material per colour.

### Loading entrance — 14 December 2026

`scenes/props/loading_entrance.tscn` (`scripts/world/loading_entrance.gd`) is the closed door of a
[closed-door building](MODULAR_TOWN.md#closed-door-buildings--14-december-2026). It wraps the three
doors above (`style` = single, double or sliding), closes the opening above a leaf taller than 2.75,
merges the parts to one mesh per leaf plus one for the frame, and has one interactable (E, click,
tap). Same origin as the other doors, +Z = outside. It only opens, shuts and emits `used`;
`closed_buildings.gd` makes one per `entrances` entry of `data/buildings.json` and does the loading.
Do not place it by hand in a building scene.

## Inventory and plan (what is left)

World-unit measurements of each door are in `docs/evidence/doors-20261113/measure.json`. Findings:

| Door(s) | Old build | Gap / issue | Planned component |
| --- | --- | --- | --- |
| Home, 11 (Front, Terrace, Hall, Study, 3 bedrooms, 3 bathrooms, Garage access) | frame mount `<X> door frame` with leaf `<X> door`; mount at scale 1 again since home step `door_heights` (13 Nov 2026; the house raise had scaled it ×1.8 in Y, when these measurements were taken: heights in `measure.json` are now 1.8× too big for the home) | opening 2.236 wide (world), leaf 2.06: about 0.09 each side; 0.03 at the head | **done 15 Dec 2026**: `door.tscn`; the root keeps the mount name `<X> door frame` and the leaf the name `<X> door` (tutorial names and paths unchanged); hinge, swing side and angle read from each old leaf; oak leaf, cream frame 0.2 wide, opening 1.72 × 2.8 |
| Bank Manager office, Vault entrance | flat sliding slab | slabs covered only part of each opening | **done 18 Nov 2026**: office `sliding_door.tscn`, vault `door.tscn` (steel, hinged), new wall pieces close the openings |
| Police Interview room, Holding cell | flat sliding slab | as bank | **done 15 Dec 2026**: `sliding_door.tscn` on the wall face (leaves `Interview room door`, `Holding cell door`, sound `cell` for the cell); a new wall piece closes the interview opening above 2.35. The "• E" labels over them were kept |
| Police Lineup room door | pivot + leaf, built by `police.gd` | 0.02 each side | **done 15 Dec 2026**: `door.tscn` |
| Airport restrooms (2) | pivot + leaf + icon, `airport.gd` `_restroom_door` | 0.02 each side | **done 15 Dec 2026**: `door.tscn`, `sign` WOMEN/MEN, navy frame |
| Tower deck door | glass slider on the deck face, `airport.gd` `tower_deck` | — | **done 15 Dec 2026**: `sliding_door.tscn`, `vision_glass`, slide 1.5 (tower check passes) |
| Hospital Pharmacy door (1.8 wide glass) | stiles + glass | — | **done 15 Dec 2026**: `double_door.tscn` with `vision_glass` (two leaves where there was one) |
| Hospital roof door | slab | — | **done 15 Dec 2026**: `door.tscn` |
| Warehouse entrance (glass slider), hall door | `scripts/world/warehouse.gd` `doors()` — **also rebuilt at runtime for the minigame copy** | 0.02 | **town warehouse done 15 Dec 2026** (step in `scripts/buildings/warehouse.gd`): glazed pocket `sliding_door.tscn` and `door.tscn` with vision glass. **Left:** `scripts/world/warehouse.gd` `doors()` still builds the old doors in the Stack & Pack copy (minigame code, not changed in this pass) |
| Static: airport Boarding door, Burger back door, Alta Cocina kitchen back door (two faces) | static slabs | — | airport Boarding door **done 15 Dec 2026** (`door.tscn`, `interactive = false`). **Left:** Burger back door and the Pizza kitchen back door: flat slabs on a solid wall with no opening behind, already merged into shells that cannot be restored to before the merge |
| Static: Chapel doors (two leaves standing open, `chapel.gd`) | open leaves | — | **nothing left**: the open leaves went with the chapel rebuild; the entrance is a loading entrance (double door) since 15 Dec 2026 |
| Pizza y Hamburguesas entrance (3.36 wide, walk-through gap behind two decorative glass doors) | facade glass, no collision | walk-through with no door | **done 23 Nov 2026**: `double_door.tscn` `Restaurants/Burger/Pizza and Burger entrance`, green glass leaves swinging in (step `pizza_burger_door` in `restaurants.gd`, [record](TOWN_DESIGN_BRIEF.md#restaurant-fixes--23-november-2026)) |
| Static: Alta Cocina entrance leaf and arched back door; Fine Dining facade door | on map facades / arched openings | need a look in `before.png` first | **left**: `Arched back door` and `Entrance door leaf` are merged into the restaurants shell (no mesh of their own any more); Alta Cocina's entrance itself is a loading entrance. **Done 15 Dec 2026** (restaurant finish): the Pizza and Burger kitchen `Back door` and Alta Cocina's `Kitchen back door` are shared static doors (`door.tscn`, `interactive = false`), one leaf on each face of the wall (`Back door` / `Back door inside`, `Kitchen service door` / `Kitchen service door inside`); the old slabs are gone (the Alta Cocina one was cut out of the merged shell with `room_finish.gd::remove_baked()`) |

Out of scope (user choice): vehicle doors, cabinet/locker/hutch doors, the home garage door, the
warehouse roll-up door, the barn doors, and the Mystery House minigame doors (`mystery_door.gd`).

### What is left (15 Dec 2026)

1. Alta Cocina: `Arched back door` (the dark arch inside the bar's bottle cabinet) and
   `Entrance door leaf` (the inside look of the loading entrance). Both are part of merged
   interior looks, not doors in a wall; left on 15 Dec, ask the user whether they are wanted.
   The other two fixed doors (Pizza and Burger `Back door`, Alta Cocina `Kitchen back door`)
   were replaced on 15 Dec, see the table above.
2. `scripts/world/warehouse.gd` `doors()` (Stack & Pack copy) and its `warehouse_exit` lookup in
   `warehouse_session.gd`: instance the components there too.
3. The school (rebuilt separately; not part of the 15 Dec pass).
4. Units with no door leaf to migrate: sports, clothing, electronics, bakery, supermarket,
   taquería, mystery, chapel (loading entrances only), furniture and the bank and police street
   entrances (open doorways), playground. Lifts, lockers, cabinets and the out-of-scope doors
   above stay as they are.
5. Checks that name doors use `<component>/<leaf_name>` (updated 15 Dec: hospital remodel,
   hospital polish, warehouse, police interior, police detective, tower deck, bath fixtures).
