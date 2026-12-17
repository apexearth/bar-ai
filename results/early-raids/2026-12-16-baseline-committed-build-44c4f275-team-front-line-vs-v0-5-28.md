<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Baseline: committed build (44c4f275, team front line) vs v0.5.28, Comet Catcher Remake 1.8 +0, 20 min", "games": 10, "W": 0, "L": 1, "w": 2, "l": 7, "inc20": 0.47, "verdict": "Behind on this map: x0.47, extractors at 10/14/20 13.3/15.7/23.2 vs 19.9/30.3/33.7. The release opens faster: extractor starts by minute 3/5 3.4/5.1 vs 7.1/11.1, constructors by 3/5 2.1/5.0 vs 3.2/6.4."} -->
# Baseline: committed build (44c4f275, team front line) vs v0.5.28, Comet Catcher Remake 1.8 +0, 20 min

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** Second map for the release matchup; committed build, no options.
- **Result:** 10 games: won 0, lost 1, timeouts ahead 2, behind 7; income at 20 min x0.47 ours/theirs
- **Verdict:** Behind on this map: x0.47, extractors at 10/14/20 13.3/15.7/23.2 vs 19.9/30.3/33.7. The release opens faster: extractor starts by minute 3/5 3.4/5.1 vs 7.1/11.1, constructors by 3/5 2.1/5.0 vs 3.2/6.4.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (10 games); Apexplant-lane-plant-standard = `44c4f27531+16eae5016402` (10 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Comet Catcher Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.55 | 3808f5663a+9d4856ba76ea, 44c4f27531+16eae5016402 | `matches/20261217-024748-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | L | 14.32 | - | 3808f5663a+9d4856ba76ea, 44c4f27531+16eae5016402 | `matches/20261217-025004-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.38 | 3808f5663a+9d4856ba76ea, 44c4f27531+16eae5016402 | `matches/20261217-025137-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.23 | 3808f5663a+9d4856ba76ea, 44c4f27531+16eae5016402 | `matches/20261217-025345-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.31 | 3808f5663a+9d4856ba76ea, 44c4f27531+16eae5016402 | `matches/20261217-025558-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.28 | 3808f5663a+9d4856ba76ea, 44c4f27531+16eae5016402 | `matches/20261217-025813-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.55 | 3808f5663a+9d4856ba76ea, 44c4f27531+16eae5016402 | `matches/20261217-030032-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.35 | 3808f5663a+9d4856ba76ea, 44c4f27531+16eae5016402 | `matches/20261217-030259-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 8 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.52 | 3808f5663a+9d4856ba76ea, 44c4f27531+16eae5016402 | `matches/20261217-030521-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 9 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.01 | 3808f5663a+9d4856ba76ea, 44c4f27531+16eae5016402 | `matches/20261217-030746-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.92 | 3.24 | - | worse, within noise (50% of resamples) |
| t2->4th moho (min) | 4.39 | 5.64 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.60 | 0.12 | 0.00 | worse, within noise (67% of resamples) |
| -income at T2 start | -43.31 | -43.13 | - | ok |
| adv plant frame x | - | 2.00 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.47 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.40 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.60 | 0.00 | ok |
| base lost /covered min | 31.34 | 25.00 | 0.00 | ok, short of aim |
| oldest plant order min | 1.49 | 1.77 | - | ok |
| no t2 by minute 20 | 0.33 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.00 | 0.80 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.10 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| commander about-turns, minutes 0-10 | 4.10 | 2.70 | - | worse, within noise (69% of resamples) |
| mex lost to ticks by 10 min | 0.40 | 0.30 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.21 | 0.21 | - | ok |
| outlying extractors with no turret | 0.31 | 0.22 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 287.28 | 713.59 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.00 | 0.25 | 0.00 | ok |
| ground guns at home by minute 5 | 5.30 | 0.70 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 450.50 | 80.50 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 1.60 | 1.00 | 0.00 | worse, within noise (61% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -354.00 | -328.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 6.30 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.70 | 0.20 | - | ok |
| walkers called back before reaching their site by minute 15 | 50.50 | 50.60 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.00 | 1.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.78 | 5.18 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.20 | 4.90 | - | ok |
| nano turrets started beside two open nano frames | 1.50 | 3.70 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.55 | 3.97 | - | ok |
| basic plants framed by minute 6 | 1.10 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.45 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.20 | - | ok |
| constructors owed an escort that hold one (neg) | -0.40 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.67 | 0.22 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 128.67 | 191.80 | - | ok |
| economy metal with no gun reaching it | 0.08 | 0.09 | - | ok |
| gun metal guarding less than its cost | 0.52 | 0.69 | - | ok |
| raider repeat kills /10min | 8.18 | 6.31 | 0.00 | worse, within noise (86% of resamples) |
| their mex killed /10min (neg) | -10.05 | -12.16 | - | worse, within noise (51% of resamples) |
| their army / ours, 8-12 min | 0.43 | 0.49 | - | ok |
| lost per killed | 1.18 | 1.46 | - | ok |
| reclaimed / killed (neg) | -0.26 | -0.35 | - | worse, within noise (59% of resamples) |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -8.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.31 | 0.41 | - | ok |
| army joins fights late | 0.31 | 0.22 | - | worse, within noise (87% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 111.99 | 17.44 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.89 | 1.27 | 0.00 | worse, within noise (65% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.85 | 0.95 | - | ok |
| building metal killed beside an idle escort | 0.21 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.50 | 0.28 | 0.00 | worse, within noise (54% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.20 | 2.07 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.68 | 0.67 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.16 | 0.22 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.18 | 0.22 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.63 | 0.30 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.66 | 2.41 | - | ok |
| advanced constructor elections to repair or reclaim | 0.91 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.11 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.23 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 6.60 | 9.20 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 93.68 | 110.94 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.50 | -10.80 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2685.00 | -1415.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -13.27 | -9.78 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.10 | 5.40 | 0.00 | worse, within noise (78% of resamples) |
| share of started buildings dropped | 0.08 | 0.06 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.20 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.14 | 1.20 | - | ok |
| defence under half its target while buildings die | 0.27 | 0.24 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.24 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 12.44 | 12.06 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.72 | 0.54 | - | worse, within noise (81% of resamples) |
| air kills worth less than the plane | 0.45 | 0.67 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.38 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.36 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| ground given up share | 0.25 | 0.15 | 0.00 | FAIL (worse than release, 95% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.90 | -1.26 | - | FAIL (worse than release, 93% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.22 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.20 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.71 | 0.81 | - | FAIL (worse than release, 98% of resamples) |
| army share (neg) | 0.54 | 0.38 | - | ok |
| share of the game stalled on energy | 0.36 | 0.36 | - | ok |
| share of the first 4 minutes stalled on energy | 0.39 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.19 | 0.24 | - | ok |
| -log income at 20 | -4.07 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.50 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.51 | 37.21 | - | ok |
| same costly building started again unpaid /10min | 0.30 | 1.55 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.61 | -6.28 | - | FAIL (worse than release, 97% of resamples) |
| largest unit type, share of army metal | 0.23 | 0.24 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 642.75 | 869.44 | 0.00 | ok, short of aim |
| games won or ahead | 0.10 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (18)** over 10 games (10 of our seats, 10 release seats); 31 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
