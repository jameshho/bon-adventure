# Sheep spec (rebuild, 30 Nov 2026)

Source: the user's "Sheep Character Blueprint" turnaround,
`../sheep-clay-20261124/reference.png` (2000 × 667). Measured on 20 px gridded crops of the
front (x 390–690), side (x 740–1120) and front 3/4 (x 30–350) sheep. Sheet pixels below; the
model uses **1 unit = 100 sheet px**, origin on the ground under the body centre, +X = the
sheep's left, the sheep faces **−Y**, +Z up.

## Which view wins

The sheet is an AI-drawn turnaround; its views do not agree exactly (the side view's wool top
is about 25 px lower than the front's, its ears sit further back, its body looks longer).
**Front and front 3/4 win.** The side view is approximate: match its general shape (head ahead
of a longer egg body, tail bump, leg spacing) but do not chase its pixels. Back and rear 3/4
are only used to check the back of the hood and the tail.

## Whole-character proportions (front view unless stated)

Total height H = top of wool (y 183) to hoof bottoms (y 528) = **345 px**.

| Part | Measured | Ratio |
|---|---|---|
| Head (wool hood top to chin) | y 183–370, 187 px | 0.54 H — the head is over half the height |
| Hood width | x 450–632, 182 px | 0.79 of body width |
| Body width (widest, y ≈ 400) | x 427–657, 230 px | 0.67 H |
| Body length (side, approximate) | x 805–1095, ~290 px | 1.26 body width |
| Belly underside | y ≈ 467 | |
| Visible legs incl. hooves | y ≈ 460–528, ~70 px | 0.20 H |
| Leg width | ~48 px each (front pair at x 478–527, 557–605) | leg centres 80 px apart = 0.35 body width |
| Leg spacing (side, approx.) | front pair x ≈ 890, back pair x ≈ 1005 | |
| Hoof height | ~25 px (y 503–528), slightly wider than the leg | |
| Ground shadow | x 402–674 front, soft oval | |

## Face (front view)

| Part | Measured | Ratio |
|---|---|---|
| Face plate | x 467–613 (146 px) × y 255–370 (115 px) | wider than tall, 1.27 : 1; 0.80 of hood width |
| Wool showing beside the face | ~15–20 px each side | the hood frames the face all round |
| Eyes | centres x 502 / 590, y 302; ~25 px wide × ~33 px tall | spacing 0.60 face width; eye width 0.17 face width |
| Nose | centre x 543, y 325, ~30 px wide, soft rounded triangle | |
| Mouth | y ≈ 350, ~55 px wide, short centre line + two curves | |
| Brows | short soft arcs above the outer eye, y ≈ 268 | |
| Blush | soft round patches on the cheeks under the outer eye corners | |
| Ears | from under the hood at brow level (root y ≈ 280, x ≈ 470 / 613), drooping sideways to a tip near x 405 / 678, y ≈ 310; ~70 px long, ~42 px wide | ear length 0.48 face width |

Side view (approximate): nose tip x 751, y 320; chin y ≈ 362; short rounded muzzle; the
face sits ahead of the hood and the hood flows straight into the body wool. Tail: one puff at
the back, y ≈ 335–400.

## Palette (sampled)

| Use | Hex |
|---|---|
| Wool body | `fce3cb` |
| Wool highlight | `fef6eb` |
| Wool shadow / creases | `efc6a0` |
| Skin, forehead | `fee0bf` |
| Skin, cheeks / lower face | `fcca9d` |
| Ear outside | `fce5cd` |
| Ear inside | `fbc597` |
| Legs | `fdcca0` |
| Hooves | `9f653b` |
| Sheet background | `fdf1e7` |

Eyes: dark ovals, browner toward the bottom, one big white glint upper area and one small
glint, no white rim; three short thick lashes at the outer top. Lighting: soft, warm,
mostly frontal key from upper left, very soft contact shadows.

## Review rules

Every round renders the whole sheep in 3/4, front and side at sheet scale (1x and 2x) beside the
blueprint, plus a thumbnail at game viewing distance (`review_<round>_*.png`, made by
`build_sheep.py`). Face crops are secondary. Differences are reported in words; numbers are
never enough to call it a match.
