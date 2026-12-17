<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Comet Catcher vs BARb hard: checkpoint c8c32ae5", "games": 10, "W": 0, "L": 0, "w": 5, "l": 5, "inc20": 1.14, "verdict": "0 lost, income at 20 94 vs 82, extractors 29.4 vs 21.8: ahead, as the committed-build baselines were."} -->
# Comet Catcher vs BARb hard: checkpoint c8c32ae5

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** The committed checkpoint on the map the discount regressed.
- **Result:** 10 games: won 0, lost 0, timeouts ahead 5, behind 5; income at 20 min x1.14 ours/theirs
- **Verdict:** 0 lost, income at 20 94 vs 82, extractors 29.4 vs 21.8: ahead, as the committed-build baselines were.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `44c4f27531+5beff5d0d6b7` (10 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.24 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-062257-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.08 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-062526-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x6.47 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-062759-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.92 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-063016-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.54 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-063215-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.43 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-063415-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.59 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-063608-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.55 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-063758-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.35 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-063951-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 9 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.40 | 44c4f27531+5beff5d0d6b7, ? | `matches/20261217-064149-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.45 | 5.49 | - | ok |
| t2->4th moho (min) | 2.19 | 5.49 | 3.00 | ok |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -46.00 | -40.36 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 52.50 | - | 0.00 | n/a |
| oldest plant order min | 1.56 | - | - | n/a |
| no t2 by minute 20 | 0.10 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.30 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 4.70 | 2.60 | - | FAIL (worse than release, 96% of resamples) |
| mex lost to ticks by 10 min | 2.80 | 0.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.36 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.45 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 431.66 | - | - | n/a |
| second advanced plant framed before the first stood | 0.20 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 1.90 | 1.80 | - | ok |
| metal in ground guns at home by minute 5 | 161.50 | 153.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.60 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -55.00 | -339.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 3.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.70 | 0.00 | - | FAIL (worse than release, 94% of resamples) |
| walkers called back before reaching their site by minute 15 | 78.40 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 3.43 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.70 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 4.40 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.54 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.20 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.71 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.90 | 0.00 | - | worse, within noise (67% of resamples) |
| constructors owed an escort that hold one (neg) | -0.46 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.60 | 0.10 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 127.17 | - | - | n/a |
| economy metal with no gun reaching it | 0.16 | 0.05 | - | worse, within noise (56% of resamples) |
| gun metal guarding less than its cost | 0.62 | 0.57 | - | ok |
| raider repeat kills /10min | 10.20 | 3.78 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -7.30 | -18.44 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.69 | - | - | n/a |
| lost per killed | 2.54 | 1.16 | - | FAIL (worse than release, 99% of resamples) |
| reclaimed / killed (neg) | -0.42 | -0.18 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.38 | 0.27 | - | worse, within noise (82% of resamples) |
| army joins fights late | 0.33 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 176.95 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.73 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.88 | - | - | n/a |
| building metal killed beside an idle escort | 0.26 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.65 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.25 | 0.11 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.79 | 0.42 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.21 | 0.14 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.50 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.06 | 0.04 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.11 | 0.07 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.66 | 0.15 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.08 | 1.26 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.00 | - | - | n/a |
| buildings killed unanswered | 0.07 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.02 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.00 | 8.60 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 87.88 | 111.82 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.60 | -7.60 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2685.00 | -3395.00 | - | worse, within noise (71% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -11.66 | -11.45 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 6.60 | 2.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.13 | 0.05 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 0.20 | 0.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.40 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.32 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.75 | - | 0.00 | n/a |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 11.52 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.71 | - | - | n/a |
| air kills worth less than the plane | 0.49 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.05 | - | 0.00 | n/a |
| ground given up share | 0.19 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.83 | -1.44 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.10 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.63 | - | ok |
| army share (neg) | 0.52 | 0.40 | - | ok |
| share of the game stalled on energy | 0.32 | 0.29 | - | ok |
| share of the first 4 minutes stalled on energy | 0.19 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.21 | 0.15 | - | worse, within noise (64% of resamples) |
| -log income at 20 | -4.60 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.84 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.70 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.35 | -6.00 | - | worse, within noise (81% of resamples) |
| largest unit type, share of army metal | 0.22 | 0.27 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 915.00 | 1043.06 | 0.00 | ok, short of aim |
| games won or ahead | 0.60 | 0.50 | - | ok |

Contract: **FAIL (28)** over 10 games (10 of our seats, 10 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
