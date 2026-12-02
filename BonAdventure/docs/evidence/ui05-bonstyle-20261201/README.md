# UI-05: BonStyle helpers, no look change (1 Dec 2026)

Improvement plan [UI-05](../../guides/improvement-plan/TASK_TRACKER.md); rule:
[UI_STYLE.md#parts](../../guides/UI_STYLE.md#parts).

## What changed

New in `scripts/ui/bon_style.gd`:

| Helper | Replaces |
| --- | --- |
| `flat(fill, radius, rim, shadow, edge)`: new `edge` argument (rim colour, default `RIM`) | `border_color` set by hand after `flat()` |
| `lift(look, size, drop, alpha)`: the soft teal shadow | the shadow lines copied into every box |
| `corner_box(fill, edge)`, `corner_button(button)` | `vocabulary_hud.gd` `make_ui_card()` + `style_corner_button()` body, `touch_controls.gd` `_styles()` |
| `style_scrollbar(scroll, f)` | the journal's hand-set scroll bar width |
| `keycap(scale, pad)` | the F1 guide's key cap box |

Every hand-made `StyleBoxFlat` in `vocabulary_hud`, `touch_controls`, `vocabulary_book` (the mini
bar), `family_panel`, `flight_panel`, `outfit_picker`, `day_clock`, `electrical_box_panel` and
`elevator_floor_picker` now comes from `BonStyle.flat()` (with `lift()` where it has a shadow).
`make_ui_card()` and the unused `corner_styles` list are gone; `hud.style_corner_button()` stays as
a one-line wrapper for its other callers (picker, Passport, inspect panels). Nothing was meant to
look different, and nothing does.

## Check

`capture.gd` renders 14 states with `UI_FLAT=1 --fixed-fps 60`, `VT_FOCUS=home,hospital,airport`,
before (HEAD `4f6c3ad9`) and after, at 1280 × 800 and 844 × 390; `compare.gd` compares them pixel
by pixel (names passed explicitly: Godot's `DirAccess` listed nothing in this folder here).

| State | 1280 × 800 | 844 × 390 |
| --- | --- | --- |
| 01 HUD, keyboard (key hints) | identical | identical |
| 02 HUD, touch (name tags, Run) | identical | identical |
| 03 word card | identical | identical |
| 04 F1 guide, keyboard (key caps) | identical | identical |
| 05 F1 guide, touch (chips) | identical | identical |
| 06 journal contents | identical | identical |
| 07 journal (meant as a word page) | identical | identical |
| 08 clock panel | identical | identical |
| 09 family game | 766 px: the "Hoy:" date text only | 301 px: same |
| 10 flight game | 21585 px: a different random question and timetable; every box the same | 8701 px: same |
| 11 outfit picker | identical | identical |
| 12 electrical box bar and ✕ | identical | identical |
| 13 electrical box "Repaired!" pill | identical | identical |
| 14 elevator floor picker | identical | identical |

The family and flight differences are content (their question and schedule are not seeded by the
script); their cards, buttons, tabs and boards match.

Gaps (not re-run, verification budget):
- **07** shows the contents page again: `open_detail("apple")` opened no word page, so the
  journal's scroll bar (`style_scrollbar`) is not in a shot. It hands the bar the theme's own
  boxes and the same width as before.
- **14** shows only the HUD: the picker's bar is not drawn without a real lift. Its bar and ✕
  use the same replaced code as the electrical box (12, 13), which is identical.
- `02` shows the Run button, not the joystick (not shown until a touch); the joystick was not
  restyled.

Seen on the phone renders, not part of this change: the ▶ and journal HUD buttons sit over the
family game card at 844 × 390.

Kept: `after-1280x800/`, `after-844x390/` and their contact sheets `after-1280x800.png`,
`after-844x390.png` (`sheet.gd`). The before PNGs were not kept (identical except the two content
differences above).
