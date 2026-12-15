# Outfit changes lose the fur round the head — 15 December 2026

Two user bug reports on changing clothes in the fitting room (clothing store).

## What the user saw

1. **Phone video** (iPhone, web app, 25.8 s; held upright, so the landscape game is turned 90°).
   A lion avatar tries on outfits in *El probador*: its own look, Tendero, …, Policía, Médico,
   Piloto (cap), Jardinero (straw hat), Profesor (no hat), Piloto, Profesor… After the hat
   outfits, the top of the mane is gone in Profesor; only the sides show. One picker card
   shows the raw id **electronics_shopkeeper** instead of a name.
2. **Report:** "by changing clothes in animals that have fur, the fur disappears around the
   head area and does not come back even if I change back to a costume without a hat".

## Cause

`plush_costume.gd` `_build()` changes the **wearer's own parts**, outside the `Costume` node
(`data/plush_costumes.json` `species`):
- a cap, straw hat or chef hat **presses** a lion's `Mane/Front` / `Mane/Back` and a sheep's
  `Torso/Visual` (replaces the mesh with a flattened copy);
- it **hides** a crocodile's `Head/Spikes`;
- a shirt **tucks** the mane into the collar.

`dress_player()` only removed the old `Costume` node, so those changes stayed: the next outfit
tucked an already-pressed mane, and even the player's own look kept it flat. The
`SculptCache` record of what the wearer was built as also stayed on the reshaped meshes.

The zookeeper outfit (24 Nov) and the electronics shopkeeper outfit had no `outfits.*`
phrase, so the picker showed their ids (as the fortune teller and librarian did before 14 Nov).

## Fix

- `PlushCostume.remember_bare()` (called by `dress_player()` before the first costume) keeps
  the bare meshes and visibility of every part a species' `hide` / `tuck` / `press` names,
  plus `SculptCache.built_entry()`, in wearer meta `plush_costume_bare`.
- `PlushCostume.undress()` removes `Costume`, puts those parts back and restores the cache
  record (`SculptCache.set_built_entry()`); `dress_player()` calls it before every change.
- Only the player is remembered: NPCs are dressed once, and keeping bare meshes on them would
  hold extra meshes in memory and in baked scenes.
- `data/phrases.json`: *Vendedor de electrónica* / Electronics shopkeeper / 電器店店主 and
  *Cuidador del zoo* / Zookeeper / 動物園管理員.

## Check: `verify.gd`

Loads Main, sits in the fitting booth and checks every outfit has a name. Then:
- a lion goes own → Teacher → Pilot → Teacher → Gardener → own;
- the mane's top height and meshes are compared with a fresh Teacher and with the bare sculpt;
- a crocodile wears Police then Teacher (spikes back);
- a sheep wears Chef then its own look (wool back).

With a window it saves the mirror views here.

| Run | Result |
|---|---|
| Before the fix (`VT_FOCUS=clothing`, window 1200 × 900, `VT_SHOT_TAG=before`) | 30 checks, **6 failures**: the two names, Teacher-after-Pilot mane 2.197 vs fresh 2.351, own look after hats, crocodile spikes, sheep wool 2.340 → 2.164 → 2.164 |
| After (same, `VT_SHOT_TAG=after`) | 30 checks, 0 failures |
| After, `run_checks.py --only outfit_fur` (headless, full town) | PASS |

Views (mirror camera, lion):

| Step | Before | After |
|---|---|---|
| Own look | [before](before_1_lion_own.png) | [after](after_1_lion_own.png) |
| Teacher | [before](before_2_lion_teacher.png) | [after](after_2_lion_teacher.png) |
| Pilot (cap) | [before](before_3_lion_pilot.png) | [after](after_3_lion_pilot.png) |
| Teacher after Pilot | [before](before_4_lion_teacher_again.png) — mane top flat | [after](after_4_lion_teacher_again.png) — full mane |
| Own look again | [before](before_5_lion_own_again.png) — flat, still tucked | [after](after_5_lion_own_again.png) — full mane |

## Other checks (run once, after the fix)

- `run_checks.py --only fitting_room,language,npc_registry`: 3 PASS.
- `check_plush_costumes.gd` (headless, full town, isolated HOME): 713 checks, **4 failures**,
  none from this change (that check dresses with `PlushCostume.dress()`, which did not change,
  and never calls `dress_player()` / `undress()`):
  - "Hair stays under the cap" for lion and sheep in `fortune_teller` (3): the pointed hat is
    not in the `press` list. Open since the fortune teller outfit (9 Nov), low priority:
    Madame Luna is a cat.
  - "Nine Home plushes": the check counts `HouseCharacters` children, and the cast moved to
    `data/npcs.json` on 23 Nov. The check is stale.

## Not checked

- A real phone or the web build. The picker's two new name cards were checked by data
  (`UiText.has`), not in a rendered view.
- The rendered views loaded only the clothing unit (`VT_FOCUS`; `dev_focus.txt` stayed `all`).
