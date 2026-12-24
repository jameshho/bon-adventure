extends RefCounted
## Police station own script (docs/guides/MODULAR_TOWN.md, "Changing a building"); the station itself
## is saved in scenes/town/police.scn. Plan: 20 x 22 shell (enlarged 6 Nov 2026 for the two
## detective minigames, docs/evidence/police-detective-20261106/PROMPT.md), front fixed (facade z 37.5,
## door gap x 41.25..44.75). Inside walls x 33.12..52.88, z 37.62..59.38; walls 5.8 high,
## rooms 3 high. Rear row (z 52..59.38), left to right seen from the door: interview room,
## equipment/records alcove, holding cell, suspect lineup room; front left: evidence room.
##
## DESIGN COORDINATES: the constants below are written as if low x were the left seen from the
## door, but in the station's frame (RelocatedSites/Police children) low x is on the RIGHT, so
## a design point is placed with mirror_point() (mirrored about the door axis x = 43). The
## constants were moved here from the deleted startup pass police_interior.gd (6 Nov 2026);
## the checks in docs/police-*/ use them.
const STEPS := []

const LEFT := 33.12
const RIGHT := 52.88
const FRONT := 37.62
const REAR := 59.38
## Rear rooms: front wall line, and the partitions between them.
const ROW := 52.0
const INTERVIEW_RIGHT := 38.6
const RECORDS_RIGHT := 41.6
## Officer spots (floor level): the crocodile in front of the lineup room, the cat behind the
## evidence counter.
const LINEUP_OFFICER_SPOT := Vector3(45.25, 0, 50.55)
const EVIDENCE_OFFICER_SPOT := Vector3(38.35, 0, 43.5)
## The door axis the design coordinates are mirrored about.
const AXIS := 43.0

## A design point in the station's frame.
static func mirror_point(p: Vector3) -> Vector3:
	return Vector3(2.0 * AXIS - p.x, p.y, p.z)
