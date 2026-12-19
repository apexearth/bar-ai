<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "Line guns credited over their reach vs v0.5.28 at +0", "games": 3, "W": 0, "L": 1, "w": 2, "l": 0, "inc20": 0.59, "verdict": "Advanced gun metal after minute 15: 0 / 9,150 / 3,960 vs 0 / 0 / 3,230 (before the change: 0 on all three). Red Comet lost at 21.5 as before; Isthmus and Tangerine to the time limit. Army in attack groups still ~0 (the C++ bar fix is not in this build)."} -->
# Line guns credited over their reach vs v0.5.28 at +0

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** His 8v8: no T3 defences. A gun is credited every front slot in its range, so an advanced gun can pay its price after T2.
- **Result:** 3 games: won 0, lost 1, timeouts ahead 2, behind 0; income at 20 min x0.59 ours/theirs
- **Verdict:** Advanced gun metal after minute 15: 0 / 9,150 / 3,960 vs 0 / 0 / 3,230 (before the change: 0 on all three). Red Comet lost at 21.5 as before; Isthmus and Tangerine to the time limit. Army in attack groups still ~0 (the C++ bar fix is not in this build).
- **Game build tested:** test-32279-1d0dc3b (3 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (3 games); Apexunlock-lane-unlock-standard = `06a9e8e5e0+351e13afd03d` (3 games)
- **Maps:** Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 30 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 21.48 | x0.07 | 06a9e8e5e0+351e13afd03d, 3808f5663a+9d4856ba76ea | `matches/20261219-065402-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 30.0 | x3.74 | 06a9e8e5e0+351e13afd03d, 3808f5663a+9d4856ba76ea | `matches/20261219-065533-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 30.0 | x0.83 | 06a9e8e5e0+351e13afd03d, 3808f5663a+9d4856ba76ea | `matches/20261219-065703-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.69 | 1.91 | - | FAIL (worse than release, 100% of resamples) |
| t2->4th moho (min) | 5.69 | 6.02 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.17 | 0.00 | n/a |
| -income at T2 start | -35.65 | -32.30 | - | ok |
| adv plant frame x | - | 1.46 | 1.50 | n/a |
| near-done /10k built | 0.02 | 0.10 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.00 | 0.00 | ok |
| lone t2 con minutes | 2.00 | 0.00 | 0.00 | worse, within noise (84% of resamples) |
| base lost /covered min | 10.00 | 240.00 | 0.00 | ok, short of aim |
| oldest plant order min | 4.92 | 3.59 | - | worse, within noise (62% of resamples) |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.50 | 2.50 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 4.67 | 1.67 | - | worse, within noise (86% of resamples) |
| mex lost to ticks by 10 min | 0.33 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.43 | 0.28 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.50 | 0.39 | 0.00 | worse, within noise (70% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 207.09 | 290.53 | - | ok |
| second advanced plant framed before the first stood | 0.67 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| no anti-air standing when enemy air came | 0.33 | 0.00 | 0.00 | worse, within noise (74% of resamples) |
| ground guns at home by minute 5 | 1.00 | 1.67 | - | ok |
| metal in ground guns at home by minute 5 | 90.00 | 315.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.67 | 0.33 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -796.67 | -195.00 | - | ok |
| anti-nukes short of their volley for a minute | - | 0.00 | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 0.00 | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 2.00 | 4.33 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 76.67 | 123.33 | - | ok |
| extractors short of the opponent at minute 5 | 3.00 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| extractor trips dropped by minute 5 | 0.33 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 17.67 | 77.33 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.33 | 0.67 | - | worse, within noise (69% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.34 | 2.74 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -1.50 | - | worse, within noise (59% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -1.50 | - | worse, within noise (65% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 8.67 | 9.67 | - | ok |
| nano turrets started beside two open nano frames | 0.67 | 10.67 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 6.08 | 5.98 | - | ok |
| basic plants framed by minute 6 | 1.00 | 1.33 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.51 | 0.15 | 0.00 | FAIL (worse than release, 96% of resamples) |
| plants of ours sent for reclaim | 0.67 | 0.33 | - | worse, within noise (72% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 271.67 | 330.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.36 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.33 | 0.33 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 147.50 | 190.00 | - | ok |
| economy metal with no gun reaching it | 0.23 | 0.19 | - | ok |
| gun metal guarding less than its cost | 0.59 | 0.56 | - | ok |
| raider repeat kills /10min | 7.67 | 8.62 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -11.28 | -6.62 | - | ok |
| their army / ours, 8-12 min | 0.61 | 0.99 | - | ok |
| lost per killed | 2.15 | 0.96 | - | worse, within noise (45% of resamples) |
| reclaimed / killed (neg) | -0.18 | -0.23 | - | worse, within noise (45% of resamples) |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.27 | 0.37 | - | ok |
| army joins fights late | 0.20 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 264.28 | 16.33 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 2.17 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.80 | 0.91 | - | ok |
| building metal killed beside an idle escort | 0.18 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.22 | 0.29 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.67 | 0.69 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.85 | 0.70 | 0.00 | worse, within noise (72% of resamples) |
| tower frames started and never finished | 0.24 | 0.19 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.67 | 0.00 | 0.00 | worse, within noise (70% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | 4.00 | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.03 | 0.05 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | 36.00 | 35.50 | 0.00 | ok, short of aim |
| fusions standing at the first advanced fusion | 3.00 | - | - | n/a |
| minutes with fighters owed and no air plant | 0.67 | 0.00 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.00 | 0.67 | 0.00 | ok |
| building metal killed by long-range guns with no shield standing | - | 1702.00 | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.03 | 0.24 | - | worse, within noise (71% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.74 | 0.45 | 0.00 | FAIL (worse than release, 95% of resamples) |
| minutes until a lost extractor spot is retaken | 5.21 | 5.68 | - | ok |
| advanced constructor elections to repair or reclaim | 0.14 | 0.00 | - | worse, within noise (44% of resamples) |
| buildings killed unanswered | 0.12 | 0.22 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.32 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.15 | - | ok |
| army idle in our base while their army is in it | 0.54 | 0.53 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.40 | 0.16 | - | ok |
| -scouts and radar planes built /10min | -1.89 | -21.43 | - | FAIL (worse than release, 96% of resamples) |
| -army share in attack groups, min 10-20 | 0.00 | 0.20 | - | worse, within noise (82% of resamples) |
| -fighters guarding per bomber sortie | -0.17 | -0.24 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 6.00 | 9.33 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 104.15 | 134.47 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.33 | -7.33 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1920.00 | -895.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.31 | -10.09 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.33 | 7.33 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.07 | 0.04 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.67 | 1.67 | - | ok |
| defence under half its target while buildings die | 0.16 | 0.27 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.25 | 0.25 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.17 | 6.41 | 0.00 | worse, within noise (76% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.00 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.00 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.76 | 0.54 | - | worse, within noise (74% of resamples) |
| air kills worth less than the plane | 0.50 | 0.74 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.67 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.36 | 0.36 | 0.00 | ok, short of aim |
| ground given up share | 0.31 | 0.29 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.85 | -1.22 | - | worse, within noise (83% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.33 | 0.00 | ok |
| first gantry order minute | 30.00 | 23.86 | - | worse, within noise (74% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.72 | - | ok |
| army share (neg) | 0.26 | 0.34 | - | worse, within noise (47% of resamples) |
| share of the game stalled on energy | 0.67 | 0.56 | - | worse, within noise (60% of resamples) |
| share of the first 4 minutes stalled on energy | 0.12 | 0.12 | - | ok |
| share of the game stalled on metal | 0.64 | 0.42 | - | worse, within noise (68% of resamples) |
| -log income at 20 | -4.10 | -4.29 | - | worse, within noise (72% of resamples) |
| water-only weapons share against a fleet (neg) | 0.00 | 0.04 | - | worse, within noise (62% of resamples) |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | 9.70 | 5.20 | - | worse, within noise (61% of resamples) |
| heaviest units standing idle, longest min | 0.17 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.67 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.56 | 57.51 | - | ok |
| same costly building started again unpaid /10min | 1.17 | 1.33 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.38 | 0.62 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 5.08 | 2.21 | 0.00 | worse, within noise (70% of resamples) |
| their basic towers killed /10min (neg) | -4.11 | -3.29 | - | ok |
| largest unit type, share of army metal | 0.30 | 0.24 | - | worse, within noise (57% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 53.67 | 360.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.67 | 0.50 | - | ok |

Contract: **FAIL (12)** over 3 games (3 of our seats, 3 release seats); 38 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
