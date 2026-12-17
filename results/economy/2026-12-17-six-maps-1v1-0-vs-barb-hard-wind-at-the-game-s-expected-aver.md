<!-- meta {"date": "2026-12-17", "topic": "economy", "title": "Six maps 1v1 +0 vs BARb hard: wind at the game's expected average", "games": 18, "W": 6, "L": 4, "w": 3, "l": 5, "inc20": 1.07, "verdict": "kept (f33dcc25): Great Divide 3-0 after 0-3 twice; our metal income at 20 min 58 -> 65; Glacier 0-3 after 3-0 (middle extractors lost in fights); overall 9/9 ahead/behind (was 10/8)"} -->
# Six maps 1v1 +0 vs BARb hard: wind at the game's expected average

- **Date:** 2026-12-17
- **Topic:** economy
- **Purpose:** Wind turbines priced at the game's own expected wind (BAR's Monte Carlo table) instead of the midpoint of the map's range (DLL: CircuitDef makeE and the economy manager). Great Divide 0-20: 14.9 E for 10; Glacier 13.5 for 11; Carrot 9.7 for 9; Altair 20.8 for 19.5; the Comets 3 for 2.5. Same scripts as the head-of-plan batches.
- **Result:** 18 games: won 6, lost 4, timeouts ahead 3, behind 5; income at 20 min x1.07 ours/theirs
- **Verdict:** kept (f33dcc25): Great Divide 3-0 after 0-3 twice; our metal income at 20 min 58 -> 65; Glacier 0-3 after 3-0 (middle extractors lost in fights); overall 9/9 ahead/behind (was 10/8)
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `e82b1d5846+9efcf3acdec0` (18 games); BARb-stable-hard = `?` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.61 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-120005-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Legion | None | 0 | W | 24.02 | x3.73 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-120203-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | L | 13.71 | - | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-120403-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.81 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-120515-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | l | 25.0 | x0.58 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-120713-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 22.82 | x0.63 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-120922-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 35.0 | x1.30 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-121117-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Legion | None | 0 | W | 24.11 | x3.05 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-121530-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 8 | Carrot Mountains v2.0 | Armada | None | 0 | W | 31.07 | x2.82 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-121816-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 9 | Great Divide V1 | Cortex | None | 0 | w | 35.0 | x1.82 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-122150-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 10 | Great Divide V1 | Legion | None | 0 | W | 11.91 | - | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-122427-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 11 | Great Divide V1 | Armada | None | 0 | W | 31.59 | x1.45 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-122536-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 12 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 26.65 | x3.81 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-122758-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 13 | Altair_Crossing_V4.1 | Legion | None | 0 | w | 30.0 | x0.37 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-122959-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 14 | Altair_Crossing_V4.1 | Armada | None | 0 | L | 13.56 | - | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-123223-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 15 | Glacier Pass 1.2 | Cortex | None | 0 | l | 30.0 | x0.67 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-123330-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 16 | Glacier Pass 1.2 | Legion | None | 0 | l | 30.0 | x0.42 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-123540-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 17 | Glacier Pass 1.2 | Armada | None | 0 | L | 28.16 | x0.36 | ?, e82b1d5846+9efcf3acdec0 | `matches/20261217-123750-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.97 | 10.51 | - | ok |
| t2->4th moho (min) | 6.96 | 10.51 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | - | 0.00 | n/a |
| -income at T2 start | -24.49 | -31.29 | - | worse, within noise (64% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.91 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.79 | - | - | n/a |
| no t2 by minute 20 | 0.40 | 0.13 | - | worse, within noise (87% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.58 | 0.00 | - | worse, within noise (62% of resamples) |
| com lost on their half | 0.06 | 0.00 | 0.00 | worse, within noise (63% of resamples) |
| commander lost anywhere | 0.22 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 4.83 | 3.06 | - | worse, within noise (88% of resamples) |
| mex lost to ticks by 10 min | 1.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.54 | 0.39 | - | worse, within noise (79% of resamples) |
| outlying extractors with no turret | 0.59 | 0.39 | 0.00 | FAIL (worse than release, 92% of resamples) |
| metal spilled from a full bank | 0.02 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 349.04 | - | - | n/a |
| second advanced plant framed before the first stood | 0.06 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.22 | 0.00 | n/a |
| ground guns at home by minute 5 | 1.22 | 1.50 | - | ok |
| metal in ground guns at home by minute 5 | 105.00 | 131.39 | - | ok |
| radars and ground guns standing by minute 2 | 0.39 | 0.50 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -197.22 | -517.78 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.61 | 0.83 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.67 | 0.00 | - | FAIL (worse than release, 97% of resamples) |
| walkers called back before reaching their site by minute 15 | 61.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.44 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.38 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -2.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.38 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 2.67 | 0.00 | - | FAIL (worse than release, 97% of resamples) |
| nano turrets started beside two open nano frames | 1.67 | 0.00 | - | worse, within noise (82% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.70 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.06 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.46 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.28 | 0.00 | - | worse, within noise (66% of resamples) |
| constructors owed an escort that hold one (neg) | -0.49 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.40 | 0.47 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 200.10 | - | - | n/a |
| economy metal with no gun reaching it | 0.48 | 0.37 | - | worse, within noise (60% of resamples) |
| gun metal guarding less than its cost | 0.37 | 0.53 | - | ok |
| raider repeat kills /10min | 9.53 | 4.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.57 | -13.20 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.86 | - | - | n/a |
| lost per killed | 1.85 | 1.07 | - | worse, within noise (77% of resamples) |
| reclaimed / killed (neg) | -0.33 | -0.15 | - | ok |
| bare-hands minutes | 0.00 | 0.22 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.37 | - | ok |
| army joins fights late | 0.24 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 124.49 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 8.22 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.06 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.80 | - | - | n/a |
| building metal killed beside an idle escort | 0.26 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.97 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.80 | 0.02 | 0.00 | FAIL (worse than release, 99% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.82 | 0.55 | 0.00 | FAIL (worse than release, 99% of resamples) |
| tower frames started and never finished | 0.22 | 0.09 | 0.00 | worse, within noise (78% of resamples) |
| half-built frames left with nobody building | 0.50 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.05 | 0.08 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.09 | 0.14 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.36 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.10 | 4.05 | - | ok |
| advanced constructor elections to repair or reclaim | 0.71 | - | - | n/a |
| buildings killed unanswered | 0.13 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.14 | - | ok |
| minutes without a land lab | 0.18 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 9.50 | 20.06 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 77.46 | 75.86 | - | worse, within noise (56% of resamples) |
| basic extractors standing at minute 4 (neg) | -5.17 | -5.94 | - | worse, within noise (64% of resamples) |
| army when the advanced lab starts (neg) | -1465.00 | -2212.50 | - | worse, within noise (74% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.22 | -12.97 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 7.39 | 3.67 | 0.00 | FAIL (worse than release, 99% of resamples) |
| share of started buildings dropped | 0.12 | 0.08 | 0.00 | worse, within noise (55% of resamples) |
| minutes at 200+ metal income with no gantry | 1.22 | 0.00 | 0.00 | worse, within noise (58% of resamples) |
| advanced plants standing before the first gantry | 1.40 | 1.06 | - | ok |
| defence under half its target while buildings die | 0.33 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.11 | 0.00 | ok |
| minutes without a converter | 0.43 | - | 0.00 | n/a |
| wiped bomber runs | 0.51 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 16.53 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.74 | - | - | n/a |
| air kills worth less than the plane | 0.77 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.17 | - | 0.00 | n/a |
| ground given up share | 0.17 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.14 | -1.44 | - | FAIL (worse than release, 94% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 28.00 | 28.00 | - | ok |
| ground cleared then not built on | 0.28 | 0.00 | 0.00 | worse, within noise (53% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.76 | - | worse, within noise (54% of resamples) |
| army share (neg) | 0.56 | 0.41 | - | ok |
| share of the game stalled on energy | 0.36 | 0.35 | - | ok |
| share of the first 4 minutes stalled on energy | 0.22 | 0.11 | - | FAIL (worse than release, 94% of resamples) |
| share of the game stalled on metal | 0.26 | 0.24 | - | ok |
| -log income at 20 | -3.91 | -3.90 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 6.10 | - | - | n/a |
| heaviest units standing idle, longest min | 1.33 | 0.00 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 1.17 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.05 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.20 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.64 | -4.00 | - | ok |
| largest unit type, share of army metal | 0.25 | 0.35 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 483.15 | 500.17 | 0.00 | ok, short of aim |
| games won or ahead | 0.56 | 0.50 | - | ok |

Contract: **FAIL (22)** over 18 games (18 of our seats, 18 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
