<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Team front line + commander trip price + army share 0.15 vs BARb hard, Red Comet +0", "games": 10, "W": 0, "L": 0, "w": 2, "l": 8, "inc20": 0.52, "verdict": "Same behaviour as the sha batch, read as noise: the commander trip price did not move the commander (minutes 0-10 farthest 2,726 vs 2,744, walked 12,078 vs 11,224, far orders 1.4 vs 1.8) and in a 1v1 the team line is the old line. x0.52 here vs x0.71 there is the spread of two 10-game batches of one build. Newly measured: BARb fields its first T2 combat unit at minute 10.7 (median) and 3,852 m of T2 combat units by 20; we 18.6 and 492."} -->
# Team front line + commander trip price + army share 0.15 vs BARb hard, Red Comet +0

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** Newest code (7573e8fc plus the team front line) with --ai-option apex_share_army=0.15, against BARb hard at +0, 20 minutes; compare with the same setting on 53be2a66 (sha).
- **Result:** 10 games: won 0, lost 0, timeouts ahead 2, behind 8; income at 20 min x0.52 ours/theirs
- **Verdict:** Same behaviour as the sha batch, read as noise: the commander trip price did not move the commander (minutes 0-10 farthest 2,726 vs 2,744, walked 12,078 vs 11,224, far orders 1.4 vs 1.8) and in a 1v1 the team line is the old line. x0.52 here vs x0.71 there is the spread of two 10-game batches of one build. Newly measured: BARb fields its first T2 combat unit at minute 10.7 (median) and 3,852 m of T2 combat units by 20; we 18.6 and 492.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `7573e8fcc0+177c765928b0` (10 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada --ai-option apex_share_army=0.15`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.14 | 7573e8fcc0+177c765928b0, ? | `matches/20261217-012827-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.53 | 7573e8fcc0+177c765928b0, ? | `matches/20261217-013007-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.45 | 7573e8fcc0+177c765928b0, ? | `matches/20261217-013203-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.21 | 7573e8fcc0+177c765928b0, ? | `matches/20261217-013341-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.36 | 7573e8fcc0+177c765928b0, ? | `matches/20261217-013524-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.13 | 7573e8fcc0+177c765928b0, ? | `matches/20261217-013715-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.94 | 7573e8fcc0+177c765928b0, ? | `matches/20261217-013901-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.28 | 7573e8fcc0+177c765928b0, ? | `matches/20261217-014045-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.46 | 7573e8fcc0+177c765928b0, ? | `matches/20261217-014228-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.43 | 7573e8fcc0+177c765928b0, ? | `matches/20261217-014413-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.66 | 4.62 | - | ok |
| t2->4th moho (min) | 4.19 | 4.62 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -34.48 | -33.54 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.27 | - | - | n/a |
| no t2 by minute 20 | 0.20 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.80 | 0.00 | - | worse, within noise (88% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.10 | 4.60 | - | ok |
| mex lost to ticks by 10 min | 2.30 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.09 | 0.06 | - | ok |
| outlying extractors with no turret | 0.15 | 0.08 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 179.43 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.20 | 0.00 | n/a |
| ground guns at home by minute 5 | 5.00 | 3.60 | - | worse, within noise (64% of resamples) |
| metal in ground guns at home by minute 5 | 456.50 | 306.00 | - | worse, within noise (88% of resamples) |
| radars and ground guns standing by minute 2 | 1.60 | 0.60 | 0.00 | FAIL (worse than release, 98% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -35.00 | -456.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.30 | 0.00 | 0.00 | worse, within noise (80% of resamples) |
| extractor trips dropped by minute 5 | 3.20 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 57.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.21 | 0.00 | - | worse, within noise (78% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.30 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 1.20 | 0.00 | - | worse, within noise (65% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.52 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.10 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.42 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.20 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.23 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.40 | 0.30 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 119.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.10 | 0.02 | - | ok |
| gun metal guarding less than its cost | 0.50 | 0.52 | - | ok |
| raider repeat kills /10min | 11.95 | 2.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.10 | -14.44 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.12 | - | - | n/a |
| lost per killed | 2.65 | 0.68 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.39 | -0.26 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.48 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.23 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 148.15 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.61 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.79 | - | - | n/a |
| building metal killed beside an idle escort | 0.17 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 3.05 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.60 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.52 | 0.31 | 0.00 | FAIL (worse than release, 98% of resamples) |
| tower frames started and never finished | 0.19 | 0.10 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.21 | 0.24 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.64 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.02 | 2.04 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.94 | - | - | n/a |
| buildings killed unanswered | 0.07 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.04 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 9.30 | 11.30 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 91.46 | 94.63 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.00 | -6.30 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1590.00 | -2250.00 | - | worse, within noise (88% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -11.91 | -12.13 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.10 | 1.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.08 | 0.02 | 0.00 | worse, within noise (86% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.11 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.31 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.39 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 15.36 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.70 | - | - | n/a |
| air kills worth less than the plane | 0.72 | - | - | n/a |
| strike wing size at first contact (neg) | -1.25 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.08 | - | 0.00 | n/a |
| ground given up share | 0.20 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.69 | -1.51 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.77 | - | ok |
| army share (neg) | 0.48 | 0.40 | - | ok |
| share of the game stalled on energy | 0.31 | 0.38 | - | ok |
| share of the first 4 minutes stalled on energy | 0.09 | 0.10 | - | ok |
| share of the game stalled on metal | 0.15 | 0.25 | - | ok |
| -log income at 20 | -3.57 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.15 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.15 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.15 | -11.22 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.33 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 527.50 | 765.28 | 0.00 | ok, short of aim |
| games won or ahead | 0.10 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (24)** over 10 games (10 of our seats, 10 release seats); 20 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
