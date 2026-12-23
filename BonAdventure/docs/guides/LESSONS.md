# Short lessons before the questions

22 Dec 2026, user: *a small card explains each idea with examples, then asks easy questions; the game
tests grammar it has not taught.* This is the first set (step 8 of [PROGRESSION.md](PROGRESSION.md),
phase P1 of [SPANISH_COURSE.md](SPANISH_COURSE.md)), for a true beginner: tiny steps, no grammar terms.

## For the player

- **Where:** the book button *Lessons* in the games list (▶), the same button on the journal's first
  page, and Lana's third answer at the school, *A lesson first* (it opens the next lesson not done).
- **A lesson** is one card: an idea in two or three short sentences, three examples, *Try it*. Then easy
  questions with the English under each. A right answer goes on by itself. A miss shows the right
  sentence and why, waits for *Next*, and comes back once at the end.
- **It is done** after 5 right in a row, or when the questions run out. Every fourth question is from a
  lesson done before. Nothing is locked: any lesson can be opened at any time, and every game stays open.

## The first set (Spanish)

Six lessons in order: el and la; un and una; soy, eres, es; estoy, estás, está; soy or estoy;
tengo, tienes, tiene. They use the game's own words and sentences (`data/words.json`,
`data/grammar_class/es.json`, the classroom poster). Lana's Desk Dash asks what lessons 3 to 5 teach.

**Open:** the Spanish needs a proofreader. The explanations are in English only; another native
language sees English until its text is added. No voices yet, no stars or XP, and the other two
taught languages have no lessons (their buttons stay hidden).

## For the developer

| Part | Where |
| --- | --- |
| Texts and questions | `data/lessons/<code>.json` (its `about` line has the rules) |
| Order, rounds, what is done | `scripts/learning/lessons.gd`; saved in `lessons.json` per profile and language |
| The card | `scripts/ui/lesson_panel.gd` (`main.lesson_panel`, a `minigame_wiring.gd` PANELS entry); an empty node until it is opened |
| Lana's third answer | `grammar_session.gd` `learn_label()`, shown by `minigame_host.gd` `offer()` for any game that has it |
| Check | `docs/evidence/lessons-20261222/verify.gd` (`lessons` in `tools/run_checks.py`) |

A new lesson: add it to the file (three examples, at least five questions, every wrong choice
impossible in its sentence), run the check, and have the sentences proofread.
