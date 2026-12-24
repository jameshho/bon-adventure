# What each level of a game brings (24 Dec 2026)

The minigame picker says under the chosen game what its level holds, and in grey what the next closed level adds:
[phone](phone.jpg) (left: a new player; right: level 2 chosen, 3 open), [laptop](laptop.jpg). Text: `games_level.*` in `data/phrases.json`.

Check: `verify.gd` (needs a window and an isolated HOME): 964 checks, 0 failures at 667x375, 844x390 and 1280x800; every level of
the 13 games with levels, in English, Spanish and Chinese. `run_checks.py --only runtime_resources,language,compact_layout,minigame_launcher`:
all pass (the Chinese text was changed after a first language failure; the views and the check above ran before that change).
Not checked: a real phone, the full suite. The Chinese lines await a speaker's review.
