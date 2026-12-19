<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "Extractor rebuild billed to the cheapest hand, vs v0.5.28 at +0", "games": 3, "W": 0, "L": 1, "w": 1, "l": 1, "inc20": 0.65, "verdict": "hc: extractors at minute 10 9/5/10; Tangerine ahead at 25 (21 vs 23 extractors, army 3.2k vs 2.8k), Isthmus even (39 vs 37), Red Comet lost. Far spots keep 0.8-0.97. Kept."} -->
# Extractor rebuild billed to the cheapest hand, vs v0.5.28 at +0

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** The rebuy keep (80ac72dd) billed each rebuild to the first owned builder type, often the commander, at its lathe rate over a round trip; far spots read keep 0.02-0.6 and extractors at minute 10 fell to 7/5/4 (hk) from 8/13/9 (hh) against v0.5.28 at +0 on Red Comet, Supreme Isthmus, Tangerine. Now the cheapest hand type, walk out and lathe only, as the first purchase is billed.
- **Result:** 3 games: won 0, lost 1, timeouts ahead 1, behind 1; income at 20 min x0.65 ours/theirs
- **Verdict:** hc: extractors at minute 10 9/5/10; Tangerine ahead at 25 (21 vs 23 extractors, army 3.2k vs 2.8k), Isthmus even (39 vs 37), Red Comet lost. Far spots keep 0.8-0.97. Kept.
- **Game build tested:** test-32279-1d0dc3b (3 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (3 games); Apexplant-lane-plant-standard = `d0987419a1+43f05e67d086` (3 games)
- **Maps:** Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 23.79 | x0.13 | 3808f5663a+9d4856ba76ea, d0987419a1+43f05e67d086 | `matches/20261219-055956-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 25.0 | x0.56 | 3808f5663a+9d4856ba76ea, d0987419a1+43f05e67d086 | `matches/20261219-060127-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 25.0 | x3.58 | 3808f5663a+9d4856ba76ea, d0987419a1+43f05e67d086 | `matches/20261219-060257-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 6.16 | 4.57 | - | worse, within noise (63% of resamples) |
| t2->4th moho (min) | 6.36 | 8.03 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.88 | 0.67 | 0.00 | worse, within noise (81% of resamples) |
| -income at T2 start | -30.03 | -20.36 | - | ok |
| adv plant frame x | - | 2.20 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.07 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.33 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 1.33 | 0.00 | ok |
| base lost /covered min | 15.83 | 33.33 | 0.00 | ok, short of aim |
| oldest plant order min | 3.82 | 3.44 | - | ok |
| no t2 by minute 20 | 0.67 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 1.33 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.67 | 5.33 | - | ok |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.26 | 0.33 | - | ok |
| outlying extractors with no turret | 0.46 | 0.42 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 259.85 | 385.28 | - | ok |
| second advanced plant framed before the first stood | 0.67 | 0.00 | 0.00 | FAIL (worse than release, 95% of resamples) |
| no anti-air standing when enemy air came | 0.33 | 0.00 | 0.00 | worse, within noise (62% of resamples) |
| ground guns at home by minute 5 | 2.00 | 0.67 | - | worse, within noise (81% of resamples) |
| metal in ground guns at home by minute 5 | 180.00 | 126.67 | - | ok |
| radars and ground guns standing by minute 2 | 1.00 | 0.33 | 0.00 | worse, within noise (74% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -465.00 | -336.67 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.67 | 4.00 | 0.00 | worse, within noise (72% of resamples) |
| advanced solar and nano metal started by minute 5 | 76.67 | 246.67 | - | ok |
| extractors short of the opponent at minute 5 | 4.33 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.00 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 9.67 | 45.33 | - | ok |
| radar and construction turrets placed before the fourth generator | 2.67 | 0.67 | - | worse, within noise (69% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.32 | 1.14 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 3.33 | 17.33 | - | ok |
| nano turrets started beside two open nano frames | 2.00 | 4.33 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.79 | 2.77 | - | worse, within noise (74% of resamples) |
| basic plants framed by minute 6 | 1.67 | 1.00 | - | FAIL (worse than release, 98% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.58 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.33 | 0.00 | - | worse, within noise (72% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 48.33 | 233.33 | - | ok |
| constructors owed an escort that hold one (neg) | -0.37 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.67 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| seconds a fusion takes to build | 96.00 | 167.33 | - | ok |
| economy metal with no gun reaching it | 0.42 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.59 | 0.57 | - | ok |
| raider repeat kills /10min | 11.79 | 10.15 | 0.00 | worse, within noise (68% of resamples) |
| their mex killed /10min (neg) | -10.47 | -8.22 | - | ok |
| their army / ours, 8-12 min | 0.56 | 0.60 | - | ok |
| lost per killed | 1.32 | 1.41 | - | ok |
| reclaimed / killed (neg) | -0.26 | -0.21 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.36 | 0.43 | - | ok |
| army joins fights late | 0.26 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 261.28 | 11.77 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 2.00 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.82 | 0.77 | - | ok |
| building metal killed beside an idle escort | 0.15 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.00 | 0.28 | 0.00 | ok |
| converters reclaimed with no advanced one started /10min | 0.56 | 1.12 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.71 | 0.79 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.23 | 0.06 | 0.00 | worse, within noise (70% of resamples) |
| half-built frames left with nobody building | 0.33 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.04 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.67 | 0.00 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 1.33 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.05 | 0.26 | - | worse, within noise (66% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.83 | 0.66 | 0.00 | worse, within noise (84% of resamples) |
| minutes until a lost extractor spot is retaken | 3.25 | 4.24 | - | ok |
| advanced constructor elections to repair or reclaim | 0.00 | 0.00 | - | ok |
| buildings killed unanswered | 0.07 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.17 | 0.35 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.09 | - | ok |
| army idle in our base while their army is in it | 0.28 | 0.45 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.34 | - | FAIL (worse than release, 100% of resamples) |
| -scouts and radar planes built /10min | -0.83 | -16.94 | - | FAIL (worse than release, 98% of resamples) |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 5.00 | 8.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 111.04 | 141.02 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.00 | -9.33 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1780.00 | -895.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.57 | -5.97 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.67 | 4.33 | 0.00 | worse, within noise (85% of resamples) |
| share of started buildings dropped | 0.18 | 0.05 | 0.00 | worse, within noise (86% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 2.50 | 1.33 | - | FAIL (worse than release, 90% of resamples) |
| defence under half its target while buildings die | 0.28 | 0.23 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 1.34 | 0.00 | ok |
| wiped bomber runs | 0.50 | 0.50 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.65 | 5.53 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.73 | 0.49 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 1.00 | 0.58 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -1.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.46 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.75 | 0.26 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.31 | 0.22 | 0.00 | worse, within noise (86% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.57 | -1.06 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 22.00 | - | worse, within noise (48% of resamples) |
| ground cleared then not built on | 0.00 | 0.33 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.63 | - | ok |
| army share (neg) | 0.46 | 0.26 | - | ok |
| share of the game stalled on energy | 0.60 | 0.65 | - | ok |
| share of the first 4 minutes stalled on energy | 0.16 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.51 | 0.61 | - | ok |
| -log income at 20 | -4.46 | -4.80 | - | worse, within noise (76% of resamples) |
| water-only weapons share against a fleet (neg) | 0.03 | 0.05 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 1.67 | 1.00 | 0.00 | worse, within noise (70% of resamples) |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 57.61 | - | ok |
| same costly building started again unpaid /10min | 0.14 | 1.16 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.37 | 0.63 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 2.67 | 1.08 | 0.00 | worse, within noise (60% of resamples) |
| their basic towers killed /10min (neg) | -1.43 | -4.46 | - | worse, within noise (71% of resamples) |
| largest unit type, share of army metal | 0.39 | 0.23 | - | FAIL (worse than release, 100% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 133.33 | 372.92 | 0.00 | ok, short of aim |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (22)** over 3 games (3 of our seats, 3 release seats); 34 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
