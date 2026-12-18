<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Isthmus Armada: a new plant's constructors credited only with the spots they reach", "games": 7, "W": 1, "L": 2, "w": 2, "l": 2, "inc20": 0.63, "verdict": "Shipyard 1.1 min -> 2.6-5.9 min (ship constructor reaches 6 of 88 spots); 3 of 7 ahead at minute 20 (305/124, 493/164, 332/281), 2 lost to early bot rushes (minute 12), 2 starved; old code 0 of 5 ahead"} -->
# Isthmus Armada: a new plant's constructors credited only with the spots they reach

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Same probes plus ConReachShare in the plan's constructor hands (eta.as)
- **Result:** 7 games: won 1, lost 2, timeouts ahead 2, behind 2; income at 20 min x0.63 ours/theirs
- **Verdict:** Shipyard 1.1 min -> 2.6-5.9 min (ship constructor reaches 6 of 88 spots); 3 of 7 ahead at minute 20 (305/124, 493/164, 332/281), 2 lost to early bot rushes (minute 12), 2 starved; old code 0 of 5 ahead
- **Game build tested:** test-32279-1d0dc3b (7 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `9ddeadd3ed+8641c633a164` (7 games); BARb-stable-hard = `?` (7 games)
- **Maps:** Supreme Isthmus v2.1
- **Sides:** Armada; **bonus:** 50; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Supreme Isthmus v2.1 --minutes 25 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 11.9 | - | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-171257-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x0.12 | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-171415-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Supreme Isthmus v2.1 | Armada | None | 0 | w | 25.0 | x1.94 | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-171633-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x0.12 | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-171950-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Supreme Isthmus v2.1 | Armada | None | 0 | W | 23.66 | x2.68 | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-171334-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 12.39 | - | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-171645-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Supreme Isthmus v2.1 | Armada | None | 0 | w | 25.0 | x1.24 | 9ddeadd3ed+8641c633a164, ? | `matches/20261218-171817-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.70 | 12.89 | - | ok |
| t2->4th moho (min) | 2.97 | 12.89 | 3.00 | ok |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -72.00 | -46.98 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 565.67 | - | 0.00 | n/a |
| oldest plant order min | 1.70 | - | - | n/a |
| no t2 by minute 20 | 0.40 | 0.00 | - | FAIL (worse than release, 91% of resamples) |
| frozen minutes | 0.29 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.07 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.29 | 0.00 | 0.00 | FAIL (worse than release, 92% of resamples) |
| commander about-turns, minutes 0-10 | 2.71 | 3.86 | - | ok |
| mex lost to ticks by 10 min | 2.57 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.62 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.78 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.17 | 0.01 | - | FAIL (worse than release, 100% of resamples) |
| mean metal banked, minutes 2 to 15 | 948.55 | - | - | n/a |
| second advanced plant framed before the first stood | 0.33 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 2.43 | 1.71 | - | ok |
| metal in ground guns at home by minute 5 | 206.43 | 145.71 | - | worse, within noise (54% of resamples) |
| radars and ground guns standing by minute 2 | 0.43 | 0.57 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -80.00 | -370.71 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.71 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 115.71 | 525.71 | - | ok |
| extractors short of the opponent at minute 5 | 0.43 | 1.00 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.00 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 30.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.14 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.90 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 13.86 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| nano turrets started beside two open nano frames | 4.43 | 0.00 | - | FAIL (worse than release, 90% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 2.98 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| basic plants framed by minute 6 | 2.29 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.74 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.14 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.29 | - | - | n/a |
| fusions short of the opponent at minute 20 | 2.40 | 0.60 | 0.00 | worse, within noise (84% of resamples) |
| seconds a fusion takes to build | 74.76 | - | - | n/a |
| economy metal with no gun reaching it | 0.54 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.38 | 0.47 | - | ok |
| raider repeat kills /10min | 6.96 | 1.27 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -2.59 | -9.80 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.12 | - | - | n/a |
| lost per killed | 2.34 | 0.60 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.20 | -0.06 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -6.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.36 | 0.33 | - | ok |
| army joins fights late | 0.22 | 0.33 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 65.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.76 | - | - | n/a |
| building metal killed beside an idle escort | 0.18 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.82 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.06 | 0.00 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.86 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.12 | 0.06 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.29 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.21 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 1.00 | 0.00 | 0.00 | worse, within noise (78% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.07 | 0.16 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.59 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.66 | 2.33 | - | worse, within noise (86% of resamples) |
| advanced constructor elections to repair or reclaim | 0.18 | - | - | n/a |
| buildings killed unanswered | 0.08 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.33 | 0.00 | ok, short of aim |
| army off the line | 0.19 | 0.07 | - | FAIL (worse than release, 98% of resamples) |
| minutes without a land lab | 1.94 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 6.00 | 18.71 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 115.88 | 123.83 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.86 | -5.29 | - | ok |
| army when the advanced lab starts (neg) | -2650.00 | -4860.00 | - | worse, within noise (89% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.71 | -9.77 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 6.29 | 2.71 | 0.00 | FAIL (worse than release, 98% of resamples) |
| share of started buildings dropped | 0.09 | 0.02 | 0.00 | FAIL (worse than release, 93% of resamples) |
| minutes at 200+ metal income with no gantry | 2.57 | 0.29 | 0.00 | FAIL (worse than release, 91% of resamples) |
| advanced plants standing before the first gantry | 3.33 | 1.14 | - | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.37 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.57 | 0.00 | 0.00 | worse, within noise (63% of resamples) |
| minutes without a converter | -0.46 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 7.81 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.87 | - | - | n/a |
| air kills worth less than the plane | 0.89 | - | - | n/a |
| strike wing size at first contact (neg) | -1.50 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.39 | - | 0.00 | n/a |
| ground given up share | 0.33 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.33 | -2.08 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 1.57 | 0.00 | 0.00 | FAIL (worse than release, 91% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.81 | 0.78 | - | ok |
| army share (neg) | 0.50 | 0.43 | - | ok |
| share of the game stalled on energy | 0.30 | 0.14 | - | worse, within noise (79% of resamples) |
| share of the first 4 minutes stalled on energy | 0.02 | 0.04 | - | ok |
| share of the game stalled on metal | 0.22 | 0.02 | - | FAIL (worse than release, 98% of resamples) |
| -log income at 20 | -5.90 | -5.68 | - | ok |
| water-only weapons share against a fleet (neg) | 0.01 | 0.00 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.33 | 0.67 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.69 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.19 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.54 | 0.46 | - | ok |
| enemy buildings on our half, min 5-20 | 2.64 | 2.36 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.85 | -3.32 | - | worse, within noise (78% of resamples) |
| largest unit type, share of army metal | 0.43 | 0.33 | - | worse, within noise (70% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 897.92 | 1602.27 | 0.00 | ok, short of aim |
| games won or ahead | 0.43 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (31)** over 7 games (7 of our seats, 7 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
