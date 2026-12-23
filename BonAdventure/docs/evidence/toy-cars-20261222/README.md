# Toy cars: family car, taxi, police car (22 Dec 2026)

One rounded toy car in three liveries. **Switched off until the user has approved it** (user: "ask me again after
building it"): `"on": false` in `data/toy_cars.json`. To see it without changing anything, open the web game with
`?cars=toy` in the address (`?cars=old` forces the old cars), or set `VT_CARS=toy` for a local run.

- [Family car](family.jpg) · [taxi](taxi.jpg) · [police car](police.jpg): old left, toy right, same camera.

Only the look changes: `scripts/world/toy_car.gd` hides the old meshes at start and hangs the new ones on the same
wheels, door hinge and lamps. Collisions, words, driving and saves are untouched, and the scenes still hold the old
cars. The meshes in `scenes/props/toy_cars/` are made by `tools/build_toy_cars.gd`.

| Draw calls / triangles (web build, 1280 x 720) | Old | Toy |
| --- | ---: | ---: |
| Taxi alone | 63 / 19,672 | 6 / 5,576 |
| Police car alone | 50 / 6,356 | 8 / 5,712 |
| Family car in front of the home (whole view) | 694 / 257,288 | 661 / 255,474 |
| Taxi at its stand (whole view) | 843 / 790,208 | 786 / 776,112 |
| Police car at its place (whole view) | 595 / 684,070 | 553 / 683,426 |

"Alone" is the car in an empty sky, less the 12 draws and 1,483 triangles of that sky.

Checked with toy cars on and again with the old cars: `road_physics`, `vehicle_arcade`, `vehicle_boarding`,
`vehicle_doors`, `zoo_vehicles`, `sfx`, `runtime_resources` pass both ways. With toy cars on: [verify.gd](verify.gd)
(old meshes hidden, wheels on the road, door swings, lamps and beacons light) and the vehicle light checks pass.
Not checked: a real drive by hand, and a phone.
