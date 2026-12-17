<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Line worth by reach and body alone, vs v0.5.28, Red Comet +0", "games": 10, "W": 0, "L": 3, "w": 0, "l": 7, "inc20": 0.21, "verdict": "Confirms the revert: 0 won, 3 lost, x0.21; extractors at 20 9.6 vs 20.6. The early lab costs the same against the release as against BARb."} -->
# Line worth by reach and body alone, vs v0.5.28, Red Comet +0

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** LineWorth in LineCpm against the release (reverted in the tree before this finished).
- **Result:** 10 games: won 0, lost 3, timeouts ahead 0, behind 7; income at 20 min x0.21 ours/theirs
- **Verdict:** Confirms the revert: 0 won, 3 lost, x0.21; extractors at 20 9.6 vs 20.6. The early lab costs the same against the release as against BARb.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (10 games); Apexunlock-lane-unlock-standard = `7573e8fcc0+4ae6121b8e6a` (10 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.19 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+4ae6121b8e6a | `matches/20261217-022850-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.43 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+4ae6121b8e6a | `matches/20261217-023046-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.02 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+4ae6121b8e6a | `matches/20261217-023238-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | L | 9.25 | - | 3808f5663a+9d4856ba76ea, 7573e8fcc0+4ae6121b8e6a | `matches/20261217-023429-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | L | 18.85 | - | 3808f5663a+9d4856ba76ea, 7573e8fcc0+4ae6121b8e6a | `matches/20261217-023533-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.31 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+4ae6121b8e6a | `matches/20261217-023724-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | L | 18.8 | - | 3808f5663a+9d4856ba76ea, 7573e8fcc0+4ae6121b8e6a | `matches/20261217-023916-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.19 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+4ae6121b8e6a | `matches/20261217-024103-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.28 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+4ae6121b8e6a | `matches/20261217-024251-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.80 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+4ae6121b8e6a | `matches/20261217-024440-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.20 | 2.60 | - | worse, within noise (86% of resamples) |
| t2->4th moho (min) | 7.34 | 6.64 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | 0.27 | 0.00 | worse, within noise (56% of resamples) |
| -income at T2 start | -15.77 | -29.91 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 1.53 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.12 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.22 | 0.00 | ok |
| lone t2 con minutes | 1.33 | 0.67 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 41.67 | 0.00 | ok |
| oldest plant order min | 2.81 | 2.23 | - | ok |
| no t2 by minute 20 | 0.43 | - | - | n/a |
| frozen minutes | 0.20 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 1.55 | 2.20 | - | ok |
| com lost on their half | 0.10 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| commander lost anywhere | 0.20 | 0.00 | 0.00 | FAIL (worse than release, 90% of resamples) |
| commander about-turns, minutes 0-10 | 4.60 | 5.30 | - | ok |
| mex lost to ticks by 10 min | 0.20 | 0.20 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.15 | 0.12 | - | ok |
| outlying extractors with no turret | 0.25 | 0.12 | 0.00 | worse, within noise (80% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 122.38 | 291.66 | - | ok |
| second advanced plant framed before the first stood | 0.10 | 0.00 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.40 | 0.67 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 4.50 | 2.70 | - | FAIL (worse than release, 93% of resamples) |
| metal in ground guns at home by minute 5 | 393.00 | 296.50 | - | worse, within noise (84% of resamples) |
| radars and ground guns standing by minute 2 | 1.80 | 1.10 | 0.00 | worse, within noise (69% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -348.00 | -188.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.10 | 0.20 | 0.00 | worse, within noise (82% of resamples) |
| extractor trips dropped by minute 5 | 1.30 | 0.60 | - | ok |
| walkers called back before reaching their site by minute 15 | 31.20 | 52.40 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.00 | 1.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.60 | 2.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -0.25 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.50 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.10 | 2.30 | - | ok |
| nano turrets started beside two open nano frames | 0.10 | 1.70 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.32 | 2.28 | - | worse, within noise (89% of resamples) |
| basic plants framed by minute 6 | 1.20 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.71 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.47 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.25 | 0.25 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 219.00 | 187.60 | - | worse, within noise (50% of resamples) |
| economy metal with no gun reaching it | 0.15 | 0.20 | - | ok |
| gun metal guarding less than its cost | 0.41 | 0.65 | - | ok |
| raider repeat kills /10min | 6.73 | 4.31 | 0.00 | worse, within noise (80% of resamples) |
| their mex killed /10min (neg) | -6.25 | -7.22 | - | ok |
| their army / ours, 8-12 min | 0.56 | 1.32 | - | ok |
| lost per killed | 2.57 | 1.44 | - | worse, within noise (68% of resamples) |
| reclaimed / killed (neg) | -0.20 | -0.26 | - | worse, within noise (52% of resamples) |
| bare-hands minutes | 0.40 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -3.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.07 | 0.00 | ok, short of aim |
| army lost outgunned | 0.31 | 0.48 | - | ok |
| army joins fights late | 0.26 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 59.94 | 20.93 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.64 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.81 | 0.75 | - | ok |
| building metal killed beside an idle escort | 0.16 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.65 | 0.85 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.38 | 1.00 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.63 | 0.50 | 0.00 | worse, within noise (63% of resamples) |
| tower frames started and never finished | 0.18 | 0.18 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.08 | 0.49 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.67 | 0.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.59 | 2.44 | - | worse, within noise (60% of resamples) |
| advanced constructor elections to repair or reclaim | 0.81 | 0.01 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.14 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.26 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.06 | - | ok |
| minutes without a land lab | 0.19 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 7.30 | 6.70 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 105.92 | 96.63 | - | worse, within noise (88% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.40 | -6.30 | - | FAIL (worse than release, 91% of resamples) |
| army when the advanced lab starts (neg) | -1235.00 | -1160.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.52 | -8.95 | - | worse, within noise (83% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 5.60 | 4.70 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.18 | 0.10 | 0.00 | worse, within noise (78% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.20 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.22 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.18 | 0.13 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.13 | 0.34 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.32 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.88 | 10.55 | 0.00 | worse, within noise (65% of resamples) |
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
| air metal lost, share of air trade | 0.60 | 0.58 | - | ok |
| air kills worth less than the plane | 0.72 | 0.63 | - | worse, within noise (60% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.09 | 0.13 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.19 | 0.08 | 0.00 | worse, within noise (72% of resamples) |
| ground given up share | 0.21 | 0.19 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.85 | -0.90 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 95% of resamples) |
| ground cleared then not built on | 0.10 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.70 | - | ok |
| army share (neg) | 0.54 | 0.36 | - | ok |
| share of the game stalled on energy | 0.51 | 0.48 | - | ok |
| share of the first 4 minutes stalled on energy | 0.33 | 0.27 | - | worse, within noise (54% of resamples) |
| share of the game stalled on metal | 0.43 | 0.39 | - | ok |
| -log income at 20 | -3.00 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.67 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.20 | 0.70 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 53.79 | - | ok |
| same costly building started again unpaid /10min | 0.06 | 1.67 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.23 | -6.11 | - | FAIL (worse than release, 98% of resamples) |
| largest unit type, share of army metal | 0.25 | 0.21 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 460.83 | 375.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.20 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (12)** over 10 games (10 of our seats, 10 release seats); 37 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
