<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Front line across the middle, valued by the extractors standing behind it", "games": 20, "W": 1, "L": 0, "w": 7, "l": 12, "inc20": 0.59, "verdict": "Kept for now, inside noise. 1 win, 7 ahead, 12 behind (re-run without the line: 0, 4, 15); income at 20 x0.59 (x0.55), but our own metal at 10/14/20 29.3/32.6/43.4 against 25.7/46.0/58.4. Guns moved forward a little: mean position 0.22 -> 0.27, middle share 0.13 -> 0.17 (BARb 0.28), army lost to towers 2,458 -> 2,131. The line is never whole: its weakest slot holds 0 in every game at minutes 10 and 19, so guards behind it kept their full value."} -->
# Front line across the middle, valued by the extractors standing behind it

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** The front line with the two fixes from the broken first batch: slot value from extractors standing on our half, no spot-table refresh. +0 vs BARb hard, Red Comet, 20 min.
- **Result:** 20 games: won 1, lost 0, timeouts ahead 7, behind 12; income at 20 min x0.59 ours/theirs
- **Verdict:** Kept for now, inside noise. 1 win, 7 ahead, 12 behind (re-run without the line: 0, 4, 15); income at 20 x0.59 (x0.55), but our own metal at 10/14/20 29.3/32.6/43.4 against 25.7/46.0/58.4. Guns moved forward a little: mean position 0.22 -> 0.27, middle share 0.13 -> 0.17 (BARb 0.28), army lost to towers 2,458 -> 2,131. The line is never whole: its weakest slot holds 0 in every game at minutes 10 and 19, so guards behind it kept their full value.
- **Game build tested:** test-32189-2da8472 (20 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `c23542b4a2+5d151df9a693` (10 games); Apexplant-lane-plant-standard = `c23542b4a2+5d151df9a693` (10 games); BARb-stable-hard = `?` (20 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.02 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-003303-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.67 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-003304-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | W | 19.47 | - | ?, c23542b4a2+5d151df9a693 | `matches/20261217-003440-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.28 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-003441-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.99 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-003617-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.32 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-003619-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.44 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-003755-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.21 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-003756-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.20 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-003935-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.33 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-003935-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.42 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-004107-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.56 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-004112-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 12 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.15 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-004244-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 13 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.48 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-004249-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 14 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.06 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-004418-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 15 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.37 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-004425-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 16 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.64 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-004554-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 17 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.44 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-004600-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 18 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.46 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-004729-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 19 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.52 | ?, c23542b4a2+5d151df9a693 | `matches/20261217-004735-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.27 | 3.93 | - | ok |
| t2->4th moho (min) | 4.10 | 3.93 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -27.95 | -37.06 | - | FAIL (worse than release, 92% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.14 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.24 | - | - | n/a |
| no t2 by minute 20 | 0.32 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.80 | 0.00 | - | worse, within noise (90% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.55 | 4.30 | - | worse, within noise (63% of resamples) |
| mex lost to ticks by 10 min | 1.60 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.13 | 0.09 | - | ok |
| outlying extractors with no turret | 0.26 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 163.23 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 4.20 | 2.70 | - | FAIL (worse than release, 93% of resamples) |
| metal in ground guns at home by minute 5 | 357.00 | 229.50 | - | FAIL (worse than release, 98% of resamples) |
| radars and ground guns standing by minute 2 | 1.40 | 0.65 | 0.00 | worse, within noise (86% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -139.75 | -397.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.90 | 0.10 | 0.00 | FAIL (worse than release, 99% of resamples) |
| extractor trips dropped by minute 5 | 1.95 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| walkers called back before reaching their site by minute 15 | 45.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.05 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.89 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.05 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.50 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.29 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.05 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.40 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.05 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.45 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.20 | 0.10 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 203.25 | - | - | n/a |
| economy metal with no gun reaching it | 0.09 | 0.03 | - | ok |
| gun metal guarding less than its cost | 0.43 | 0.53 | - | ok |
| raider repeat kills /10min | 8.05 | 3.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.95 | -10.81 | - | FAIL (worse than release, 98% of resamples) |
| their army / ours, 8-12 min | 0.66 | - | - | n/a |
| lost per killed | 2.08 | 0.86 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.43 | -0.10 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.40 | 0.29 | - | worse, within noise (85% of resamples) |
| army joins fights late | 0.24 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 115.66 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.61 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.82 | - | - | n/a |
| building metal killed beside an idle escort | 0.19 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.59 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.33 | 0.03 | 0.00 | FAIL (worse than release, 91% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.56 | 0.38 | 0.00 | FAIL (worse than release, 97% of resamples) |
| tower frames started and never finished | 0.18 | 0.12 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.17 | 0.28 | - | worse, within noise (49% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.68 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.80 | 1.97 | - | FAIL (worse than release, 99% of resamples) |
| advanced constructor elections to repair or reclaim | 0.96 | - | - | n/a |
| buildings killed unanswered | 0.09 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 9.05 | 12.05 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 98.71 | 101.38 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.30 | -6.10 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2450.00 | -2745.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.36 | -12.52 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 2.75 | 1.60 | 0.00 | worse, within noise (62% of resamples) |
| share of started buildings dropped | 0.07 | 0.02 | 0.00 | FAIL (worse than release, 93% of resamples) |
| minutes at 200+ metal income with no gantry | 0.10 | 0.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.06 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.25 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.09 | - | 0.00 | n/a |
| wiped bomber runs | 0.19 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 11.22 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.53 | - | - | n/a |
| air kills worth less than the plane | 0.78 | - | - | n/a |
| strike wing size at first contact (neg) | -1.50 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.07 | - | 0.00 | n/a |
| ground given up share | 0.16 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.12 | -1.36 | - | worse, within noise (80% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.71 | - | ok |
| army share (neg) | 0.56 | 0.39 | - | ok |
| share of the game stalled on energy | 0.38 | 0.37 | - | ok |
| share of the first 4 minutes stalled on energy | 0.21 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.27 | 0.28 | - | ok |
| -log income at 20 | -3.59 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.13 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.13 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.13 | -7.69 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.25 | 0.32 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 646.25 | 836.11 | 0.00 | ok, short of aim |
| games won or ahead | 0.30 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (27)** over 20 games (20 of our seats, 20 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
