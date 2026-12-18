<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "Constructor need counts the banked metal as already here (reverted)", "games": 8, "W": 1, "L": 0, "w": 3, "l": 4, "inc20": 0.8, "verdict": "Reverted. Income at minute 8 36.6 vs 34.1 (stake alone), minute 14 101.7 vs 108.2, minute 20 mean 185 vs 200; median ratio 1.15/0.85 vs 1.48/1.14. W1 L0 T7. On Full Metal Plate it added ~5 m/s at minute 5 (mean ~29 vs ~22-24 over 12 games) but more constructors did not close the gap: matched counts later still read ~28 vs ~41"} -->
# Constructor need counts the banked metal as already here (reverted)

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Full Metal Plate made 2-8 constructors by minute 5 to v0.5.28's 10-14 while the bank sat full; the constructor need waited on income for every head of the plan. The constructors' share of banked metal and energy now paid the first heads at once. 1v1 vs BARb hard +50, 25 min, four maps x Armada/Cortex, with the constructor stake
- **Result:** 8 games: won 1, lost 0, timeouts ahead 3, behind 4; income at 20 min x0.80 ours/theirs
- **Verdict:** Reverted. Income at minute 8 36.6 vs 34.1 (stake alone), minute 14 101.7 vs 108.2, minute 20 mean 185 vs 200; median ratio 1.15/0.85 vs 1.48/1.14. W1 L0 T7. On Full Metal Plate it added ~5 m/s at minute 5 (mean ~29 vs ~22-24 over 12 games) but more constructors did not close the gap: matched counts later still read ~28 vs ~41
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `b97dc57475+c6fb825bcca0` (8 games); BARb-stable-hard = `?` (8 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Supreme Isthmus v2.1, Tangerine_Remake 1.0
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Tangerine_Remake 1.0 --minutes 25 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Tangerine_Remake 1.0 | Armada | None | 0 | w | 25.0 | x0.81 | ?, b97dc57475+c6fb825bcca0 | `matches/20261218-210129-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.42 | ?, b97dc57475+c6fb825bcca0 | `matches/20261218-210350-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 2 | Carrot Mountains v2.0 | Armada | None | 0 | W | 22.34 | x2.36 | ?, b97dc57475+c6fb825bcca0 | `matches/20261218-210605-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 3 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 25.0 | x0.28 | ?, b97dc57475+c6fb825bcca0 | `matches/20261218-210824-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 4 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 25.0 | x1.02 | ?, b97dc57475+c6fb825bcca0 | `matches/20261218-211041-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x0.72 | ?, b97dc57475+c6fb825bcca0 | `matches/20261218-211255-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 6 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 25.0 | x1.17 | ?, b97dc57475+c6fb825bcca0 | `matches/20261218-211504-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |
| 7 | Supreme Isthmus v2.1 | Cortex | None | 0 | l | 25.0 | x0.88 | ?, b97dc57475+c6fb825bcca0 | `matches/20261218-211731-Apexunlock-lane-unlock-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.09 | 13.36 | - | ok |
| t2->4th moho (min) | 7.36 | 13.36 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -26.16 | -39.39 | - | FAIL (worse than release, 90% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.02 | 0.00 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 117.92 | - | 0.00 | n/a |
| oldest plant order min | 3.71 | - | - | n/a |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.25 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.75 | 2.75 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 1.00 | 0.25 | 0.00 | worse, within noise (67% of resamples) |
| extractors with no turret reaching them | 0.50 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.58 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.06 | 0.05 | - | ok |
| mean metal banked, minutes 2 to 15 | 1075.53 | - | - | n/a |
| second advanced plant framed before the first stood | 0.38 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 2.00 | 1.50 | - | ok |
| metal in ground guns at home by minute 5 | 197.50 | 130.62 | - | worse, within noise (53% of resamples) |
| radars and ground guns standing by minute 2 | 0.75 | 0.25 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -86.88 | -424.38 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.12 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 287.50 | 492.50 | - | ok |
| extractors short of the opponent at minute 5 | 0.88 | 1.25 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.62 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 20.88 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.50 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.82 | 0.00 | - | worse, within noise (86% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -1.57 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.71 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 15.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| nano turrets started beside two open nano frames | 8.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 5.78 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 2.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.32 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.38 | 0.00 | - | worse, within noise (60% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 237.50 | 54.38 | - | worse, within noise (88% of resamples) |
| constructors owed an escort that hold one (neg) | -0.38 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.75 | 0.38 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 111.43 | - | - | n/a |
| economy metal with no gun reaching it | 0.27 | 0.09 | - | FAIL (worse than release, 95% of resamples) |
| gun metal guarding less than its cost | 0.50 | 0.44 | - | ok |
| raider repeat kills /10min | 14.97 | 3.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.25 | -14.22 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.68 | - | - | n/a |
| lost per killed | 2.18 | 0.98 | - | worse, within noise (84% of resamples) |
| reclaimed / killed (neg) | -0.25 | -0.06 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.48 | 0.28 | - | worse, within noise (86% of resamples) |
| army joins fights late | 0.25 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 192.23 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.85 | - | - | n/a |
| building metal killed beside an idle escort | 0.23 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.24 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.62 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.87 | 0.36 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.16 | 0.04 | 0.00 | worse, within noise (78% of resamples) |
| half-built frames left with nobody building | 1.00 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.05 | 0.07 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 3.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.06 | 0.06 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.64 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.05 | 4.02 | - | ok |
| advanced constructor elections to repair or reclaim | 0.30 | - | - | n/a |
| buildings killed unanswered | 0.11 | 0.26 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.27 | 0.00 | ok, short of aim |
| army off the line | 0.11 | 0.08 | - | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 10.00 | 12.25 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 106.97 | 125.20 | - | ok |
| basic extractors standing at minute 4 (neg) | -6.00 | -5.62 | - | ok |
| army when the advanced lab starts (neg) | -882.50 | -2730.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.10 | -8.91 | - | worse, within noise (87% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 10.38 | 4.12 | 0.00 | FAIL (worse than release, 99% of resamples) |
| share of started buildings dropped | 0.14 | 0.01 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 0.50 | 0.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.62 | 1.12 | - | ok |
| defence under half its target while buildings die | 0.42 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 4.46 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air kills worth less than the plane | 0.59 | - | - | n/a |
| strike wing size at first contact (neg) | -1.50 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.15 | - | 0.00 | n/a |
| ground given up share | 0.38 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.29 | -2.34 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 1.00 | 0.00 | 0.00 | worse, within noise (81% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.61 | - | ok |
| army share (neg) | 0.43 | 0.34 | - | ok |
| share of the game stalled on energy | 0.33 | 0.35 | - | ok |
| share of the first 4 minutes stalled on energy | 0.06 | 0.03 | - | ok |
| share of the game stalled on metal | 0.21 | 0.14 | - | worse, within noise (62% of resamples) |
| -log income at 20 | -5.22 | -5.56 | - | worse, within noise (60% of resamples) |
| water-only weapons share against a fleet (neg) | 0.00 | 0.01 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.37 | 0.19 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.33 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.12 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.57 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.53 | 0.47 | - | ok |
| enemy buildings on our half, min 5-20 | 0.14 | 1.47 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.78 | -5.17 | - | worse, within noise (88% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.31 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1015.62 | 1855.21 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (24)** over 8 games (8 of our seats, 8 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
