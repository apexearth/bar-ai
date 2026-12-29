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

## Result (Mac, 16 seeds 4v4 Comet +50, 857a8df8 against the 16 before it)

Clean. `retreat-post-hit` fired on 63 of 64 seats, about 50 times a game. Army metal lost by m20 29.2k (4.8) vs
29.1k (6.6). Share lost on a retreat order 0.80 vs 0.83. Of that, standing 44% (163k) vs 47% (184k), slow 10% vs
10%, moving 46% vs 43%: standing fell 11% in metal. They still die mid-map (median 1,929 from own start, 1,312 from
the centre) with an order a median 1 s before death. Idle standing deaths rose (23.5k vs 15.4k). m20 lost/killed
1.34 (0.44) vs 1.38 (0.32); standing share at m26 0.479 (0.222) vs 0.369 (0.158); ahead in 7 vs 4. Contract row 0.57
vs 0.62 (aim 0.40). Frame time 0.618 vs 0.582 ms.

So the post-hit case is real but a small part: most standing retreat deaths are not units hit at a post. Kept (no
harm shown). Still to explain: a unit on a retreat order, mid-map, standing, re-ordered twice a second. Suspects
left: `Start()` re-run every other update re-paths the unit before it moves; with lanes on the path is replaced by
points down the lane's middle (`LaneRetreatPath`). Next: log per standing death the order count in its last 5 s,
whether the lane path replaced the pathfinder's, and its distance to the first path point.

## The death log (`apex: retreat-death`, one PC game 4v4 Comet s1, uncapped)

449 units died on a retreat order. Seconds on the order at death: p25 0, median 1, p75 4; 335 of 449 within 3 s
of joining. 259 had no path applied yet (until the path query answers, `Start()` gives the unit a path of its own
position, so it stands). Hit at a post and re-sent: 66. Within 400 of the destination: 27. Paths applied to those on
the order 5 s or more: median 0.37 a second.

Reading: most deaths counted as "standing on a retreat order" are units that were handed the order in their last
second or two in a fight, not units stuck on a walk. Two things remain to separate on the Mac (the PC's uncapped
speed delays a path by several game seconds, so the no-path share here is inflated): how many die before their first
path at 6x, and how many retreats end in recovery against death (`apex: retreat-stat`, joined / recovered / died /
died within 3 s, with metal; `hp0=` on the death line is health when the order was given).

If it holds at 6x, the cost the order does not see is that a unit which cannot leave their reach before it dies gives
up its remaining fire for nothing; and the contract row should count only deaths later than 3 s after joining.

At speed 6 (PC, 4v4 Comet s3, `retreat-stat`): 922 retreats, 336 recovered, 561 died, 372 of those within 3 s of the
order (median 1 s, no path applied at the median). So the reading holds at a realistic speed: two thirds of the
deaths on a retreat order are units ordered out in their last seconds of a fight.
