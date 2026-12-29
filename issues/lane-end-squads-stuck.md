# A squad that reaches the end of its lane waits there

Reported 12-29 from an 8v8 (lanes on): one seat's army reached the far end of its lane and stayed.

Read from that game's logs: the lane binds a squad to its own lane up to a line three quarters of the way across
(`laneFreeU`, SquadNet.inc:329). Past it a squad may take only targets that also stand past it (`IsLaneOpen`), and a
squad that steps out of its lane short of the line is sent home (`LaneLeash`). One edge seat had 42-45k of army at
7,400-7,500 (the line is near 6,800), first attacking, then all on a retreat order there, then back at 2,400-4,300;
`lane-push` read have 46-60k against 10-13k the whole time.

Missing cost: none is charged for leaving a lane already won; the bound forbids it outright.

Change (C++, unproven): a squad whose leader crosses the line is free of the lane (targets in any lane, no leash)
until it stands inside its own lane short of the line again. `apex: lane-freed`. To test: lane drill and 8v8, the
freed count, where freed squads go, buildings lost in the seat's own lane while it is away.
Also seen, not changed: a unit retreating from past the line outside its lane is routed sideways to its lane's
middle first (`LaneRetreatPath`).

First 8v8 (PC, Baryon Tar Lake vs BARb hard, 40 min, b18836df): clean; `lane-freed` twice, one seat (2 units 14.9k
at minute 35, 12 units 23.7k at minute 38). Too few to judge; this opponent kept the armies on our half.
