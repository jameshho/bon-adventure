# Click distance (16 Dec 2026)

User request: "make stuff clickable at a further distance."

## What changed

| Constant / field | Before | Now | Used for |
| --- | --- | --- | --- |
| `interaction_controller.gd` `INTERACT_DISTANCE` | 8 m | **12 m** | a click or tap on a plain word opens its card; between this and `EXTERIOR_DISTANCE` the "Walk closer" toast shows; the open card closes past this + 1.2 m |
| `interactable.gd` `click_distance` (new, opt-in) | – | 0 = `prompt_distance` + `CLICK_SLACK` (unchanged) | horizontal reach of a click or tap *on* the object (not E, not the badge) |
| `door_animator.gd` `DOOR_CLICK_DISTANCE` (new) | 2.4 + 0.6 m | **6 m** | room doors (every `main.doors` leaf, 37 in the full town) |

Unchanged: `EXTERIOR_DISTANCE` 40 m, `COARSE_RANGE` 18 m, `MAX_RISE` 2.6 m, `CLICK_SLACK` 0.6 m,
every `prompt_distance` (E and the focus badge).

### Why these numbers

- **12 m for words**: 1.5 times the old reach; covers the far side of a typical room or shop
  aisle and across a street, while a word label on a laptop screen is still large enough to aim
  at. Larger reach starts to compete with the exterior-word band (40 m) and makes the card's
  walk-away dismissal (reach + 1.2 m) feel sticky.
- **The E badge keeps its distances.** The focus pass still uses each interactable's
  `prompt_distance`, so the badge does not jump to something far when a near thing is meant;
  only an explicit click or tap reaches farther. Aimed-at items still need to be in prompt range
  to become the focus (verified: a door 5 m away is clickable but not focused).
- **Interactables are opt-in, doors only.** Seats and vehicles move the player into them, NPC
  talk starts close-up dialogue, and many game pieces (eggs, warehouse goods, animal feeding,
  minigame stations, the warehouse exit, mystery doors) use their reach as a game rule, so a
  blanket longer click reach would break them. A room door opened or closed from across the room
  is harmless: 6 m stays under `PLAYER_NEAR` (4 m) + a leaf's width, so the "door would hit the
  player" test (P3-07) still covers every click that could reach a closing leaf.

### Occlusion

The aim ray (`aimed_hit()`) returns the first collider, so a word behind a wall, floor or another
building is never picked: no change was needed. The longer reach only matters where the word is
actually visible (through a doorway, across a room or street). No extra visibility check was
added (no code hides interiors while their colliders stay active).

## Files changed

- `scripts/player/interaction_controller.gd`: `INTERACT_DISTANCE` 12; `click_reach(item)`;
  `_clickable()` now uses `_too_far()` (same rule, one place).
- `scripts/core/interactable.gd`: `click_distance` export.
- `scripts/core/door_animator.gd`: `DOOR_CLICK_DISTANCE` 6, set on room doors.
- `scripts/learning/mystery_session.gd`: comment only (mystery doors use their own 2.6 m reach,
  not `INTERACT_DISTANCE`; the hall clamp is unaffected).
- `docs/evidence/town-checks/check_interaction.gd`: the "beyond interaction distance" step now
  stands `INTERACT_DISTANCE + 2` m away instead of a fixed 10 m (was 12.5 m to the hit, which was
  only just past the new reach).
- `docs/guides/ARCHITECTURE_REVIEW_PART1.md` (Interactable and Click / tap rows) and
  `docs/guides/COMPONENTS.md` (Interaction bullets).
- New: this folder's `verify.gd`.

Other users of the constants, unchanged: `docs/evidence/electronics-interior-20261101/verify.gd`
and `electronics-makeover-20261118/verify.gd` use `INTERACT_DISTANCE` as the pickable range
(more lenient now); `mystery-door-reach-20261125/verify.gd` uses `MAX_RISE`;
`game-exits-20261125/verify.gd` checks a door 11.3 m away is too far (still true at 6 m).
Not edited (building file, other helper): `scripts/buildings/base.gd` zoo comment "animals are
studied from within 8 m" is now stale (12 m).

## Checks

`verify.gd` (full town, `VT_FOCUS=all VT_SPAWN=none`, headless): **CLICK DISTANCE: 14 checks, 0
failures (room doors 37)**. It builds a test room 400 m above the town and checks: a word 11.3 m
away is picked and its card opens; a word ~10 m away (inside the reach) behind a wall is not picked
and the click shows no card and no toast; a word 16.8 m away is not picked and says "Walk closer";
a door 5 m away is clickable and used but not focused by E; 8 m away it is too far ("Walk
closer"); within 1.5 m the badge focuses it; all 37 town interactables with a `click_distance`
are room doors.

`tools/run_checks.py --only runtime_resources,interaction,game_exits,mystery_door_reach,seats_swan_boats,vehicle_doors,tutorial`
(isolated HOME, `dev_focus.txt` = `all`):

| check | result | label |
| --- | --- | --- |
| runtime_resources | PASS | |
| interaction | PASS | `PASS: interaction targeting, cards, signals, interactables (...) dismissal and range` |
| game_exits | PASS | `GAME EXITS: ... 0 failures` (Godot exit 134 after the summary) |
| mystery_door_reach | PASS | `MYSTERY DOOR REACH: ... 0 failures` (exit 134) |
| seats_swan_boats | PASS | (exit 134) |
| vehicle_doors | PASS | (exit 134) |
| tutorial | NEW, 3 | `TUTORIAL: 179 checks, 3 failures`: `guide / friend_1 / friend_2 never moved during the market act` |

The tutorial failures check that the cast stands exactly still (< 5 cm) at the market while the
player shops; that path uses no word click or interactable click reach. Other helpers were
editing `scripts/buildings/base.gd` and other building scripts/scenes in the same working tree
during this run, so it is most likely unrelated, but it was not re-run (budget rule) and is not
proven unrelated. Re-check it once the parallel building work has landed.

## Limits

- Headless only: no rendered check of how a 12 m word looks or how easy it is to aim at.
- The minigame checks (`minigame_launcher`, `minigame_progression`) were not run: minigame
  interactables keep their reach and word cards are off while a game runs.
- Only room doors got a longer click reach; ask the user before extending it to other kinds.

**Later the same day:** the tutorial failures were a stale check, not this change. Since bdc7ec8f
(15 Dec), the act places the cast outside the store after shopping. The check now reads those spots
from `data/tutorial.json`; rerun **PASS** (see FINAL_VERIFICATION, 16 Dec, later).
