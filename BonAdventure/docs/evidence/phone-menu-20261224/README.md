# Phone menu, the way in Spanish, pictures for places and games (24 Dec 2026)

- **Menu button** (phone): one button for passport, map, games, journal and settings; it no longer
  covers the word card's star. [Before and after](menu-before-after.jpg) (top: before, after; below: the open menu, the tutorial's pulse).
- **Guide arrow** says the way in the learned language: [view](guide-arrow.jpg).
- **Journal places** are cut from the town map: [before and after](places-before-after.jpg).
- **Minigame picker** shows who you play with: [before and after](games-before-after.jpg), drawn by `tools/bake_game_faces.gd`.

Check: `verify.gd` (needs a window; run with an isolated HOME, `--resolution 667x375`, `844x390` or `1280x800`;
`OUT_DIR` for pictures). 24 Dec: 186, 186 and 146 checks, 0 failures. `run_checks.py --only runtime_resources,language,
compact_layout,touch_controls,minigame_launcher,passport_missions,journal_sticker_book,tutorial_parts_park,tutorial,game_exits`: 10 of 10 pass.
Not checked: a real phone, and the full suite.
