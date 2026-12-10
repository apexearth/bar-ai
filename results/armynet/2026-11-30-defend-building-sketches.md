# Defending a building under threat: two routes (sketch, 11-30)

The replays cannot show that sending army to a threatened building saves it. At matched threat, the buildings players
sent 20%+ of their army to survived less often in 14 of 15 bands (pooled -0.136; issues/army-ignores-buildings-at-risk.md).
So copying and outcome weighting cannot teach it (E5's arms not run for this). Two routes.

## 1. A defend scenario (arena_scenarios, the gym lane)

**Staging** (as s4_breakin): Red Comet, one side per ally.
- Ours: a costly building at the home end (an advanced lab under construction at 60% and finished, the two kinds
  in separate scenarios), a few cheap buildings around it, a radar so the attack is known.
- Our army away forward at a set distance from the building.
- Theirs: one group of a set metal, scripted to walk at the building from a random bearing and fight what it meets.

**What varies**, set per try from the seed:
- distance of our army: its travel time to the building against the group's time to reach and kill it (0.5x, 1x,
  2x): in reach, just in reach, out of reach;
- group size against the building's cost (0.5x, 1.5x, 3x) and against our army (0.5x, 1x);
- feint: in a third of tries the group turns away at 900 elmos and walks to another target across the map (the
  scripted fight point changes), so answering with everything costs position and trade elsewhere.

**Score** over 180 s: killed minus lost (all metal, as s4), plus the building's metal if it stands at the end,
minus it if it dies (its cost counts twice: in the trade and as the building kept). A feint try's score also takes
the metal the decoy target lost elsewhere, so pulling the whole army home for a feint costs.

**Arms** on the same seeds: held (scripted: the army keeps its task), sent (scripted: all of it to the building at
once), G2 (served as online), the rules guard (our AI's own army, no model), later a candidate.

**First run is the measurement**, not training: held vs sent per cell gives the causal survival and score gain of
answering, which the replays cannot. If sending pays only in the "in reach" cells, the fix is position beforehand,
not reaction.

**Pass** (a candidate, on held-out seeds 50001+, paired by seed and try, gym_eval.py intervals): mean score above
G2 with the interval clear of zero, not below the rules guard, and on feint tries not below held (it must not
chase decoys). Building survival reported beside it.

**Time** (from the s1/s3 runs: one engine, a 30-engine-minute run gives ~10 tries in ~8 wall minutes):
- s1 needed ~25-40 tries an arm for its spread;
- the measurement: 3 distances x 2 sizes x feint or not = 12 cells, held and sent, ~25 tries per cell and arm,
  about 600 tries: ~8 wall hours on one engine, ~4 on two;
- a first cut on the 4 corner cells (near/far x real/feint): ~200 tries, ~2.5-3 hours on one engine.

Building it: the scenario files and the feint step in dev_arena (fight-point change at a distance), plus the score
term; about half a day with a smoke.

## 2. A rule in the guards (serve_guards, behind a flag, like home_fight / breach)

**Reads**, every decision, for each building of ours whose cost is large against our income:
- the enemy armed metal closing on it (in sight or remembered, moving toward it), its time to arrive (distance over
  speed) and its time to kill (the building's health over the group's damage per second at its stats);
- for each of our forces: travel time to the building and its fight power against that group.

**Decides**:
- it acts only when a force can arrive before the kill completes (arrival under arrive + kill time); otherwise the
  building is lost to position, and moving the army only gives away its current task;
- how much: the nearest forces, in order of arrival, until the arriving power beats the group by the margin our
  fight guards already use to commit; never more;
- whether at all: the building's cost plus the trade expected from the fight, against what the moved forces were
  expected to gain where they are (the guards' existing pricing of a force's current target). No fixed threshold:
  every cut is a comparison of two metal amounts or two times.

**Order**: to the point on the group's path at the building's edge, as home_fight meets a break-in.

**Judged**: on the defend scenario first (score, survival, feint tries), then Blitz both seatings vs the mirror's
same seat, with the loss-turn table and army_place on the page.

## Recommendation

The scenario measurement first: whether answering pays at all, and in which cells, decides between reaction (the
guard rule, or a model trained in the scenario) and position beforehand (an earlier, closer army).
