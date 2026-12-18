<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Three-way, new DLL: hand score earns the plan's saving (reverted)", "games": 16, "W": 1, "L": 2, "w": 8, "l": 5, "inc20": 0.75, "verdict": "Reverted: inert for its purpose. Small generators bought past minute 15: 0-23 per game against the baseline's 0-15. Income minute 14 96, minute 20 203 (baseline 90/183). An earlier 30-min batch (ce/cf) read minute 14 78 with both Isthmus games collapsed"} -->
# Three-way, new DLL: hand score earns the plan's saving (reverted)

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** The hand score of an economy start scaled by the share of its own build time it saves the plan, as its plan score already was, to stop basic constructors buying solars that save nothing late. Plus the kept changes
- **Result:** 16 games: won 1, lost 2, timeouts ahead 8, behind 5; income at 20 min x0.75 ours/theirs
- **Verdict:** Reverted: inert for its purpose. Small generators bought past minute 15: 0-23 per game against the baseline's 0-15. Income minute 14 96, minute 20 203 (baseline 90/183). An earlier 30-min batch (ce/cf) read minute 14 78 with both Isthmus games collapsed
- **Game build tested:** test-32279-1d0dc3b (16 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `159f2a8983+d053a0768eb1` (8 games); Apexunlock-lane-unlock-standard = `4957f006cf+1f674afc412c` (8 games); BARb-stable-hard = `?` (16 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 25, 30 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Tangerine_Remake 1.0 --minutes 25 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Tangerine_Remake 1.0 | Armada | None | 0 | L | 21.12 | x0.22 | 159f2a8983+d053a0768eb1, ? | `matches/20261218-215711-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 25.0 | x1.28 | 159f2a8983+d053a0768eb1, ? | `matches/20261218-215911-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Carrot Mountains v2.0 | Armada | None | 0 | w | 25.0 | x1.13 | 159f2a8983+d053a0768eb1, ? | `matches/20261218-220132-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Supreme Isthmus v2.1 | Armada | None | 0 | w | 25.0 | x1.35 | 159f2a8983+d053a0768eb1, ? | `matches/20261218-220417-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 25.0 | x1.42 | 159f2a8983+d053a0768eb1, ? | `matches/20261218-220712-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.65 | 159f2a8983+d053a0768eb1, ? | `matches/20261218-221001-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 25.0 | x1.37 | 159f2a8983+d053a0768eb1, ? | `matches/20261218-221221-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Supreme Isthmus v2.1 | Cortex | None | 0 | L | 18.06 | - | 159f2a8983+d053a0768eb1, ? | `matches/20261218-221521-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 8 | Tangerine_Remake 1.0 | Armada | None | 0 | l | 30.0 | x0.57 | 4957f006cf+1f674afc412c, ? | `matches/20261218-212135-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 9 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 30.0 | x0.57 | 4957f006cf+1f674afc412c, ? | `matches/20261218-212413-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 10 | Carrot Mountains v2.0 | Armada | None | 0 | w | 30.0 | x2.33 | 4957f006cf+1f674afc412c, ? | `matches/20261218-212705-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 11 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 30.0 | x0.18 | 4957f006cf+1f674afc412c, ? | `matches/20261218-213041-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 12 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 30.0 | x1.28 | 4957f006cf+1f674afc412c, ? | `matches/20261218-213311-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 13 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 30.0 | x1.02 | 4957f006cf+1f674afc412c, ? | `matches/20261218-213639-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 14 | Carrot Mountains v2.0 | Cortex | None | 0 | W | 21.88 | x1.34 | 4957f006cf+1f674afc412c, ? | `matches/20261218-213911-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 15 | Supreme Isthmus v2.1 | Cortex | None | 0 | l | 30.0 | x0.09 | 4957f006cf+1f674afc412c, ? | `matches/20261218-214119-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.49 | 13.79 | - | ok |
| t2->4th moho (min) | 6.90 | 13.79 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| -income at T2 start | -28.20 | -43.00 | - | FAIL (worse than release, 96% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.14 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.97 | - | - | n/a |
| no t2 by minute 20 | 0.07 | 0.00 | - | ok |
| frozen minutes | 0.12 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.38 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.12 | 0.00 | 0.00 | worse, within noise (87% of resamples) |
| commander about-turns, minutes 0-10 | 5.12 | 3.94 | - | worse, within noise (59% of resamples) |
| mex lost to ticks by 10 min | 2.00 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| extractors with no turret reaching them | 0.51 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.62 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.06 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 888.53 | - | - | n/a |
| second advanced plant framed before the first stood | 0.50 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 1.50 | 1.62 | - | ok |
| metal in ground guns at home by minute 5 | 135.62 | 142.81 | - | ok |
| radars and ground guns standing by minute 2 | 0.44 | 0.25 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -90.00 | -544.06 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | 0.00 | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 0.57 | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.19 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 195.62 | 536.88 | - | ok |
| extractors short of the opponent at minute 5 | 0.44 | 0.56 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.69 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 31.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 1.81 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.46 | 0.00 | - | worse, within noise (87% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -2.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.50 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 9.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 5.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 7.03 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 2.19 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.39 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 1.12 | 0.00 | - | FAIL (worse than release, 96% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 50.62 | 24.06 | - | ok |
| constructors owed an escort that hold one (neg) | -0.34 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.94 | 0.38 | 0.00 | worse, within noise (50% of resamples) |
| seconds a fusion takes to build | 119.61 | - | - | n/a |
| economy metal with no gun reaching it | 0.31 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.54 | 0.38 | - | worse, within noise (85% of resamples) |
| raider repeat kills /10min | 13.07 | 4.51 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.99 | -14.67 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.80 | - | - | n/a |
| lost per killed | 2.45 | 0.75 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.33 | -0.08 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.50 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.42 | 0.32 | - | worse, within noise (68% of resamples) |
| army joins fights late | 0.24 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 156.19 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.01 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.86 | - | - | n/a |
| building metal killed beside an idle escort | 0.18 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.56 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.42 | 0.00 | 0.00 | FAIL (worse than release, 95% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.22 | 0.05 | 0.00 | FAIL (worse than release, 99% of resamples) |
| half-built frames left with nobody building | 0.94 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 3.00 | 1.60 | 0.00 | worse, within noise (60% of resamples) |
| share of energy spilled after minute 10 | 0.11 | 0.06 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | 35.94 | 22.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| fusions standing at the first advanced fusion | 3.83 | 4.33 | - | ok |
| minutes with fighters owed and no air plant | 1.50 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 3.31 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | 45.00 | 381.67 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.12 | 0.05 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.77 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.95 | 2.67 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | 0.54 | - | - | n/a |
| buildings killed unanswered | 0.11 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.05 | - | ok |
| minutes without a land lab | 0.07 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 9.44 | 11.19 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 98.82 | 113.79 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.50 | -5.38 | - | ok |
| army when the advanced lab starts (neg) | -850.00 | -3090.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.87 | -9.25 | - | worse, within noise (73% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 10.25 | 2.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.12 | 0.03 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes at 200+ metal income with no gantry | 2.25 | 1.75 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 2.33 | 1.19 | - | FAIL (worse than release, 99% of resamples) |
| defence under half its target while buildings die | 0.40 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.04 | - | 0.00 | n/a |
| wiped bomber runs | 0.44 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 6.79 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.00 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.00 | - | - | n/a |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.66 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.56 | 0.78 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.16 | 0.00 | 0.00 | worse, within noise (89% of resamples) |
| ground given up share | 0.35 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.23 | -2.07 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.19 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.50 | - | ok |
| army share (neg) | 0.49 | 0.36 | - | ok |
| share of the game stalled on energy | 0.31 | 0.32 | - | ok |
| share of the first 4 minutes stalled on energy | 0.10 | 0.06 | - | ok |
| share of the game stalled on metal | 0.19 | 0.12 | - | worse, within noise (83% of resamples) |
| -log income at 20 | -5.28 | -5.34 | - | ok |
| water-only weapons share against a fleet (neg) | 0.05 | 0.01 | - | ok |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | 6.30 | - | - | n/a |
| heaviest units standing idle, longest min | 0.85 | 0.15 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.92 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.06 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.90 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 1.04 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.54 | 0.46 | - | ok |
| enemy buildings on our half, min 5-20 | 0.34 | 0.94 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.24 | -4.85 | - | worse, within noise (88% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.28 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1074.17 | 1906.67 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (32)** over 16 games (16 of our seats, 16 release seats); 34 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
