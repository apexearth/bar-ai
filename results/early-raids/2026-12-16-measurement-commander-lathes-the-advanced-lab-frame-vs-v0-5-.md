<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Measurement: commander lathes the advanced-lab frame, vs v0.5.28, Red Comet +0", "games": 10, "W": 1, "L": 2, "w": 5, "l": 2, "inc20": 1.17, "verdict": "Best of the day against the release: x1.17 at 20 min (earlier batches x0.75 and x0.60), 1 won, 2 lost, 5 ahead, 2 behind; extractors 15.0 vs 15.3. First T2 combat unit at 14.8 (release 13.1), T2 combat metal by 20 1,157 vs 3,014. Forced measurement switch: the result says the time is worth pricing, not that the switch ships."} -->
# Measurement: commander lathes the advanced-lab frame, vs v0.5.28, Red Comet +0

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** apex_com_t2frame=1 against the release (with the constructor-trip change since reverted).
- **Result:** 10 games: won 1, lost 2, timeouts ahead 5, behind 2; income at 20 min x1.17 ours/theirs
- **Verdict:** Best of the day against the release: x1.17 at 20 min (earlier batches x0.75 and x0.60), 1 won, 2 lost, 5 ahead, 2 behind; extractors 15.0 vs 15.3. First T2 combat unit at 14.8 (release 13.1), T2 combat metal by 20 1,157 vs 3,014. Forced measurement switch: the result says the time is worth pricing, not that the switch ships.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (10 games); Apexplant-lane-plant-standard = `7573e8fcc0+b96521350577` (10 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada --ai-option apex_com_t2frame=1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.91 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+b96521350577 | `matches/20261217-020503-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.10 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+b96521350577 | `matches/20261217-020702-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.45 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+b96521350577 | `matches/20261217-020857-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | L | 15.78 | - | 3808f5663a+9d4856ba76ea, 7573e8fcc0+b96521350577 | `matches/20261217-021045-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x3.26 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+b96521350577 | `matches/20261217-021222-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.23 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+b96521350577 | `matches/20261217-021420-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.02 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+b96521350577 | `matches/20261217-021618-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | L | 11.83 | - | 3808f5663a+9d4856ba76ea, 7573e8fcc0+b96521350577 | `matches/20261217-021815-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | W | 9.62 | - | 3808f5663a+9d4856ba76ea, 7573e8fcc0+b96521350577 | `matches/20261217-021930-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x38.87 | 3808f5663a+9d4856ba76ea, 7573e8fcc0+b96521350577 | `matches/20261217-022034-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.64 | 3.27 | - | ok |
| t2->4th moho (min) | 3.87 | 6.10 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.24 | 0.00 | n/a |
| -income at T2 start | -25.95 | -29.54 | - | worse, within noise (48% of resamples) |
| adv plant frame x | - | 1.90 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.04 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.22 | 0.00 | ok |
| lone t2 con minutes | 0.40 | 0.22 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 16.67 | 0.00 | ok |
| oldest plant order min | 1.72 | 2.46 | - | ok |
| no t2 by minute 20 | 0.29 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.80 | 2.55 | - | ok |
| com lost on their half | 0.20 | 0.10 | 0.00 | worse, within noise (66% of resamples) |
| commander lost anywhere | 0.20 | 0.10 | 0.00 | worse, within noise (66% of resamples) |
| commander about-turns, minutes 0-10 | 6.00 | 4.50 | - | worse, within noise (73% of resamples) |
| mex lost to ticks by 10 min | 0.30 | 0.50 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.13 | 0.18 | - | ok |
| outlying extractors with no turret | 0.27 | 0.18 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 182.77 | 470.46 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.33 | 0.67 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 4.70 | 1.70 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 399.50 | 201.00 | - | FAIL (worse than release, 97% of resamples) |
| radars and ground guns standing by minute 2 | 1.20 | 1.10 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -397.00 | -248.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.40 | 0.10 | 0.00 | FAIL (worse than release, 97% of resamples) |
| extractor trips dropped by minute 5 | 1.40 | 0.10 | - | worse, within noise (66% of resamples) |
| walkers called back before reaching their site by minute 15 | 35.40 | 34.40 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.10 | 1.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.23 | 2.54 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.70 | 1.30 | - | ok |
| nano turrets started beside two open nano frames | 0.20 | 1.60 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 1.33 | 5.08 | - | ok |
| basic plants framed by minute 6 | 1.00 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.39 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.56 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.29 | 0.29 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 112.00 | 283.33 | - | ok |
| economy metal with no gun reaching it | 0.09 | 0.13 | - | ok |
| gun metal guarding less than its cost | 0.48 | 0.57 | - | ok |
| raider repeat kills /10min | 4.33 | 6.62 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -7.21 | -5.72 | - | ok |
| their army / ours, 8-12 min | 0.37 | 1.70 | - | ok |
| lost per killed | 0.99 | 1.62 | - | ok |
| reclaimed / killed (neg) | -0.26 | -0.30 | - | ok |
| bare-hands minutes | 0.20 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -4.00 | - | worse, within noise (56% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.27 | 0.30 | - | ok |
| army joins fights late | 0.26 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 114.89 | 12.51 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.42 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.67 | 0.75 | - | ok |
| building metal killed beside an idle escort | 0.31 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.39 | 0.61 | 0.00 | worse, within noise (88% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.15 | 0.39 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.60 | 0.54 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.13 | 0.25 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.34 | 0.26 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.78 | 2.41 | - | ok |
| advanced constructor elections to repair or reclaim | 1.00 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.08 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.09 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.02 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 10.60 | 6.30 | - | FAIL (worse than release, 100% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 101.80 | 106.20 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.60 | -6.90 | - | FAIL (worse than release, 99% of resamples) |
| army when the advanced lab starts (neg) | -1550.00 | -780.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.95 | -7.18 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.00 | 5.80 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.09 | 0.13 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.10 | 0.27 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.17 | 0.19 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.25 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 12.05 | 12.31 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.53 | 0.50 | - | ok |
| air kills worth less than the plane | 0.59 | 0.73 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.41 | 0.08 | 0.00 | FAIL (worse than release, 98% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.11 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| ground given up share | 0.18 | 0.20 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.03 | -1.17 | - | worse, within noise (64% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.78 | - | ok |
| army share (neg) | 0.59 | 0.40 | - | ok |
| share of the game stalled on energy | 0.35 | 0.43 | - | ok |
| share of the first 4 minutes stalled on energy | 0.24 | 0.22 | - | ok |
| share of the game stalled on metal | 0.28 | 0.32 | - | ok |
| -log income at 20 | -4.33 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 50.62 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 1.02 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -5.75 | -4.57 | - | ok |
| largest unit type, share of army metal | 0.26 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 441.00 | 571.83 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (12)** over 10 games (10 of our seats, 10 release seats); 30 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
