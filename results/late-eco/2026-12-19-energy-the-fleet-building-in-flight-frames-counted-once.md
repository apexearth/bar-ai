<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "Energy: the fleet building in-flight frames counted once", "games": 7, "W": 0, "L": 0, "w": 3, "l": 4, "inc20": 0.67, "verdict": "FMP minute 20: nanos 26-35 (fl 12-23), energy 8.6-13.6k (fl 5.2-9.0k), army vs theirs 1.53/0.82/0.79 mean 1.04 (fl 0.83), metal income ratio 1.87/0.54/0.70. Normal maps: army vs BARb 1.10 (nc 1.12), metal 124 (nc 135), noise either way; Comet Catcher collapses in both. Kept."} -->
# Energy: the fleet building in-flight frames counted once

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** Nanos 11-23 to v0.5.28's 38-64 on Full Metal Plate: the nano energy test read demand at income plus 1,000-2,700 E/s of in-flight drain, the fleet building those frames counted in the pull and again at full pace. EDrainAhead (in-flight drain past what building draws now) replaces EDrainInFlight at all nine pull+drain sums. dr = FMP vs v0.5.28 at +50, 20 min (compare fl); nd = Comet x2, Tangerine, Carrot vs BARb hard at +50 (compare nc committed, np).
- **Result:** 7 games: won 0, lost 0, timeouts ahead 3, behind 4; income at 20 min x0.67 ours/theirs
- **Verdict:** FMP minute 20: nanos 26-35 (fl 12-23), energy 8.6-13.6k (fl 5.2-9.0k), army vs theirs 1.53/0.82/0.79 mean 1.04 (fl 0.83), metal income ratio 1.87/0.54/0.70. Normal maps: army vs BARb 1.10 (nc 1.12), metal 124 (nc 135), noise either way; Comet Catcher collapses in both. Kept.
- **Game build tested:** test-32279-1d0dc3b (7 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (3 games); Apexplant-lane-plant-standard = `9883ce0d65+4f6781f51dd1` (7 games); BARb-stable-hard = `?` (4 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Full Metal Plate 1.7, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex, Cortex/Armada, Legion; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Full Metal Plate 1.7 --minutes 20 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Full Metal Plate 1.7 | Armada | None | 0 | w | 20.0 | x1.75 | 3808f5663a+9d4856ba76ea, 9883ce0d65+4f6781f51dd1 | `matches/20261219-032428-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Full Metal Plate 1.7 | Cortex | None | 0 | l | 20.0 | x0.47 | 3808f5663a+9d4856ba76ea, 9883ce0d65+4f6781f51dd1 | `matches/20261219-032513-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Full Metal Plate 1.7 | Legion | None | 0 | l | 20.0 | x0.69 | 3808f5663a+9d4856ba76ea, 9883ce0d65+4f6781f51dd1 | `matches/20261219-032558-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.62 | 9883ce0d65+4f6781f51dd1, ? | `matches/20261219-033201-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Tangerine_Remake 1.0 | Cortex/Armada | None | 0 | w | 20.0 | x1.05 | 9883ce0d65+4f6781f51dd1, ? | `matches/20261219-033352-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | l | 20.0 | x0.10 | 9883ce0d65+4f6781f51dd1, ? | `matches/20261219-033557-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex/Armada | None | 0 | w | 20.0 | x1.65 | 9883ce0d65+4f6781f51dd1, ? | `matches/20261219-033740-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.60 | 6.43 | - | ok |
| t2->4th moho (min) | 6.83 | 7.41 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.85 | 0.00 | n/a |
| -income at T2 start | -31.91 | -84.26 | - | FAIL (worse than release, 99% of resamples) |
| adv plant frame x | - | 4.88 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.12 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.43 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 2.75 | 1.97 | - | ok |
| no t2 by minute 20 | 0.00 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 7.00 | 4.57 | - | FAIL (worse than release, 94% of resamples) |
| mex lost to ticks by 10 min | 1.86 | 0.00 | 0.00 | worse, within noise (89% of resamples) |
| extractors with no turret reaching them | 0.73 | 0.31 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.75 | 0.32 | 0.00 | FAIL (worse than release, 94% of resamples) |
| metal spilled from a full bank | 0.08 | 0.10 | - | ok |
| mean metal banked, minutes 2 to 15 | 1634.23 | 4173.69 | - | ok |
| second advanced plant framed before the first stood | 0.57 | 0.67 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 0.14 | 1.14 | - | ok |
| metal in ground guns at home by minute 5 | 12.86 | 97.14 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.00 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -104.29 | -194.29 | - | worse, within noise (60% of resamples) |
| anti-nukes short of their volley for a minute | 0.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 2.14 | 5.00 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 328.57 | 658.57 | - | ok |
| extractors short of the opponent at minute 5 | 5.00 | 0.29 | 0.00 | FAIL (worse than release, 98% of resamples) |
| extractor trips dropped by minute 5 | 0.43 | 5.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 27.57 | 16.43 | - | worse, within noise (65% of resamples) |
| radar and construction turrets placed before the fourth generator | 3.71 | 3.43 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.33 | 4.86 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 3.00 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| nano turrets started beside two open nano frames | 9.86 | 29.14 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 7.73 | 7.78 | - | ok |
| basic plants framed by minute 6 | 3.14 | 1.57 | - | FAIL (worse than release, 99% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.44 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.43 | 0.29 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 177.14 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| constructors owed an escort that hold one (neg) | -0.54 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.43 | 1.43 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 116.77 | 147.67 | - | ok |
| economy metal with no gun reaching it | 0.59 | 0.32 | - | FAIL (worse than release, 94% of resamples) |
| gun metal guarding less than its cost | 0.48 | 0.32 | - | worse, within noise (64% of resamples) |
| raider repeat kills /10min | 10.86 | 1.59 | 0.00 | FAIL (worse than release, 99% of resamples) |
| their mex killed /10min (neg) | -3.29 | -16.43 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.80 | 0.12 | - | FAIL (worse than release, 99% of resamples) |
| lost per killed | 2.07 | 1.13 | - | worse, within noise (86% of resamples) |
| reclaimed / killed (neg) | -0.18 | -0.07 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -6.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.43 | 0.31 | - | worse, within noise (70% of resamples) |
| army joins fights late | 0.26 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 21.14 | 3.25 | - | FAIL (worse than release, 94% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.14 | 0.00 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.83 | 0.92 | - | ok |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.57 | 0.16 | 0.00 | worse, within noise (68% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.50 | 0.32 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.98 | 0.61 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.48 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 3.14 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 2.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.09 | 0.07 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 5.71 | 7.57 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.02 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.77 | 0.34 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes until a lost extractor spot is retaken | 3.08 | 1.38 | - | FAIL (worse than release, 96% of resamples) |
| advanced constructor elections to repair or reclaim | 0.45 | 0.01 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.08 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.07 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.06 | - | ok |
| army idle in our base while their army is in it | 0.36 | 0.45 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 17.29 | 19.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 88.54 | 137.80 | - | ok |
| basic extractors standing at minute 4 (neg) | -6.14 | -10.86 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1550.00 | -5475.00 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.43 | -9.30 | - | worse, within noise (74% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 15.71 | 8.71 | 0.00 | FAIL (worse than release, 99% of resamples) |
| share of started buildings dropped | 0.12 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 2.86 | 4.57 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.00 | 2.29 | - | ok |
| defence under half its target while buildings die | 0.29 | 0.09 | 0.00 | worse, within noise (89% of resamples) |
| minutes 2-10 without a constructor | 0.29 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 1.46 | 0.00 | 0.00 | worse, within noise (61% of resamples) |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.09 | 0.00 | 0.00 | worse, within noise (75% of resamples) |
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
| air metal lost, share of air trade | 1.00 | 0.59 | - | worse, within noise (71% of resamples) |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | -4.00 | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 1.00 | 0.00 | ok |
| ground given up share | 0.30 | 0.52 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.99 | -1.87 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 2.43 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 99% of resamples) |
| ground cleared then not built on | 0.14 | 0.43 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.77 | - | ok |
| army share (neg) | 0.55 | 0.42 | - | ok |
| share of the game stalled on energy | 0.41 | 0.22 | - | FAIL (worse than release, 96% of resamples) |
| share of the first 4 minutes stalled on energy | 0.11 | 0.04 | - | worse, within noise (62% of resamples) |
| share of the game stalled on metal | 0.26 | 0.09 | - | FAIL (worse than release, 92% of resamples) |
| -log income at 20 | -5.32 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.67 | 0.00 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.27 | 5.02 | - | ok |
| same costly building started again unpaid /10min | 1.00 | 0.19 | 0.00 | worse, within noise (82% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.46 | 0.54 | - | worse, within noise (86% of resamples) |
| enemy buildings on our half, min 5-20 | 0.14 | 0.12 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.00 | -3.02 | - | FAIL (worse than release, 94% of resamples) |
| largest unit type, share of army metal | 0.23 | 0.34 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2040.00 | 1761.11 | 0.00 | worse, within noise (61% of resamples) |
| games won or ahead | 0.86 | 0.50 | - | ok |

Contract: **FAIL (29)** over 7 games (7 of our seats, 7 release seats); 35 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
