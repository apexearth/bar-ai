<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Comet Catcher vs BARb hard: committed build plus the two early-raid fixes only", "games": 10, "W": 0, "L": 0, "w": 5, "l": 5, "inc20": 1.1, "verdict": "Best of the set: 0 lost, income at 20 86 vs 78, extractors 34.5 vs 18.9 (baseline 82 vs 83, 28.7 vs 20.3). The early fixes are not the regression."} -->
# Comet Catcher vs BARb hard: committed build plus the two early-raid fixes only

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** Variant A isolating the evening regression: bare keep in the plan and the home-shaped bare-hazard prior, nothing else.
- **Result:** 10 games: won 0, lost 0, timeouts ahead 5, behind 5; income at 20 min x1.10 ours/theirs
- **Verdict:** Best of the set: 0 lost, income at 20 86 vs 78, extractors 34.5 vs 18.9 (baseline 82 vs 83, 28.7 vs 20.3). The early fixes are not the regression.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `44c4f27531+a832c69585dc` (10 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.98 | 44c4f27531+a832c69585dc, ? | `matches/20261217-053908-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.89 | 44c4f27531+a832c69585dc, ? | `matches/20261217-054119-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.35 | 44c4f27531+a832c69585dc, ? | `matches/20261217-054321-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.25 | 44c4f27531+a832c69585dc, ? | `matches/20261217-054531-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.98 | 44c4f27531+a832c69585dc, ? | `matches/20261217-054737-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.94 | 44c4f27531+a832c69585dc, ? | `matches/20261217-054934-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.37 | 44c4f27531+a832c69585dc, ? | `matches/20261217-055131-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.32 | 44c4f27531+a832c69585dc, ? | `matches/20261217-055327-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.54 | 44c4f27531+a832c69585dc, ? | `matches/20261217-055532-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 9 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.00 | 44c4f27531+a832c69585dc, ? | `matches/20261217-055729-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.17 | 3.78 | - | ok |
| t2->4th moho (min) | 4.79 | 3.78 | 3.00 | worse, within noise (42% of resamples) |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -46.45 | -40.22 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 5.05 | - | 0.00 | n/a |
| oldest plant order min | 1.64 | - | - | n/a |
| no t2 by minute 20 | 0.50 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.85 | 0.00 | - | worse, within noise (72% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 4.30 | 2.30 | - | FAIL (worse than release, 96% of resamples) |
| mex lost to ticks by 10 min | 1.90 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.20 | 0.10 | - | worse, within noise (62% of resamples) |
| outlying extractors with no turret | 0.24 | 0.09 | 0.00 | FAIL (worse than release, 99% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 386.45 | - | - | n/a |
| second advanced plant framed before the first stood | 0.10 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 2.00 | 2.40 | - | ok |
| metal in ground guns at home by minute 5 | 191.00 | 204.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.80 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -30.00 | -187.00 | - | FAIL (worse than release, 99% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 3.20 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.00 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 50.60 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.10 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.43 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.30 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 3.40 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.84 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.46 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.10 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.48 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.50 | 0.30 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 132.50 | - | - | n/a |
| economy metal with no gun reaching it | 0.08 | 0.08 | - | ok |
| gun metal guarding less than its cost | 0.60 | 0.59 | - | ok |
| raider repeat kills /10min | 6.70 | 3.67 | 0.00 | FAIL (worse than release, 96% of resamples) |
| their mex killed /10min (neg) | -7.00 | -12.17 | - | FAIL (worse than release, 96% of resamples) |
| their army / ours, 8-12 min | 0.60 | - | - | n/a |
| lost per killed | 2.43 | 0.84 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.35 | -0.13 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.00 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.40 | - | ok |
| army joins fights late | 0.28 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 114.60 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.42 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.87 | - | - | n/a |
| building metal killed beside an idle escort | 0.24 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.65 | 0.06 | 0.00 | worse, within noise (88% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.40 | 0.00 | 0.00 | worse, within noise (87% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.68 | 0.36 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.20 | 0.12 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 2.20 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.24 | 0.08 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.68 | 0.13 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.34 | 1.23 | - | worse, within noise (74% of resamples) |
| advanced constructor elections to repair or reclaim | 0.80 | - | - | n/a |
| buildings killed unanswered | 0.05 | 0.19 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.03 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 7.40 | 9.60 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 88.18 | 119.33 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.10 | -7.30 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -3650.00 | -3805.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -13.40 | -12.36 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.00 | 1.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.08 | 0.01 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.29 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.22 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 11.40 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.55 | - | - | n/a |
| air kills worth less than the plane | 0.69 | - | - | n/a |
| strike wing size at first contact (neg) | -2.50 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.02 | - | 0.00 | n/a |
| ground given up share | 0.20 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.70 | -1.43 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.10 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.71 | - | ok |
| army share (neg) | 0.57 | 0.39 | - | ok |
| share of the game stalled on energy | 0.24 | 0.35 | - | ok |
| share of the first 4 minutes stalled on energy | 0.15 | 0.06 | - | worse, within noise (76% of resamples) |
| share of the game stalled on metal | 0.16 | 0.20 | - | ok |
| -log income at 20 | -4.47 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.04 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.75 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.55 | -5.33 | - | worse, within noise (63% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.35 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 832.50 | 745.83 | 0.00 | ok, short of aim |
| games won or ahead | 0.70 | 0.50 | - | ok |

Contract: **FAIL (22)** over 10 games (10 of our seats, 10 release seats); 19 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
