<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Opening probe: energy bank spent once, lab guard charged the energy it draws", "games": 6, "W": 0, "L": 3, "w": 1, "l": 2, "inc20": 1.19, "verdict": "Comet 2 of 3 ahead at 20 (0.58, 1.12, 1.74); with the bank-only probe 3 of 6 against c367a495's 0 of 6 (v0.5.28 6 of 6). Full Metal Plate still lost 3 of 3. Guard wins by minute 5 1-7 of 3-8 bids (bank-only 1-12 of 2-13). Cause found for Full Metal Plate: the commander's extractor road priced the depth prior (0.13 at 13% depth) times his whole stake, every extractor off his doorstep at -5 net from minute 1.4"} -->
# Opening probe: energy bank spent once, lab guard charged the energy it draws

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** As the energy-bank probe, plus the lab-guard bid credited with spilled metal only as far as the energy left over can pay for it
- **Result:** 6 games: won 0, lost 3, timeouts ahead 1, behind 2; income at 20 min x1.19 ours/theirs
- **Verdict:** Comet 2 of 3 ahead at 20 (0.58, 1.12, 1.74); with the bank-only probe 3 of 6 against c367a495's 0 of 6 (v0.5.28 6 of 6). Full Metal Plate still lost 3 of 3. Guard wins by minute 5 1-7 of 3-8 bids (bank-only 1-12 of 2-13). Cause found for Full Metal Plate: the commander's extractor road priced the depth prior (0.13 at 13% depth) times his whole stake, every extractor off his doorstep at -5 net from minute 1.4
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (3 games); Apexplant-lane-plant-standard = `c367a49512+f2d69092a4a0` (6 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Comet Catcher Remake 1.8, Full Metal Plate 1.7
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 20, 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 25 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.61 | ?, c367a49512+f2d69092a4a0 | `matches/20261218-192354-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Full Metal Plate 1.7 | Armada | None | 0 | L | 16.34 | - | 3808f5663a+9d4856ba76ea, c367a49512+f2d69092a4a0 | `matches/20261218-192624-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x1.13 | ?, c367a49512+f2d69092a4a0 | `matches/20261218-192754-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Full Metal Plate 1.7 | Cortex | None | 0 | L | 14.76 | - | 3808f5663a+9d4856ba76ea, c367a49512+f2d69092a4a0 | `matches/20261218-192925-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x2.42 | ?, c367a49512+f2d69092a4a0 | `matches/20261218-193055-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Full Metal Plate 1.7 | Legion | None | 0 | L | 12.1 | - | 3808f5663a+9d4856ba76ea, c367a49512+f2d69092a4a0 | `matches/20261218-193225-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.72 | 7.69 | - | ok |
| t2->4th moho (min) | 6.21 | 7.77 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.78 | 0.00 | n/a |
| -income at T2 start | -29.21 | -119.97 | - | FAIL (worse than release, 95% of resamples) |
| adv plant frame x | - | 7.56 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.15 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.67 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 1.95 | 1.49 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.50 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.50 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| commander about-turns, minutes 0-10 | 5.83 | 4.17 | - | worse, within noise (82% of resamples) |
| mex lost to ticks by 10 min | 0.67 | 0.00 | 0.00 | worse, within noise (51% of resamples) |
| extractors with no turret reaching them | 0.80 | 0.54 | - | FAIL (worse than release, 98% of resamples) |
| outlying extractors with no turret | 0.83 | 0.29 | 0.00 | FAIL (worse than release, 97% of resamples) |
| metal spilled from a full bank | 0.10 | 0.07 | - | ok |
| mean metal banked, minutes 2 to 15 | 1310.78 | 3921.22 | - | ok |
| second advanced plant framed before the first stood | 0.50 | 0.67 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns at home by minute 5 | 0.50 | 0.83 | - | ok |
| metal in ground guns at home by minute 5 | 42.50 | 72.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.33 | 0.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -25.00 | -378.33 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.83 | 3.00 | 0.00 | worse, within noise (86% of resamples) |
| advanced solar and nano metal started by minute 5 | 191.67 | 757.50 | - | ok |
| extractors short of the opponent at minute 5 | 6.17 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.67 | 4.67 | - | ok |
| walkers called back before reaching their site by minute 15 | 35.67 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.83 | 4.50 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.35 | 3.28 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -0.33 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 11.50 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| nano turrets started beside two open nano frames | 4.33 | 14.83 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.57 | 9.73 | - | ok |
| basic plants framed by minute 6 | 1.83 | 1.67 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.62 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.33 | 0.33 | - | ok |
| constructors owed an escort that hold one (neg) | -0.38 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.67 | 0.33 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 146.85 | 109.00 | - | worse, within noise (56% of resamples) |
| economy metal with no gun reaching it | 0.65 | 0.55 | - | ok |
| gun metal guarding less than its cost | 0.50 | 0.26 | - | worse, within noise (88% of resamples) |
| raider repeat kills /10min | 18.85 | 1.94 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.56 | -22.30 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.59 | 0.01 | - | FAIL (worse than release, 100% of resamples) |
| lost per killed | 3.37 | 0.49 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.25 | -0.04 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -5.00 | - | worse, within noise (63% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.57 | 0.25 | - | FAIL (worse than release, 90% of resamples) |
| army joins fights late | 0.24 | 0.39 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 186.49 | 1.48 | - | FAIL (worse than release, 99% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 7.40 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.17 | 0.00 | 0.00 | ok, short of aim |
| buildings killed with the commander away | 0.74 | - | - | n/a |
| building metal killed beside an idle escort | 0.25 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.22 | 0.10 | 0.00 | FAIL (worse than release, 92% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.14 | 0.31 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.94 | 0.79 | 0.00 | worse, within noise (66% of resamples) |
| tower frames started and never finished | 0.29 | 0.20 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 1.67 | 0.00 | 0.00 | FAIL (worse than release, 94% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.13 | 0.02 | 0.00 | worse, within noise (84% of resamples) |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 5.00 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 2.67 | 6.83 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.08 | 0.02 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.88 | 0.36 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.88 | 3.19 | - | ok |
| advanced constructor elections to repair or reclaim | 0.78 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.10 | 0.25 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.21 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.09 | - | ok |
| minutes without a land lab | 0.04 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 10.33 | 19.83 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 82.23 | 133.34 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.50 | -11.67 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -795.00 | -5740.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.24 | -9.22 | - | FAIL (worse than release, 95% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 8.67 | 6.67 | 0.00 | worse, within noise (60% of resamples) |
| share of started buildings dropped | 0.14 | 0.02 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes at 200+ metal income with no gantry | 1.67 | 3.33 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.33 | 2.00 | - | ok |
| defence under half its target while buildings die | 0.36 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 1.00 | 0.00 | 0.00 | worse, within noise (87% of resamples) |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.75 | 2.02 | 0.00 | worse, within noise (88% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.00 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.88 | 0.74 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.77 | 1.00 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.10 | 0.00 | 0.00 | worse, within noise (74% of resamples) |
| ground given up share | 0.25 | 0.50 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.15 | -1.71 | - | FAIL (worse than release, 95% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.17 | 0.17 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.68 | - | ok |
| army share (neg) | 0.59 | 0.51 | - | ok |
| share of the game stalled on energy | 0.26 | 0.26 | - | ok |
| share of the first 4 minutes stalled on energy | 0.03 | 0.02 | - | ok |
| share of the game stalled on metal | 0.14 | 0.11 | - | ok |
| -log income at 20 | -5.60 | -5.44 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 2.00 | 0.17 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.91 | 3.31 | - | ok |
| same costly building started again unpaid /10min | 1.01 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.38 | 0.62 | - | FAIL (worse than release, 91% of resamples) |
| enemy buildings on our half, min 5-20 | 0.00 | 1.93 | 0.00 | ok |
| their basic towers killed /10min (neg) | -3.89 | -5.69 | - | worse, within noise (88% of resamples) |
| largest unit type, share of army metal | 0.20 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1955.83 | 1487.50 | 0.00 | worse, within noise (48% of resamples) |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (30)** over 6 games (6 of our seats, 6 release seats); 39 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
