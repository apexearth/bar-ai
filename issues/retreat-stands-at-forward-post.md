# Wounded units stand at a forward post and die there

Reported 12-29 (and earlier as a retreat target the unit already stands on).

## Measured (Mac, 16 games 4v4 Comet vs BARb hard +50, add55f67, by minute 20)

84% of the army metal lost died on a retreat order. Of that: 47% standing (2,114 units, 184k metal), 10% slow, 43%
moving; idle army for comparison 33% standing. The standing ones were given an order a median 1 s before death and
1,274 of 2,110 end in an unbroken run of move orders, twice a second. They died a median 1,834 from their own start
and 1,436 from the map centre. Mostly basic bots (corak 987, armpw 317, corthud 245, corstorm 210). Retreat
destinations are mostly a post short of home (`apex: retreat-dest heal=276 home=19`, stock `heal=495 home=484`).

## Cause

`CRetreatTask`: a unit that arrives stops (state REGROUP). When it is hit there, `OnUnitDamaged` restarts its travel
and `Start()` picks the destination again, which is the same post (the heal spot, or the step behind the front): it
reads as ours and out of the reach of enemies seen. So the unit is sent to where it stands, twice a second, until it
dies. Missing cost: the post is taken as a place the unit is repaired; being hit there is the evidence it is not.

## Change (not yet proven)

A unit hit while within reach of a post short of home goes home for the rest of that retreat (`postState`,
`apex: retreat-post-hit`). Contract `army lost on a retreat walk` (0.50 on three PC games before the change).

## To test

16 seeds an arm on the Mac: the standing share of retreat deaths, army metal lost by m20, lost/killed, standing share.
With lanes on a retreat path that leaves the lane is also replaced by points down the lane's middle
(`LaneRetreatPath`), which ignores the threat the path bent around: 3-56 times a seat a game. Separate change if needed.
