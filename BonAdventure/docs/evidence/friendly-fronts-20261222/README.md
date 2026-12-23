# Friendlier hospital, airport and bank fronts (22 Dec 2026)

Steps `seaside_front` in `hospital.gd`, `airport.gd` and `bank.gd`; code in `scripts/buildings/seaside_fronts.gd`.
Rooms, doors and routes are unchanged. Not yet reviewed by the user.

- [Hospital](hospital.jpg): mint walls, coral bands and sign, a striped entrance roof on white columns
- [Airport and tower](airport.jpg): sky blue, cobalt sign, a striped arched porch
- [Bank](bank.jpg): butter yellow, cobalt sign, terracotta roof, a tiled porch on columns

The entrance roofs can be stood on; the columns have no collision, so doors and streets stay as clear as before
(`map_facades`).

| View (web build, draw calls / triangles) | Before | After |
| --- | ---: | ---: |
| Hospital, near / far | 312 / 164,505 · 475 / 306,959 | 312 / 165,353 · 475 / 307,807 |
| Airport, near / far | 82 / 43,930 · 178 / 195,487 | 83 / 44,330 · 179 / 195,887 |
| Bank, front / corner | 141 / 105,969 · 259 / 146,910 | 141 / 106,883 · 259 / 147,824 |

Checked: `map_facades`, `building_access`, `rooftops`, `hospital_remodel`, `bank_rework`, `bank_teller`,
`bank_teller_polish`, `world_signs`, `signs` pass. Not checked on a phone.
