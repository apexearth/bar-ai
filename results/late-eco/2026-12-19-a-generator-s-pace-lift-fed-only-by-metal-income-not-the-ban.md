<!-- meta {"date": "2026-12-19", "topic": "late-eco", "title": "A generator's pace lift fed only by metal income, not the bank", "games": 4, "W": 0, "L": 0, "w": 3, "l": 1, "inc20": 0.93, "verdict": "Minute 5 extractors 5-8 (nw 5-7); income at minute 8 31 (32); metal at minute 20 mean 151 (146); army at minute 20 mean 32k (21k); no Comet collapse (nw 1 of 2); extractors with no turret 0.44 (0.44). Kept."} -->
# A generator's pace lift fed only by metal income, not the bank

- **Date:** 2026-12-19
- **Topic:** late-eco
- **Purpose:** PaceLiftM (the ladder's credit for a generator speeding every energy-stalled build) counted the metal bank over the 30 s lookahead as supply, and the ladder adds the lift to income for good: 1,000-1,300 banked metal at minute 2 lifted a solar 0.43 -> 6.53 and an advanced solar 1.71 -> 10.81, past a fully kept extractor. Now its metal cap is SustainedMInc alone (the ladder carries the bank separately). nl vs nw (rebuy keep), same 4 maps vs BARb hard.
- **Result:** 4 games: won 0, lost 0, timeouts ahead 3, behind 1; income at 20 min x0.93 ours/theirs
- **Verdict:** Minute 5 extractors 5-8 (nw 5-7); income at minute 8 31 (32); metal at minute 20 mean 151 (146); army at minute 20 mean 32k (21k); no Comet collapse (nw 1 of 2); extractors with no turret 0.44 (0.44). Kept.
- **Game build tested:** test-32279-1d0dc3b (4 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexplant-lane-plant-standard = `80ac72ddca+ef0afd2a1cf7` (4 games); BARb-stable-hard = `?` (4 games)
- **Maps:** Carrot Mountains v2.0, Comet Catcher Remake 1.8, Tangerine_Remake 1.0
- **Sides:** Cortex/Armada; **bonus:** 50; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --minutes 20 --handicap 50 --speed 20 --sides Cortex,Armada`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | w | 20.0 | x1.04 | 80ac72ddca+ef0afd2a1cf7, ? | `matches/20261219-051259-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 1 | Tangerine_Remake 1.0 | Cortex/Armada | None | 0 | l | 20.0 | x0.34 | 80ac72ddca+ef0afd2a1cf7, ? | `matches/20261219-051450-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex/Armada | None | 0 | w | 20.0 | x1.61 | 80ac72ddca+ef0afd2a1cf7, ? | `matches/20261219-051647-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |
| 3 | Carrot Mountains v2.0 | Cortex/Armada | None | 0 | w | 20.0 | x1.32 | 80ac72ddca+ef0afd2a1cf7, ? | `matches/20261219-051840-Apexplant-lane-plant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.03 | 6.51 | - | ok |
| t2->4th moho (min) | 6.29 | 6.51 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -44.00 | -55.30 | - | worse, within noise (63% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 0.00 | - | 0.00 | n/a |
| oldest plant order min | 2.33 | - | - | n/a |
| no t2 by minute 20 | 0.00 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 7.50 | 4.75 | - | FAIL (worse than release, 95% of resamples) |
| mex lost to ticks by 10 min | 1.50 | 0.00 | 0.00 | worse, within noise (83% of resamples) |
| extractors with no turret reaching them | 0.44 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.51 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.01 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 547.21 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | 0.00 | 0.00 | n/a |
| ground guns at home by minute 5 | 0.50 | 2.00 | - | ok |
| metal in ground guns at home by minute 5 | 45.00 | 170.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.25 | 0.25 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -50.00 | -490.00 | - | FAIL (worse than release, 99% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 2.00 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 115.00 | 517.50 | - | ok |
| extractors short of the opponent at minute 5 | 1.25 | 0.00 | 0.00 | worse, within noise (60% of resamples) |
| extractor trips dropped by minute 5 | 0.50 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 42.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.25 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.64 | 0.00 | - | worse, within noise (79% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 1.75 | 0.00 | - | worse, within noise (69% of resamples) |
| nano turrets started beside two open nano frames | 3.25 | 0.00 | - | FAIL (worse than release, 95% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 4.37 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.76 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 60.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.46 | - | - | n/a |
| fusions short of the opponent at minute 20 | 0.50 | 0.25 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 124.78 | - | - | n/a |
| economy metal with no gun reaching it | 0.26 | 0.12 | - | FAIL (worse than release, 92% of resamples) |
| gun metal guarding less than its cost | 0.57 | 0.49 | - | ok |
| raider repeat kills /10min | 9.62 | 2.78 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.38 | -18.61 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.83 | - | - | n/a |
| lost per killed | 2.16 | 1.48 | - | worse, within noise (66% of resamples) |
| reclaimed / killed (neg) | -0.37 | -0.16 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.00 | 0.00 | ok, short of aim |
| army lost outgunned | 0.44 | 0.26 | - | worse, within noise (84% of resamples) |
| army joins fights late | 0.19 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 368.38 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.56 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.89 | - | - | n/a |
| building metal killed beside an idle escort | 0.30 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.88 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.88 | 0.28 | 0.00 | FAIL (worse than release, 95% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.86 | 0.34 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.25 | 0.16 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.00 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.04 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 2.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.06 | 0.01 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.71 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.62 | 1.93 | - | worse, within noise (80% of resamples) |
| advanced constructor elections to repair or reclaim | 0.79 | - | - | n/a |
| buildings killed unanswered | 0.08 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.11 | 0.00 | ok, short of aim |
| army off the line | 0.13 | 0.04 | - | worse, within noise (64% of resamples) |
| army idle in our base while their army is in it | 0.45 | 0.36 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 8.25 | 13.50 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 82.13 | 98.02 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.75 | -6.00 | - | worse, within noise (88% of resamples) |
| army when the advanced lab starts (neg) | -2785.00 | -3707.50 | - | worse, within noise (87% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -9.58 | -10.25 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 5.25 | 1.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.06 | 0.01 | 0.00 | worse, within noise (86% of resamples) |
| minutes at 200+ metal income with no gantry | 1.00 | 0.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.75 | 1.00 | - | worse, within noise (62% of resamples) |
| defence under half its target while buildings die | 0.50 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.67 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 12.59 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.65 | - | - | n/a |
| air kills worth less than the plane | 0.46 | - | - | n/a |
| strike wing size at first contact (neg) | -3.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | 0.02 | - | 0.00 | n/a |
| ground given up share | 0.22 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.97 | -1.70 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.25 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.61 | - | ok |
| army share (neg) | 0.49 | 0.38 | - | ok |
| share of the game stalled on energy | 0.29 | 0.23 | - | worse, within noise (55% of resamples) |
| share of the first 4 minutes stalled on energy | 0.27 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.16 | 0.06 | - | worse, within noise (83% of resamples) |
| -log income at 20 | -5.23 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.03 | 0.02 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.67 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.62 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.55 | 0.45 | - | ok |
| enemy buildings on our half, min 5-20 | 0.50 | 0.18 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.88 | -4.86 | - | FAIL (worse than release, 98% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.20 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1585.00 | 2255.56 | 0.00 | ok, short of aim |
| games won or ahead | 0.75 | 0.50 | - | ok |

Contract: **FAIL (23)** over 4 games (4 of our seats, 4 release seats); 25 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
