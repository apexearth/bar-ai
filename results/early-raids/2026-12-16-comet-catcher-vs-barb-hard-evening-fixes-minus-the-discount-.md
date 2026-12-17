<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Comet Catcher vs BARb hard: evening fixes minus the discount, plus the stay-on-frame energy and arrival price", "games": 10, "W": 0, "L": 0, "w": 3, "l": 7, "inc20": 0.88, "verdict": "Recovered: 0 lost, income at 20 96 vs 93 (full tree with the discount 67 vs 93; committed build 82 vs 83). Extractors 26.4 vs 23.4."} -->
# Comet Catcher vs BARb hard: evening fixes minus the discount, plus the stay-on-frame energy and arrival price

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** Regression check after removing the spendable-metal discount from the plan.
- **Result:** 10 games: won 0, lost 0, timeouts ahead 3, behind 7; income at 20 min x0.88 ours/theirs
- **Verdict:** Recovered: 0 lost, income at 20 96 vs 93 (full tree with the discount 67 vs 93; committed build 82 vs 83). Extractors 26.4 vs 23.4.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `44c4f27531+895591dd3ed1` (10 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.63 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-060020-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x3.12 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-060218-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.38 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-060421-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.54 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-060622-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.57 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-060833-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.51 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-061033-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.50 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-061235-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.38 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-061440-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.69 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-061650-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 9 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.80 | 44c4f27531+895591dd3ed1, ? | `matches/20261217-061905-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.67 | 4.41 | - | ok |
| t2->4th moho (min) | 2.67 | 4.41 | 3.00 | ok |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -41.59 | -45.02 | - | worse, within noise (47% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 1.74 | - | - | n/a |
| no t2 by minute 20 | 0.40 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.60 | 0.00 | - | worse, within noise (58% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.40 | 3.50 | - | worse, within noise (86% of resamples) |
| mex lost to ticks by 10 min | 2.00 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.26 | 0.12 | - | FAIL (worse than release, 95% of resamples) |
| outlying extractors with no turret | 0.36 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 271.63 | - | - | n/a |
| second advanced plant framed before the first stood | 0.12 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.20 | 0.00 | n/a |
| ground guns at home by minute 5 | 1.80 | 1.60 | - | ok |
| metal in ground guns at home by minute 5 | 153.00 | 136.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.10 | 0.20 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -45.00 | -425.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.40 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.90 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 54.20 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.14 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.80 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.60 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.90 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.10 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.52 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.30 | 0.00 | - | worse, within noise (51% of resamples) |
| constructors owed an escort that hold one (neg) | -0.42 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.80 | 0.00 | 0.00 | FAIL (worse than release, 92% of resamples) |
| seconds a fusion takes to build | 86.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.12 | 0.10 | - | ok |
| gun metal guarding less than its cost | 0.53 | 0.62 | - | ok |
| raider repeat kills /10min | 9.80 | 2.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.25 | -16.33 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.62 | - | - | n/a |
| lost per killed | 2.15 | 0.65 | - | FAIL (worse than release, 99% of resamples) |
| reclaimed / killed (neg) | -0.37 | -0.19 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.00 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.31 | - | worse, within noise (74% of resamples) |
| army joins fights late | 0.28 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 126.35 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.80 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.84 | - | - | n/a |
| building metal killed beside an idle escort | 0.30 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.95 | 0.17 | 0.00 | FAIL (worse than release, 96% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.60 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.68 | 0.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.22 | 0.10 | 0.00 | worse, within noise (66% of resamples) |
| half-built frames left with nobody building | 0.50 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.11 | 0.05 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.62 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.09 | 1.44 | - | FAIL (worse than release, 96% of resamples) |
| advanced constructor elections to repair or reclaim | 1.00 | - | - | n/a |
| buildings killed unanswered | 0.06 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.03 | - | ok |
| minutes without a land lab | 0.14 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 7.00 | 11.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 99.36 | 78.06 | - | FAIL (worse than release, 95% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.10 | -6.50 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2962.50 | -3030.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -14.44 | -12.04 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 5.50 | 1.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.06 | 0.01 | 0.00 | worse, within noise (76% of resamples) |
| minutes at 200+ metal income with no gantry | 0.20 | 0.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.14 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.41 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.25 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 10.96 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.58 | - | - | n/a |
| air kills worth less than the plane | 0.61 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.04 | - | 0.00 | n/a |
| ground given up share | 0.18 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.98 | -1.26 | - | worse, within noise (86% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.20 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.65 | - | ok |
| army share (neg) | 0.57 | 0.33 | - | ok |
| share of the game stalled on energy | 0.30 | 0.33 | - | ok |
| share of the first 4 minutes stalled on energy | 0.22 | 0.04 | - | FAIL (worse than release, 99% of resamples) |
| share of the game stalled on metal | 0.20 | 0.22 | - | ok |
| -log income at 20 | -4.12 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.17 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.36 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.05 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.50 | -6.89 | - | FAIL (worse than release, 98% of resamples) |
| largest unit type, share of army metal | 0.22 | 0.27 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 797.50 | 595.83 | 0.00 | ok, short of aim |
| games won or ahead | 0.40 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (27)** over 10 games (10 of our seats, 10 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
