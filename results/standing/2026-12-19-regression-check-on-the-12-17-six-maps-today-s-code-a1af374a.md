<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Regression check on the 12-17 six maps: today's code (a1af374a)", "games": 12, "W": 1, "L": 2, "w": 4, "l": 5, "inc20": 0.55, "verdict": "Regression: 5 of 12 ahead (won 1, lost 2), x0.55, against 21 of 36 and x1.05 / x1.41 on 12-17 (the evening batch, 11 of 18 and x1.05, ran after the 12-17 19:30 game update, so the update does not explain it). Carrot read x0.64-0.67 against x1.09-2.12. Bisect follows: the 12-17 evening scripts (a283f17d) and the 12-18 opening commit (f87fe74b), each on today's DLL."} -->
# Regression check on the 12-17 six maps: today's code (a1af374a)

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Was the AI better on 12-17? The 12-17 six maps and setup (25 min, +0) with today's code, against the two 12-17 batches (21 of 36 ahead).
- **Result:** 12 games: won 1, lost 2, timeouts ahead 4, behind 5; income at 20 min x0.55 ours/theirs
- **Verdict:** Regression: 5 of 12 ahead (won 1, lost 2), x0.55, against 21 of 36 and x1.05 / x1.41 on 12-17 (the evening batch, 11 of 18 and x1.05, ran after the 12-17 19:30 game update, so the update does not explain it). Carrot read x0.64-0.67 against x1.09-2.12. Bisect follows: the 12-17 evening scripts (a283f17d) and the 12-18 opening commit (f87fe74b), each on today's DLL.
- **Game build tested:** test-32279-1d0dc3b (12 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (12 games); Apexplant-lane-plant-standard = `9abdb6d391+de2ccee763f8` (12 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.21 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-212812-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | l | 25.0 | x0.52 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-212942-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Altair_Crossing_V4.1 | Cortex | None | 0 | w | 25.0 | x0.58 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-213113-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Glacier Pass 1.2 | Cortex | None | 0 | l | 25.0 | x0.66 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-213244-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x0.67 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-213413-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 25.0 | x0.67 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-213543-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 24.0 | x0.18 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-213714-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Great Divide V1 | Cortex | None | 0 | w | 25.0 | x0.85 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-213844-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 8 | Altair_Crossing_V4.1 | Cortex | None | 0 | w | 25.0 | x1.47 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-214014-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Cortex | None | 0 | W | 12.94 | - | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-214144-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 10 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 18.31 | - | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-214315-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 11 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 25.0 | x0.64 | 3808f5663a+9d4856ba76ea, 9abdb6d391+de2ccee763f8 | `matches/20261219-214445-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.75 | 2.67 | - | FAIL (worse than release, 93% of resamples) |
| t2->4th moho (min) | 7.10 | 6.59 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.47 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -20.73 | -22.53 | - | ok |
| adv plant frame x | - | 1.26 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.24 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.75 | 0.40 | 0.00 | ok, short of aim |
| base lost /covered min | 57.92 | 25.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.84 | 2.86 | - | ok |
| no t2 by minute 20 | 0.20 | 0.10 | - | ok |
| frozen minutes | 0.17 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.67 | 2.67 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.08 | 0.08 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 6.08 | 3.42 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.07 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.24 | 0.11 | - | worse, within noise (83% of resamples) |
| outlying extractors with no turret | 0.33 | 0.14 | 0.00 | FAIL (worse than release, 97% of resamples) |
| metal spilled from a full bank | 0.03 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 208.68 | 489.12 | - | ok |
| second advanced plant framed before the first stood | 0.08 | 0.00 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.18 | 0.44 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.75 | 2.75 | - | ok |
| metal in ground guns at home by minute 5 | 166.25 | 332.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.75 | 1.08 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -463.33 | -291.67 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.75 | 5.17 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 119.17 | 235.00 | - | ok |
| extractors short of the opponent at minute 5 | 3.08 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.83 | 0.08 | - | ok |
| walkers called back before reaching their site by minute 15 | 17.25 | 47.08 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.33 | 1.08 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.01 | 3.74 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -3.17 | - | FAIL (worse than release, 96% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -3.67 | - | FAIL (worse than release, 97% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 3.25 | 5.42 | - | ok |
| nano turrets started beside two open nano frames | 2.83 | 5.25 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.58 | 5.61 | - | ok |
| basic plants framed by minute 6 | 1.08 | 1.08 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.49 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.08 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 49.58 | 70.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.53 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.45 | 0.55 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 275.67 | 173.69 | - | FAIL (worse than release, 96% of resamples) |
| economy metal with no gun reaching it | 0.26 | 0.07 | - | FAIL (worse than release, 93% of resamples) |
| gun metal guarding less than its cost | 0.45 | 0.53 | - | ok |
| raider repeat kills /10min | 7.07 | 6.68 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -6.94 | -7.58 | - | ok |
| their army / ours, 8-12 min | 0.65 | 0.86 | - | ok |
| lost per killed | 2.15 | 1.07 | - | worse, within noise (84% of resamples) |
| reclaimed / killed (neg) | -0.38 | -0.24 | - | ok |
| bare-hands minutes | 0.33 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -4.00 | - | worse, within noise (84% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.36 | 0.32 | - | ok |
| army joins fights late | 0.25 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 147.80 | 16.70 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 10.70 | 2.53 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.66 | 0.78 | - | ok |
| building metal killed beside an idle escort | 0.25 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.62 | 1.17 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 1.60 | 1.12 | 0.00 | worse, within noise (70% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.77 | 0.56 | 0.00 | FAIL (worse than release, 97% of resamples) |
| tower frames started and never finished | 0.22 | 0.16 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.17 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.03 | 0.08 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.10 | 1.88 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 1.50 | 0.25 | 0.00 | FAIL (worse than release, 94% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.25 | 0.29 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.68 | 0.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.63 | 3.63 | - | worse, within noise (54% of resamples) |
| advanced constructor elections to repair or reclaim | 0.48 | 0.06 | - | worse, within noise (79% of resamples) |
| buildings killed unanswered | 0.09 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.05 | 0.23 | 0.00 | ok, short of aim |
| army off the line | 0.11 | 0.07 | - | ok |
| army idle in our base while their army is in it | 0.18 | 0.25 | - | ok |
| planner offers of buildings we cannot build | 0.08 | 0.00 | 0.00 | ok, short of aim |
| -advanced share of gun metal after T2 | 0.10 | 0.08 | - | ok |
| -scouts and radar planes built /10min | -0.62 | -0.24 | - | ok |
| -army share in attack groups, min 10-20 | 0.13 | 0.19 | - | worse, within noise (70% of resamples) |
| -fighters guarding per bomber sortie | -0.22 | -0.80 | - | FAIL (worse than release, 100% of resamples) |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 8.42 | 9.25 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 68.26 | 73.13 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.17 | -7.25 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -560.00 | -420.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.83 | -9.34 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 6.83 | 5.33 | 0.00 | worse, within noise (64% of resamples) |
| share of started buildings dropped | 0.11 | 0.07 | 0.00 | worse, within noise (64% of resamples) |
| minutes at 200+ metal income with no gantry | 0.17 | 0.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.33 | 1.55 | - | ok |
| defence under half its target while buildings die | 0.26 | 0.21 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.21 | 0.38 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.36 | 0.33 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 25.38 | 9.20 | 0.00 | worse, within noise (88% of resamples) |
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
| air metal lost, share of air trade | 0.65 | 0.70 | - | ok |
| air kills worth less than the plane | 0.75 | 0.73 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.32 | 0.20 | 0.00 | worse, within noise (76% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.27 | 0.15 | 0.00 | worse, within noise (76% of resamples) |
| ground given up share | 0.16 | 0.16 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.98 | -1.18 | - | worse, within noise (78% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.36 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.08 | 0.08 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.71 | 0.69 | - | ok |
| army share (neg) | 0.47 | 0.38 | - | ok |
| share of the game stalled on energy | 0.62 | 0.51 | - | worse, within noise (87% of resamples) |
| share of the first 4 minutes stalled on energy | 0.31 | 0.14 | - | FAIL (worse than release, 96% of resamples) |
| share of the game stalled on metal | 0.51 | 0.39 | - | FAIL (worse than release, 95% of resamples) |
| -log income at 20 | -3.99 | -4.54 | - | FAIL (worse than release, 92% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 1.00 | 0.33 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.17 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.07 | 49.64 | - | ok |
| same costly building started again unpaid /10min | 0.21 | 0.76 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.39 | 0.61 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 3.26 | 0.76 | 0.00 | worse, within noise (89% of resamples) |
| their basic towers killed /10min (neg) | -3.02 | -4.11 | - | worse, within noise (68% of resamples) |
| largest unit type, share of army metal | 0.35 | 0.29 | - | worse, within noise (73% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 731.25 | 343.75 | 0.00 | worse, within noise (71% of resamples) |
| games won or ahead | 0.33 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (23)** over 12 games (12 of our seats, 12 release seats); 47 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
