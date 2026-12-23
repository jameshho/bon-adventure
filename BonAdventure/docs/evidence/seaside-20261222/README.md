# Seaside village, first step (22 Dec 2026)

Theme B of [the five looks](../themes-20261222/README.md), approved by the user. This step covers the
sky, sea, sand, grass, streets and the home. **The shops keep their colours until the user has looked
at it on a phone.** Code: `scripts/buildings/seaside.gd`, base step `seaside_ground`, home step
`seaside_home`, `data/day_night.json`, `shaders/grass.tres`, `shaders/sand.tres`, colours in
`scripts/core/game_palette.gd`.

- [Town, street, coast](town.jpg) · [road and park](road-and-park.jpg) · [with the phone's graphics](phone-graphics.jpg)

Colours only, so nothing new is drawn. Draw calls / triangles, web build, 1280 x 720, same camera:

| View | Before | After (with the home, bank, hospital and airport work of the same day) |
| --- | ---: | ---: |
| Start (home gate) | 643 / 339,712 | 649 / 341,866 |
| Shop street | 379 / 245,911 | 383 / 250,393 |
| Coast | 8 draws | 8 draws |
| Farm road | 466 / 1,061,481 | 473 / 885,767 (lighter animals) |

With the phone's graphics (`?phone=1`): start 557 / 313,929 to 563 / 324,703; street 229 / 172,297 to
231 / 177,355; farm road 188 / 692,173 to 189 / 672,601. That phone run used an earlier, slightly
heavier home; the final one was not measured again. Counts move a little from run to run.

Pictures come from a web build in a browser on a Mac, **not from a phone**: smoothness still needs a try
on the phone. No evening or night pictures were made. `assets/maps/town_map.png` (the in-game map picture)
still shows the old colours; its tool needs a window.
