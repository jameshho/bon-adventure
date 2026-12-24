extends RefCounted
## Mystery House ("Casa de las Estrellas") own script (docs/guides/MODULAR_TOWN.md, "Changing a
## building"); saved in scenes/town/mystery.scn. Design: docs/guides/TOWN_DESIGN_BRIEF.md, "Mystery
## House and Mystery Doors" (user brief and approval, 9 Nov 2026): a cream-stone house with purple
## roofs, a gold-ribbed purple dome and crystal, an arched purple entrance, stained-glass windows,
## lanterns and flowers; inside a hall with the shape and colour posters, then the high, starry
## mystery room under the dome with the twelve zodiac constellations and three locked doors that
## open only in the Mystery Doors minigame (scripts/learning/mystery_session.gd).
## Bake:  godot --headless --path . --script res://tools/bake_unit.gd -- mystery
## Finished steps are taken out by tools/retire_steps.py; git history has their code.
##
## Coordinates are house-local (the MysteryHouse node; town units, Apartment scale 1.3 applies).
## The house is turned a quarter so its front (local -Z) faces the loop road to the east (town
## -X): local x runs south (+x = town -Z), local z runs west (+z = town +X). Shell x -12..12,
## z -15 (front) .. 15 (rear); floor top FLOOR. Hall z -15..-5; mystery room z -5..15 with the
## door wall at z DOOR_WALL and the three alcoves behind it.
const STEPS := []

const W2 := 12.0
const FRONT := -15.0
const REAR := 15.0
const WALL := 0.4
## Floor top, on a stone plinth (three steps at the entrance).
const FLOOR := 0.6
const HALL_REAR := -5.0
## The mystery room: walls ROOM_H high, a drum and dome rise over DOME_Z (peak about
## FLOOR + 16.5 inside: "high, mysterious ceiling", user 9 Nov 2026).
const ROOM_H := 7.0
## The three doors' wall (its room-side face) and the door centres, left to right seen from the
## room (local +x is the viewer's left there: the doors face local -z).
const DOOR_WALL := 11.0
const DOOR_X := [6.5, 0.0, -6.5]
const DOOR_W := 2.6
const DOOR_NAMES := ["MysteryDoor A", "MysteryDoor B", "MysteryDoor C"]
## Door look outside a game (the session recolours the leaves and swaps the symbols).
const DOOR_DEFAULTS := [["red", "circle"], ["yellow", "star"], ["blue", "triangle"]]
const ARCH := Vector2(4.0, 4.8)
## Minigame spots (house-local, floor level). START: where every round begins, facing the doors.
const START := Vector3(0.0, FLOOR, 0.5)
const START_LOOK := Vector3(0, 0, 1)
## Madame Luna, the fortune-teller (cat plush), by the crystal-ball table, facing the room.
const LUNA := "MadameLuna"
const LUNA_SPOT := Vector3(8.6, FLOOR, -2.6)
## Leaving a game early (user, 10 Nov 2026): the player stands across the fortune table (centre
## LUNA_SPOT + (-1.3, 0, 1.0), cloth radius 0.9) from Luna, about 1.45 from its centre, facing her.
const GUEST_SPOT := Vector3(6.15, FLOOR, -0.72)
const GUEST_LOOK := Vector3(0.79, 0, -0.61)
## Leaving the room during a game: a trigger just inside the hall side of the arch; "No, I'll
## stay" puts the player at INSIDE.
const DOORWAY := Vector3(0.0, FLOOR + 2.0, HALL_REAR - 1.2)
const DOORWAY_SIZE := Vector3(4.4, 4.0, 1.2)
const INSIDE := Vector3(0.0, FLOOR, -2.4)
## The endless hall (user, 9 Nov 2026: "the mystery house should feel like an endless hall ... just
## one straight line"; the door shuts behind the player). Two identical rooms hidden under the
## house, joined by three identical door walls whose room-side faces stand at HALL_WALLS (like
## DOOR_WALL; each wall is WALL thick behind its face). The first round is played at the mystery
## room's doors; every later one at wall B. Once the right door has shut behind the player in the
## second room, the session moves them back HALL_STEP into the first room, which looks the same,
## so the line of rooms never ends. Hidden outside a game (hidden meshes are never batched by
## render_culling.gd, so showing it works). Floor top ENDLESS_FLOOR (Main respawns below -15).
const ENDLESS := "EndlessHall"
const ENDLESS_FLOOR := -11.0
const HALL_WALLS := [-12.0, 0.0, 12.0]
const HALL_WALL_NAMES := ["Wall A", "Wall B", "Wall C"]
const HALL_STEP := 12.0
## The end of a game (user, 9 Nov 2026): after the last door the second room shows a large
## treasure chest (TREASURE, hidden otherwise) with Luna's diamond; once it has flown back to her,
## one door of wall C opens onto a dark doorway EXIT_DEPTH deep (like the mystery room's alcoves),
## and walking in brings the player out of a mystery room door.
const TREASURE := "Treasure"
const TREASURE_Z := 6.2

## Door colours the game uses (keys of words.json, colours of the leaf).
const COLORS := {
	"red": Color("d63c3c"), "blue": Color("2f6fd6"), "green": Color("33a852"), "yellow": Color("f2c230"),
	"purple": Color("8a4fd0"), "orange": Color("f08a24"), "pink": Color("f07ab0"),
}
const SHAPES := ["circle", "square", "triangle", "star"]

var game
