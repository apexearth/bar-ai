<!-- meta {"date": "2026-12-17", "topic": "army", "title": "Six maps vs BARb hard at +0: army cover and tracked army metal live again", "games": 18, "W": 5, "L": 1, "w": 7, "l": 5, "inc20": 1.39, "verdict": "kept: 12/18 ahead (won 5, lost 1) vs 9/18 for 3b65388e, income at 20 x1.39 vs x1.25; unitCover non-zero in 842/1348 prices (0 before), defence spend share unmoved (0.12 at minute 10)"} -->
# Six maps vs BARb hard at +0: army cover and tracked army metal live again

- **Date:** 2026-12-17
- **Topic:** army
- **Purpose:** The army-cover sample (our army at home and the commander's trips as tower cover) and the tracked army metal ran only inside the withdraw pass, which the stock army silenced: unitCover read 0 in every defence price and OurArmyNow fell back to TeamArmyCost. Both now run every 2 s from the combat roll call (0.05 ms).
- **Result:** 18 games: won 5, lost 1, timeouts ahead 7, behind 5; income at 20 min x1.39 ours/theirs
- **Game build tested:** test-32189-2da8472 (18 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `3b65388e04+45fc9003c7cc` (18 games); BARb-stable-hard = `?` (18 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 0; **time cap:** 25, 30, 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.79 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-201247-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Great Divide V1 | Cortex | None | 0 | L | 20.91 | x0.10 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-203455-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Great Divide V1 | Legion | None | 0 | l | 35.0 | x1.01 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-203631-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Great Divide V1 | Armada | None | 0 | l | 35.0 | x0.61 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-203911-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Altair_Crossing_V4.1 | Cortex | None | 0 | l | 30.0 | x0.80 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-204143-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Altair_Crossing_V4.1 | Legion | None | 0 | W | 8.21 | - | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-204354-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Altair_Crossing_V4.1 | Armada | None | 0 | W | 27.78 | x5.24 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-204444-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Glacier Pass 1.2 | Cortex | None | 0 | W | 17.79 | - | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-204654-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Glacier Pass 1.2 | Legion | None | 0 | w | 30.0 | x2.07 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-204816-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Glacier Pass 1.2 | Armada | None | 0 | w | 30.0 | x2.39 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-205031-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Legion | None | 0 | w | 25.0 | x1.18 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-201447-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.17 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-201647-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 12 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x9.70 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-201838-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 13 | Comet Catcher Remake 1.8 | Legion | None | 0 | l | 25.0 | x0.57 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-202059-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 14 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 25.0 | x4.00 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-202306-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Carrot Mountains v2.0 | Cortex | None | 0 | W | 25.7 | x4.04 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-202519-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 16 | Carrot Mountains v2.0 | Legion | None | 0 | w | 35.0 | x1.87 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-202757-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Carrot Mountains v2.0 | Armada | None | 0 | W | 25.33 | x2.42 | 3b65388e04+45fc9003c7cc, ? | `matches/20261217-203214-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.91 | 9.98 | - | ok |
| t2->4th moho (min) | 6.73 | 9.98 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -28.61 | -31.24 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.43 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 7.14 | - | 0.00 | n/a |
| oldest plant order min | 2.62 | - | - | n/a |
| no t2 by minute 20 | 0.12 | 0.25 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.00 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.06 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| commander about-turns, minutes 0-10 | 4.28 | 3.50 | - | ok |
| mex lost to ticks by 10 min | 1.89 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| extractors with no turret reaching them | 0.60 | 0.41 | - | FAIL (worse than release, 98% of resamples) |
| outlying extractors with no turret | 0.70 | 0.42 | 0.00 | FAIL (worse than release, 99% of resamples) |
| metal spilled from a full bank | 0.02 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 461.15 | - | - | n/a |
| second advanced plant framed before the first stood | 0.12 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.20 | 0.00 | n/a |
| ground guns at home by minute 5 | 0.78 | 1.39 | - | ok |
| metal in ground guns at home by minute 5 | 66.67 | 121.39 | - | ok |
| radars and ground guns standing by minute 2 | 0.28 | 0.44 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -167.50 | -590.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | 0.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 2.33 | 2.00 | 0.00 | ok, short of aim |
| minutes 4-12 with nothing raiding | 5.33 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 296.94 | 141.11 | - | FAIL (worse than release, 97% of resamples) |
| extractors short of the opponent at minute 5 | 0.94 | 1.00 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.94 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 26.78 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.22 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.44 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -1.33 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.78 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 6.17 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 2.33 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.04 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.54 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.67 | 0.00 | - | worse, within noise (89% of resamples) |
| constructors owed an escort that hold one (neg) | -0.42 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.38 | 0.56 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 186.77 | - | - | n/a |
| economy metal with no gun reaching it | 0.47 | 0.38 | - | ok |
| gun metal guarding less than its cost | 0.44 | 0.47 | - | ok |
| raider repeat kills /10min | 12.58 | 4.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.01 | -14.86 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.88 | - | - | n/a |
| lost per killed | 1.97 | 1.00 | - | FAIL (worse than release, 97% of resamples) |
| reclaimed / killed (neg) | -0.44 | -0.09 | - | ok |
| bare-hands minutes | 0.22 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.36 | 0.31 | - | worse, within noise (54% of resamples) |
| army joins fights late | 0.25 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 135.99 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 7.30 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.06 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.74 | - | - | n/a |
| building metal killed beside an idle escort | 0.22 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.21 | 0.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.29 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.87 | 0.60 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.19 | 0.08 | 0.00 | worse, within noise (64% of resamples) |
| half-built frames left with nobody building | 0.39 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 2.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.05 | 0.07 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.20 | 0.12 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.52 | 4.35 | - | ok |
| advanced constructor elections to repair or reclaim | 0.51 | - | - | n/a |
| buildings killed unanswered | 0.07 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.09 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.13 | - | ok |
| minutes without a land lab | 0.01 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 10.78 | 14.33 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 83.30 | 91.40 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.94 | -5.89 | - | ok |
| army when the advanced lab starts (neg) | -1195.00 | -2960.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.67 | -13.04 | - | worse, within noise (87% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 7.83 | 3.72 | 0.00 | FAIL (worse than release, 96% of resamples) |
| share of started buildings dropped | 0.10 | 0.06 | 0.00 | worse, within noise (67% of resamples) |
| minutes at 200+ metal income with no gantry | 1.78 | 0.00 | 0.00 | worse, within noise (83% of resamples) |
| advanced plants standing before the first gantry | 1.67 | 1.00 | - | worse, within noise (73% of resamples) |
| defence under half its target while buildings die | 0.31 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.42 | - | 0.00 | n/a |
| wiped bomber runs | 0.48 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 9.73 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.75 | - | - | n/a |
| air kills worth less than the plane | 0.77 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.19 | - | 0.00 | n/a |
| ground given up share | 0.22 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.04 | -1.37 | - | FAIL (worse than release, 96% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.06 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.77 | - | ok |
| army share (neg) | 0.51 | 0.36 | - | ok |
| share of the game stalled on energy | 0.35 | 0.40 | - | ok |
| share of the first 4 minutes stalled on energy | 0.15 | 0.11 | - | ok |
| share of the game stalled on metal | 0.27 | 0.30 | - | ok |
| -log income at 20 | -4.15 | -3.81 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 6.53 | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.17 | 0.00 | n/a |
| armed aircraft held at home, longest min | 1.08 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.57 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.35 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.54 | 0.46 | - | ok |
| enemy buildings on our half, min 5-20 | 1.18 | 2.19 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -4.06 | -5.16 | - | worse, within noise (69% of resamples) |
| largest unit type, share of army metal | 0.26 | 0.32 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 762.92 | 434.37 | 0.00 | worse, within noise (46% of resamples) |
| games won or ahead | 0.72 | 0.50 | - | ok |

Contract: **FAIL (25)** over 18 games (18 of our seats, 18 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
