<!-- meta {"date": "2026-12-17", "topic": "economy", "title": "Six maps vs v0.5.28: extractor walkers keep a claim until it scores worse", "games": 18, "W": 8, "L": 1, "w": 4, "l": 5, "inc20": 0.95, "verdict": "kept: 12/18 ahead (won 8, lost 1) vs ~56% standing"} -->
# Six maps vs v0.5.28: extractor walkers keep a claim until it scores worse

- **Date:** 2026-12-17
- **Topic:** economy
- **Purpose:** A constructor walking to an extractor lets the job go only when the claim scores below the rate it was taken at (income x P(open) x (1-risk) per second of walk), not when its road reads riskier than at the start. 844 -> 395 hot-site extractor drops over six games.
- **Result:** 18 games: won 8, lost 1, timeouts ahead 4, behind 5; income at 20 min x0.95 ours/theirs
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (18 games); Apexunlock-lane-unlock-standard = `3e8017a95c+d45cbaeab989` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.25 | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-192354-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | W | 17.44 | - | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-195357-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Great Divide V1 | Legion | None | 0 | w | 35.0 | x1.37 | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-195529-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Great Divide V1 | Armada | None | 0 | W | 32.23 | x0.65 | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-195844-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 14.29 | - | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-200125-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 16.29 | - | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-200242-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Altair_Crossing_V4.1 | Armada | None | 0 | W | 15.28 | - | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-200409-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Glacier Pass 1.2 | Cortex | None | 0 | W | 14.61 | - | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-200529-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 8 | Glacier Pass 1.2 | Legion | None | 0 | W | 9.85 | - | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-200642-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Armada | None | 0 | l | 30.0 | x0.82 | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-200740-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 10 | Red Comet Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.80 | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-192601-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | w | 25.0 | x0.89 | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-192818-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 12 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.66 | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-193021-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 13 | Comet Catcher Remake 1.8 | Legion | None | 0 | l | 25.0 | x0.79 | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-193255-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 14 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.70 | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-193553-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 15 | Carrot Mountains v2.0 | Cortex | None | 0 | L | 32.65 | x0.96 | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-193829-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 16 | Carrot Mountains v2.0 | Legion | None | 0 | W | 33.9 | x1.89 | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-194321-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 17 | Carrot Mountains v2.0 | Armada | None | 0 | l | 35.0 | x1.13 | 3808f5663a+9d4856ba76ea, 3e8017a95c+d45cbaeab989 | `matches/20261217-194904-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.15 | 3.20 | - | worse, within noise (66% of resamples) |
| t2->4th moho (min) | 6.85 | 8.29 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.38 | 0.33 | 0.00 | ok, short of aim |
| -income at T2 start | -24.65 | -28.23 | - | worse, within noise (43% of resamples) |
| adv plant frame x | 9.81 | 1.34 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.01 | 0.22 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.36 | 0.00 | ok |
| lone t2 con minutes | 0.13 | 0.43 | 0.00 | ok, short of aim |
| base lost /covered min | 17.86 | 129.99 | 0.00 | ok, short of aim |
| oldest plant order min | 3.06 | 2.76 | - | ok |
| no t2 by minute 20 | 0.17 | 0.00 | - | worse, within noise (66% of resamples) |
| frozen minutes | 0.11 | 0.33 | 0.00 | ok, short of aim |
| com minutes on their half | 0.81 | 1.06 | - | ok |
| com lost on their half | 0.00 | 0.22 | 0.00 | ok |
| commander lost anywhere | 0.06 | 0.33 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 4.94 | 4.50 | - | ok |
| mex lost to ticks by 10 min | 0.17 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.61 | 0.44 | - | FAIL (worse than release, 93% of resamples) |
| outlying extractors with no turret | 0.65 | 0.51 | 0.00 | worse, within noise (79% of resamples) |
| metal spilled from a full bank | 0.02 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 388.85 | 497.69 | - | ok |
| second advanced plant framed before the first stood | 0.06 | 0.12 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.12 | 0.40 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.56 | 1.28 | - | ok |
| metal in ground guns at home by minute 5 | 48.33 | 199.44 | - | ok |
| radars and ground guns standing by minute 2 | 0.44 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -438.89 | -447.78 | - | ok |
| anti-nukes short of their volley for a minute | 1.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 3.67 | 0.80 | 0.00 | worse, within noise (88% of resamples) |
| minutes 4-12 with nothing raiding | 5.50 | 6.78 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 310.28 | 263.61 | - | ok |
| extractors short of the opponent at minute 5 | 2.33 | 0.50 | 0.00 | worse, within noise (87% of resamples) |
| extractor trips dropped by minute 5 | 0.89 | 0.28 | - | ok |
| walkers called back before reaching their site by minute 15 | 18.33 | 52.78 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.61 | 1.44 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.37 | 3.56 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -1.22 | -4.57 | - | worse, within noise (86% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.56 | -5.43 | - | FAIL (worse than release, 91% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 5.72 | 4.11 | - | worse, within noise (58% of resamples) |
| nano turrets started beside two open nano frames | 6.72 | 8.67 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.89 | 5.38 | - | ok |
| basic plants framed by minute 6 | 1.00 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.38 | 0.09 | 0.00 | FAIL (worse than release, 99% of resamples) |
| plants of ours sent for reclaim | 0.33 | 0.11 | - | ok |
| constructors owed an escort that hold one (neg) | -0.48 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.25 | 0.67 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 181.67 | 160.37 | - | ok |
| economy metal with no gun reaching it | 0.51 | 0.44 | - | ok |
| gun metal guarding less than its cost | 0.53 | 0.54 | - | ok |
| raider repeat kills /10min | 9.16 | 10.93 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -10.81 | -12.21 | - | ok |
| their army / ours, 8-12 min | 0.43 | 1.71 | - | ok |
| lost per killed | 1.11 | 1.65 | - | ok |
| reclaimed / killed (neg) | -0.23 | -0.27 | - | ok |
| bare-hands minutes | 0.00 | 0.67 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -4.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.29 | 0.45 | - | ok |
| army joins fights late | 0.29 | 0.23 | - | worse, within noise (67% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 99.47 | 17.77 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 6.37 | 5.73 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.17 | 0.00 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.71 | 0.79 | - | ok |
| building metal killed beside an idle escort | 0.27 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.00 | 0.99 | 0.00 | FAIL (worse than release, 91% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.71 | 0.52 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.89 | 0.76 | 0.00 | worse, within noise (84% of resamples) |
| tower frames started and never finished | 0.15 | 0.22 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.61 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 10.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | 0.14 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.21 | 0.12 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.45 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.80 | 5.02 | - | ok |
| advanced constructor elections to repair or reclaim | 0.41 | 0.05 | - | FAIL (worse than release, 95% of resamples) |
| buildings killed unanswered | 0.09 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.10 | 0.07 | - | ok |
| minutes without a land lab | 0.00 | 0.22 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 10.06 | 8.28 | - | worse, within noise (75% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 82.32 | 92.77 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.28 | -7.11 | - | FAIL (worse than release, 96% of resamples) |
| army when the advanced lab starts (neg) | -980.00 | -685.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.96 | -8.34 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 9.11 | 11.50 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.10 | 0.14 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 2.11 | 0.56 | 0.00 | worse, within noise (73% of resamples) |
| advanced plants standing before the first gantry | 1.69 | 1.69 | - | ok |
| defence under half its target while buildings die | 0.21 | 0.21 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.11 | 0.00 | ok |
| minutes without a converter | 0.05 | 0.60 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.37 | 0.42 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 10.62 | 5.99 | 0.00 | worse, within noise (88% of resamples) |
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
| air metal lost, share of air trade | 0.71 | 0.62 | - | worse, within noise (64% of resamples) |
| air kills worth less than the plane | 0.73 | 0.65 | - | worse, within noise (58% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.15 | 0.11 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.26 | 0.08 | 0.00 | worse, within noise (87% of resamples) |
| ground given up share | 0.24 | 0.26 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.00 | -1.17 | - | worse, within noise (70% of resamples) |
| advanced lab copies before the gantry | 0.29 | 0.64 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.17 | 0.22 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.67 | - | ok |
| army share (neg) | 0.49 | 0.46 | - | ok |
| share of the game stalled on energy | 0.47 | 0.52 | - | ok |
| share of the first 4 minutes stalled on energy | 0.15 | 0.16 | - | ok |
| share of the game stalled on metal | 0.35 | 0.39 | - | ok |
| -log income at 20 | -4.20 | -4.49 | - | worse, within noise (58% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 7.70 | 5.87 | - | ok |
| heaviest units standing idle, longest min | 0.17 | 1.58 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.00 | 0.33 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.56 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.99 | 41.72 | - | ok |
| same costly building started again unpaid /10min | 0.27 | 0.87 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.48 | 0.52 | - | worse, within noise (58% of resamples) |
| enemy buildings on our half, min 5-20 | 0.96 | 2.06 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -6.44 | -4.16 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 212.12 | 447.62 | 0.00 | ok, short of aim |
| games won or ahead | 0.67 | 0.50 | - | ok |

Contract: **FAIL (9)** over 18 games (18 of our seats, 18 release seats); 49 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
