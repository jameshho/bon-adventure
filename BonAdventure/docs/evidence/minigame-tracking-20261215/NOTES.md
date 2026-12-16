# Desk Dash levels, and tracking for Desk Dash and Spot the Suspect (15 Dec 2026)

Purpose and progression are on the learning cards in the
[game guide](../../game/minigames.md#desk-dash); rules and data format in
[GRAMMAR_CLASS.md](../../guides/GRAMMAR_CLASS.md) and the
[practice tracker](../../guides/ARCHITECTURE_REVIEW_PART1.md#practice-tracker). This file records
what was done and checked. Nothing here is committed yet; the lineup tracking and the new
questions wait for the user's review.

## What changed

- **Desk Dash questions.** 30 new questions per language (10 each at levels 2, 3 and 4; the 16
  existing ones are level 1), inside the content decisions of 6 Nov 2026 (Spanish ser / estar,
  Chinese measure words, English agreement and prepositions). A class at game level n draws only
  bank level n (`data/activities.json` `bank_level`, `grammar_questions.gd` `pick()`); the seconds
  (15, 10, 10, 7) are unchanged.
- **Desk Dash tracking.** A question's `noun` (Chinese) or new `word` (Spanish estar and English
  am / is / are: `to be`; English place words and *at night*, *at noon*, *in the morning*) is its
  journal item. Questions with no listed word are not tracked: Spanish ser (no `ser` in
  `data/words.json`; a listed word needs an object or poster in town), English -s endings,
  do / does, have / has, in / on / at before months, seasons and dates.
  Tracked questions per level: Spanish 8 · 4 · 6 · 7, English 8 · 6 · 8 · 7, Chinese all.
  **Later on 15 Dec (user):** the word `to be (identity)` (ser · to be · 是) was added, so every
  Spanish question is tracked (ser 21, estar 25), and six English am / is / are questions about
  identity moved to it. Its classroom poster is built in the school unit by other work; until
  the two are merged the word has no place in town.
- **Spot the Suspect tracking.** Each clue's describing word, marked by whether the first suspect
  chosen fits that clue. It replaces the 7 Nov 2026 "untracked" decision: **to confirm**.
- **Next, Please!** stays untracked; the reason is on its learning card.
- No word was added to `data/words.json`, and no save format changed.

## Checks

`verify.gd` here (runner id `minigame_tracking`, full suite): the banks (one right answer among
four, levels, tracked keys, a class draws only its level, ser and estar stay mixed, an old
practice log loads), then in the town: a class at each level in Spanish, English and Chinese, a
right and a wrong desk landing on the question's journal item (and on nothing for a question
without one), the word memory and the results card's word list, and a level 4 lineup (a wrong
suspect first, a right one at once, leaving mid-round).

Existing checks updated for the new behaviour: `practice_log` (a Spanish question opens a
practice question only when it has a tracked word), `word_memory` (the due noun is taken from
level 1) and `minigame_progression` (each level draws its own questions).

Results of the one final run are in the table below (`tools/run_checks.py --only …`,
`dev_focus.txt` = `all`, 15 Dec 2026).

| Check | Result |
| --- | --- |
| `runtime_resources`, `language` (5579 checks), `word_memory` | PASS |
| `minigame_tracking` (new, 135 checks) | PASS |
| `grammar_class`, `police_detective`, `bank_teller`, `minigame_progression` | PASS |
| `journal_sticker_book`, `results_screen`, `minigame_launcher`, `game_exits` | PASS |
| `vocabulary_report` (`--write`) | PASS; it rewrote `docs/game/words.md`, `docs/guides/vocabulary-report/` and `data/journal_places.json` (Desk Dash now tests 53 words, was 16; the lineup's describing words moved from shown to tested) |
| `practice_log` | **NEW, 1 of 69:** `flight: all first-tap rows tested { "near miss": false, "other country": false, "right": false }`. Not from this work: the same label fails on an untouched copy of `HEAD` (`00685575`, run once in a scratch folder). The check found no tracked Flight Finder question; not traced. Its Desk Dash rows pass |

Totals: PASS 13, NEW 1 (already failing before this work), 353 s. Every town check also printed
the known macOS abort while quitting after its summary ("judged by the summary").

Not run: the full suite, and the checks of other buildings and systems.

## Views

`capture.gd` here (windowed, `VT_FOCUS=school,police`, 1280 × 800):

| File | Shows |
| --- | --- |
| `desk-dash-l4-es.png`, `-zh.png`, `-en.png` | The longest level 4 question of each language on the board, from the player's start |
| `desk-dash-l4-es-feedback.png`, `-zh-`, `-en-` | The same question after the time ran out: the filled sentence, pinyin for Chinese, and the reason in the player's language |
| `desk-dash-results.png` | The results card with the tracked word (*estar*) |
| `lineup-results.png` | The results card after a lineup: the clue words, one already known |

Looked at: every board and card line fits. The first Chinese level 4 sentences wrapped in the
middle of a word (咖 / 啡), so they were shortened to five characters plus 。 and rendered again.
The lineup room itself was not rendered (the script's player is not inside the station).

## Limits and open points

- The new Spanish and Chinese sentences and all explanations and meanings are Claude's draft,
  not reviewed by a speaker.
- The game font subset lacks three characters that were already in the data before this work
  (儲 槌 淋, `tools/build_cjk_font.py --check`); the new text adds none.
- `棵` (the measure word for trees) is in neither the font subset nor the pinyin table, so there
  is no tree question; adding it needs a font rebuild (a download).
- Level 2 now has new questions as well as 10 seconds instead of 15: the user may want 15 s there.
