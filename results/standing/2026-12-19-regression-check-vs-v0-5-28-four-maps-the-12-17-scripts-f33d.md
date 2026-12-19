<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Regression check vs v0.5.28, four maps: the 12-17 scripts (f33dcc25) on today's DLL and net", "games": 8, "W": 1, "L": 0, "w": 1, "l": 6, "inc20": 0.67, "verdict": "No better: 1 win (Isthmus, 15.1 min) + 1 ahead / 6 behind, income at 20 min x0.67; today's build x1.00 (3 ahead / 5 behind), the beta x0.54 (2 / 6). No regression since 12-17 on these maps; the 12-17 standing (~56%) was on six other maps. The code column reads the lane's deploy stamp (a1af374a), not f33dcc25, because the scripts were copied in by hand."} -->
# Regression check vs v0.5.28, four maps: the 12-17 scripts (f33dcc25) on today's DLL and net

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Third arm of the regression check: the scripts of the 12-17 standing (f33dcc25, ~56% vs v0.5.28 on six other maps) in lane perf with today's DLL (3 C++ commits newer) and today's release net, same four maps and settings as today's build and the beta.
- **Result:** 8 games: won 1, lost 0, timeouts ahead 1, behind 6; income at 20 min x0.67 ours/theirs
- **Verdict:** No better: 1 win (Isthmus, 15.1 min) + 1 ahead / 6 behind, income at 20 min x0.67; today's build x1.00 (3 ahead / 5 behind), the beta x0.54 (2 / 6). No regression since 12-17 on these maps; the 12-17 standing (~56%) was on six other maps. The code column reads the lane's deploy stamp (a1af374a), not f33dcc25, because the scripts were copied in by hand.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexperf-lane-perf-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexperf-lane-perf-standard = `a1af374a90+16eae5016402` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexperf:lane-perf:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.49 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-174751-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.49 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-174921-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.99 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-175052-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.24 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-175222-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.83 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-175352-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x2.05 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-175522-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | W | 15.14 | - | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-175453-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.57 | 3808f5663a+9d4856ba76ea, a1af374a90+16eae5016402 | `matches/20261219-175623-Apexperf-lane-perf-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.89 | 2.25 | - | worse, within noise (63% of resamples) |
| t2->4th moho (min) | 5.31 | 4.37 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.23 | 0.00 | n/a |
| -income at T2 start | -43.05 | -32.68 | - | ok |
| adv plant frame x | - | 1.12 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.16 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.57 | 0.00 | ok |
| base lost /covered min | - | 12.50 | 0.00 | n/a |
| oldest plant order min | 1.83 | 2.82 | - | ok |
| no t2 by minute 20 | 0.14 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.75 | 1.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.12 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 4.50 | 3.38 | - | worse, within noise (54% of resamples) |
| mex lost to ticks by 10 min | 0.50 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.64 | 0.29 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.75 | 0.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 313.12 | 446.86 | - | ok |
| second advanced plant framed before the first stood | 0.25 | 0.00 | 0.00 | FAIL (worse than release, 93% of resamples) |
| no anti-air standing when enemy air came | 0.33 | 0.60 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.25 | 1.25 | - | ok |
| metal in ground guns at home by minute 5 | 22.50 | 204.38 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.75 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -419.38 | -485.62 | - | worse, within noise (58% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.12 | 3.62 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 247.50 | 150.00 | - | worse, within noise (64% of resamples) |
| extractors short of the opponent at minute 5 | 4.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.88 | 0.12 | - | ok |
| walkers called back before reaching their site by minute 15 | 75.38 | 61.00 | - | worse, within noise (80% of resamples) |
| radar and construction turrets placed before the fourth generator | 2.12 | 1.12 | - | worse, within noise (62% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.63 | 2.10 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -0.25 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -0.25 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 3.75 | 4.25 | - | ok |
| nano turrets started beside two open nano frames | 0.75 | 2.12 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.85 | 6.06 | - | ok |
| basic plants framed by minute 6 | 1.38 | 1.12 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.33 | 0.01 | 0.00 | FAIL (worse than release, 97% of resamples) |
| plants of ours sent for reclaim | 0.12 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 476.88 | 428.75 | - | ok |
| constructors owed an escort that hold one (neg) | -0.44 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.29 | 0.29 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 114.00 | 199.00 | - | ok |
| economy metal with no gun reaching it | 0.41 | 0.16 | - | FAIL (worse than release, 99% of resamples) |
| gun metal guarding less than its cost | 0.43 | 0.60 | - | ok |
| raider repeat kills /10min | 11.14 | 8.41 | 0.00 | FAIL (worse than release, 96% of resamples) |
| their mex killed /10min (neg) | -9.59 | -14.10 | - | worse, within noise (81% of resamples) |
| their army / ours, 8-12 min | 0.64 | 0.60 | - | ok |
| lost per killed | 1.30 | 1.52 | - | ok |
| reclaimed / killed (neg) | -0.26 | -0.24 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -5.50 | - | FAIL (worse than release, 96% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.29 | 0.46 | - | ok |
| army joins fights late | 0.26 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.00 | 16.07 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.73 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.89 | 0.85 | - | ok |
| building metal killed beside an idle escort | 0.30 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.62 | 0.42 | 0.00 | worse, within noise (48% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.50 | 0.56 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.70 | 0.00 | FAIL (worse than release, 96% of resamples) |
| tower frames started and never finished | 0.26 | 0.21 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.12 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.06 | 0.07 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.67 | 0.75 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.88 | 0.25 | 0.00 | worse, within noise (56% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.04 | 0.15 | - | worse, within noise (60% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.72 | 0.30 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.30 | 2.94 | - | ok |
| advanced constructor elections to repair or reclaim | 0.70 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.06 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.08 | - | ok |
| army idle in our base while their army is in it | 0.25 | 0.45 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.17 | - | worse, within noise (76% of resamples) |
| -scouts and radar planes built /10min | -3.46 | -7.15 | - | worse, within noise (74% of resamples) |
| -army share in attack groups, min 10-20 | 0.13 | 0.26 | - | FAIL (worse than release, 95% of resamples) |
| -fighters guarding per bomber sortie | -0.23 | -0.67 | - | worse, within noise (61% of resamples) |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 7.50 | 7.12 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 100.91 | 128.48 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.50 | -9.25 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1407.50 | -1342.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.96 | -9.19 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 5.12 | 6.25 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.09 | 0.13 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.57 | 1.50 | - | ok |
| defence under half its target while buildings die | 0.33 | 0.25 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.25 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.90 | 0.29 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.55 | 12.14 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.67 | 0.49 | - | worse, within noise (88% of resamples) |
| air kills worth less than the plane | 0.67 | 0.61 | - | worse, within noise (50% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.08 | 0.00 | 0.00 | worse, within noise (70% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.27 | 0.00 | 0.00 | FAIL (worse than release, 90% of resamples) |
| ground given up share | 0.23 | 0.20 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.83 | -1.13 | - | worse, within noise (74% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 98% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.64 | - | ok |
| army share (neg) | 0.36 | 0.38 | - | ok |
| share of the game stalled on energy | 0.42 | 0.47 | - | ok |
| share of the first 4 minutes stalled on energy | 0.22 | 0.07 | - | FAIL (worse than release, 92% of resamples) |
| share of the game stalled on metal | 0.37 | 0.37 | - | ok |
| -log income at 20 | -3.99 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.38 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.10 | 36.51 | - | ok |
| same costly building started again unpaid /10min | 0.24 | 0.90 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.43 | 0.57 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.45 | 0.93 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.53 | -1.89 | - | ok |
| largest unit type, share of army metal | 0.51 | 0.30 | - | FAIL (worse than release, 100% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 200.00 | 677.78 | 0.00 | ok, short of aim |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (21)** over 8 games (8 of our seats, 8 release seats); 37 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
