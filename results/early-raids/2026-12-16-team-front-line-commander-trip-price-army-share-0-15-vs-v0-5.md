<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Team front line + commander trip price + army share 0.15 vs v0.5.28, Red Comet +0", "games": 9, "W": 1, "L": 1, "w": 2, "l": 5, "inc20": 0.6, "verdict": "Worse than the same matchup before these changes (x0.75, 2 won 1 lost). Level to minute 14 (income 42.7 vs 43.7, extractors 13.4 vs 16.3), then our extractor count falls to 10.1 while the release climbs to 17.4; we kill more of its extractors to minute 14 (8.7 vs 5.0) but it rebuilds and we do not. Its defence is twice ours from minute 10."} -->
# Team front line + commander trip price + army share 0.15 vs v0.5.28, Red Comet +0

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** Newest code (7573e8fc plus the team front line) with --ai-option apex_share_army=0.15, against the release at +0, 20 minutes.
- **Result:** 9 games: won 1, lost 1, timeouts ahead 2, behind 5; income at 20 min x0.60 ours/theirs
- **Verdict:** Worse than the same matchup before these changes (x0.75, 2 won 1 lost). Level to minute 14 (income 42.7 vs 43.7, extractors 13.4 vs 16.3), then our extractor count falls to 10.1 while the release climbs to 17.4; we kill more of its extractors to minute 14 (8.7 vs 5.0) but it rebuilds and we do not. Its defence is twice ours from minute 10.
- **Game build tested:** test-32189-2da8472 (9 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (9 games); Apexnano-lane-nano-standard = `7573e8fcc0+177c765928b0` (9 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada --ai-option apex_share_army=0.15`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.55 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+177c765928b0 | `matches/20261217-012509-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.07 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+177c765928b0 | `matches/20261217-012700-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.76 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+177c765928b0 | `matches/20261217-012849-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.32 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+177c765928b0 | `matches/20261217-013054-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x1.00 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+177c765928b0 | `matches/20261217-013251-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | W | 17.23 | - | 3808f5663a+9d4856ba76ea, 7573e8fcc0+177c765928b0 | `matches/20261217-013443-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | L | 11.57 | - | 3808f5663a+9d4856ba76ea, 7573e8fcc0+177c765928b0 | `matches/20261217-013637-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.48 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+177c765928b0 | `matches/20261217-013752-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.08 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+177c765928b0 | `matches/20261217-013953-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.73 | 2.55 | - | ok |
| t2->4th moho (min) | 4.00 | 4.53 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.18 | 0.00 | ok |
| -income at T2 start | -34.00 | -34.13 | - | ok |
| adv plant frame x | - | 1.27 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.15 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.12 | 0.00 | ok |
| lone t2 con minutes | 0.33 | 0.25 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 20.00 | 0.00 | ok |
| oldest plant order min | 2.01 | 2.34 | - | ok |
| no t2 by minute 20 | 0.14 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.22 | 3.83 | - | ok |
| com lost on their half | 0.11 | 0.11 | 0.00 | ok, short of aim |
| commander lost anywhere | 0.11 | 0.11 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 5.67 | 4.56 | - | worse, within noise (56% of resamples) |
| mex lost to ticks by 10 min | 0.78 | 0.22 | 0.00 | worse, within noise (52% of resamples) |
| extractors with no turret reaching them | 0.11 | 0.19 | - | ok |
| outlying extractors with no turret | 0.19 | 0.22 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 231.48 | 383.19 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.25 | 0.88 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 4.67 | 2.11 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 396.67 | 281.67 | - | worse, within noise (76% of resamples) |
| radars and ground guns standing by minute 2 | 1.44 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -394.44 | -605.56 | - | worse, within noise (88% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.56 | 0.22 | 0.00 | worse, within noise (63% of resamples) |
| extractor trips dropped by minute 5 | 1.11 | 0.22 | - | ok |
| walkers called back before reaching their site by minute 15 | 56.67 | 52.11 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.11 | 1.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.75 | 2.69 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 1.22 | 2.33 | - | ok |
| nano turrets started beside two open nano frames | 1.00 | 1.89 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.90 | 4.34 | - | ok |
| basic plants framed by minute 6 | 1.11 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.33 | 0.06 | 0.00 | FAIL (worse than release, 97% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.28 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.71 | 0.14 | 0.00 | worse, within noise (58% of resamples) |
| seconds a fusion takes to build | 153.67 | 188.88 | - | ok |
| economy metal with no gun reaching it | 0.09 | 0.15 | - | ok |
| gun metal guarding less than its cost | 0.53 | 0.53 | - | ok |
| raider repeat kills /10min | 6.65 | 5.26 | 0.00 | worse, within noise (71% of resamples) |
| their mex killed /10min (neg) | -8.94 | -9.02 | - | ok |
| their army / ours, 8-12 min | 0.78 | 1.11 | - | ok |
| lost per killed | 1.47 | 2.04 | - | ok |
| reclaimed / killed (neg) | -0.24 | -0.39 | - | worse, within noise (79% of resamples) |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -3.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.37 | 0.25 | - | worse, within noise (88% of resamples) |
| army joins fights late | 0.23 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 134.50 | 16.40 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.92 | 2.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.78 | 0.76 | - | ok |
| building metal killed beside an idle escort | 0.18 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.81 | 0.63 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.33 | 0.74 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.59 | 0.56 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.20 | 0.19 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.42 | 0.48 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.62 | 0.45 | 0.00 | worse, within noise (85% of resamples) |
| minutes until a lost extractor spot is retaken | 3.55 | 2.70 | - | ok |
| advanced constructor elections to repair or reclaim | 0.68 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.05 | 0.09 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.13 | 0.00 | ok, short of aim |
| army off the line | 0.05 | 0.02 | - | ok |
| minutes without a land lab | 0.01 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 8.67 | 6.78 | - | worse, within noise (78% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 81.93 | 88.48 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.33 | -6.67 | - | worse, within noise (88% of resamples) |
| army when the advanced lab starts (neg) | -1220.00 | -1280.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.63 | -10.69 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.78 | 7.11 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.09 | 0.11 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.11 | - | ok |
| defence under half its target while buildings die | 0.19 | 0.24 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.98 | 0.00 | ok |
| wiped bomber runs | 0.46 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 24.96 | 11.84 | 0.00 | FAIL (worse than release, 90% of resamples) |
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
| air metal lost, share of air trade | 0.65 | 0.59 | - | worse, within noise (58% of resamples) |
| air kills worth less than the plane | 0.70 | 0.79 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.06 | 0.19 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.11 | 0.00 | 0.00 | worse, within noise (89% of resamples) |
| ground given up share | 0.18 | 0.16 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.79 | -0.97 | - | worse, within noise (78% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 99% of resamples) |
| ground cleared then not built on | 0.11 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.75 | - | ok |
| army share (neg) | 0.47 | 0.37 | - | ok |
| share of the game stalled on energy | 0.28 | 0.53 | - | ok |
| share of the first 4 minutes stalled on energy | 0.14 | 0.26 | - | ok |
| share of the game stalled on metal | 0.13 | 0.38 | - | ok |
| -log income at 20 | -3.70 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.11 | 0.67 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.28 | 51.49 | - | ok |
| same costly building started again unpaid /10min | 0.11 | 1.74 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -3.90 | -6.90 | - | FAIL (worse than release, 95% of resamples) |
| largest unit type, share of army metal | 0.40 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 150.00 | 338.89 | 0.00 | ok, short of aim |
| games won or ahead | 0.56 | 0.50 | - | ok |

Contract: **FAIL (13)** over 9 games (9 of our seats, 9 release seats); 34 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
