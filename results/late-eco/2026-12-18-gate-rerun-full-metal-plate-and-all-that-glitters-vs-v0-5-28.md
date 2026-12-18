<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Gate rerun: Full Metal Plate and All That Glitters vs v0.5.28, c367a495", "games": 8, "W": 0, "L": 7, "w": 0, "l": 1, "inc20": 0.16, "verdict": "Still FAIL: W0 L7 T1. Full Metal Plate income at minute 10 30-100 against v0.5.28's 160-570"} -->
# Gate rerun: Full Metal Plate and All That Glitters vs v0.5.28, c367a495

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** The failed gate part 2 (b9ef02ff lost all 6) on the committed stack, +50, 30 min
- **Result:** 8 games: won 0, lost 7, timeouts ahead 0, behind 1; income at 20 min x0.16 ours/theirs
- **Verdict:** Still FAIL: W0 L7 T1. Full Metal Plate income at minute 10 30-100 against v0.5.28's 160-570
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexplant-lane-plant-standard = `c367a49512+16eae5016402` (8 games)
- **Maps:** All That Glitters v2.2.3, Full Metal Plate 1.7
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Full Metal Plate 1.7 --minutes 30 --handicap 50 --speed 20 --sides Armada,Armada --per-side 1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Full Metal Plate 1.7 | Armada | None | 0 | L | 17.91 | - | 3808f5663a+9d4856ba76ea, c367a49512+16eae5016402 | `matches/20261218-184602-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Full Metal Plate 1.7 | Cortex | None | 0 | L | 15.39 | - | 3808f5663a+9d4856ba76ea, c367a49512+16eae5016402 | `matches/20261218-184922-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Full Metal Plate 1.7 | Legion | None | 0 | L | 17.0 | - | 3808f5663a+9d4856ba76ea, c367a49512+16eae5016402 | `matches/20261218-185121-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Full Metal Plate 1.7 | Armada | None | 0 | L | 19.41 | - | 3808f5663a+9d4856ba76ea, c367a49512+16eae5016402 | `matches/20261218-185358-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | All That Glitters v2.2.3 | Armada | None | 0 | L | 24.37 | x0.05 | 3808f5663a+9d4856ba76ea, c367a49512+16eae5016402 | `matches/20261218-185645-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | All That Glitters v2.2.3 | Cortex | None | 0 | l | 30.0 | x0.56 | 3808f5663a+9d4856ba76ea, c367a49512+16eae5016402 | `matches/20261218-190113-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Full Metal Plate 1.7 | Cortex | None | 0 | L | 15.69 | - | 3808f5663a+9d4856ba76ea, c367a49512+16eae5016402 | `matches/20261218-190823-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Full Metal Plate 1.7 | Armada | None | 0 | L | 19.78 | - | 3808f5663a+9d4856ba76ea, c367a49512+16eae5016402 | `matches/20261218-191225-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.31 | 3.64 | - | worse, within noise (61% of resamples) |
| t2->4th moho (min) | 6.76 | 5.18 | 3.00 | worse, within noise (65% of resamples) |
| lab-job leaves/job | 0.50 | 0.60 | 0.00 | ok, short of aim |
| -income at T2 start | -27.14 | -154.61 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 5.24 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.44 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.75 | 0.00 | ok |
| lone t2 con minutes | 0.80 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 539.25 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| oldest plant order min | 2.19 | 2.74 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 1.00 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.12 | 0.04 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 6.08 | 6.08 | - | ok |
| mex lost to ticks by 10 min | 0.42 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.76 | 0.39 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.78 | 0.32 | 0.00 | FAIL (worse than release, 98% of resamples) |
| metal spilled from a full bank | 0.10 | 0.10 | - | ok |
| mean metal banked, minutes 2 to 15 | 1237.91 | 3413.96 | - | ok |
| second advanced plant framed before the first stood | 0.17 | 0.50 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.60 | 0.00 | 0.00 | FAIL (worse than release, 92% of resamples) |
| ground guns at home by minute 5 | 0.75 | 1.42 | - | ok |
| metal in ground guns at home by minute 5 | 64.17 | 166.25 | - | ok |
| radars and ground guns standing by minute 2 | 0.67 | 0.25 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -60.00 | -594.17 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | 0.67 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 0.00 | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 6.00 | 3.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| advanced solar and nano metal started by minute 5 | 134.17 | 587.08 | - | ok |
| extractors short of the opponent at minute 5 | 9.83 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.75 | 5.33 | - | ok |
| walkers called back before reaching their site by minute 15 | 41.17 | 32.42 | - | worse, within noise (73% of resamples) |
| radar and construction turrets placed before the fourth generator | 2.25 | 6.83 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.43 | 8.31 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -0.50 | -3.25 | - | worse, within noise (76% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.67 | -3.92 | - | worse, within noise (82% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 1.33 | 5.75 | - | ok |
| nano turrets started beside two open nano frames | 2.42 | 43.83 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.19 | 11.81 | - | ok |
| basic plants framed by minute 6 | 1.83 | 3.25 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.55 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 1.25 | - | ok |
| constructors owed an escort that hold one (neg) | -0.41 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 2.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 195.24 | 130.86 | - | worse, within noise (72% of resamples) |
| economy metal with no gun reaching it | 0.62 | 0.36 | - | worse, within noise (88% of resamples) |
| gun metal guarding less than its cost | 0.61 | 0.38 | - | worse, within noise (75% of resamples) |
| raider repeat kills /10min | 16.79 | 1.91 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -3.61 | -22.36 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.96 | 0.21 | - | FAIL (worse than release, 97% of resamples) |
| lost per killed | 5.99 | 0.50 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.16 | -0.11 | - | ok |
| bare-hands minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -10.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.78 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.22 | 0.32 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 55.83 | 9.01 | - | FAIL (worse than release, 98% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.71 | 0.87 | - | ok |
| building metal killed beside an idle escort | 0.16 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.65 | 0.65 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.49 | 0.50 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.91 | 0.81 | 0.00 | worse, within noise (53% of resamples) |
| tower frames started and never finished | 0.43 | 0.18 | 0.00 | FAIL (worse than release, 96% of resamples) |
| half-built frames left with nobody building | 0.67 | 0.00 | 0.00 | worse, within noise (80% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 4.50 | 2.00 | 0.00 | worse, within noise (65% of resamples) |
| share of energy spilled after minute 10 | 0.11 | 0.03 | 0.00 | worse, within noise (81% of resamples) |
| wind and solars standing past minute 25 beside fusion | 29.17 | 37.50 | 0.00 | ok, short of aim |
| fusions standing at the first advanced fusion | 6.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with fighters owed and no air plant | 3.70 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 1.42 | 12.17 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.05 | 0.09 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.83 | 0.56 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes until a lost extractor spot is retaken | 4.19 | 4.34 | - | ok |
| advanced constructor elections to repair or reclaim | 0.61 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.21 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| costly building metal lost with the army away | 0.07 | 0.03 | 0.00 | ok, short of aim |
| army off the line | 0.11 | 0.15 | - | ok |
| minutes without a land lab | 0.39 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 9.25 | 31.25 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 92.05 | 122.13 | - | ok |
| basic extractors standing at minute 4 (neg) | -6.00 | -14.08 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1205.00 | -5367.50 | - | FAIL (worse than release, 95% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.29 | -9.78 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.17 | 12.08 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.19 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.67 | 8.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.50 | 3.42 | - | ok |
| defence under half its target while buildings die | 0.43 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.83 | 0.00 | 0.00 | worse, within noise (78% of resamples) |
| minutes without a converter | 0.70 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.38 | 0.00 | 0.00 | worse, within noise (72% of resamples) |
| runs turned back | 0.00 | 0.55 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 3.52 | 5.49 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.80 | 0.37 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.71 | 0.63 | - | worse, within noise (80% of resamples) |
| strike wing size at first contact (neg) | -2.50 | -3.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.26 | 0.17 | 0.00 | worse, within noise (55% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.50 | 0.13 | 0.00 | FAIL (worse than release, 99% of resamples) |
| ground given up share | 0.35 | 0.43 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.01 | -1.44 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 2.11 | 0.00 | ok |
| first gantry order minute | 18.00 | 18.36 | - | ok |
| ground cleared then not built on | 0.00 | 0.75 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.82 | - | worse, within noise (80% of resamples) |
| army share (neg) | 0.60 | 0.63 | - | worse, within noise (49% of resamples) |
| share of the game stalled on energy | 0.36 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.09 | 0.09 | - | ok |
| share of the game stalled on metal | 0.18 | 0.08 | - | worse, within noise (87% of resamples) |
| -log income at 20 | -3.74 | -5.50 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | 6.59 | 9.54 | - | ok |
| heaviest units standing idle, longest min | - | 0.92 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | 0.42 | 0.00 | ok |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.08 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.66 | 24.07 | - | ok |
| same costly building started again unpaid /10min | 0.51 | 0.99 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.29 | 0.70 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.32 | 0.42 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -0.38 | -5.29 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.24 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3084.97 | 1549.91 | 0.00 | FAIL (worse than release, 99% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (38)** over 8 games (12 of our seats, 12 release seats); 48 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
