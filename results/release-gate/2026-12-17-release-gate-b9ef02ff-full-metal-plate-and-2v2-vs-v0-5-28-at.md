<!-- meta {"date": "2026-12-17", "topic": "release-gate", "title": "Release gate b9ef02ff: Full Metal Plate and 2v2 vs v0.5.28 at +50", "games": 8, "W": 0, "L": 6, "w": 1, "l": 1, "inc20": 0.73, "verdict": "gate FAIL: Full Metal Plate lost 6/6 to v0.5.28; extractors at minute 4 5 vs 16, income at 8 min 24 vs 69"} -->
# Release gate b9ef02ff: Full Metal Plate and 2v2 vs v0.5.28 at +50

- **Date:** 2026-12-17
- **Topic:** release-gate
- **Purpose:** Release gate for b9ef02ff as v0.6.0, at +50.
- **Result:** 8 games: won 0, lost 6, timeouts ahead 1, behind 1; income at 20 min x0.73 ours/theirs
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexunlock-lane-unlock-standard = `084ff2ed33+16eae5016402` (8 games)
- **Maps:** All That Glitters v2.2.3, Full Metal Plate 1.7
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Full Metal Plate 1.7 --minutes 30 --handicap 50 --speed 20 --sides Armada,Armada --per-side 1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Full Metal Plate 1.7 | Armada | None | 0 | L | 17.07 | - | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-034315-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Full Metal Plate 1.7 | Cortex | None | 0 | L | 17.06 | - | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-034624-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Full Metal Plate 1.7 | Legion | None | 0 | L | 17.83 | - | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-034956-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Full Metal Plate 1.7 | Armada | None | 0 | L | 19.4 | - | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-035401-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | All That Glitters v2.2.3 | Armada | None | 0 | w | 30.0 | x0.87 | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-035817-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | All That Glitters v2.2.3 | Cortex | None | 0 | l | 30.0 | x0.61 | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-040725-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Full Metal Plate 1.7 | Cortex | None | 0 | L | 19.44 | - | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-041601-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Full Metal Plate 1.7 | Armada | None | 0 | L | 19.92 | - | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-042134-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.88 | 3.54 | - | ok |
| t2->4th moho (min) | 6.53 | 6.70 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | 0.60 | 0.00 | ok, short of aim |
| -income at T2 start | -32.81 | -134.45 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 5.04 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.29 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 2.42 | 0.00 | ok |
| lone t2 con minutes | 0.80 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 25.83 | 0.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.15 | 2.49 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 1.33 | 0.00 | 0.00 | worse, within noise (69% of resamples) |
| com minutes on their half | 0.04 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.58 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 5.25 | 5.17 | - | ok |
| mex lost to ticks by 10 min | 0.58 | 0.00 | 0.00 | worse, within noise (57% of resamples) |
| extractors with no turret reaching them | 0.77 | 0.28 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.80 | 0.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.19 | 0.13 | - | worse, within noise (48% of resamples) |
| mean metal banked, minutes 2 to 15 | 1270.97 | 3422.00 | - | ok |
| second advanced plant framed before the first stood | 0.27 | 0.58 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 1.00 | 0.33 | 0.00 | worse, within noise (88% of resamples) |
| ground guns at home by minute 5 | 0.67 | 1.67 | - | ok |
| metal in ground guns at home by minute 5 | 57.92 | 197.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.17 | 0.50 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -144.17 | -476.67 | - | FAIL (worse than release, 99% of resamples) |
| anti-nukes short of their volley for a minute | 1.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 1.00 | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.92 | 3.50 | 0.00 | worse, within noise (71% of resamples) |
| advanced solar and nano metal started by minute 5 | 340.00 | 505.00 | - | ok |
| extractors short of the opponent at minute 5 | 7.42 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.33 | 5.33 | - | ok |
| walkers called back before reaching their site by minute 15 | 36.08 | 24.67 | - | worse, within noise (78% of resamples) |
| radar and construction turrets placed before the fourth generator | 2.08 | 6.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.73 | 7.73 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -5.17 | -3.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -5.83 | -3.75 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 8.42 | 3.75 | - | FAIL (worse than release, 94% of resamples) |
| nano turrets started beside two open nano frames | 5.42 | 56.58 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.65 | 13.04 | - | ok |
| basic plants framed by minute 6 | 1.25 | 3.08 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.51 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.58 | 1.42 | - | ok |
| constructors owed an escort that hold one (neg) | -0.39 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.62 | 0.33 | 0.00 | worse, within noise (82% of resamples) |
| seconds a fusion takes to build | 116.97 | 120.58 | - | ok |
| economy metal with no gun reaching it | 0.65 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.63 | 0.31 | - | FAIL (worse than release, 90% of resamples) |
| raider repeat kills /10min | 13.08 | 2.65 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.11 | -22.02 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.79 | 0.22 | - | worse, within noise (84% of resamples) |
| lost per killed | 2.97 | 0.76 | - | FAIL (worse than release, 99% of resamples) |
| reclaimed / killed (neg) | -0.16 | -0.07 | - | ok |
| bare-hands minutes | 1.67 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| mex done by 3 min (neg) | -5.00 | -9.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.66 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.28 | 0.38 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 31.22 | 8.54 | - | worse, within noise (86% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.20 | 2.60 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.75 | 0.93 | - | ok |
| building metal killed beside an idle escort | 0.44 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.02 | 1.02 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 1.11 | 1.56 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.94 | 0.84 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.15 | 0.26 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.42 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 4.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.14 | 0.04 | 0.00 | worse, within noise (82% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.22 | 0.12 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.85 | 0.58 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.30 | 3.95 | - | ok |
| advanced constructor elections to repair or reclaim | 0.26 | 0.02 | - | FAIL (worse than release, 95% of resamples) |
| buildings killed unanswered | 0.15 | 0.06 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.06 | 0.00 | ok, short of aim |
| army off the line | 0.14 | 0.13 | - | ok |
| minutes without a land lab | 0.16 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 13.36 | 26.75 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 89.51 | 114.80 | - | ok |
| basic extractors standing at minute 4 (neg) | -6.83 | -13.08 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -900.00 | -4280.00 | - | FAIL (worse than release, 97% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.62 | -9.73 | - | worse, within noise (83% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 6.67 | 10.92 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.10 | 0.03 | 0.00 | FAIL (worse than release, 95% of resamples) |
| minutes at 200+ metal income with no gantry | 0.50 | 7.33 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.36 | 3.33 | - | ok |
| defence under half its target while buildings die | 0.39 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 2.00 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes without a converter | 0.19 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.53 | 0.29 | 0.00 | worse, within noise (77% of resamples) |
| runs turned back | 0.00 | 0.12 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 2.60 | 6.03 | 0.00 | ok, short of aim |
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
| nuke volleys that killed nothing | - | 0.33 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.75 | 0.43 | - | FAIL (worse than release, 99% of resamples) |
| air kills worth less than the plane | 0.80 | 0.70 | - | worse, within noise (74% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -3.50 | - | worse, within noise (29% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.40 | 0.24 | 0.00 | worse, within noise (77% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.50 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.37 | 0.43 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.47 | -1.69 | - | worse, within noise (81% of resamples) |
| advanced lab copies before the gantry | 0.00 | 2.75 | 0.00 | ok |
| first gantry order minute | 18.00 | 18.00 | - | ok |
| ground cleared then not built on | 0.08 | 0.58 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.85 | - | FAIL (worse than release, 99% of resamples) |
| army share (neg) | 0.61 | 0.66 | - | worse, within noise (50% of resamples) |
| share of the game stalled on energy | 0.30 | 0.16 | - | FAIL (worse than release, 97% of resamples) |
| share of the first 4 minutes stalled on energy | 0.03 | 0.09 | - | ok |
| share of the game stalled on metal | 0.10 | 0.05 | - | ok |
| -log income at 20 | -5.02 | -5.25 | - | worse, within noise (71% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 7.28 | 7.11 | - | ok |
| heaviest units standing idle, longest min | 0.22 | 0.33 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 1.67 | 0.73 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.08 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.67 | 24.89 | - | ok |
| same costly building started again unpaid /10min | 0.32 | 0.75 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.33 | 0.66 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.67 | 1.10 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.78 | -2.89 | - | worse, within noise (80% of resamples) |
| largest unit type, share of army metal | 0.22 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3986.51 | 1168.06 | 0.00 | worse, within noise (86% of resamples) |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (28)** over 8 games (12 of our seats, 12 release seats); 48 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
