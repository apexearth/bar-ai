<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "1v1 vs BARb hard: full stack without economy scoring", "games": 8, "W": 2, "L": 5, "w": 1, "l": 0, "inc20": 0.41, "verdict": "W2 L5 T1, income at 14 78; the control for the ramp"} -->
# 1v1 vs BARb hard: full stack without economy scoring

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Air plant one-pass anti-air math, reclaim priced by starts in the replant window, reach and unsafe-site skips, constructor reach share; no economy scoring
- **Result:** 8 games: won 2, lost 5, timeouts ahead 1, behind 0; income at 20 min x0.41 ours/theirs
- **Verdict:** W2 L5 T1, income at 14 78; the control for the ramp
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `9ddeadd3ed+8641c633a164` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Supreme Isthmus v2.1 --minutes 40 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 27.47 | x0.21 | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-175205-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Tangerine_Remake 1.0 | Armada | None | 0 | W | 38.12 | x1.33 | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-175506-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 39.56 | x0.60 | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-180133-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Carrot Mountains v2.0 | Armada | None | 0 | W | 19.6 | - | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-180538-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Supreme Isthmus v2.1 | Cortex | None | 0 | L | 27.72 | x0.41 | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-180758-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | L | 38.35 | x0.11 | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-181102-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 40.0 | x0.96 | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-181500-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Cortex | None | 0 | L | 25.43 | x0.24 | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-182101-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.70 | 21.12 | - | ok |
| t2->4th moho (min) | 5.57 | 21.12 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -38.93 | -43.19 | - | worse, within noise (47% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 266.00 | - | 0.00 | n/a |
| oldest plant order min | 2.58 | - | - | n/a |
| no t2 by minute 20 | 0.57 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 1.50 | 0.00 | 0.00 | worse, within noise (54% of resamples) |
| com minutes on their half | 0.62 | 0.00 | - | worse, within noise (56% of resamples) |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| commander lost anywhere | 0.62 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 5.00 | 3.25 | - | worse, within noise (87% of resamples) |
| mex lost to ticks by 10 min | 0.50 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.66 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.72 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.16 | 0.04 | - | worse, within noise (70% of resamples) |
| mean metal banked, minutes 2 to 15 | 910.78 | - | - | n/a |
| second advanced plant framed before the first stood | 0.43 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 0.75 | 1.25 | - | ok |
| metal in ground guns at home by minute 5 | 78.12 | 110.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.25 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -25.00 | -601.88 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | 0.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 5.50 | 0.50 | 0.00 | FAIL (worse than release, 94% of resamples) |
| minutes 4-12 with nothing raiding | 4.88 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 101.25 | 373.75 | - | ok |
| extractors short of the opponent at minute 5 | 1.00 | 1.62 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.25 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 38.88 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.50 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.89 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -9.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -10.20 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 7.75 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| nano turrets started beside two open nano frames | 9.00 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.20 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.77 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.88 | 0.00 | - | worse, within noise (80% of resamples) |
| constructors owed an escort that hold one (neg) | -0.18 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.62 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| seconds a fusion takes to build | 123.14 | - | - | n/a |
| economy metal with no gun reaching it | 0.45 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.56 | 0.41 | - | worse, within noise (77% of resamples) |
| raider repeat kills /10min | 16.47 | 5.71 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.11 | -16.90 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.85 | - | - | n/a |
| lost per killed | 2.12 | 0.76 | - | FAIL (worse than release, 91% of resamples) |
| reclaimed / killed (neg) | -0.26 | -0.04 | - | ok |
| bare-hands minutes | 2.25 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| mex done by 3 min (neg) | -5.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.31 | 0.29 | - | ok |
| army joins fights late | 0.26 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 47.47 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 11.23 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.86 | - | - | n/a |
| building metal killed beside an idle escort | 0.11 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 3.57 | 0.26 | 0.00 | FAIL (worse than release, 98% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.71 | 0.00 | 0.00 | FAIL (worse than release, 94% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.89 | 0.41 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.26 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 1.12 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 4.00 | 1.00 | 0.00 | worse, within noise (72% of resamples) |
| share of energy spilled after minute 10 | 0.29 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wind and solars standing past minute 25 beside fusion | 68.01 | 25.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| fusions standing at the first advanced fusion | 12.33 | 3.80 | - | FAIL (worse than release, 95% of resamples) |
| minutes with fighters owed and no air plant | 2.50 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 2.88 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | 60.00 | 20240.00 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.08 | 0.02 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.72 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 6.26 | 4.14 | - | worse, within noise (72% of resamples) |
| advanced constructor elections to repair or reclaim | 0.65 | - | - | n/a |
| buildings killed unanswered | 0.13 | 0.25 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.28 | 0.00 | ok, short of aim |
| army off the line | 0.22 | 0.07 | - | FAIL (worse than release, 95% of resamples) |
| minutes without a land lab | 2.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 10.50 | 17.62 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 111.49 | 106.82 | - | worse, within noise (60% of resamples) |
| basic extractors standing at minute 4 (neg) | -6.00 | -5.38 | - | ok |
| army when the advanced lab starts (neg) | -2740.00 | -2912.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.65 | -9.61 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 11.00 | 5.25 | 0.00 | FAIL (worse than release, 92% of resamples) |
| share of started buildings dropped | 0.09 | 0.05 | 0.00 | worse, within noise (55% of resamples) |
| minutes at 200+ metal income with no gantry | 2.50 | 0.00 | 0.00 | worse, within noise (82% of resamples) |
| advanced plants standing before the first gantry | 2.50 | 1.00 | - | worse, within noise (88% of resamples) |
| defence under half its target while buildings die | 0.48 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 1.50 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| minutes without a converter | 3.96 | - | 0.00 | n/a |
| wiped bomber runs | 0.06 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 3.68 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 1.83 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.00 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.58 | 0.50 | - | worse, within noise (51% of resamples) |
| air kills worth less than the plane | 0.45 | 0.69 | - | ok |
| strike wing size at first contact (neg) | -5.50 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 1.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.05 | 0.00 | 0.00 | worse, within noise (45% of resamples) |
| ground given up share | 0.45 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.20 | -2.39 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 32.00 | 32.00 | - | ok |
| ground cleared then not built on | 0.12 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.71 | 0.52 | - | ok |
| army share (neg) | 0.53 | 0.45 | - | ok |
| share of the game stalled on energy | 0.23 | 0.34 | - | ok |
| share of the first 4 minutes stalled on energy | 0.05 | 0.05 | - | ok |
| share of the game stalled on metal | 0.14 | 0.13 | - | ok |
| -log income at 20 | -4.32 | -5.24 | - | FAIL (worse than release, 90% of resamples) |
| water-only weapons share against a fleet (neg) | 0.12 | 0.00 | - | ok |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 10.75 | - | - | n/a |
| heaviest units standing idle, longest min | 0.89 | 0.31 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 1.83 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.20 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.81 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.58 | 0.42 | - | ok |
| enemy buildings on our half, min 5-20 | 0.72 | 2.38 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.51 | -3.96 | - | ok |
| largest unit type, share of army metal | 0.24 | 0.37 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2363.30 | 1357.68 | 0.00 | worse, within noise (66% of resamples) |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (33)** over 8 games (8 of our seats, 8 release seats); 35 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
