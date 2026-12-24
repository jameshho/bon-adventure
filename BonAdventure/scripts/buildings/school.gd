extends RefCounted
## School own script (docs/guides/MODULAR_TOWN.md, "Changing a building"): code steps for the school
## unit (scenes/town/school.scn) and the classroom constants the Grammar Classroom uses
## (scripts/learning/grammar_session.gd; guide docs/guides/GRAMMAR_CLASS.md).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- school
## Finished steps are taken out by tools/retire_steps.py; git history has their code.
##
## Coordinates are school-local (Buildings/School: no rotation or scale; town units, Apartment
## scale 1.3 applies). The shell runs x -12..12, front wall z -12.2 (entrance at x 0), rear
## wall z 5.675 (inner face about 5.55). Since "one_building_rooms" (14 Dec 2026) an entrance hall
## (x HALL) and a front corridor (z < CORRIDOR_Z) replace the old divider at x 0; the general
## classroom lies on the x < 0 side of the hall. Older steps describe the layout before that.
## Since "ground_up" (15 Dec 2026) the school is rebuilt from its pre-merge parts on one floor
## plan (docs/guides/TOWN_DESIGN_BRIEF.md, "School"): outer walls x -27.5..27.5, z -12.08..60.3;
## the hall runs x -1.8..1.8 between the classrooms, a corridor z 5.68..9.0 crosses the building,
## and the library's interior is the room x 15.57..27.5, z 9..24.3 (its outside is gone).
const STEPS := []

## Lana, the sheep teacher, under Buildings/School.
const LANA := "TeacherLana"
## The answer desks, front row first (A B, then C D); meta grammar_desk / grammar_seat.
const ANSWER_DESKS := ["A", "B", "C", "D"]
## The months poster ("Los meses", a word object of the hospital family game) leaves the rear wall
## for the left side wall's front end, above the piano, facing the room (+x): bigger_board.
const MONTHS_POSTER := "Classroom poster months"
## Where a class starts and where the player is walked back to after each answer: the aisle
## between desks C and D, facing the board (moved from z -2.0, behind the answer desks, closer to
## the board; user, 8 Nov 2026). Runtime only: nothing baked uses it.
const START := Vector3(-6.0, 0, -0.4)
const START_LOOK := Vector3(0, 0, 1)
## The classroom's floor (x, z): x from the outer side wall to the hall, z from the front wall to the
## board. Leaving it during a class asks "Are you finished?" (24 Dec 2026, user; before, only the
## school's front door asked, so one could walk off through the whole school).
const CLASSROOM := Rect2(-11.9, -12.2, 10.2, 17.8)
## Its door to the hall, from the hall side, and the spot just inside where "No, I'll stay" puts
## the player.
const DOORWAY := Vector3(-0.9, 1.4, -6.45)
const INSIDE := Vector3(-3.4, 0, -6.45)
const INSIDE_LOOK := Vector3(0, 0, 1)
const LT_ROOM := Transform3D(Basis(Vector3.UP, PI / 2), Vector3(3.38, -.018, 18.0))    # (x, z) -> (z + 3.38, -x + 18)
## The library turn as it acts on the library site's own frame (RelocatedSites/Library), for checks
## written against the library's layout before 16 Dec 2026: old site-local point -> turned point.
static func library_turn_in_site(school: Node3D, site: Node3D) -> Transform3D:
	var school_from_site := school.global_transform.affine_inverse() * site.global_transform
	return school_from_site.affine_inverse() * LT_ROOM * school_from_site
