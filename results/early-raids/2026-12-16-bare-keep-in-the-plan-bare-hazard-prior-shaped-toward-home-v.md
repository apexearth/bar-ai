<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Bare keep in the plan + bare-hazard prior shaped toward home, vs v0.5.28, Comet Catcher +0, 20 min", "games": 10, "W": 0, "L": 1, "w": 3, "l": 6, "inc20": 0.59, "verdict": "Better than the committed build's x0.47: x0.74 (94 vs 127 m/s), 1 lost, 9 timeouts. Extractors at 10/14/20 15.1/23.0/23.2 vs 18.6/26.4/33.4 (baseline 13.3/15.7/23.2 vs 19.9/30.3/33.7). Starts by minute 5 5.9 vs 11.6 (baseline 5.1): the opening is still slower."} -->
# Bare keep in the plan + bare-hazard prior shaped toward home, vs v0.5.28, Comet Catcher +0, 20 min

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** Same build as the Red Comet batch, on the map where v0.5.28 out-expanded the committed build (x0.47): one flat prior read home extractors as 18% kept and the commander raised six towers before a seventh extractor.
- **Result:** 10 games: won 0, lost 1, timeouts ahead 3, behind 6; income at 20 min x0.59 ours/theirs
- **Verdict:** Better than the committed build's x0.47: x0.74 (94 vs 127 m/s), 1 lost, 9 timeouts. Extractors at 10/14/20 15.1/23.0/23.2 vs 18.6/26.4/33.4 (baseline 13.3/15.7/23.2 vs 19.9/30.3/33.7). Starts by minute 5 5.9 vs 11.6 (baseline 5.1): the opening is still slower.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (10 games); Apexplant-lane-plant-standard = `44c4f27531+90a25a8301d1` (10 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Comet Catcher Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.42 | 3808f5663a+9d4856ba76ea, 44c4f27531+90a25a8301d1 | `matches/20261217-031253-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.11 | 3808f5663a+9d4856ba76ea, 44c4f27531+90a25a8301d1 | `matches/20261217-031516-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.62 | 3808f5663a+9d4856ba76ea, 44c4f27531+90a25a8301d1 | `matches/20261217-031805-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.75 | 3808f5663a+9d4856ba76ea, 44c4f27531+90a25a8301d1 | `matches/20261217-032111-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.52 | 3808f5663a+9d4856ba76ea, 44c4f27531+90a25a8301d1 | `matches/20261217-032421-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 18.77 | - | 3808f5663a+9d4856ba76ea, 44c4f27531+90a25a8301d1 | `matches/20261217-032746-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.03 | 3808f5663a+9d4856ba76ea, 44c4f27531+90a25a8301d1 | `matches/20261217-033051-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.94 | 3808f5663a+9d4856ba76ea, 44c4f27531+90a25a8301d1 | `matches/20261217-033501-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 8 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.98 | 3808f5663a+9d4856ba76ea, 44c4f27531+90a25a8301d1 | `matches/20261217-034612-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 9 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.62 | 3808f5663a+9d4856ba76ea, 44c4f27531+90a25a8301d1 | `matches/20261217-035021-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.67 | 3.52 | - | ok |
| t2->4th moho (min) | 3.67 | 5.77 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.21 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -62.67 | -53.84 | - | ok |
| adv plant frame x | - | 1.91 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.68 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.25 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 16.00 | 45.00 | 0.00 | ok, short of aim |
| oldest plant order min | 1.61 | 1.47 | - | ok |
| no t2 by minute 20 | 0.22 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.70 | 2.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.10 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| commander about-turns, minutes 0-10 | 4.00 | 2.90 | - | worse, within noise (54% of resamples) |
| mex lost to ticks by 10 min | 0.40 | 0.30 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.25 | 0.17 | - | ok |
| outlying extractors with no turret | 0.29 | 0.17 | 0.00 | worse, within noise (66% of resamples) |
| metal spilled from a full bank | 0.00 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 395.73 | 860.22 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.14 | 0.50 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.50 | 1.30 | - | ok |
| metal in ground guns at home by minute 5 | 127.50 | 156.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 1.00 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -216.00 | -238.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 5.70 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.80 | 0.10 | - | ok |
| walkers called back before reaching their site by minute 15 | 58.70 | 64.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.00 | 1.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 3.13 | 5.27 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -0.50 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -0.50 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.30 | 4.20 | - | ok |
| nano turrets started beside two open nano frames | 2.20 | 3.60 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.82 | 3.83 | - | ok |
| basic plants framed by minute 6 | 1.00 | 1.20 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.47 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.45 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.50 | 0.30 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 115.38 | 174.40 | - | ok |
| economy metal with no gun reaching it | 0.11 | 0.07 | - | ok |
| gun metal guarding less than its cost | 0.56 | 0.64 | - | ok |
| raider repeat kills /10min | 9.13 | 6.44 | 0.00 | worse, within noise (90% of resamples) |
| their mex killed /10min (neg) | -10.65 | -12.61 | - | ok |
| their army / ours, 8-12 min | 0.44 | 0.52 | - | ok |
| lost per killed | 1.09 | 1.51 | - | ok |
| reclaimed / killed (neg) | -0.23 | -0.38 | - | FAIL (worse than release, 100% of resamples) |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.50 | -7.00 | - | FAIL (worse than release, 99% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.38 | 0.28 | - | worse, within noise (75% of resamples) |
| army joins fights late | 0.25 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 104.41 | 20.94 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.22 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.85 | 0.88 | - | ok |
| building metal killed beside an idle escort | 0.22 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.81 | 0.39 | 0.00 | worse, within noise (75% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.10 | 1.44 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.76 | 0.60 | 0.00 | FAIL (worse than release, 96% of resamples) |
| tower frames started and never finished | 0.18 | 0.16 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.09 | 0.18 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.67 | 0.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.12 | 2.09 | - | worse, within noise (50% of resamples) |
| advanced constructor elections to repair or reclaim | 0.95 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.11 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.03 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 8.60 | 9.10 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 91.79 | 107.17 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.50 | -11.20 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2420.00 | -2275.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -13.56 | -10.66 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 6.60 | 6.70 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.06 | 0.07 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.20 | 0.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.12 | 1.10 | - | ok |
| defence under half its target while buildings die | 0.27 | 0.26 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.26 | 0.00 | ok |
| wiped bomber runs | 0.25 | 0.50 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 13.44 | 13.05 | 0.00 | ok, short of aim |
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
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.65 | 0.83 | - | ok |
| air kills worth less than the plane | 0.71 | 0.83 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.25 | 0.10 | 0.00 | worse, within noise (74% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.23 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| ground given up share | 0.24 | 0.21 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.03 | -0.98 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.30 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.10 | 0.10 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.77 | - | ok |
| army share (neg) | 0.54 | 0.39 | - | ok |
| share of the game stalled on energy | 0.38 | 0.38 | - | ok |
| share of the first 4 minutes stalled on energy | 0.11 | 0.04 | - | worse, within noise (65% of resamples) |
| share of the game stalled on metal | 0.22 | 0.20 | - | ok |
| -log income at 20 | -4.44 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.40 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.13 | 33.60 | - | ok |
| same costly building started again unpaid /10min | 0.55 | 2.17 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.43 | -5.72 | - | worse, within noise (73% of resamples) |
| largest unit type, share of army metal | 0.23 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 900.00 | 1194.44 | 0.00 | ok, short of aim |
| games won or ahead | 0.20 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (13)** over 10 games (10 of our seats, 10 release seats); 31 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
