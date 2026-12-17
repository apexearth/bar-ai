<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Army row priced by what the army returns per metal against the guns, vs BARb hard, Red Comet +0 (20 games)", "games": 20, "W": 0, "L": 1, "w": 3, "l": 16, "inc20": 0.51, "verdict": "Reverted. 0 won, 1 lost, 3 ahead, 16 behind, x0.51; army at 20 min 14.1k vs 12.4k. Its own log read the army returning as much per metal as the guns or more (multiplier 1.06-1.32 from minute 6, rA 0.19-0.44 vs rD 0.11-0.37), so it raised the army row: the guns-0.63-vs-army-0.36 reading that motivated it came from a different attribution (bleed.py killer class) and does not hold when kills near our guns are credited to them."} -->
# Army row priced by what the army returns per metal against the guns, vs BARb hard, Red Comet +0 (20 games)

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** Military::ArmyReturnMult replaces LossArmyMult on the ARMY budget row: kills with a gun of ours in reach are the guns', the rest the army's, each over its standing plus lost metal. Also: guns near a front slot or extractor counted at their own cost, not the light tower's.
- **Result:** 20 games: won 0, lost 1, timeouts ahead 3, behind 16; income at 20 min x0.51 ours/theirs
- **Verdict:** Reverted. 0 won, 1 lost, 3 ahead, 16 behind, x0.51; army at 20 min 14.1k vs 12.4k. Its own log read the army returning as much per metal as the guns or more (multiplier 1.06-1.32 from minute 6, rA 0.19-0.44 vs rD 0.11-0.37), so it raised the army row: the guns-0.63-vs-army-0.36 reading that motivated it came from a different attribution (bleed.py killer class) and does not hold when kills near our guns are credited to them.
- **Game build tested:** test-32189-2da8472 (20 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexplant-lane-plant-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `7573e8fcc0+c6efc335effd` (10 games); Apexunlock-lane-unlock-standard = `7573e8fcc0+1e3503b3d377` (10 games); BARb-stable-hard = `?` (20 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.42 | 7573e8fcc0+1e3503b3d377, ? | `matches/20261217-013447-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.48 | 7573e8fcc0+1e3503b3d377, ? | `matches/20261217-013634-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.59 | 7573e8fcc0+1e3503b3d377, ? | `matches/20261217-013823-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.91 | 7573e8fcc0+1e3503b3d377, ? | `matches/20261217-014007-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.48 | 7573e8fcc0+1e3503b3d377, ? | `matches/20261217-014146-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.33 | 7573e8fcc0+1e3503b3d377, ? | `matches/20261217-014323-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.52 | 7573e8fcc0+1e3503b3d377, ? | `matches/20261217-014502-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.28 | 7573e8fcc0+1e3503b3d377, ? | `matches/20261217-014639-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.30 | 7573e8fcc0+c6efc335effd, ? | `matches/20261217-014705-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.56 | 7573e8fcc0+1e3503b3d377, ? | `matches/20261217-014820-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 10 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.37 | 7573e8fcc0+c6efc335effd, ? | `matches/20261217-014848-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 11 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.67 | 7573e8fcc0+1e3503b3d377, ? | `matches/20261217-014958-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 12 | Red Comet Remake 1.8 | Armada | None | 0 | L | 19.83 | - | 7573e8fcc0+c6efc335effd, ? | `matches/20261217-015027-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 13 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.08 | 7573e8fcc0+c6efc335effd, ? | `matches/20261217-015209-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 14 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.18 | 7573e8fcc0+c6efc335effd, ? | `matches/20261217-015348-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 15 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.62 | 7573e8fcc0+c6efc335effd, ? | `matches/20261217-015530-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 16 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.63 | 7573e8fcc0+c6efc335effd, ? | `matches/20261217-015714-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 17 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.40 | 7573e8fcc0+c6efc335effd, ? | `matches/20261217-015854-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 18 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.58 | 7573e8fcc0+c6efc335effd, ? | `matches/20261217-020036-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 19 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.51 | 7573e8fcc0+c6efc335effd, ? | `matches/20261217-020217-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.99 | 3.97 | - | ok |
| t2->4th moho (min) | 5.20 | 3.97 | 3.00 | worse, within noise (57% of resamples) |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -29.54 | -37.42 | - | FAIL (worse than release, 95% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.92 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 29.17 | - | 0.00 | n/a |
| oldest plant order min | 2.33 | - | - | n/a |
| no t2 by minute 20 | 0.32 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.93 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.05 | 0.00 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 5.40 | 3.60 | - | FAIL (worse than release, 90% of resamples) |
| mex lost to ticks by 10 min | 1.70 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.13 | 0.07 | - | ok |
| outlying extractors with no turret | 0.22 | 0.09 | 0.00 | worse, within noise (87% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 144.16 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 4.35 | 2.60 | - | FAIL (worse than release, 99% of resamples) |
| metal in ground guns at home by minute 5 | 369.75 | 221.00 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 1.60 | 0.60 | 0.00 | FAIL (worse than release, 99% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -128.50 | -406.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 1.45 | 0.25 | 0.00 | worse, within noise (70% of resamples) |
| extractor trips dropped by minute 5 | 2.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 49.05 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.88 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.10 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.20 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.06 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.10 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.39 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.47 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.25 | 0.20 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 262.33 | - | - | n/a |
| economy metal with no gun reaching it | 0.09 | 0.03 | - | ok |
| gun metal guarding less than its cost | 0.47 | 0.56 | - | ok |
| raider repeat kills /10min | 7.69 | 3.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.76 | -11.56 | - | FAIL (worse than release, 98% of resamples) |
| their army / ours, 8-12 min | 0.57 | - | - | n/a |
| lost per killed | 1.81 | 0.81 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.40 | -0.14 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.35 | 0.31 | - | ok |
| army joins fights late | 0.25 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 99.69 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.73 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.85 | - | - | n/a |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.58 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.42 | 0.06 | 0.00 | FAIL (worse than release, 96% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.61 | 0.34 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.19 | 0.12 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.15 | 0.26 | - | worse, within noise (55% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.70 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.91 | 2.04 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.88 | - | - | n/a |
| buildings killed unanswered | 0.09 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.11 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.30 | 11.15 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 101.77 | 93.52 | - | worse, within noise (82% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.80 | -6.00 | - | FAIL (worse than release, 97% of resamples) |
| army when the advanced lab starts (neg) | -2480.00 | -2812.50 | - | worse, within noise (42% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.28 | -12.34 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 2.95 | 1.40 | 0.00 | worse, within noise (86% of resamples) |
| share of started buildings dropped | 0.04 | 0.02 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.25 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 11.07 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.59 | - | - | n/a |
| air kills worth less than the plane | 0.72 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.04 | - | 0.00 | n/a |
| ground given up share | 0.16 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.15 | -1.38 | - | worse, within noise (80% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.73 | - | ok |
| army share (neg) | 0.56 | 0.38 | - | ok |
| share of the game stalled on energy | 0.36 | 0.40 | - | ok |
| share of the first 4 minutes stalled on energy | 0.18 | 0.09 | - | FAIL (worse than release, 95% of resamples) |
| share of the game stalled on metal | 0.27 | 0.31 | - | ok |
| -log income at 20 | -3.43 | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.10 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.03 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -2.81 | -6.69 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.23 | 0.27 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 773.50 | 762.50 | 0.00 | ok, short of aim |
| games won or ahead | 0.15 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (27)** over 20 games (20 of our seats, 20 release seats); 21 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
