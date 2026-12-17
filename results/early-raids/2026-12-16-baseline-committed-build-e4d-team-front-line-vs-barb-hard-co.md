<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Baseline: committed build (44c4f275, team front line) vs BARb hard, Comet Catcher Remake 1.8 +0, 20 min", "games": 10, "W": 0, "L": 0, "w": 7, "l": 3, "inc20": 1.1, "verdict": "Ahead on this map: extractors at 20 31.4 vs 20.0, income 99 vs 86, 7 of 10 ahead; level at minute 10 (13.3 vs 15.0 extractors). Red Comet the same day read x0.4-0.8."} -->
# Baseline: committed build (44c4f275, team front line) vs BARb hard, Comet Catcher Remake 1.8 +0, 20 min

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** First map besides Red Comet for the goal's spread of maps; committed build, no options.
- **Result:** 10 games: won 0, lost 0, timeouts ahead 7, behind 3; income at 20 min x1.10 ours/theirs
- **Verdict:** Ahead on this map: extractors at 20 31.4 vs 20.0, income 99 vs 86, 7 of 10 ahead; level at minute 10 (13.3 vs 15.0 extractors). Red Comet the same day read x0.4-0.8.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexnano-lane-nano-standard = `44c4f27531+16eae5016402` (10 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.08 | 44c4f27531+16eae5016402, ? | `matches/20261217-024748-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.61 | 44c4f27531+16eae5016402, ? | `matches/20261217-024949-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.40 | 44c4f27531+16eae5016402, ? | `matches/20261217-025149-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.80 | 44c4f27531+16eae5016402, ? | `matches/20261217-025347-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.03 | 44c4f27531+16eae5016402, ? | `matches/20261217-025543-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.89 | 44c4f27531+16eae5016402, ? | `matches/20261217-025739-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.96 | 44c4f27531+16eae5016402, ? | `matches/20261217-025940-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 7 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.03 | 44c4f27531+16eae5016402, ? | `matches/20261217-030138-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 8 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.20 | 44c4f27531+16eae5016402, ? | `matches/20261217-030343-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |
| 9 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.41 | 44c4f27531+16eae5016402, ? | `matches/20261217-030536-Apexnano-lane-nano-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.82 | 4.11 | - | ok |
| t2->4th moho (min) | 2.92 | 4.11 | 3.00 | ok |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -50.19 | -42.05 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.22 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 20.83 | - | 0.00 | n/a |
| oldest plant order min | 1.68 | - | - | n/a |
| no t2 by minute 20 | 0.10 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.65 | 0.00 | - | worse, within noise (62% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.20 | 3.60 | - | worse, within noise (80% of resamples) |
| mex lost to ticks by 10 min | 1.60 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| extractors with no turret reaching them | 0.22 | 0.10 | - | worse, within noise (72% of resamples) |
| outlying extractors with no turret | 0.32 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 331.60 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 5.60 | 2.10 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 476.00 | 178.50 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 1.50 | 0.70 | 0.00 | worse, within noise (87% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -45.00 | -313.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.20 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.70 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 49.40 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 3.42 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.30 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.70 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.11 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.45 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.20 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.44 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.50 | 0.10 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 242.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.06 | 0.04 | - | ok |
| gun metal guarding less than its cost | 0.54 | 0.62 | - | ok |
| raider repeat kills /10min | 9.35 | 3.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -7.10 | -15.11 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.72 | - | - | n/a |
| lost per killed | 2.20 | 0.85 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.34 | -0.24 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.00 | 0.00 | ok, short of aim |
| army lost outgunned | 0.41 | 0.36 | - | worse, within noise (50% of resamples) |
| army joins fights late | 0.24 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 163.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.05 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.90 | - | - | n/a |
| building metal killed beside an idle escort | 0.19 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.80 | 0.11 | 0.00 | FAIL (worse than release, 94% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.35 | 0.00 | 0.00 | worse, within noise (85% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.71 | 0.37 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.19 | 0.11 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.19 | 0.04 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.63 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.64 | 1.32 | - | FAIL (worse than release, 93% of resamples) |
| advanced constructor elections to repair or reclaim | 0.75 | - | - | n/a |
| buildings killed unanswered | 0.07 | 0.19 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.06 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.03 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.40 | 9.40 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 90.64 | 109.27 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.60 | -6.80 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -3330.00 | -3395.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -13.89 | -12.05 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.60 | 1.90 | 0.00 | FAIL (worse than release, 99% of resamples) |
| share of started buildings dropped | 0.06 | 0.02 | 0.00 | worse, within noise (64% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.24 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 10.08 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.64 | - | - | n/a |
| air kills worth less than the plane | 0.68 | - | - | n/a |
| strike wing size at first contact (neg) | -1.25 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.03 | - | 0.00 | n/a |
| ground given up share | 0.20 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.76 | -1.39 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.10 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.73 | - | ok |
| army share (neg) | 0.55 | 0.36 | - | ok |
| share of the game stalled on energy | 0.25 | 0.32 | - | ok |
| share of the first 4 minutes stalled on energy | 0.30 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.14 | 0.19 | - | ok |
| -log income at 20 | -4.55 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.35 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.85 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.85 | -6.61 | - | FAIL (worse than release, 99% of resamples) |
| largest unit type, share of army metal | 0.23 | 0.30 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 697.50 | 829.17 | 0.00 | ok, short of aim |
| games won or ahead | 0.90 | 0.50 | - | ok |

Contract: **FAIL (25)** over 10 games (10 of our seats, 10 release seats); 20 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
