# V1 and V2: G2 with a forced answer when a force takes fire (V1) or sees a new cluster (V2), against our rules army

Plan: the Fable session 11-27 (waiting-work item 5). Two serve-only arms on G2 (C, md5 2c0819b4, `BARAI_ABSENT=1`,
`--forces --learned --rally --arc --fbias -0.19 --cluster-fight --force-idle --absent`), each adding one trigger that
gives every force a forced answer (pf_k=1) and logs it per minute ("objectives-V"):
- **V1 `--force-fire`**: a force whose members were newly hurt (token 39 below -0.01).
- **V2 `--force-seen`**: a force when a new enemy cluster comes into view.

Our rules army on the other side, the 12 seeds as G2's: Red Comet 1v1, +50 both, 40 min, speed 20.
- V1 is set mvr-v1 seeds 1-10 plus mvr-v1b 11-12 (seed 11 replayed after his game cut it). Seed 10 played but its
  replay did not build, so the tables read 11 games.
- V2 is mvr-v2 seed 1 plus mvr-v2b 2-12.

**Reader: memory fix on** (`BARAI_ABSENT=1`), `objectives_army.py --mvr-log ... --side model`.

## Results (model side, against the rules army)

| | W-L-T | building metal killed per 1k army metal-min at a live cluster | lost per killed there | outgunned in contact | army lost while outgunned | there at first contact | their half (metal) | out-ranged deaths: share of army lost |
|---|---|---|---|---|---|---|---|---|
| **V1 `--force-fire`** | **5-6-1** | **821** | **0.45** | **.044** | **.247** | .396 | .494 | .100 |
| V2 `--force-seen` | 1-11-0 | 965 | 1.15 | .092 | .403 | .456 | .286 | .126 |
| G2 (what he plays) | 4-6-2 | 595 | 1.03 | .072 | .331 | .317 | .513 | .108 |
| G1 (`--hybrid-cluster`) | 4-8-0 | 1,106 | 0.33 | .079 | .363 | .369 | .374 | .097 |

The forced answers, summed over each set's serve logs ("objectives-V", answers relative to the force's heading):

| | answers | toward | away | forward | sideways | stay | back |
|---|---|---|---|---|---|---|---|
| V1 (fire) | 5,788 | .25 | .15 | .29 | .04 | .19 | .08 |
| V2 (seen) | 427 | .61 | .11 | .11 | .01 | .13 | .03 |

(V1's sum includes the part of seed 11 played before the cut.)

## Read

1. **V1 is the best G2 variant so far on trade:** lost per killed at clusters 0.45 against G2's 1.03, outgunned in
   contact .044 against .072, and a quarter of its losses outgunned against a third. It still stands as far forward
   as G2 (.49 vs .51 of metal in their half). 5-6-1 against G2's 4-6-2 on the same seeds: a direction.
2. **V2 hurts:** 1-11. Its forces were sent toward newly seen clusters (.61 of its answers), and it pulled back from
   the middle (their half .29). Its trade is G2's (1.15).
3. V1's answers to fire are mixed (forward .29, toward .25, stay .19, away .15). Being made to decide when hurt
   helps; which way it decides is not one rule.
4. Proposed for the Fable session: V1 head-to-head against G2 as played (the keep rule's second half), and V1's
   `--force-fire` on top of contact3m as a later arm.

<!-- meta {"topic": "armynet", "date": "2026-11-27", "title": "V1 and V2: G2 with a forced answer when a force takes fire (V1) or sees a new cluster (V2), against our rules army", "games": 24, "W": 6, "L": 17, "w": 0, "l": 0, "verdict": "V1 --force-fire 5-6-1 (G2 4-6-2, same seeds): lost per killed at clusters 0.45 vs 1.03, outgunned in contact .044 vs .072, losses outgunned .25 vs .33, as far forward as G2. V2 --force-seen 1-11: forces sent toward new clusters (.61), their half .29. Reader: memory fix on."} -->
