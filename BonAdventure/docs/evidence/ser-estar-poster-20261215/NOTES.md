# Classroom SER / ESTAR poster — 15 December 2026

**Status: built and rendered; not yet reviewed by the user. Needs the word `to be (identity)`
(ser) in `data/words.json`, which arrives from another branch.**

Desk Dash teaches ser vs estar, and neither verb had an object in town. Step `ser_estar_poster`
of `scripts/buildings/school.gd` adds `Buildings/School/Classroom poster ser estar` on the board
wall, right of the whiteboard, where the desks face.

| Card (word root) | Key | Shows |
| --- | --- | --- |
| `Verb ser` | `to be (identity)` | a name badge, the word, "who? · what?", two example lines |
| `Verb estar` | `to be` (the existing word; it had no object before) | a house with a place pin, the word, "where? · how?", two example lines |

- Built like the other classroom posters: each card is one root (`word_key`, `assigned_zone`)
  with its meshes, one pick `Area3D` (`word`, `object_name`, `root`) and labels bound through
  `live_labels.gd`, so they follow the language shown and EN (hold to peek). A click on either
  card opens the poster close-up (`poster_inspect_ui.gd`).
- The word labels come from `words.json`. The title, hints and example lines are per-language
  texts (es, en, zh) written in the step and passed as values to the existing phrases
  `posters.title` and `posters.month_row`, because this work could not add phrases to
  `data/phrases.json`. Moving them there is a small follow-up.
- Frame, paper and header are one mesh with meta `keep_own_draw`: merged into the baked room
  meshes they were missing from the close-up's copy (first render).
- The contrast is Spanish grammar. In Chinese the two keys read 是 and 在, and the second estar
  line ("I am tired", 我累了) has no 在; in English both cards read "to be".

Views: [room](room-view.jpg), [from the desks](from-the-desks.jpg), [close-up](closeup.png).
In these pictures the ser card shows its key, `to be (identity)`, because the word is not in
this branch's `words.json`; with the word it reads "ser" like the estar card.

## Checks (15 Dec 2026)

`verify.gd` here (windowed, isolated HOME, `VT_FOCUS=school`): 24 checks, 1 failure:
`word to be (identity) is in words.json` — **expected until the word is merged**.

On the final scene, `python3 tools/run_checks.py --only runtime_resources,signs,world_signs,grammar_class,library_shelves,library_sorting,building_access,npc_registry`
(`dev_focus.txt` = `all`): 7 PASS; `world_signs` 1 failure, `supermarket sign labels: 36 (37 since
18 Nov 2026)` (about the supermarket, not in the expected-failures file, not investigated).

## After the word is merged

- Run `verify.gd` again and look at the ser card: its label is bound to the word, so it should
  read "ser" once the word exists (not seen here). The text cached in the scene is the key until
  the next school bake.
- Rerun `tools/vocabulary_report.gd -- --write` (journal places, `docs/game/words.md`): `to be`
  and `to be (identity)` are now findable in the school.
- Not run here: the vocabulary checks, which need the word.
