# A walled start built no plant

Reported 12-29 from a hosted game (Charlie In The Hills, T1 only): one seat had no factory at minute 16. Its start is
walled: no bot, vehicle or hover line reaches the enemy from it, so it read as cut off, and the cut-off rules allow
only a yard or a hover lab as the first plant. It has no water it can reach, so every plant was refused, silently.

Reproduced (`matches/eco/hills-noshore`, four seats on the bottom edge, all cut off). Fixed: the cut-off rules and the
naval mandate they hand out need a shore a yard can stand on (`OwnShore`); every refusal on that path now logs
`plant-skip`. All four seats place a lab by minute 1.4.

Air for such a seat (no walking line, no shore: `AirOnlyOut`): the ground-before-air holds and cautions are lifted,
since no ground army of its can reach anyone. One seat of four (the air lead) now opens with the air plant at minute
1.3 (`matches/eco/hills-air2`). Open: on the other three the air plant is still dropped once the lab stands
(`airplant-drop dominated=1`, production half 0); and a ground lab outside the walls, sited by air constructors, is
not built: plants are only sited around the base.
