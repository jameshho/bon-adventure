# Looks round: sky, evenings, map, airport, playground (23 December 2026)

Before on the left, after on the right in every picture. Not yet reviewed by the user, not published.

| Change | Picture | Where |
| --- | --- | --- |
| Lit windows, twinkling stars, a softer night and a pinker evening | [evening-night.jpg](evening-night.jpg) (phone graphics) | `scripts/world/window_light.gd`, `scripts/world/sky_decor.gd`, `data/day_night.json` |
| Big rounded clouds, on phones too (the old puffs were beyond the phone's view distance; the computer keeps them, some carry platforms) | [clouds.jpg](clouds.jpg) (phone graphics) | `scripts/world/sky_decor.gd`, `shaders/sky_decor.gdshader` |
| Town map and loading pictures show today's town | [map.jpg](map.jpg), [loading.jpg](loading.jpg) | `tools/bake_town_map.gd`, `tools/capture_app_art.gd` |
| Airport sign no longer hidden by the entrance roof | [airport.jpg](airport.jpg) | step `sign_clear` in `scripts/buildings/airport.gd` |
| Playground ground: warm sand instead of dark brown bark | [playground.jpg](playground.jpg) | step `sunny_ground` in `scripts/buildings/playground.gd` |

The [winter festival](../winter-festival-20261222/README.md) with the new windows and clouds: [festival.jpg](festival.jpg).

## Cost (draw calls / triangles, native build with `VT_PHONE=1`)

| View | Before | After, evening | Draws | Triangles |
| --- | --- | --- | --- | --- |
| Home and Alta Cocina | 574 / 243,026 | 576 / 243,876 | +2 | +0.3 % |
| Taquería | 459 / 215,763 | 462 / 216,615 | +3 | +0.4 % |
| Statue plaza | 157 / 612,048 | 159 / 612,898 | +2 | +0.1 % |

Measured with 110 stars; there are 130 now (+40 triangles). By day the stars are hidden: +1 draw. No lights, shadows,
textures, collision or script per frame: the vertex shader keeps the sky round the camera and one global value lights
the windows. Frame times were **not** measured on a phone or in the web build.

## Known limits

- Some painted panes are merged into a building's shell (the bank's left window, some school windows) and stay dark at night.
- The grey ground before the airport is the plane's apron and is unchanged.

## Checks

Full suite, 89 checks: 86 pass or known. `library_sorting` and `results_screen` each fail one mission label ("Quest
updated!"); both fail the same way without this change (commit dfb564d7). `mahjong_hand_toggle` failed once under load and
passed alone. The runner itself stopped on a `killpg` PermissionError at the end, so the table was made from its logs.
