<!-- meta {"date": "2026-12-17", "topic": "release-gate", "title": "Six maps 1v1 +50 vs BARb hard: checkpoint f33dcc25", "games": 18, "W": 8, "L": 3, "w": 4, "l": 3, "inc20": 1.09, "verdict": "12 ahead / 6 behind (8-3 decisive); Red Comet and Glacier 1/2, the rest ahead. +50 flatters us against BARb (memory: judge BARb at +0), where the same code is even over 72 games"} -->
# Six maps 1v1 +50 vs BARb hard: checkpoint f33dcc25

- **Date:** 2026-12-17
- **Topic:** release-gate
- **Purpose:** Checkpoint f33dcc25 (hands by the head of the plan, wind table DLL, anti-nuke/shield pricing, threat per seat), both sides +50. 1v1, 3 games each on six maps.
- **Result:** 18 games: won 8, lost 3, timeouts ahead 4, behind 3; income at 20 min x1.09 ours/theirs
- **Verdict:** 12 ahead / 6 behind (8-3 decisive); Red Comet and Glacier 1/2, the rest ahead. +50 flatters us against BARb (memory: judge BARb at +0), where the same code is even over 72 games
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `04945df456+16eae5016402` (18 games); BARb-stable-hard = `?` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 25 --handicap 50 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x1.32 | 04945df456+16eae5016402, ? | `matches/20261217-134000-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.20 | 04945df456+16eae5016402, ? | `matches/20261217-134205-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.96 | 04945df456+16eae5016402, ? | `matches/20261217-134420-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x1.01 | 04945df456+16eae5016402, ? | `matches/20261217-134626-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x2.58 | 04945df456+16eae5016402, ? | `matches/20261217-134840-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 25.0 | x1.01 | 04945df456+16eae5016402, ? | `matches/20261217-135119-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 35.0 | x1.94 | 04945df456+16eae5016402, ? | `matches/20261217-135346-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Legion | None | 0 | W | 22.7 | x4.87 | 04945df456+16eae5016402, ? | `matches/20261217-135837-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 8 | Carrot Mountains v2.0 | Armada | None | 0 | W | 19.73 | - | 04945df456+16eae5016402, ? | `matches/20261217-140125-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 9 | Great Divide V1 | Cortex | None | 0 | L | 18.89 | - | 04945df456+16eae5016402, ? | `matches/20261217-140345-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 10 | Great Divide V1 | Legion | None | 0 | W | 9.54 | - | 04945df456+16eae5016402, ? | `matches/20261217-140521-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 11 | Great Divide V1 | Armada | None | 0 | W | 31.04 | x1.97 | 04945df456+16eae5016402, ? | `matches/20261217-140621-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 12 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 23.23 | x4.42 | 04945df456+16eae5016402, ? | `matches/20261217-140848-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 13 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 21.59 | x1.72 | 04945df456+16eae5016402, ? | `matches/20261217-141044-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 14 | Altair_Crossing_V4.1 | Armada | None | 0 | W | 17.39 | - | 04945df456+16eae5016402, ? | `matches/20261217-141239-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 15 | Glacier Pass 1.2 | Cortex | None | 0 | W | 28.09 | x0.90 | 04945df456+16eae5016402, ? | `matches/20261217-141406-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 16 | Glacier Pass 1.2 | Legion | None | 0 | L | 25.27 | x0.23 | 04945df456+16eae5016402, ? | `matches/20261217-141613-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 17 | Glacier Pass 1.2 | Armada | None | 0 | L | 26.96 | x0.03 | 04945df456+16eae5016402, ? | `matches/20261217-141812-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.89 | 13.23 | - | ok |
| t2->4th moho (min) | 7.26 | 13.23 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| -income at T2 start | -38.97 | -35.65 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.02 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.53 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 88.00 | - | 0.00 | n/a |
| oldest plant order min | 2.77 | - | - | n/a |
| no t2 by minute 20 | 0.07 | 0.07 | - | ok |
| frozen minutes | 0.11 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.08 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.17 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| commander about-turns, minutes 0-10 | 5.11 | 4.00 | - | worse, within noise (60% of resamples) |
| mex lost to ticks by 10 min | 1.17 | 0.00 | 0.00 | worse, within noise (90% of resamples) |
| extractors with no turret reaching them | 0.51 | 0.42 | - | ok |
| outlying extractors with no turret | 0.56 | 0.42 | 0.00 | worse, within noise (77% of resamples) |
| metal spilled from a full bank | 0.05 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 660.84 | - | - | n/a |
| second advanced plant framed before the first stood | 0.18 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.22 | 0.00 | n/a |
| ground guns at home by minute 5 | 1.33 | 1.00 | - | ok |
| metal in ground guns at home by minute 5 | 141.11 | 93.61 | - | ok |
| radars and ground guns standing by minute 2 | 0.50 | 0.06 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -222.78 | -733.89 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.28 | 0.33 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 2.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 101.22 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 2.28 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.69 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.11 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.11 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 6.67 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 7.44 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 5.08 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.39 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.72 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| constructors owed an escort that hold one (neg) | -0.37 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.50 | 0.38 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 166.75 | - | - | n/a |
| economy metal with no gun reaching it | 0.44 | 0.39 | - | ok |
| gun metal guarding less than its cost | 0.46 | 0.34 | - | worse, within noise (64% of resamples) |
| raider repeat kills /10min | 10.63 | 4.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.93 | -12.24 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.95 | - | - | n/a |
| lost per killed | 1.34 | 1.44 | - | ok |
| reclaimed / killed (neg) | -0.26 | -0.10 | - | ok |
| bare-hands minutes | 0.44 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.34 | 0.36 | - | ok |
| army joins fights late | 0.28 | 0.31 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 125.93 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 7.26 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.28 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.75 | - | - | n/a |
| building metal killed beside an idle escort | 0.26 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.16 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.12 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.82 | 0.60 | 0.00 | FAIL (worse than release, 99% of resamples) |
| tower frames started and never finished | 0.20 | 0.10 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.44 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.13 | 0.15 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.21 | 0.11 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.68 | 0.24 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.14 | 3.47 | - | ok |
| advanced constructor elections to repair or reclaim | 0.64 | - | - | n/a |
| buildings killed unanswered | 0.06 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.10 | - | ok |
| minutes without a land lab | 0.04 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 16.61 | 20.44 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 87.58 | 105.41 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.78 | -5.72 | - | worse, within noise (84% of resamples) |
| army when the advanced lab starts (neg) | -1940.00 | -3030.00 | - | worse, within noise (78% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.65 | -9.07 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 6.89 | 4.61 | 0.00 | FAIL (worse than release, 90% of resamples) |
| share of started buildings dropped | 0.08 | 0.11 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 2.33 | 0.11 | 0.00 | worse, within noise (90% of resamples) |
| advanced plants standing before the first gantry | 1.88 | 1.29 | - | worse, within noise (59% of resamples) |
| defence under half its target while buildings die | 0.27 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.11 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.43 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 10.01 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.68 | - | - | n/a |
| air kills worth less than the plane | 0.69 | - | - | n/a |
| strike wing size at first contact (neg) | -1.50 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.25 | - | 0.00 | n/a |
| ground given up share | 0.22 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.28 | -1.72 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.11 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.56 | - | ok |
| army share (neg) | 0.56 | 0.37 | - | ok |
| share of the game stalled on energy | 0.31 | 0.38 | - | ok |
| share of the first 4 minutes stalled on energy | 0.11 | 0.04 | - | worse, within noise (75% of resamples) |
| share of the game stalled on metal | 0.21 | 0.23 | - | ok |
| -log income at 20 | -4.78 | -4.67 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 12.42 | - | - | n/a |
| heaviest units standing idle, longest min | 0.33 | 0.13 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 1.22 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 3.76 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.40 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.99 | -5.63 | - | worse, within noise (52% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.24 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1197.22 | 1265.77 | 0.00 | ok, short of aim |
| games won or ahead | 0.61 | 0.50 | - | ok |

Contract: **FAIL (21)** over 18 games (18 of our seats, 18 release seats); 31 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
