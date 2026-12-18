<!-- meta {"date": "2026-12-17", "topic": "release-gate", "title": "Release gate b9ef02ff: candidate vs BARb hard, Comet Catcher +50", "games": 6, "W": 0, "L": 1, "w": 2, "l": 3, "inc20": 0.65, "verdict": "gate FAIL: 2/6 ahead vs BARb, income x0.65, where v0.5.28 had 5/6 and x1.40"} -->
# Release gate b9ef02ff: candidate vs BARb hard, Comet Catcher +50

- **Date:** 2026-12-17
- **Topic:** release-gate
- **Purpose:** Release gate for b9ef02ff as v0.6.0, at +50.
- **Result:** 6 games: won 0, lost 1, timeouts ahead 2, behind 3; income at 20 min x0.65 ours/theirs
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `282b089547+ec3296110d0a` (6 games); BARb-stable-hard = `?` (6 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** 50; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 25 --handicap 50 --speed 20 --sides Armada,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | None | 0 | l | 25.0 | x0.39 | 282b089547+ec3296110d0a, ? | `matches/20261218-034315-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.63 | 282b089547+ec3296110d0a, ? | `matches/20261218-034803-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Legion | None | 0 | l | 25.0 | x0.53 | 282b089547+ec3296110d0a, ? | `matches/20261218-035254-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Armada | None | 0 | w | 25.0 | x0.97 | 282b089547+ec3296110d0a, ? | `matches/20261218-035826-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 24.93 | x0.13 | 282b089547+ec3296110d0a, ? | `matches/20261218-040317-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Legion | None | 0 | w | 25.0 | x4.67 | 282b089547+ec3296110d0a, ? | `matches/20261218-040800-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.98 | 13.05 | - | ok |
| t2->4th moho (min) | 5.93 | 13.05 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -55.67 | -44.47 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.40 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.16 | - | - | n/a |
| no t2 by minute 20 | 0.33 | 0.00 | - | FAIL (worse than release, 92% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.17 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.17 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| commander about-turns, minutes 0-10 | 4.33 | 3.83 | - | ok |
| mex lost to ticks by 10 min | 2.17 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| extractors with no turret reaching them | 0.65 | 0.39 | - | FAIL (worse than release, 96% of resamples) |
| outlying extractors with no turret | 0.74 | 0.37 | 0.00 | FAIL (worse than release, 99% of resamples) |
| metal spilled from a full bank | 0.03 | 0.05 | - | ok |
| mean metal banked, minutes 2 to 15 | 826.63 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | - | 0.00 | n/a |
| ground guns at home by minute 5 | 1.17 | 1.33 | - | ok |
| metal in ground guns at home by minute 5 | 100.83 | 115.83 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.17 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -33.33 | -706.67 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.50 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 486.67 | 421.67 | - | worse, within noise (51% of resamples) |
| extractors short of the opponent at minute 5 | 2.00 | 0.17 | 0.00 | worse, within noise (84% of resamples) |
| extractor trips dropped by minute 5 | 0.33 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 65.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.17 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.64 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -2.75 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -3.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 10.67 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| nano turrets started beside two open nano frames | 7.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.46 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.70 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.17 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.36 | - | - | n/a |
| fusions short of the opponent at minute 20 | 1.83 | 0.17 | 0.00 | FAIL (worse than release, 97% of resamples) |
| seconds a fusion takes to build | 104.30 | - | - | n/a |
| economy metal with no gun reaching it | 0.40 | 0.43 | - | ok |
| gun metal guarding less than its cost | 0.36 | 0.43 | - | ok |
| raider repeat kills /10min | 26.60 | 4.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.60 | -25.21 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.91 | - | - | n/a |
| lost per killed | 2.39 | 0.65 | - | FAIL (worse than release, 90% of resamples) |
| reclaimed / killed (neg) | -0.44 | -0.06 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.24 | 0.48 | - | ok |
| army joins fights late | 0.25 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 102.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.50 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.01 | 0.00 | 0.00 | ok, short of aim |
| armed units priced with no power | 0.33 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.83 | - | - | n/a |
| building metal killed beside an idle escort | 0.20 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.25 | 0.35 | 0.00 | worse, within noise (77% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.92 | 0.54 | 0.00 | FAIL (worse than release, 98% of resamples) |
| tower frames started and never finished | 0.23 | 0.08 | 0.00 | FAIL (worse than release, 99% of resamples) |
| half-built frames left with nobody building | 1.17 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.15 | 0.07 | 0.00 | worse, within noise (65% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.03 | 0.25 | - | worse, within noise (84% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.65 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.70 | 4.39 | - | ok |
| advanced constructor elections to repair or reclaim | 0.55 | - | - | n/a |
| buildings killed unanswered | 0.14 | 0.25 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.27 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.04 | - | ok |
| minutes without a land lab | 0.02 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 12.33 | 13.83 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 86.27 | 105.31 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.33 | -5.17 | - | FAIL (worse than release, 96% of resamples) |
| army when the advanced lab starts (neg) | -2290.00 | -2985.00 | - | worse, within noise (71% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.84 | -9.34 | - | ok |
| own extractors reclaimed | 0.33 | - | 0.00 | n/a |
| frames left unfinished to decay | 7.67 | 2.67 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.07 | 0.01 | 0.00 | worse, within noise (86% of resamples) |
| minutes at 200+ metal income with no gantry | 1.67 | 0.33 | 0.00 | worse, within noise (64% of resamples) |
| advanced plants standing before the first gantry | 1.50 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.48 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.33 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 11.28 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | - | - | - | n/a |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | - | 0.00 | n/a |
| ground given up share | 0.25 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.22 | -2.17 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.67 | 0.00 | 0.00 | worse, within noise (72% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.48 | - | ok |
| army share (neg) | 0.56 | 0.33 | - | ok |
| share of the game stalled on energy | 0.26 | 0.30 | - | ok |
| share of the first 4 minutes stalled on energy | 0.18 | 0.01 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.17 | 0.10 | - | worse, within noise (51% of resamples) |
| -log income at 20 | -4.86 | -5.40 | - | worse, within noise (83% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.50 | 0.22 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.33 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.90 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.28 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.52 | 0.48 | - | ok |
| enemy buildings on our half, min 5-20 | 2.06 | 2.04 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -4.03 | -7.15 | - | worse, within noise (90% of resamples) |
| largest unit type, share of army metal | 0.27 | 0.27 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 597.92 | 455.21 | 0.00 | ok, short of aim |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (26)** over 6 games (6 of our seats, 6 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
