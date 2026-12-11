<!-- meta {"date": "2026-12-09", "topic": "armynet", "title": "Watch game r1 (60k) vs BARb stable hard, Comet Catcher 2v2: fights entered outnumbered, the base front, lost defences", "games": 1, "W": 0, "L": 0, "w": 0, "l": 1, "inc20": 0.79, "verdict": "Ended by hand at 34.9 min, behind: army at minute 20 9k vs 29k, army lost 163k vs 79k. r1 entered 63% of its army metal into engagements below 1:1 (34% below 1:2) against BARb's 5% (1%); by what r1 knew, 78% below 1:1; 59% of r1's army losses came from engagements entered below 1:1 (BARb 6%). Concentration does not separate them: team share within two zones of the largest body r1 0.56, BARb 0.44. Zone orders into twice the known enemy: 21% of orders, 16% of metal; those groups lost 4.7 metal per metal killed in 120 s. Front base zones: 96k building metal lost, 60k while outnumbered, the rest of the army then mostly at the back of the base (41k). Lost armed buildings: 112k, 89% not back to half within 3 min. Early raid: kills before minute 8, ours 1 and 2, BARb 8 and 3. Reply delay median 20, p95 30 frames. Our side built no strike aircraft."} -->
# Watch game r1 (60k) vs BARb stable hard, Comet Catcher 2v2: fights entered outnumbered, the base front, lost defences

- **Date:** 2026-12-09
- **Topic:** armynet
- **Purpose:** His watch game (Fable L132): r1 at 60k with the rules air against BARb stable hard, 2v2 Comet Catcher, +50 all, 10x. Read afterwards for his three reports from it (L134-L138) and the in-play grouping read (L136) with tools/armynet/grouping.py and odds_orders.py on the game's recording.
- **Result:** 1 games: won 0, lost 0, timeouts ahead 0, behind 1; income at 20 min x0.79 ours/theirs
- **Verdict:** Ended by hand at 34.9 min, behind: army at minute 20 9k vs 29k, army lost 163k vs 79k. r1 entered 63% of its army metal into engagements below 1:1 (34% below 1:2) against BARb's 5% (1%); by what r1 knew, 78% below 1:1; 59% of r1's army losses came from engagements entered below 1:1 (BARb 6%). Concentration does not separate them: team share within two zones of the largest body r1 0.56, BARb 0.44. Zone orders into twice the known enemy: 21% of orders, 16% of metal; those groups lost 4.7 metal per metal killed in 120 s. Front base zones: 96k building metal lost, 60k while outnumbered, the rest of the army then mostly at the back of the base (41k). Lost armed buildings: 112k, 89% not back to half within 3 min. Early raid: kills before minute 8, ours 1 and 2, BARb 8 and 3. Reply delay median 20, p95 30 frames. Our side built no strike aircraft.
- **Game build tested:** test-32189-2da8472 (1 games) | **his lobby's build:** test-32189-2da8472
- **Ours:** Apexr1-lane-r1
- **Opponents:** BARb-stable-hard
- **Code:** Apexr1-lane-r1 = `ea68e61340+a478b89fdd21` (1 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** 50; **time cap:** 60 min
- **Runs:** .
- **Command (first game):** `run_match.py --watch --speed 10 --handicap 50 --a Apexr1:lane-r1 --b BARb:stable:hard --sides Armada,Armada --map Comet Catcher Remake 1.8 --per-side 2 --minutes 60 --timeout 7200 --ai-option apex_verbose=1 --out matches/watch-r1-barb-comet`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 34.88 | x0.79 | ?, ea68e61340+a478b89fdd21 | `matches/watch-r1-barb-comet` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.50 | 23.36 | - | ok |
| t2->4th moho (min) | 5.90 | 23.36 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.54 | - | 0.00 | n/a |
| adv plant frame x | 1.40 | - | 1.50 | n/a |
| near-done /10k built | 0.05 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 515.00 | - | 0.00 | n/a |
| oldest plant order min | 3.67 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.25 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| mex lost to ticks by 10 min | 2.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 16.47 | 0.88 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.41 | -13.53 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.21 | - | - | n/a |
| lost per killed | 4.40 | 0.34 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.19 | -0.03 | - | ok |
| bare-hands minutes | 1.00 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -5.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.58 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.32 | 0.30 | - | ok |
| orders into 2x their strength, metal | 0.16 | - | - | n/a |
| orders into 2x their strength, orders | 0.21 | - | - | n/a |
| those groups lost per killed, 120 s | 4.66 | - | - | n/a |
| front base metal lost outnumbered /10min | 17579.71 | - | - | n/a |
| front incursion to first order, s | 7.00 | - | - | n/a |
| defence lost, unreplaced in 3 min | 0.89 | - | - | n/a |
| defence elections dropped /10min | 12.79 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | 0.63 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| army lost in fights entered below 1:1 | 0.59 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| army near its largest body (neg) | -0.81 | -0.73 | - | ok |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.83 | - | - | n/a |
| buildings killed unanswered | 0.19 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| costly building metal lost with the army away | 0.08 | 0.04 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -1030.00 | -2937.50 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.49 | -9.25 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.34 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 3.43 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | 0.03 | - | 0.00 | n/a |
| armed unit-s idle over 10 s | 0.07 | 0.08 | 0.00 | ok, short of aim |
| army metal-s idle, no enemy in reach | 0.06 | 0.09 | 0.00 | ok, short of aim |
| idle groups sent alone, metal lost in 120 s | 0.71 | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | -1.50 | -5.50 | - | FAIL (worse than release, 100% of resamples) |
| enemy extractors+builders killed by min 12 (neg) | -5.50 | -9.00 | - | FAIL (worse than release, 100% of resamples) |
| unit-min in enemy-held zones by min 10 (neg) | -0.54 | -0.85 | - | ok |
| own extractors lost uncovered by min 12 | 5.00 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| gun battery minutes on a target losing nothing | 0.25 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.00 | - | - | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | - | - | - | n/a |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | - | 0.00 | n/a |
| ground given up share | 0.31 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.53 | -2.36 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.42 | 0.43 | - | ok |
| share of the game stalled on energy | 0.40 | 0.36 | - | ok |
| share of the game stalled on metal | 0.27 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -5.00 | -5.24 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.33 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 2.50 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 54.52 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 2.06 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.94 | -10.00 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.28 | 0.24 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 4526.47 | 2259.41 | 0.00 | FAIL (worse than release, 100% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (23)** over 1 games (2 of our seats, 2 release seats); 14 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
