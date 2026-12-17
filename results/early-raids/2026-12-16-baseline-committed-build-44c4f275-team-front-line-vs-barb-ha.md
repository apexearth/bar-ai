<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Baseline: committed build (44c4f275, team front line) vs BARb hard, Carrot Mountains v2.0 1v1 +0, 20 min", "games": 10, "W": 1, "L": 0, "w": 9, "l": 0, "inc20": 2.56, "verdict": "Ahead on this map: 1 won, 9 ahead, 0 behind, x2.56; extractors at 20 54.6 vs 22.6, level at 10 (12.9 each). Against BARb hard the build is ahead on Carrot and Comet Catcher and behind on Red Comet (small, raid-heavy)."} -->
# Baseline: committed build (44c4f275, team front line) vs BARb hard, Carrot Mountains v2.0 1v1 +0, 20 min

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** Third map for the goal's spread; committed build, no options.
- **Result:** 10 games: won 1, lost 0, timeouts ahead 9, behind 0; income at 20 min x2.56 ours/theirs
- **Verdict:** Ahead on this map: 1 won, 9 ahead, 0 behind, x2.56; extractors at 20 54.6 vs 22.6, level at 10 (12.9 each). Against BARb hard the build is ahead on Carrot and Comet Catcher and behind on Red Comet (small, raid-heavy).
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `44c4f27531+16eae5016402` (10 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Carrot Mountains v2.0
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Carrot Mountains v2.0 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Carrot Mountains v2.0 | Armada | None | 0 | w | 20.0 | x1.67 | 44c4f27531+16eae5016402, ? | `matches/20261217-024729-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Carrot Mountains v2.0 | Armada | None | 0 | w | 20.0 | x4.58 | 44c4f27531+16eae5016402, ? | `matches/20261217-024940-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Carrot Mountains v2.0 | Armada | None | 0 | w | 20.0 | x3.54 | 44c4f27531+16eae5016402, ? | `matches/20261217-025147-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Carrot Mountains v2.0 | Armada | None | 0 | w | 20.0 | x6.07 | 44c4f27531+16eae5016402, ? | `matches/20261217-025409-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Carrot Mountains v2.0 | Armada | None | 0 | w | 20.0 | x2.54 | 44c4f27531+16eae5016402, ? | `matches/20261217-025627-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Carrot Mountains v2.0 | Armada | None | 0 | W | 19.05 | - | 44c4f27531+16eae5016402, ? | `matches/20261217-025841-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Armada | None | 0 | w | 20.0 | x1.29 | 44c4f27531+16eae5016402, ? | `matches/20261217-030049-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Carrot Mountains v2.0 | Armada | None | 0 | w | 20.0 | x1.25 | 44c4f27531+16eae5016402, ? | `matches/20261217-030311-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 8 | Carrot Mountains v2.0 | Armada | None | 0 | w | 20.0 | x3.72 | 44c4f27531+16eae5016402, ? | `matches/20261217-030530-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 9 | Carrot Mountains v2.0 | Armada | None | 0 | w | 20.0 | x1.86 | 44c4f27531+16eae5016402, ? | `matches/20261217-030812-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.84 | 2.28 | - | ok |
| t2->4th moho (min) | 2.21 | 2.28 | 3.00 | ok |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -51.69 | -43.98 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 21.43 | - | 0.00 | n/a |
| oldest plant order min | 1.44 | - | - | n/a |
| no t2 by minute 20 | 0.11 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.60 | 0.00 | - | worse, within noise (64% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.40 | 2.70 | - | FAIL (worse than release, 98% of resamples) |
| mex lost to ticks by 10 min | 1.20 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| extractors with no turret reaching them | 0.30 | 0.19 | - | worse, within noise (58% of resamples) |
| outlying extractors with no turret | 0.37 | 0.15 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.03 | 0.03 | - | ok |
| mean metal banked, minutes 2 to 15 | 522.94 | - | - | n/a |
| second advanced plant framed before the first stood | 0.50 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.17 | 0.00 | n/a |
| ground guns at home by minute 5 | 3.00 | 0.90 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 255.00 | 76.50 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 2.00 | 0.40 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -105.50 | -312.00 | - | FAIL (worse than release, 99% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 0.40 | 0.40 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.40 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 47.90 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 4.14 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.30 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 2.00 | 0.00 | - | worse, within noise (89% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.93 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.44 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.41 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.00 | 0.00 | 0.00 | ok |
| seconds a fusion takes to build | 108.67 | - | - | n/a |
| economy metal with no gun reaching it | 0.13 | 0.07 | - | ok |
| gun metal guarding less than its cost | 0.47 | 0.62 | - | ok |
| raider repeat kills /10min | 6.19 | 5.17 | 0.00 | worse, within noise (63% of resamples) |
| their mex killed /10min (neg) | -6.24 | -11.94 | - | FAIL (worse than release, 95% of resamples) |
| their army / ours, 8-12 min | 0.61 | - | - | n/a |
| lost per killed | 1.65 | 2.02 | - | ok |
| reclaimed / killed (neg) | -0.25 | -0.01 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.35 | - | worse, within noise (55% of resamples) |
| army joins fights late | 0.23 | 0.19 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 135.29 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.17 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.93 | - | - | n/a |
| building metal killed beside an idle escort | 0.23 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.93 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.30 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.75 | 0.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.21 | 0.12 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.03 | 0.00 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.69 | 0.45 | 0.00 | FAIL (worse than release, 95% of resamples) |
| minutes until a lost extractor spot is retaken | 3.04 | 1.87 | - | worse, within noise (63% of resamples) |
| advanced constructor elections to repair or reclaim | 0.56 | - | - | n/a |
| buildings killed unanswered | 0.18 | 0.26 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.16 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 7.90 | 14.20 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 83.59 | 85.73 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.80 | -4.80 | - | ok |
| army when the advanced lab starts (neg) | -3117.50 | -4497.50 | - | worse, within noise (87% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.79 | -14.72 | - | worse, within noise (82% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 5.60 | 2.80 | 0.00 | worse, within noise (87% of resamples) |
| share of started buildings dropped | 0.06 | 0.07 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.40 | 0.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.78 | 1.12 | - | worse, within noise (70% of resamples) |
| defence under half its target while buildings die | 0.23 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.20 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.17 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 11.98 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.47 | - | - | n/a |
| air kills worth less than the plane | 0.90 | - | - | n/a |
| strike wing size at first contact (neg) | -1.50 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.03 | - | 0.00 | n/a |
| ground given up share | 0.21 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.72 | -1.51 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.10 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.63 | 0.83 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.48 | 0.56 | - | worse, within noise (85% of resamples) |
| share of the game stalled on energy | 0.21 | 0.21 | - | ok |
| share of the first 4 minutes stalled on energy | 0.24 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.12 | 0.09 | - | ok |
| -log income at 20 | -4.76 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.92 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.16 | -3.50 | - | worse, within noise (79% of resamples) |
| largest unit type, share of army metal | 0.19 | 0.41 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 523.75 | 675.00 | 0.00 | ok, short of aim |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (21)** over 10 games (10 of our seats, 10 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
