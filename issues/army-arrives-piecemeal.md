# The army arrives a few units at a time

Reported 12-30. An attack should form up first and arrive together; ours reaches the enemy in small pieces and is
killed piece by piece.

Seen in the hosted 8-seat game of 12-30 (Carrot Mountains): many `apex: atk-pick` lines are squads of one unit
(`n=1 pow=2..10`) picking targets on their own, beside squads of 50-90. Not traced: where single units are released
as their own attack task instead of joining the massed squad, whether the assembly gate (stock `AttackTask`) is met
by one unit, and how far apart in time the members of one squad reach the target.

Measure wanted: for each attack, the spread in arrival time of its units at first contact, and the share of army
metal lost by units that were more than a few seconds ahead of or behind the body.
