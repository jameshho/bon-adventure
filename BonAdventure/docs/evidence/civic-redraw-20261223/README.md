# Bank, police, hospital, warehouse, airport and control tower redrawn inside (24 Dec 2026)

The user asked for "at least 20 on look improvements" and "all old ugly code to be review and gone"; not yet reviewed by them.
Pictures, before left, after right: `bank.jpg`, `police.jpg`, `hospital.jpg`, `hospital-corridors.jpg`, `warehouse.jpg`, `airport.jpg`, `tower.jpg`.

- **Shared look:** one calm stone or plank floor per place (small corner tiles close to the stone's own colour), panelled lower
  walls with a wooden rail, thin cream ceiling moulding, wooden desks with coloured panels, leafy potted plants instead of green balls.
- **Bank:** teller front with columns, arches and a gable; cash-machine wall, reception desk, brass queue posts, globe lamps, vault rooms, office.
- **Police:** front desk with a brass shield, evidence counter, plank floors in the evidence and interview rooms, records cabinets, cork board with string.
- **Hospital:** each room's colour on the lower wall with a wooden rail, plain ceilings, panelled reception, drawers and medicine
  cabinets instead of grey boxes.
- **Warehouse:** warm walls, wooden beams, blue roller doors, slab floor, reception desk with a parcel mark, warm outside walls.
- **Airport:** one floor instead of checkers and patches, redrawn check-in, gate, shop, café and information desks, kiosks, baggage
  carousel; the gate desk's top no longer floats. **Tower:** plank floor, pale sill walls, wood and blue desks instead of red.
- **How:** one step `<unit>_redraw` per unit (`scripts/buildings/<unit>_redraw.gd`, helpers in `civic_kit.gd`). Old merged furniture
  is cut out of the baked meshes, not hidden. `shaders/hospital_floor.gdshader` is used by the hospital only.
- **Kept:** `verify.gd <old.scn> <new.scn>` compares every word, script, seat, door, sign, collider (place, size, layer): 0 differences (the outside parts too).

## Cost, phone mode (`VT_PHONE=1 VT_NEARBY=1`), draws / triangles

| View | Before | After | Change |
| --- | --- | --- | --- |
| bank_lobby | 147 / 106,017 | 133 / 96,274 | -14 / -9.2% |
| bank_back | 293 / 354,302 | 291 / 351,832 | -2 / -0.7% |
| bank_sofas | 188 / 220,540 | 189 / 217,604 | +1 / -1.3% |
| police_lobby | 258 / 187,517 | 250 / 179,673 | -8 / -4.2% |
| police_waiting | 220 / 296,901 | 217 / 292,651 | -3 / -1.4% |
| police_rear | 79 / 47,512 | 74 / 47,891 | -5 / +0.8% |
| police_cell | 104 / 44,369 | 81 / 42,009 | -23 / -5.3% |
| hosp_lobby | 552 / 511,860 | 579 / 511,765 | +27 / -0.0% |
| hosp_f2 | 554 / 484,459 | 544 / 483,224 | -10 / -0.3% |
| hosp_office | 480 / 529,532 | 479 / 532,547 | -1 / +0.6% |
| ware_rec | 198 / 179,129 | 197 / 173,566 | -1 / -3.1% |
| air_wait | 708 / 479,369 | 704 / 470,140 | -4 / -1.9% |
| air_gate | 175 / 92,520 | 176 / 89,914 | +1 / -2.8% |
| air_cafe | 112 / 57,466 | 110 / 54,608 | -2 / -5.0% |
| air_hall | 149 / 103,453 | 145 / 93,204 | -4 / -9.9% |
| tower | 455 / 437,872 | 454 / 430,118 | -1 / -1.8% |
| f_bank | 152 / 128,435 | 150 / 128,472 | -2 / +0.0% |
| f_police | 289 / 194,241 | 286 / 194,589 | -3 / +0.2% |
| f_ware | 464 / 201,751 | 462 / 194,024 | -2 / -3.8% |
| f_hosp | 270 / 165,504 | 271 / 165,575 | +1 / +0.0% |
| bank_in | 157 / 112,849 | 141 / 103,066 | -16 / -8.7% |
| bank_teller | 164 / 163,843 | 150 / 153,032 | -14 / -6.6% |
| bank_rec | 264 / 539,534 | 263 / 535,034 | -1 / -0.8% |
| bank_atm | 221 / 263,716 | 212 / 255,983 | -9 / -2.9% |
| bank_vault | 173 / 228,669 | 166 / 224,174 | -7 / -2.0% |
| bank_deposit | 188 / 215,108 | 181 / 210,613 | -7 / -2.1% |
| bank_office | 113 / 177,785 | 106 / 170,748 | -7 / -4.0% |
| police_in | 248 / 194,205 | 240 / 186,361 | -8 / -4.0% |
| police_desk | 291 / 316,297 | 286 / 311,245 | -5 / -1.6% |
| police_evid | 166 / 114,691 | 162 / 112,534 | -4 / -1.9% |
| police_line | 197 / 87,237 | 195 / 87,526 | -2 / +0.3% |
| police_inter | 54 / 42,746 | 51 / 43,955 | -3 / +2.8% |
| police_alc | 79 / 41,851 | 76 / 43,068 | -3 / +2.9% |
| police_cell | 104 / 44,369 | 102 / 44,714 | -2 / +0.8% |
| hosp_in | 610 / 541,116 | 600 / 541,810 | -10 / +0.1% |
| hosp_rec | 383 / 376,283 | 376 / 376,820 | -7 / +0.1% |
| hosp_wait | 365 / 400,040 | 362 / 404,098 | -3 / +1.0% |
| hosp_hall | 388 / 422,641 | 387 / 425,940 | -1 / +0.8% |
| hosp_ward | 117 / 233,006 | 117 / 241,392 | +0 / +3.6% |
| hosp_er | 228 / 221,747 | 229 / 226,229 | +1 / +2.0% |
| hosp_f2h | 393 / 419,735 | 390 / 423,037 | -3 / +0.8% |
| hosp_f2w | 181 / 320,633 | 181 / 330,717 | +0 / +3.1% |
| hosp_f3h | 304 / 348,291 | 299 / 349,058 | -5 / +0.2% |
| hosp_f3g | 148 / 197,455 | 149 / 207,545 | +1 / +5.1% |
| hosp_f3d | 326 / 328,550 | 324 / 331,144 | -2 / +0.8% |
| ware_hall | 186 / 160,082 | 187 / 156,396 | +1 / -2.3% |
| ware_hall2 | 485 / 311,182 | 483 / 305,590 | -2 / -1.8% |
| ware_doors | 1215 / 1,078,592 | 1210 / 1,073,568 | -5 / -0.5% |
| ware_in | 207 / 138,479 | 208 / 132,923 | +1 / -4.0% |
| air_check | 79 / 49,179 | 83 / 48,238 | +4 / -1.9% |
| air_secur | 94 / 67,089 | 95 / 63,101 | +1 / -5.9% |
| air_bag | 662 / 497,125 | 656 / 484,479 | -6 / -2.5% |
| air_shop | 115 / 84,974 | 114 / 85,020 | -1 / +0.1% |
| air_cafe2 | 103 / 52,600 | 102 / 51,211 | -1 / -2.6% |
| air_lounge | 218 / 143,618 | 222 / 137,962 | +4 / -3.9% |
| air_wc | 466 / 353,093 | 462 / 341,058 | -4 / -3.4% |
| tower2 | 225 / 185,850 | 229 / 182,731 | +4 / -1.7% |
| d_bank | 207 / 177,405 | 201 / 171,399 | -6 / -3.4% |
| d_police | 325 / 286,963 | 320 / 280,431 | -5 / -2.3% |
| d_hosp | 176 / 167,022 | 177 / 167,093 | +1 / +0.0% |

Left out: street and airfield views where neighbours were still loading in one of the two runs, so the numbers say nothing.
Over the limits: hosp_f3g (+5.1% triangles; the limit was 5%), and a few views with 1 to 4 more draws. In hosp_lobby (and in hosp_in in one
earlier run, 638) the loading screen was still fading out and counts for the extra 27 or so draws; a rerun of air_check without it is used here.

Scene files (bytes, before / after):
bank 640061 / 825687;
police 659265 / 749086;
hospital 1758430 / 1866660;
warehouse 617484 / 599036;
airport 1574358 / 1614807;
together 5,249,598 / 5655276.
Outside part of hospital: 715410 / 718793.
Outside part of airport: 350234 / 349430.

## Checks

Full town (`VT_FOCUS=all`), headless, isolated saves, in a copy of the repository plus this work; run before the last change, which only
made the floor tiles' pattern paler (then `verify.gd` and the pictures were run again).

- PASS (25): runtime_resources, hospital_remodel, hospital_departments, elevator_call_button, police_detective, police_interior,
  police_officer, warehouse, warehouse_game, bank_teller, bank_teller_levels, bank_rework, bank_teller_polish, radar_patrol_rules,
  flight_logic, minigame_launcher, minigame_tracking, game_exits, building_access, building_lookup, npc_registry, rooftops, signs,
  interaction, seats_swan_boats.
- One failure, not from these scenes: minigame_progression "the level buttons are large targets". It passes with these scenes and
  the project as it was before the 24 Dec phone-screen changes.
- Already failing with the old scenes, same labels: `tower-fixes-20261123/verify.gd` (5 of 22) and
  `family-game-20261104/verify_town.gd` (stops on a function that no longer exists).
- Not checked: a real phone, a web export, a person playing the seven games, night-time views, the coplanar scan.

`capture.gd -- out=<folder> tag=<name> views=<views.txt>` makes the pictures and the numbers.
