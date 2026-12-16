# Journal silhouettes (16 Dec 2026)

User report: in the journal, words not found yet were supposed to show the dark outline
(silhouette) of their object, and often it was missing. The user allowed removing or
restructuring it.

## Cause

The silhouette was not a stored image. `scripts/ui/word_pictures.gd` draws each picture at
runtime from the word's **loaded** object in the town (`area_vocabulary.gd` targets), and the
sticker book tinted that picture into a soft shape (`vocabulary_book.gd`, a shader). So a
silhouette appears only when the word's object is in memory and can be drawn. It was missing in
three cases:

1. **Building not loaded (web/phone).** Nearby loading (`nearby_units.gd`, 17 Nov 2026) loads only
   buildings near the player and frees far ones; closed-door buildings (14 Dec 2026) load only while
   the player is inside. A chapter for any other building has no object to draw. Reproduced
   natively with `VT_FOCUS=home` opening the Supermarket chapter (stand-in for an unloaded
   building): 1 of 8 stickers had a shape (`chapter-supermarket-before-unloaded.png`); with the
   supermarket loaded 8 of 8 (`chapter-supermarket-before-native.png`).
2. **No picture by design.** 147 words are `"picture": false` in `data/words.json` (body-chart blobs,
   blank boards, user 23 Nov 2026) and four categories never get one (Time & Directions, Colours &
   Descriptions, Actions, Places & Rooms). Full town, native: **444 of 765 findable words** can be
   drawn, so 321 (42 %) were always a plain "?" (Hospital page 1: 2 of 8 shapes,
   `chapter-hospital-before-native.png`).
3. Pictures draw lazily, two at a time; a freed or failed object leaves the slot blank.

So the mixed page (some shapes, many empty slots) looked like the shapes were "not loading". A
small fix cannot make it complete: cases 1 and 2 have no shape to show.

## Choice: removed

Every word not found yet is now the same plain "?" slot (the existing `SLOT` cream-deep card and
"?" mark, BonStyle; no new UI). Reasons: it is consistent on every page and device, cannot look
broken, reveals nothing, and saves the phone the off-screen drawing of pictures for unfound words.
Rejected: baking silhouettes into a data file (a new baker and a ~760-image asset to keep in sync,
and still nothing for the 321 words without a picture); drawing them from building scenes loaded
on demand (too heavy for the phone's memory).
Found words still show their drawn picture, unchanged (`chapter-around_town-after.png`).

## Files changed

- `scripts/ui/vocabulary_book.gd`: `_draw_sticker()` asks for a picture only for found words and
  clears it otherwise; the silhouette shader and material are deleted; header comment updated.
- `docs/evidence/journal-sticker-book-20261125/verify.gd`: new check per unfound sticker, "unfound
  sticker <key> shows no picture or silhouette"; header comment updated.
- `docs/guides/JOURNAL.md`: the **Sticker** bullet (design → Places tab) now says "a plain "?" slot"
  with a dated note and a link here.
- New: this folder (`capture.gd`, screenshots, NOTES.md).

**For the coordinator (not edited, outside my brief):** JOURNAL.md still says "silhouette" in the
decision table rows 5 and 6 (user decisions; row 5 is what the user just changed), the **Search**
bullets (about lines 147 and 271: "unfound words show the silhouette ..."), and
`docs/game/*` if it mentions silhouettes. They should read "a "?" slot".

## Images (1280x800, windowed, isolated HOME, fresh profile with apple and dog found)

| | |
| --- | --- |
| Before, supermarket loaded (full town) | `chapter-supermarket-before-native.png` (8 shapes) |
| Before, supermarket not loaded (`VT_FOCUS=home`) | `chapter-supermarket-before-unloaded.png` (1 shape) |
| Before, hospital (full town) | `chapter-hospital-before-native.png` (2 shapes, 6 empty) |
| Before, bakery (full town) | `chapter-bakery-before-native.png` |
| After, supermarket (full town) | `chapter-supermarket-after.png` (8 plain "?") |
| After, Around town (`VT_FOCUS=home`) | `chapter-around_town-after.png` (found apple keeps its picture) |

Re-render: `HOME=<scratch>/home VT_FOCUS=<units> VT_SPAWN=none godot --path . --resolution 1280x800
--script res://docs/evidence/journal-silhouettes-20261216/capture.gd -- <tag> <chapter,chapter>`.

## Checks (`HOME=<scratch> python3 tools/run_checks.py --only runtime_resources,journal_sticker_book`, dev focus `all`)

- runtime_resources: PASS, "Runtime resources: 612 checked; 0 failures"
- journal_sticker_book: PASS, "JOURNAL STICKER BOOK: 71 checks, 0 failures" (Godot crashed on exit
  after the summary, -6; judged by the summary)

## Limits

- The web/phone build was **not** tested; the unloaded-building case was reproduced natively with
  `VT_FOCUS=home` as a stand-in (same code path: no target, no picture). The fix does not depend
  on the renderer: unfound stickers never request a picture.
- `journal_sticker_book` runs headless, where no pictures are drawn at all, so its new "no picture"
  check is meaningful only for the code path; the windowed screenshots are the visual proof.
- One windowed capture (`after` with supermarket,hospital,around_town) stalled after the first
  chapter (window stopped drawing frames); it was killed and the Around town view re-rendered once
  with `VT_FOCUS=home`. No after image of the hospital; it is the same "?" slot code path.
- The Chapel chapter showed 0 stickers in the full town (`VT_FOCUS=all`); not investigated (place
  index, outside this task).
- Results screen and the found word page still use drawn pictures (unchanged).
