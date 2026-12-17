<!-- meta {"date": "2026-12-17", "topic": "release-gate", "title": "Six maps vs BARb hard at +0, clean wind DLL (rez survival trial inert)", "games": 18, "W": 3, "L": 3, "w": 3, "l": 9, "inc20": 0.97, "verdict": "Standing read: 6 ahead, 12 behind (3 won, 3 lost, 3 ahead and 9 behind at the limit); earlier same-code batches read 9/9 and 10/8, so this is inside the noise seen today."} -->
# Six maps vs BARb hard at +0, clean wind DLL (rez survival trial inert)

- **Date:** 2026-12-17
- **Topic:** release-gate
- **Purpose:** Standing after the cpp revert of the con stay test: the wind DLL rebuilt from cpp/, rez demand with a build-time survival discount (read 0.98-0.99, inert). 18 1v1s, 3 each on six maps, factions rotating.
- **Result:** 18 games: won 3, lost 3, timeouts ahead 3, behind 9; income at 20 min x0.97 ours/theirs
- **Verdict:** Standing read: 6 ahead, 12 behind (3 won, 3 lost, 3 ahead and 9 behind at the limit); earlier same-code batches read 9/9 and 10/8, so this is inside the noise seen today.
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `48670d5a72+ca0602d17bdc` (18 games); BARb-stable-hard = `?` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.22 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-180255-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Legion | None | 0 | L | 18.66 | - | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-180446-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.60 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-180611-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.52 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-180804-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | l | 25.0 | x1.53 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-181000-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.77 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-181220-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | W | 25.18 | x3.42 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-181438-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Legion | None | 0 | w | 35.0 | x2.86 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-181728-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 8 | Carrot Mountains v2.0 | Armada | None | 0 | W | 21.4 | x2.39 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-182154-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 9 | Great Divide V1 | Cortex | None | 0 | W | 12.1 | - | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-182401-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 10 | Great Divide V1 | Legion | None | 0 | l | 35.0 | x0.50 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-182506-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 11 | Great Divide V1 | Armada | None | 0 | w | 35.0 | x0.97 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-182745-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 12 | Altair_Crossing_V4.1 | Cortex | None | 0 | L | 19.68 | - | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-183012-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 13 | Altair_Crossing_V4.1 | Legion | None | 0 | w | 30.0 | x0.80 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-183143-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 14 | Altair_Crossing_V4.1 | Armada | None | 0 | l | 30.0 | x0.70 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-183359-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 15 | Glacier Pass 1.2 | Cortex | None | 0 | L | 22.3 | x0.30 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-183613-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 16 | Glacier Pass 1.2 | Legion | None | 0 | l | 30.0 | x2.11 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-183753-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 17 | Glacier Pass 1.2 | Armada | None | 0 | l | 30.0 | x1.84 | 48670d5a72+ca0602d17bdc, ? | `matches/20261217-184008-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.03 | 8.22 | - | ok |
| t2->4th moho (min) | 7.25 | 8.22 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -34.54 | -34.06 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 1.69 | 0.00 | 0.00 | FAIL (worse than release, 90% of resamples) |
| base lost /covered min | 47.81 | - | 0.00 | n/a |
| oldest plant order min | 3.01 | - | - | n/a |
| no t2 by minute 20 | 0.33 | 0.20 | - | worse, within noise (60% of resamples) |
| frozen minutes | 0.22 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.92 | 0.00 | - | worse, within noise (90% of resamples) |
| com lost on their half | 0.06 | 0.00 | 0.00 | worse, within noise (63% of resamples) |
| commander lost anywhere | 0.17 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| commander about-turns, minutes 0-10 | 4.44 | 4.33 | - | ok |
| mex lost to ticks by 10 min | 1.39 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| extractors with no turret reaching them | 0.55 | 0.39 | - | worse, within noise (88% of resamples) |
| outlying extractors with no turret | 0.63 | 0.42 | 0.00 | FAIL (worse than release, 94% of resamples) |
| metal spilled from a full bank | 0.04 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 351.35 | - | - | n/a |
| second advanced plant framed before the first stood | 0.24 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 1.00 | 1.28 | - | ok |
| metal in ground guns at home by minute 5 | 86.11 | 111.11 | - | ok |
| radars and ground guns standing by minute 2 | 0.39 | 0.44 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -151.67 | -406.11 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 2.57 | 2.00 | 0.00 | ok, short of aim |
| minutes 4-12 with nothing raiding | 5.67 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 289.72 | 141.11 | - | FAIL (worse than release, 98% of resamples) |
| extractors short of the opponent at minute 5 | 1.17 | 0.67 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 2.44 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 63.28 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.83 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.27 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -1.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.27 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 3.22 | 0.00 | - | FAIL (worse than release, 90% of resamples) |
| nano turrets started beside two open nano frames | 2.50 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.09 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.17 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.40 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.11 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.49 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.41 | 0.59 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 179.31 | - | - | n/a |
| economy metal with no gun reaching it | 0.47 | 0.39 | - | ok |
| gun metal guarding less than its cost | 0.38 | 0.48 | - | ok |
| raider repeat kills /10min | 9.97 | 3.26 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.93 | -11.11 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.78 | - | - | n/a |
| lost per killed | 3.02 | 0.68 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.42 | -0.14 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.37 | 0.34 | - | ok |
| army joins fights late | 0.27 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 114.07 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.79 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.06 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.72 | - | - | n/a |
| building metal killed beside an idle escort | 0.21 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.96 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.49 | 0.07 | 0.00 | worse, within noise (83% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.83 | 0.54 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.18 | 0.09 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.44 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.11 | 0.05 | 0.00 | worse, within noise (57% of resamples) |
| building metal killed by long-range guns with no shield standing | 1708.50 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.21 | 0.21 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 5.04 | 4.33 | - | ok |
| advanced constructor elections to repair or reclaim | 0.73 | - | - | n/a |
| buildings killed unanswered | 0.07 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.12 | - | ok |
| minutes without a land lab | 0.06 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 10.28 | 16.22 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 78.35 | 74.16 | - | worse, within noise (66% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.78 | -5.28 | - | ok |
| army when the advanced lab starts (neg) | -1400.00 | -2240.00 | - | worse, within noise (79% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.39 | -13.16 | - | worse, within noise (46% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 6.50 | 2.83 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.11 | 0.04 | 0.00 | FAIL (worse than release, 95% of resamples) |
| minutes at 200+ metal income with no gantry | 1.78 | 0.22 | 0.00 | worse, within noise (70% of resamples) |
| advanced plants standing before the first gantry | 1.62 | 1.00 | - | worse, within noise (72% of resamples) |
| defence under half its target while buildings die | 0.36 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.02 | - | 0.00 | n/a |
| wiped bomber runs | 0.64 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 13.57 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.66 | - | - | n/a |
| air kills worth less than the plane | 0.82 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.09 | - | 0.00 | n/a |
| ground given up share | 0.22 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.14 | -1.58 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.39 | 0.00 | 0.00 | worse, within noise (70% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.66 | - | ok |
| army share (neg) | 0.53 | 0.38 | - | ok |
| share of the game stalled on energy | 0.37 | 0.43 | - | ok |
| share of the first 4 minutes stalled on energy | 0.19 | 0.12 | - | worse, within noise (73% of resamples) |
| share of the game stalled on metal | 0.31 | 0.33 | - | ok |
| -log income at 20 | -3.99 | -4.07 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 6.07 | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | 0.00 | - | n/a |
| large sites open, seconds of income | 0.44 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.12 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.52 | 0.48 | - | ok |
| enemy buildings on our half, min 5-20 | 1.48 | 1.38 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.35 | -5.13 | - | FAIL (worse than release, 99% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 444.15 | 403.68 | 0.00 | ok, short of aim |
| games won or ahead | 0.39 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (27)** over 18 games (18 of our seats, 18 release seats); 31 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
