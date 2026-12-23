# A home that welcomes you (22 Dec 2026)

Same Seaside palette. Home step `welcome_home`, code in `scripts/buildings/home_welcome.gd`.

- [Outside, four sides](outside.jpg) · [rooms](rooms.jpg)
- Outside: whitewashed walls with a cobalt base band, terracotta roof, shutters, flower boxes, a porch with
  bougainvillea and a new front door. Inside: softer seats, a rug, four pictures and a bookshelf in the living room.
- **Shutter colour:** teal for now, the user still chooses. It is one line, `albedo_color` in
  `materials/home/shutters.tres` (coral and meadow green are written next to it); no bake needed.
- To pay for the new pieces, 32 round plants have fewer triangles, and the room pieces are drawn only within 26 m.

| View (web build, draw calls / triangles) | Before | After |
| --- | ---: | ---: |
| Front | 471 / 244,436 | 474 / 247,840 |
| Back | 571 / 405,022 | 572 / 407,064 |
| Living room | 257 / 183,791 | 266 / 193,046 |
| Living room, other way | 517 / 396,501 | 527 / 404,667 |
| Kitchen | 160 / 131,098 | 169 / 141,178 |
| Entry | 309 / 225,023 | 309 / 222,218 |

Checked: `tutorial`, `player_place`, `building_access`, `rooftops`, `electrical_box`, `mahjong_table`,
`compact_layout` pass. Not checked on a phone.
