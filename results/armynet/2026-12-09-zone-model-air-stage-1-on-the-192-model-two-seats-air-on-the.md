<!-- meta {"date": "2026-12-09", "topic": "armynet", "title": "Zone-model air stage 1 on the 192 model: two seats' air on the zone model, two on the rules, one game", "games": 1, "W": 0, "L": 0, "w": 0, "l": 1, "inc20": 1.52, "verdict": "Runs clean. The zone model keeps planes hovering near home: t1 flew about as many bomber-seconds as rules seat t2 and killed 1,745 enemy metal against 24,006. Waves arrive tight (median 2-4 s first to last). Bombers in AA reach with no target: 0.1-0.4% of their time on every seat. One seed; not a basis for turning it on."} -->
# Zone-model air stage 1 on the 192 model: two seats' air on the zone model, two on the rules, one game

- **Date:** 2026-12-09
- **Topic:** armynet
- **Game build tested:** test-32018-ad135b9 (BAR.sdd synced 11-21) | **his lobby's build:** test-32189-2da8472 (his newest demo, 12-09)
- **Purpose:** First run of air under the zone model (out of contact the zone pass moves planes as groups and they hold over their point; in contact the per-unit model flies them). Same game, two seats each way, on the bomber-seconds in enemy AA with nothing to hit, arrival spread and what the air killed.
- **Result:** 1 games: won 0, lost 0, timeouts ahead 0, behind 1; income at 20 min x1.52 ours/theirs
- **Verdict:** Runs clean. The zone model keeps planes hovering near home: t1 flew about as many bomber-seconds as rules seat t2 and killed 1,745 enemy metal against 24,006. Waves arrive tight (median 2-4 s first to last). Bombers in AA reach with no target: 0.1-0.4% of their time on every seat. One seed; not a basis for turning it on.
- **Ours:** Apexzair-lane-zair
- **Opponents:** BARb-stable-hard
- **Code:** Apexzair-lane-zair = `ea68e61340+a478b89fdd21` (1 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Supreme Isthmus v2.1
- **Sides:** Armada/Cortex; **bonus:** 0; **time cap:** 45 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexzair:lane-zair --b BARb:stable:hard --map Supreme Isthmus v2.1 --per-side 4 --minutes 45 --speed 20 --seed 3 --replay --out matches/zair-s3`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada/Cortex | 3 | 0 | l | 45.0 | x1.52 | ?, ea68e61340+a478b89fdd21 | `matches/zair-s3` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.57 | 23.43 | - | ok |
| t2->4th moho (min) | 11.00 | 23.43 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.48 | - | 0.00 | n/a |
| adv plant frame x | 1.39 | - | 1.50 | n/a |
| near-done /10k built | 0.28 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| t2 cons given early | 1.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 1.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| lone t2 con minutes | 1.00 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 23.48 | - | 0.00 | n/a |
| oldest plant order min | 4.17 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.75 | - | ok |
| frozen minutes | 0.00 | 0.50 | 0.00 | ok |
| com minutes on their half | 1.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.25 | 0.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 2.39 | 1.70 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -1.31 | -2.84 | - | ok |
| their army / ours, 8-12 min | 0.80 | - | - | n/a |
| lost per killed | 2.66 | 1.12 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.26 | -0.09 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.64 | 0.31 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.29 | 0.29 | - | ok |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.91 | - | - | n/a |
| buildings killed unanswered | 0.26 | 0.23 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.32 | 0.32 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.06 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -650.00 | -4377.50 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -13.14 | -18.06 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.07 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.37 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 2.58 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 2.08 | - | 0.00 | n/a |
| aircraft handed to a ground attack | 0.00 | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| ground given up share | 0.27 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.31 | -2.01 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.45 | 0.39 | - | ok |
| share of the game stalled on energy | 0.56 | 0.52 | - | ok |
| share of the game stalled on metal | 0.52 | 0.36 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -4.08 | -3.74 | - | ok |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 17.00 | 29.00 | - | ok |
| heaviest units standing idle, longest min | 0.50 | 0.71 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | 0.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 1.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | -1.00 | - | - | n/a |
| large sites open, seconds of income | 71.71 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 0.85 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.53 | 0.46 | - | ok |
| their basic towers killed /10min (neg) | -1.02 | -2.61 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.19 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1557.95 | 604.55 | 0.00 | FAIL (worse than release, 100% of resamples) |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (16)** over 1 games (4 of our seats, 4 release seats); 13 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
