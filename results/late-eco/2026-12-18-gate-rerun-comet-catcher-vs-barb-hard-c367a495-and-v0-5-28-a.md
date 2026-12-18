<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Gate rerun: Comet Catcher vs BARb hard, c367a495 and v0.5.28 alternating", "games": 12, "W": 1, "L": 0, "w": 6, "l": 5, "inc20": 0.89, "verdict": "Still FAIL: ours 0/6 ahead at minute 20 (ratios 0.50-0.95), v0.5.28 6/6 (1.10-1.95, one win). Our opening stalls: 3-7 extractors at minutes 2-9 vs 7-13; metal banked ~1000 at minutes 1-2 while energy sits at 20-50 of 1100, extractor frames left for solars 900 elmos away"} -->
# Gate rerun: Comet Catcher vs BARb hard, c367a495 and v0.5.28 alternating

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** The failed gate part (b9ef02ff: 2/6 ahead) on the committed stack; odd games ours, even v0.5.28, six factions-pairs, 25 min, +50
- **Result:** 12 games: won 1, lost 0, timeouts ahead 6, behind 5; income at 20 min x0.89 ours/theirs
- **Verdict:** Still FAIL: ours 0/6 ahead at minute 20 (ratios 0.50-0.95), v0.5.28 6/6 (1.10-1.95, one win). Our opening stalls: 3-7 extractors at minutes 2-9 vs 7-13; metal banked ~1000 at minutes 1-2 while energy sits at 20-50 of 1100, extractor frames left for solars 900 elmos away
- **Game build tested:** test-32279-1d0dc3b (12 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apex-v0.5.28-standard, Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexnano-lane-nano-standard = `c367a49512+16eae5016402` (6 games); BARb-stable-hard = `?` (12 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 25 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.61 | ?, c367a49512+16eae5016402 | `matches/20261218-184603-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x2.11 | 3808f5663a+9d4856ba76ea, ? | `matches/20261218-190530-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Legion | None | 0 | l | 25.0 | x0.69 | ?, c367a49512+16eae5016402 | `matches/20261218-190741-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Legion | None | 0 | W | 17.74 | - | 3808f5663a+9d4856ba76ea, ? | `matches/20261218-190954-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 25.0 | x1.26 | 3808f5663a+9d4856ba76ea, ? | `matches/20261218-184824-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.43 | ?, c367a49512+16eae5016402 | `matches/20261218-185028-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.93 | 3808f5663a+9d4856ba76ea, ? | `matches/20261218-185242-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 7 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.08 | ?, c367a49512+16eae5016402 | `matches/20261218-185444-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.23 | 3808f5663a+9d4856ba76ea, ? | `matches/20261218-185702-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 9 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.51 | ?, c367a49512+16eae5016402 | `matches/20261218-185908-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 10 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 25.0 | x1.17 | 3808f5663a+9d4856ba76ea, ? | `matches/20261218-190122-Apex-v0.5.28-standard_vs_BARb-stable-hard` |
| 11 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.36 | ?, c367a49512+16eae5016402 | `matches/20261218-190326-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.56 | 11.56 | - | ok |
| t2->4th moho (min) | 6.38 | 11.56 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -23.66 | -47.84 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 1.73 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.11 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.33 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.11 | 0.00 | ok |
| base lost /covered min | 160.00 | 50.42 | 0.00 | ok, short of aim |
| oldest plant order min | 1.93 | 1.90 | - | ok |
| no t2 by minute 20 | 0.33 | 0.00 | - | worse, within noise (89% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.33 | 0.03 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 4.33 | 3.67 | - | ok |
| mex lost to ticks by 10 min | 0.17 | 0.78 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.62 | 0.38 | - | worse, within noise (83% of resamples) |
| outlying extractors with no turret | 0.70 | 0.38 | 0.00 | FAIL (worse than release, 93% of resamples) |
| metal spilled from a full bank | 0.02 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 1062.88 | 1140.14 | - | ok |
| second advanced plant framed before the first stood | 0.33 | 0.50 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 0.83 | 2.00 | - | ok |
| metal in ground guns at home by minute 5 | 71.67 | 220.83 | - | ok |
| radars and ground guns standing by minute 2 | 0.33 | 0.33 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -115.83 | -468.33 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.67 | 5.50 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 330.00 | 428.33 | - | ok |
| extractors short of the opponent at minute 5 | 1.33 | 1.50 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.50 | 0.00 | - | worse, within noise (85% of resamples) |
| walkers called back before reaching their site by minute 15 | 46.33 | 26.11 | - | FAIL (worse than release, 98% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.33 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 3.41 | 1.02 | - | FAIL (worse than release, 94% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -10.17 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -12.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 9.33 | 6.28 | - | worse, within noise (68% of resamples) |
| nano turrets started beside two open nano frames | 7.83 | 9.67 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.50 | 2.05 | - | FAIL (worse than release, 97% of resamples) |
| basic plants framed by minute 6 | 1.67 | 0.50 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.31 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.17 | 0.28 | - | ok |
| constructors owed an escort that hold one (neg) | -0.35 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 2.17 | 0.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 150.50 | 128.94 | - | ok |
| economy metal with no gun reaching it | 0.44 | 0.39 | - | ok |
| gun metal guarding less than its cost | 0.45 | 0.40 | - | ok |
| raider repeat kills /10min | 20.97 | 6.41 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.11 | -18.02 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.12 | 0.73 | - | worse, within noise (88% of resamples) |
| lost per killed | 2.71 | 0.76 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.48 | -0.09 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.35 | - | ok |
| army joins fights late | 0.26 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 299.58 | 7.01 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 11.23 | 1.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.50 | 0.00 | 0.00 | worse, within noise (70% of resamples) |
| buildings killed with the commander away | 0.89 | 0.89 | - | ok |
| building metal killed beside an idle escort | 0.19 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.43 | 0.19 | 0.00 | FAIL (worse than release, 98% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.60 | 0.19 | 0.00 | FAIL (worse than release, 99% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.89 | 0.60 | 0.00 | FAIL (worse than release, 98% of resamples) |
| tower frames started and never finished | 0.32 | 0.11 | 0.00 | FAIL (worse than release, 95% of resamples) |
| half-built frames left with nobody building | 1.33 | 0.00 | 0.00 | FAIL (worse than release, 94% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | 1.33 | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | 0.07 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | 1.67 | - | n/a |
| minutes with fighters owed and no air plant | 5.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 4.17 | 0.61 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | - | 0.00 | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.05 | 0.08 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.83 | 0.15 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.51 | 2.85 | - | ok |
| advanced constructor elections to repair or reclaim | 0.87 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.07 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.03 | - | ok |
| minutes without a land lab | 0.26 | 0.19 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 11.33 | 16.06 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 93.20 | 105.33 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.67 | -6.83 | - | FAIL (worse than release, 99% of resamples) |
| army when the advanced lab starts (neg) | -1215.00 | -2605.00 | - | worse, within noise (89% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.77 | -9.02 | - | worse, within noise (86% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 11.50 | 4.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.13 | 0.03 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 1.67 | 1.89 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.17 | 1.33 | - | worse, within noise (64% of resamples) |
| defence under half its target while buildings die | 0.41 | 0.33 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.17 | 0.58 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.46 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.88 | 0.75 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.87 | 0.61 | - | FAIL (worse than release, 95% of resamples) |
| strike wing size at first contact (neg) | -1.50 | -2.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.15 | 0.25 | 0.00 | ok, short of aim |
| ground given up share | 0.32 | 0.24 | 0.00 | worse, within noise (78% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.23 | -1.87 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.39 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.17 | 0.17 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.54 | - | ok |
| army share (neg) | 0.52 | 0.35 | - | ok |
| share of the game stalled on energy | 0.25 | 0.31 | - | ok |
| share of the first 4 minutes stalled on energy | 0.12 | 0.06 | - | worse, within noise (59% of resamples) |
| share of the game stalled on metal | 0.13 | 0.12 | - | ok |
| -log income at 20 | -4.85 | -5.29 | - | FAIL (worse than release, 96% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.26 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.33 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.41 | 11.08 | - | ok |
| same costly building started again unpaid /10min | 1.74 | 1.25 | 0.00 | worse, within noise (55% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.51 | 0.50 | - | ok |
| enemy buildings on our half, min 5-20 | 0.35 | 0.74 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.82 | -6.34 | - | FAIL (worse than release, 96% of resamples) |
| largest unit type, share of army metal | 0.20 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1515.62 | 1368.75 | 0.00 | ok, short of aim |
| games won or ahead | 0.08 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (36)** over 12 games (6 of our seats, 18 release seats); 41 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
