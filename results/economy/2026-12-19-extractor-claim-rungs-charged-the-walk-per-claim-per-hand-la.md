<!-- meta {"date": "2026-12-19", "topic": "economy", "title": "Extractor claim rungs charged the walk per claim per hand (ladder)", "games": 8, "W": 0, "L": 0, "w": 1, "l": 7, "inc20": 0.52, "verdict": "Rejected, reverted: 1 ahead / 7 behind, income at 20 min x0.52 (today's build x1.00, 3 ahead). Income at 10 min 27 vs their 42 (today's build 34 vs 42); extractors at 8 min 9-20 vs 13-34, fewer than before. Pricing the walk honestly made claims dearer on the whole ladder, so the plan leaned further from extractors rather than taking them sooner. Losses turned in the opening: behind on extractors from minute 6 in 7 of 8."} -->
# Extractor claim rungs charged the walk per claim per hand (ladder)

- **Date:** 2026-12-19
- **Topic:** economy
- **Purpose:** Opening: the ladder charged an open-spot claim batch one mean walk over every worker (~6 s) while a finished extractor held its hand ~63 s, so deferring an extractor cost the plan nothing and near winds won. Now walk x k / wide. vs v0.5.28, four maps, +0, 20 min.
- **Result:** 8 games: won 0, lost 0, timeouts ahead 1, behind 7; income at 20 min x0.52 ours/theirs
- **Verdict:** Rejected, reverted: 1 ahead / 7 behind, income at 20 min x0.52 (today's build x1.00, 3 ahead). Income at 10 min 27 vs their 42 (today's build 34 vs 42); extractors at 8 min 9-20 vs 13-34, fewer than before. Pricing the walk honestly made claims dearer on the whole ladder, so the plan leaned further from extractors rather than taking them sooner. Losses turned in the opening: behind on extractors from minute 6 in 7 of 8.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexunlock-lane-unlock-standard = `85870516d4+80c2eb22623f` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.32 | 3808f5663a+9d4856ba76ea, 85870516d4+80c2eb22623f | `matches/20261219-200237-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.33 | 3808f5663a+9d4856ba76ea, 85870516d4+80c2eb22623f | `matches/20261219-200407-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.53 | 3808f5663a+9d4856ba76ea, 85870516d4+80c2eb22623f | `matches/20261219-200537-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.35 | 3808f5663a+9d4856ba76ea, 85870516d4+80c2eb22623f | `matches/20261219-200707-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.52 | 3808f5663a+9d4856ba76ea, 85870516d4+80c2eb22623f | `matches/20261219-200837-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.02 | 3808f5663a+9d4856ba76ea, 85870516d4+80c2eb22623f | `matches/20261219-201008-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.89 | 3808f5663a+9d4856ba76ea, 85870516d4+80c2eb22623f | `matches/20261219-201138-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.62 | 3808f5663a+9d4856ba76ea, 85870516d4+80c2eb22623f | `matches/20261219-201308-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.98 | 4.46 | - | ok |
| t2->4th moho (min) | 4.09 | 5.86 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.24 | 0.00 | n/a |
| -income at T2 start | -22.84 | -34.71 | - | worse, within noise (70% of resamples) |
| adv plant frame x | - | 1.54 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.76 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.29 | 0.00 | ok |
| lone t2 con minutes | 0.33 | 0.29 | 0.00 | ok, short of aim |
| base lost /covered min | 32.50 | 25.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.12 | 2.39 | - | ok |
| no t2 by minute 20 | 0.25 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 1.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 7.50 | 2.38 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.75 | 0.00 | 0.00 | worse, within noise (56% of resamples) |
| extractors with no turret reaching them | 0.50 | 0.30 | - | FAIL (worse than release, 94% of resamples) |
| outlying extractors with no turret | 0.61 | 0.34 | 0.00 | FAIL (worse than release, 98% of resamples) |
| metal spilled from a full bank | 0.01 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 278.69 | 633.01 | - | ok |
| second advanced plant framed before the first stood | 0.38 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.60 | 0.00 | ok |
| ground guns at home by minute 5 | 1.12 | 0.88 | - | ok |
| metal in ground guns at home by minute 5 | 101.25 | 131.25 | - | ok |
| radars and ground guns standing by minute 2 | 0.75 | 0.88 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -328.75 | -413.12 | - | worse, within noise (56% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.50 | 3.88 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 103.75 | 185.00 | - | ok |
| extractors short of the opponent at minute 5 | 4.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.75 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 24.38 | 58.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.25 | 0.75 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.88 | 2.76 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -0.50 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.50 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 1.50 | 7.00 | - | ok |
| nano turrets started beside two open nano frames | 0.12 | 4.25 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 9.33 | 3.20 | - | FAIL (worse than release, 98% of resamples) |
| basic plants framed by minute 6 | 1.50 | 1.12 | - | worse, within noise (62% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.51 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.25 | 0.38 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 188.12 | 451.88 | - | ok |
| constructors owed an escort that hold one (neg) | -0.54 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.25 | 0.00 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 128.00 | 229.33 | - | ok |
| economy metal with no gun reaching it | 0.44 | 0.17 | - | FAIL (worse than release, 99% of resamples) |
| gun metal guarding less than its cost | 0.53 | 0.61 | - | ok |
| raider repeat kills /10min | 9.31 | 8.06 | 0.00 | worse, within noise (63% of resamples) |
| their mex killed /10min (neg) | -9.69 | -11.67 | - | ok |
| their army / ours, 8-12 min | 0.59 | 0.61 | - | ok |
| lost per killed | 1.36 | 1.15 | - | worse, within noise (47% of resamples) |
| reclaimed / killed (neg) | -0.24 | -0.21 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -6.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.38 | 0.45 | - | ok |
| army joins fights late | 0.19 | 0.22 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 122.31 | 17.43 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.37 | 0.50 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.91 | 0.83 | - | ok |
| building metal killed beside an idle escort | 0.22 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.12 | 0.62 | 0.00 | worse, within noise (67% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.56 | 0.62 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.86 | 0.79 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.28 | 0.19 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.25 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.05 | 0.04 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.25 | 0.40 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 2.62 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.11 | 0.25 | - | worse, within noise (82% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.72 | 0.37 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes until a lost extractor spot is retaken | 3.45 | 2.35 | - | worse, within noise (61% of resamples) |
| advanced constructor elections to repair or reclaim | - | 0.03 | - | n/a |
| buildings killed unanswered | 0.05 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.04 | - | ok |
| army idle in our base while their army is in it | 0.45 | 0.33 | - | worse, within noise (59% of resamples) |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.04 | - | ok |
| -scouts and radar planes built /10min | -1.19 | -10.69 | - | FAIL (worse than release, 100% of resamples) |
| -army share in attack groups, min 10-20 | 0.15 | 0.21 | - | worse, within noise (50% of resamples) |
| -fighters guarding per bomber sortie | -0.44 | -0.25 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 6.75 | 7.88 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 97.80 | 124.34 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.00 | -9.75 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1320.00 | -1225.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.48 | -10.07 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 7.62 | 5.50 | 0.00 | worse, within noise (71% of resamples) |
| share of started buildings dropped | 0.10 | 0.07 | 0.00 | worse, within noise (46% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.62 | 1.00 | - | worse, within noise (53% of resamples) |
| defence under half its target while buildings die | 0.36 | 0.26 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.34 | 0.00 | ok |
| wiped bomber runs | 0.25 | 0.67 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 14.35 | 11.62 | 0.00 | worse, within noise (50% of resamples) |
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
| air metal lost, share of air trade | 0.63 | 0.75 | - | ok |
| air kills worth less than the plane | 0.65 | - | - | n/a |
| strike wing size at first contact (neg) | -2.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.30 | 0.40 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.32 | 0.07 | 0.00 | worse, within noise (89% of resamples) |
| ground given up share | 0.16 | 0.25 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.68 | -1.15 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.25 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.71 | 0.70 | - | ok |
| army share (neg) | 0.42 | 0.31 | - | ok |
| share of the game stalled on energy | 0.43 | 0.50 | - | ok |
| share of the first 4 minutes stalled on energy | 0.29 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.35 | 0.41 | - | ok |
| -log income at 20 | -4.01 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.00 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.62 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.14 | 27.12 | - | ok |
| same costly building started again unpaid /10min | 0.06 | 0.42 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.38 | 0.62 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.16 | 0.43 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.19 | -3.26 | - | worse, within noise (82% of resamples) |
| largest unit type, share of army metal | 0.34 | 0.34 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 302.50 | 836.11 | 0.00 | ok, short of aim |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (19)** over 8 games (8 of our seats, 8 release seats); 36 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
