# The player as Santa (24 Dec 2026)

User: "add a santa costume along with the santa hat and have the main character [wear] the costume and the hat, and
the NPCs can adjust later."

| Front | Side | Back |
| --- | --- | --- |
| ![](santa-front.jpg) | ![](santa-side.jpg) | ![](santa-back.jpg) |

[Walking](santa-walking.jpg), [the game's own view](santa-game-view.jpg), [sitting](sit-pig.jpg), motorbike
[front](ride-motorcycle-pig.jpg) and [back](ride-motorcycle-back.jpg), [all nine characters](all-nine.jpg),
[the other eight sitting and riding](others-sitting-riding.jpg).

- **Costume:** the outfit `santa` in `data/plush_costumes.json`, only in the wardrobe while winter is on.
- **Saved outfit:** `outfit` in settings.json is not touched; winter has its own `winter_outfit` ("santa" at first).
- **Hat:** `scripts/characters/santa_hat.gd`. Made for everybody; only the player's is on (`NPCS := false`).
- **Cost, front yard:** 527 draws and 297,773 triangles as Santa; 522 and 278,463 in the own look without a hat. No
  script runs per frame.
- **Checks:** `player.gd` (winter and plain town): 8 checks, 0 failures each. `verify.gd` is for the townspeople's hats, later.
- `town-checks/check_plush_costumes.gd` fails 38 checks on main; Santa adds one, "Garments outside the body" on the
  sheep, which nearly every outfit on the sheep fails too. Its pictures look right.
