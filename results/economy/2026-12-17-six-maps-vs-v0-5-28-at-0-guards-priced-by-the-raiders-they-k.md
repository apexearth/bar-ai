<!-- meta {"date": "2026-12-17", "topic": "economy", "title": "Six maps vs v0.5.28 at +0: guards priced by the raiders they kill (reverted)", "games": 18, "W": 5, "L": 3, "w": 6, "l": 4, "inc20": 1.36, "verdict": "reverted: tower metal by minute 10 738 -> 734; 11/18 ahead vs 12/18"} -->
# Six maps vs v0.5.28 at +0: guards priced by the raiders they kill (reverted)

- **Date:** 2026-12-17
- **Topic:** economy
- **Purpose:** An extractor guard's gain also counts the raiders it kills: the raid rate at the slot times the raid wave times the share of the wave this gun adds to the guns there.
- **Result:** 18 games: won 5, lost 3, timeouts ahead 6, behind 4; income at 20 min x1.36 ours/theirs
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (18 games); Apexunlock-lane-unlock-standard = `a9eb5fc167+f5ef02d124bf` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 23.09 | x0.23 | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-012626-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | l | 35.0 | x1.58 | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-015508-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Great Divide V1 | Legion | None | 0 | W | 9.06 | - | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-015754-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Great Divide V1 | Armada | None | 0 | W | 15.51 | - | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-015858-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Altair_Crossing_V4.1 | Cortex | None | 0 | w | 30.0 | x1.71 | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-020025-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Altair_Crossing_V4.1 | Legion | None | 0 | L | 19.97 | - | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-020254-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Altair_Crossing_V4.1 | Armada | None | 0 | W | 18.65 | - | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-020443-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Glacier Pass 1.2 | Cortex | None | 0 | L | 17.82 | - | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-020623-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 8 | Glacier Pass 1.2 | Legion | None | 0 | w | 30.0 | x2.25 | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-020757-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Armada | None | 0 | w | 30.0 | x1.44 | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-021024-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 10 | Red Comet Remake 1.8 | Legion | None | 0 | l | 25.0 | x0.55 | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-012824-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | w | 25.0 | x0.70 | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-013040-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 12 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x2.89 | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-013244-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 13 | Comet Catcher Remake 1.8 | Legion | None | 0 | l | 25.0 | x0.72 | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-013515-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 14 | Comet Catcher Remake 1.8 | Armada | None | 0 | W | 24.08 | x3.88 | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-013810-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 15 | Carrot Mountains v2.0 | Cortex | None | 0 | W | 24.3 | x3.61 | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-014035-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 16 | Carrot Mountains v2.0 | Legion | None | 0 | w | 35.0 | x2.09 | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-014317-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 17 | Carrot Mountains v2.0 | Armada | None | 0 | l | 35.0 | x1.19 | 3808f5663a+9d4856ba76ea, a9eb5fc167+f5ef02d124bf | `matches/20261218-014945-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.98 | 3.66 | - | ok |
| t2->4th moho (min) | 8.12 | 8.00 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.58 | 0.37 | 0.00 | worse, within noise (74% of resamples) |
| -income at T2 start | -27.44 | -22.65 | - | ok |
| adv plant frame x | - | 1.51 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.17 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.25 | 0.00 | ok |
| lone t2 con minutes | 0.80 | 1.25 | 0.00 | ok, short of aim |
| base lost /covered min | 30.00 | 0.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.81 | 3.27 | - | ok |
| no t2 by minute 20 | 0.08 | 0.00 | - | ok |
| frozen minutes | 0.11 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.94 | 1.25 | - | ok |
| com lost on their half | 0.00 | 0.06 | 0.00 | ok |
| commander lost anywhere | 0.11 | 0.22 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 4.28 | 4.00 | - | ok |
| mex lost to ticks by 10 min | 0.11 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.57 | 0.39 | - | FAIL (worse than release, 97% of resamples) |
| outlying extractors with no turret | 0.67 | 0.46 | 0.00 | FAIL (worse than release, 96% of resamples) |
| metal spilled from a full bank | 0.03 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 509.79 | 335.48 | - | FAIL (worse than release, 92% of resamples) |
| second advanced plant framed before the first stood | 0.12 | 0.06 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.20 | 0.50 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.61 | 2.00 | - | ok |
| metal in ground guns at home by minute 5 | 52.78 | 210.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.39 | 1.06 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -422.22 | -471.67 | - | ok |
| anti-nukes short of their volley for a minute | 1.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 3.67 | 1.33 | 0.00 | worse, within noise (84% of resamples) |
| minutes 4-12 with nothing raiding | 6.00 | 6.78 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 336.94 | 169.72 | - | FAIL (worse than release, 99% of resamples) |
| extractors short of the opponent at minute 5 | 2.11 | 0.17 | 0.00 | FAIL (worse than release, 94% of resamples) |
| extractor trips dropped by minute 5 | 0.78 | 0.33 | - | ok |
| walkers called back before reaching their site by minute 15 | 16.44 | 59.33 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.00 | 1.44 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 3.10 | 2.78 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -2.40 | -1.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.90 | -1.29 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 7.11 | 4.78 | - | worse, within noise (69% of resamples) |
| nano turrets started beside two open nano frames | 3.11 | 4.94 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.71 | 5.61 | - | ok |
| basic plants framed by minute 6 | 1.11 | 1.06 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.30 | 0.06 | 0.00 | FAIL (worse than release, 99% of resamples) |
| plants of ours sent for reclaim | 0.33 | 0.17 | - | ok |
| constructors owed an escort that hold one (neg) | -0.52 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.53 | 0.60 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 192.37 | 166.76 | - | ok |
| economy metal with no gun reaching it | 0.48 | 0.39 | - | ok |
| gun metal guarding less than its cost | 0.46 | 0.54 | - | ok |
| raider repeat kills /10min | 10.39 | 8.90 | 0.00 | worse, within noise (71% of resamples) |
| their mex killed /10min (neg) | -10.15 | -11.75 | - | ok |
| their army / ours, 8-12 min | 0.50 | 1.37 | - | ok |
| lost per killed | 1.34 | 1.24 | - | ok |
| reclaimed / killed (neg) | -0.19 | -0.22 | - | ok |
| bare-hands minutes | 0.00 | 0.22 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (76% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.06 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.28 | 0.41 | - | ok |
| army joins fights late | 0.28 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 94.45 | 15.87 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.49 | 1.50 | 0.00 | worse, within noise (69% of resamples) |
| one-way aircraft share of army metal | 0.01 | 0.01 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.11 | 0.00 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.75 | 0.71 | - | ok |
| building metal killed beside an idle escort | 0.16 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.75 | 0.46 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.76 | 0.54 | 0.00 | worse, within noise (47% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.85 | 0.67 | 0.00 | FAIL (worse than release, 96% of resamples) |
| tower frames started and never finished | 0.14 | 0.20 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.44 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 4.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | 0.10 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.28 | 0.27 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.71 | 0.42 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.31 | 4.77 | - | ok |
| advanced constructor elections to repair or reclaim | 0.64 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.09 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.07 | - | ok |
| minutes without a land lab | 0.00 | 0.22 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 10.56 | 7.94 | - | FAIL (worse than release, 91% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 82.16 | 93.77 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.44 | -7.39 | - | FAIL (worse than release, 99% of resamples) |
| army when the advanced lab starts (neg) | -1457.50 | -610.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.47 | -7.43 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.44 | 9.17 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.09 | 0.12 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 2.00 | 0.67 | 0.00 | worse, within noise (60% of resamples) |
| advanced plants standing before the first gantry | 1.62 | 1.65 | - | ok |
| defence under half its target while buildings die | 0.24 | 0.19 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.19 | 1.09 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.25 | 0.47 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.44 | 5.87 | 0.00 | worse, within noise (86% of resamples) |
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
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.59 | 0.69 | - | ok |
| air kills worth less than the plane | 0.64 | 0.77 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.21 | 0.17 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.16 | 0.22 | 0.00 | ok, short of aim |
| ground given up share | 0.21 | 0.26 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.19 | -1.22 | - | ok |
| advanced lab copies before the gantry | 0.06 | 0.81 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.28 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.69 | - | ok |
| army share (neg) | 0.51 | 0.42 | - | ok |
| share of the game stalled on energy | 0.41 | 0.59 | - | ok |
| share of the first 4 minutes stalled on energy | 0.17 | 0.18 | - | ok |
| share of the game stalled on metal | 0.28 | 0.41 | - | ok |
| -log income at 20 | -4.23 | -4.04 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 6.52 | 5.64 | - | ok |
| heaviest units standing idle, longest min | 0.50 | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.33 | 0.50 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.17 | 0.56 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.64 | 55.03 | - | ok |
| same costly building started again unpaid /10min | 0.21 | 1.05 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.47 | 0.53 | - | worse, within noise (82% of resamples) |
| enemy buildings on our half, min 5-20 | 1.42 | 2.76 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -6.59 | -5.34 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.27 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 285.56 | 541.16 | 0.00 | ok, short of aim |
| games won or ahead | 0.61 | 0.50 | - | ok |

Contract: **FAIL (13)** over 18 games (18 of our seats, 18 release seats); 47 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
