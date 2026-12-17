<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Current build vs v0.5.28 at +0, Red Comet, 20 min", "games": 10, "W": 2, "L": 1, "w": 3, "l": 4, "inc20": 0.75, "verdict": "Roughly level, not ahead: 2 won, 1 lost, 3 ahead and 4 behind at the time limit, income at 20 min x0.75. We raid it harder than it raids us (its extractors lost by minute 14 7.2 vs ours 3.3) but it out-earns us by minute 20."} -->
# Current build vs v0.5.28 at +0, Red Comet, 20 min

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** His question 12-17: how do we do against the release right now. Front line + plant pricing + energy pricing build (53be2a66 deployed on nano), Armada mirror.
- **Result:** 10 games: won 2, lost 1, timeouts ahead 3, behind 4; income at 20 min x0.75 ours/theirs
- **Verdict:** Roughly level, not ahead: 2 won, 1 lost, 3 ahead and 4 behind at the time limit, income at 20 min x0.75. We raid it harder than it raids us (its extractors lost by minute 14 7.2 vs ours 3.3) but it out-earns us by minute 20.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (10 games); Apexnano-lane-nano-standard = `c23542b4a2+5d151df9a693` (10 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.62 | 3808f5663a+9d4856ba76ea, c23542b4a2+5d151df9a693 | `matches/20261217-004909-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | L | 16.18 | - | 3808f5663a+9d4856ba76ea, c23542b4a2+5d151df9a693 | `matches/20261217-005056-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.79 | 3808f5663a+9d4856ba76ea, c23542b4a2+5d151df9a693 | `matches/20261217-005228-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.86 | 3808f5663a+9d4856ba76ea, c23542b4a2+5d151df9a693 | `matches/20261217-005417-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | W | 10.79 | - | 3808f5663a+9d4856ba76ea, c23542b4a2+5d151df9a693 | `matches/20261217-005601-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | W | 16.76 | - | 3808f5663a+9d4856ba76ea, c23542b4a2+5d151df9a693 | `matches/20261217-005705-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.37 | 3808f5663a+9d4856ba76ea, c23542b4a2+5d151df9a693 | `matches/20261217-005830-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x3.37 | 3808f5663a+9d4856ba76ea, c23542b4a2+5d151df9a693 | `matches/20261217-010024-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.04 | 3808f5663a+9d4856ba76ea, c23542b4a2+5d151df9a693 | `matches/20261217-010218-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.11 | 3808f5663a+9d4856ba76ea, c23542b4a2+5d151df9a693 | `matches/20261217-010414-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.09 | 2.66 | - | ok |
| t2->4th moho (min) | 4.27 | 3.62 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.23 | 0.00 | n/a |
| -income at T2 start | -33.84 | -24.95 | - | ok |
| adv plant frame x | - | 2.29 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.16 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.33 | 0.50 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 25.00 | 0.00 | ok |
| oldest plant order min | 1.88 | 2.06 | - | ok |
| no t2 by minute 20 | 0.14 | - | - | n/a |
| frozen minutes | 0.00 | 0.20 | 0.00 | ok |
| com minutes on their half | 1.45 | 3.05 | - | ok |
| com lost on their half | 0.10 | 0.10 | 0.00 | ok, short of aim |
| commander lost anywhere | 0.10 | 0.10 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 4.70 | 4.40 | - | ok |
| mex lost to ticks by 10 min | 0.60 | 0.30 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.13 | 0.17 | - | ok |
| outlying extractors with no turret | 0.25 | 0.23 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.04 | - | ok |
| mean metal banked, minutes 2 to 15 | 194.11 | 364.58 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.33 | 0.71 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 4.60 | 2.30 | - | FAIL (worse than release, 94% of resamples) |
| metal in ground guns at home by minute 5 | 391.00 | 252.00 | - | worse, within noise (85% of resamples) |
| radars and ground guns standing by minute 2 | 1.40 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -498.00 | -356.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.40 | 0.70 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.40 | 0.10 | - | worse, within noise (67% of resamples) |
| walkers called back before reaching their site by minute 15 | 41.40 | 37.60 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.10 | 1.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.05 | 1.54 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -1.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -1.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.70 | - | ok |
| nano turrets started beside two open nano frames | 0.30 | 1.80 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.84 | 5.90 | - | ok |
| basic plants framed by minute 6 | 1.10 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.42 | 0.12 | 0.00 | worse, within noise (90% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.10 | - | ok |
| constructors owed an escort that hold one (neg) | -0.46 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.57 | 0.14 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 114.00 | 239.33 | - | ok |
| economy metal with no gun reaching it | 0.11 | 0.19 | - | ok |
| gun metal guarding less than its cost | 0.45 | 0.64 | - | ok |
| raider repeat kills /10min | 4.59 | 6.74 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -7.61 | -6.73 | - | ok |
| their army / ours, 8-12 min | 0.40 | 1.51 | - | ok |
| lost per killed | 1.02 | 1.73 | - | ok |
| reclaimed / killed (neg) | -0.26 | -0.42 | - | FAIL (worse than release, 100% of resamples) |
| bare-hands minutes | 0.00 | 1.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -3.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.26 | 0.37 | - | ok |
| army joins fights late | 0.24 | 0.19 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 90.70 | 15.24 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.52 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.82 | 0.78 | - | ok |
| building metal killed beside an idle escort | 0.19 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.79 | 0.38 | 0.00 | worse, within noise (77% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.36 | 0.33 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.60 | 0.50 | 0.00 | worse, within noise (50% of resamples) |
| tower frames started and never finished | 0.12 | 0.22 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.30 | 0.39 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.63 | 0.56 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 2.93 | 2.69 | - | ok |
| advanced constructor elections to repair or reclaim | 0.83 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.11 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.07 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | 0.90 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 7.50 | 7.40 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 99.06 | 96.73 | - | worse, within noise (57% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.40 | -5.10 | - | worse, within noise (57% of resamples) |
| army when the advanced lab starts (neg) | -1950.00 | -770.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.09 | -9.09 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.00 | 4.70 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.11 | 0.11 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.14 | 1.33 | - | ok |
| defence under half its target while buildings die | 0.16 | 0.26 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.28 | 0.00 | ok |
| wiped bomber runs | 0.58 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 13.00 | 13.00 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.60 | 0.51 | - | worse, within noise (67% of resamples) |
| air kills worth less than the plane | 0.69 | 0.69 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.16 | 0.07 | 0.00 | worse, within noise (68% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.07 | 0.17 | 0.00 | ok, short of aim |
| ground given up share | 0.19 | 0.14 | 0.00 | worse, within noise (49% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.18 | -1.02 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.11 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 94% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.75 | - | ok |
| army share (neg) | 0.57 | 0.40 | - | ok |
| share of the game stalled on energy | 0.37 | 0.44 | - | ok |
| share of the first 4 minutes stalled on energy | 0.22 | 0.20 | - | ok |
| share of the game stalled on metal | 0.26 | 0.31 | - | ok |
| -log income at 20 | -3.81 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.50 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.81 | 33.96 | - | ok |
| same costly building started again unpaid /10min | 0.10 | 1.16 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -4.39 | -4.59 | - | ok |
| largest unit type, share of army metal | 0.26 | 0.21 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 332.88 | 680.90 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (6)** over 10 games (10 of our seats, 10 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
