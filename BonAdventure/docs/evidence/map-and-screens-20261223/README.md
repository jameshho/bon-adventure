# Drawn town map and tidier screens — 24 December 2026

Pictures: before on the left, after on the right; phone (844 × 390) above, laptop (1280 × 800) below.
Captured with `capture.gd` in a scratch copy, made-up profile "Leo".

| Change | Before | After | Picture |
| --- | --- | --- | --- |
| Town map | A photo from straight above, flat slabs | An island drawn by `tools/bake_town_map.gd`; each building a small picture of its real front | [map](map-before-after.jpg) |
| Settings | On a phone taller than the screen, a huge pin, the clock on top | Fits; two columns on a phone | [settings](settings-before-after.jpg) |
| Game picker | Play and Go there ran off a phone's screen, 7 px text | Fits, text at least 11 px, the shared green and soft pills | [picker](picker-before-after.jpg) |
| Passport | The clock covered the Missions tab, words touched the tab edges | Clock behind it, pill tabs, wider on a phone | [passport](passport-before-after.jpg) |
| Journal places | "Electronics Store" ran into its count on a phone, very pale | Icon and count in one row over the name | [journal](journal-before-after.jpg) |
| Place line and messages | Outlined text straight on the scene | A small soft pill | [HUD](hud-before-after.jpg) |

| Town map picture | Before | After |
| --- | --- | --- |
| Pixels (memory) | 1400 × 1281 | 1400 × 932 (−27 %) |
| Source PNG | 1,463,625 bytes | 701,548 bytes |
| Imported file in the game | 172,370 bytes | 157,246 bytes |

`places` and `games` in `data/town_map.json` are identical to before; only `frame` changed and
`pictures` (where each building's picture is) was added. The map is still drawn only when something
on it changes, and let go when it closes.

## Checks (24 December 2026, isolated saves, whole town)

- `verify.gd` at 844 × 390 and 1280 × 800, English, Spanish and Chinese: 0 failures at both sizes
  (21 places, names inside and apart, taps on entrance / name / picture, the dot at every entrance 0 px off,
  mission stars, Go there, Settings with all its buttons, Passport pages, picker).
- `wayfinding-20261118/verify.gd`: 1 failure, "supermarket lists its two games". The town has one
  supermarket game (the same in the map data before this change), so the check is out of date. Turning: 10.4 ms with
  nothing open, 12.0 ms with the map open, on a Mac busy with other builds, so only a rough guide.
- `passport-missions-20261121` 86 checks, `stamps-page-20261122` 22, `minigame-launcher-20261109` 202: 0 failures.

**Not checked:** a real phone, the web build, and the map after the other building changes of the same night
(it needs one more bake at the end).
