<!-- meta {"date": "2026-12-16", "topic": "early-raids", "title": "Red Comet vs BARb: planner dependency term reads the kept, spendable extractor yield (reverted)", "games": 10, "W": 0, "L": 2, "w": 2, "l": 5, "inc20": 0.62, "verdict": "Worse, reverted: 2 lost, 8 timeouts, x0.56 (44 vs 79). Forward extractor starts fell from ~80 to 30 per 10 games and gun starts did not rise (21.1 a game vs 25.2); extractors at 20 8.5 vs 22.8. Lowering the extractor's score did not raise the guard's."} -->
# Red Comet vs BARb: planner dependency term reads the kept, spendable extractor yield (reverted)

- **Date:** 2026-12-16
- **Topic:** early-raids
- **Purpose:** Agent finding: PnDeps credited an extractor its market gain (whole stream plus growth premium), most of its start score, so extractors outranked guards. Switched WK_MEX/MEXUP/CONVERT to PlanPowerOf on top of every other evening fix.
- **Result:** 10 games: won 0, lost 2, timeouts ahead 2, behind 5; income at 20 min x0.62 ours/theirs
- **Verdict:** Worse, reverted: 2 lost, 8 timeouts, x0.56 (44 vs 79). Forward extractor starts fell from ~80 to 30 per 10 games and gun starts did not rise (21.1 a game vs 25.2); extractors at 20 8.5 vs 22.8. Lowering the extractor's score did not raise the guard's.
- **Game build tested:** test-32189-2da8472 (10 games) | **his lobby's build:** test-32235-f9206a9
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `44c4f27531+ed65b1e75def` (10 games); BARb-stable-hard = `?` (10 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.25 | 44c4f27531+ed65b1e75def, ? | `matches/20261217-044908-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x1.12 | 44c4f27531+ed65b1e75def, ? | `matches/20261217-045413-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.40 | 44c4f27531+ed65b1e75def, ? | `matches/20261217-045626-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.60 | 44c4f27531+ed65b1e75def, ? | `matches/20261217-045824-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Red Comet Remake 1.8 | Armada | None | 0 | w | 20.0 | x2.05 | 44c4f27531+ed65b1e75def, ? | `matches/20261217-050035-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Red Comet Remake 1.8 | Armada | None | 0 | L | 18.06 | - | 44c4f27531+ed65b1e75def, ? | `matches/20261217-050239-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Red Comet Remake 1.8 | Armada | None | 0 | - | 20.0 | - | 44c4f27531+ed65b1e75def, ? | `matches/20261217-050431-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Red Comet Remake 1.8 | Armada | None | 0 | L | 19.65 | - | 44c4f27531+ed65b1e75def, ? | `matches/20261217-050632-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 8 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.60 | 44c4f27531+ed65b1e75def, ? | `matches/20261217-050836-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 9 | Red Comet Remake 1.8 | Armada | None | 0 | l | 20.0 | x0.43 | 44c4f27531+ed65b1e75def, ? | `matches/20261217-051041-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.96 | 4.04 | - | ok |
| t2->4th moho (min) | 7.14 | 4.04 | 3.00 | FAIL (worse than release, 94% of resamples) |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -22.74 | -31.84 | - | worse, within noise (88% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 135.83 | - | 0.00 | n/a |
| oldest plant order min | 2.89 | - | - | n/a |
| no t2 by minute 20 | 0.25 | 0.00 | - | FAIL (worse than release, 99% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.10 | 0.00 | - | worse, within noise (84% of resamples) |
| com lost on their half | 0.10 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| commander lost anywhere | 0.30 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| commander about-turns, minutes 0-10 | 5.40 | 3.30 | - | FAIL (worse than release, 90% of resamples) |
| mex lost to ticks by 10 min | 1.30 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractors with no turret reaching them | 0.11 | 0.08 | - | ok |
| outlying extractors with no turret | 0.16 | 0.09 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.01 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 130.98 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 2.50 | 3.30 | - | ok |
| metal in ground guns at home by minute 5 | 223.00 | 280.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.70 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -88.50 | -301.00 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| extractors short of the opponent at minute 5 | 2.30 | 0.20 | 0.00 | FAIL (worse than release, 94% of resamples) |
| extractor trips dropped by minute 5 | 0.50 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 19.80 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.20 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.28 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.40 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.30 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.66 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.26 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.55 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.22 | 0.11 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 245.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.10 | 0.03 | - | ok |
| gun metal guarding less than its cost | 0.45 | 0.57 | - | ok |
| raider repeat kills /10min | 5.24 | 1.77 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -3.58 | -5.78 | - | worse, within noise (61% of resamples) |
| their army / ours, 8-12 min | 0.73 | - | - | n/a |
| lost per killed | 2.78 | 0.64 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.39 | -0.12 | - | ok |
| bare-hands minutes | 0.40 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.49 | 0.26 | - | FAIL (worse than release, 93% of resamples) |
| army joins fights late | 0.21 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 141.04 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.73 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.77 | - | - | n/a |
| building metal killed beside an idle escort | 0.28 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.06 | 0.11 | 0.00 | FAIL (worse than release, 98% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.91 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.44 | 0.34 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.24 | 0.09 | 0.00 | FAIL (worse than release, 93% of resamples) |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.13 | 0.40 | - | FAIL (worse than release, 90% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.72 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.55 | 1.76 | - | FAIL (worse than release, 94% of resamples) |
| advanced constructor elections to repair or reclaim | 0.95 | - | - | n/a |
| buildings killed unanswered | 0.10 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.04 | 0.16 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.04 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 11.60 | 9.70 | - | worse, within noise (69% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 97.47 | 103.19 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.50 | -6.60 | - | FAIL (worse than release, 99% of resamples) |
| army when the advanced lab starts (neg) | -1410.00 | -2465.00 | - | FAIL (worse than release, 96% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.90 | -11.85 | - | worse, within noise (71% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 4.20 | 1.50 | 0.00 | worse, within noise (89% of resamples) |
| share of started buildings dropped | 0.08 | 0.04 | 0.00 | worse, within noise (70% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.19 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.20 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.39 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 12.04 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.73 | - | - | n/a |
| air kills worth less than the plane | 0.83 | - | - | n/a |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.02 | - | 0.00 | n/a |
| ground given up share | 0.14 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.81 | -1.46 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 95% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.77 | 0.71 | - | ok |
| army share (neg) | 0.51 | 0.34 | - | ok |
| share of the game stalled on energy | 0.62 | 0.30 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.14 | 0.06 | - | FAIL (worse than release, 91% of resamples) |
| share of the game stalled on metal | 0.58 | 0.22 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -3.53 | -4.85 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.05 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| their basic towers killed /10min (neg) | -1.52 | -7.57 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.26 | 0.34 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 807.50 | 725.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.10 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (31)** over 10 games (10 of our seats, 10 release seats); 23 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
