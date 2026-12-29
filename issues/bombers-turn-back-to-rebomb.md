# Bombers turn back to bomb the same target again

Reported 12-29. After a drop a wing comes round for a second pass on what it just hit. Often worth more: fly on and
bomb what lies ahead on the heading (front-line shields, then their economy), with no new target until the reload
allows a drop on it.

Missing in the choice after a drop: time until a drop is possible on each candidate (reload left against flight time,
with the turn a bomber needs to come round) and the anti-air on each route. Under investigation; contract check and
change to follow.

## Reading (12-29, `cpp/src/circuit/task/fighter/BombTask.cpp`, three PC games + Glacial Gap)

- The task holds its target until it dies: `FindTarget` re-scores every enemy and then forces the current target back
  (lines 892-899). Each plane keeps its aim until that aim is dead or hidden.
- Between passes the AI does nothing. A unit attack order never ends on a salvo, so the engine loops the plane back
  until the target dies or the 60 s order lapses.
- When an aim dies the next one is chosen with no heading, reload or turn in the score (value/health over distance
  from the leader), so a building just behind the wing scores best.
- A wave cannot fly on: a cleared cell sends it home (`spent`, 901-905; script `ReArm`/`RecallWave`).
- A fly-on order exists for the way in only (`EnRouteDrops`, `apex_bomb_enroute`, off, no recorded result): attack
  ground plus a queued move, so the engine makes one pass and flies on.

Data at hand: reload per def (6-7 s), each plane's reload frame (so the frame of its last drop), speed (234-258),
velocity for heading, the priced candidate list `FindTarget` already builds, `LineThreat` for a route. Turn rate is
not cached (rudder x speed reads about 1.5 rad/s, a half turn in about 2 s: unmeasured). If that holds the reload
outlasts the turn, and coming round costs the same time as anything within about 1,500 ahead; the choice then turns
on what is left of the target and the anti-air on each route.

Evidence: the logs cannot count passes (nothing logs a drop). Indirect: one building held for three reload cycles
(p55-s3, 10 planes on one advanced extractor for 20 s); the primary outlives a full pass in 7 of 77 plans; aims
replaced 41-45 times on a wing of 17-30 within 20 s. Damage per bomber sent is about one pass (283-755).

Proposal on file (not applied): after each plane's drop, one rate for every candidate, the target just bombed
included: worth x share of it one pass kills (less what is already falling on it) x surviving the route, over the
time until a drop is possible (the larger of reload left and turn + flight). Static targets get the one-pass order
shape; the cell follows the wing when it leaves it. Needs first: a drop log line (`apex: bomb drop`), then a baseline
batch, then contract checks (share of drops that are a second pass on the same target; strike metal lost within a
reload of the plane's own drop). Open: the way home is not priced, so a wing could chain inward with empty racks;
threat units along a route are unverified; the choice is per plane and can fan a wave out.

`apex: bomb drop` (one line per salvo: plane, target, the count of salvos by that plane on that target) and the
contract row "bomb salvos that are a second pass on the same target" are in. First PC game (4v4 Comet, 26 min, basic
bombers): 90 salvos, 4 second passes (0.03). The reported case is late game against shielded targets; needs a long
game with advanced bombers before the pass order is changed.
