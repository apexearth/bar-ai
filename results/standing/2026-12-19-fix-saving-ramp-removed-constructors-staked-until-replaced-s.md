<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Fix: saving ramp removed, constructors staked until replaced -- six maps", "games": 22, "W": 2, "L": 2, "w": 8, "l": 10, "inc20": 1.04, "verdict": "Income fixed, results not yet: 10 of 22 ahead (won 2, lost 2), x1.04 -- today x0.55, b9ef02ff 9 of 12 and x1.28. Two games produced no match folder (engine load)."} -->
# Fix: saving ramp removed, constructors staked until replaced -- six maps

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** The two 12-18 drops fixed on today's code: the economy saving ramp (c367a495) removed, and a constructor's stake (b97dc574) charged only over the seconds a plant needs to replace it. 12-17 six maps, 25 min, +0, lanes plant and nano.
- **Result:** 22 games: won 2, lost 2, timeouts ahead 8, behind 10; income at 20 min x1.04 ours/theirs
- **Verdict:** Income fixed, results not yet: 10 of 22 ahead (won 2, lost 2), x1.04 -- today x0.55, b9ef02ff 9 of 12 and x1.28. Two games produced no match folder (engine load).
- **Game build tested:** test-32279-1d0dc3b (22 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (22 games); Apexnano-lane-nano-standard = `c32a4afbd9+98086d9a2d25` (11 games); Apexplant-lane-plant-standard = `c32a4afbd9+98086d9a2d25` (11 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Great Divide V1 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Great Divide V1 | Cortex | None | 0 | w | 25.0 | x1.72 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232251-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Altair_Crossing_V4.1 | Cortex | None | 0 | l | 25.0 | x0.28 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232421-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Glacier Pass 1.2 | Cortex | None | 0 | w | 25.0 | x7.99 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232552-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.90 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232722-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 25.0 | x0.45 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232853-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 25.0 | x1.02 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-233023-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Great Divide V1 | Cortex | None | 0 | W | 13.01 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-233254-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 23.35 | x8.19 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-233424-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 8 | Glacier Pass 1.2 | Cortex | None | 0 | w | 25.0 | x7.07 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-233554-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 9 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.12 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-233724-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 10 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 25.0 | x0.58 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-233854-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 11 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 24.99 | x0.29 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232121-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 12 | Altair_Crossing_V4.1 | Cortex | None | 0 | w | 25.0 | x1.24 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232421-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 13 | Glacier Pass 1.2 | Cortex | None | 0 | l | 25.0 | x3.24 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232552-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 14 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.56 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232722-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 15 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 25.0 | x0.96 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232853-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 16 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 23.22 | x0.25 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-233023-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 17 | Great Divide V1 | Cortex | None | 0 | l | 25.0 | x1.82 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-233254-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 18 | Altair_Crossing_V4.1 | Cortex | None | 0 | w | 25.0 | x2.75 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-233424-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 19 | Glacier Pass 1.2 | Cortex | None | 0 | w | 25.0 | x0.58 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-233554-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 20 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.62 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-233725-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 21 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 25.0 | x1.15 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-233855-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.16 | 4.10 | - | ok |
| t2->4th moho (min) | 7.87 | 8.29 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.41 | 0.00 | FAIL (worse than release, 93% of resamples) |
| -income at T2 start | -27.10 | -22.99 | - | ok |
| adv plant frame x | - | 1.40 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.21 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.58 | 0.00 | ok |
| lone t2 con minutes | 1.10 | 1.26 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 49.58 | 0.00 | ok |
| oldest plant order min | 3.03 | 3.14 | - | ok |
| no t2 by minute 20 | 0.24 | 0.10 | - | worse, within noise (59% of resamples) |
| frozen minutes | 0.09 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.25 | 1.59 | - | ok |
| com lost on their half | 0.00 | 0.05 | 0.00 | ok |
| commander lost anywhere | 0.14 | 0.09 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 6.00 | 3.64 | - | FAIL (worse than release, 98% of resamples) |
| -commander forward share, min 4-10 | 0.04 | 0.21 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.41 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.48 | 0.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.02 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 296.15 | 591.20 | - | ok |
| second advanced plant framed before the first stood | 0.09 | 0.09 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.41 | 0.44 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.55 | 2.45 | - | ok |
| metal in ground guns at home by minute 5 | 49.09 | 315.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.32 | 1.05 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -451.36 | -464.55 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.27 | 5.27 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 155.00 | 290.00 | - | ok |
| extractors short of the opponent at minute 5 | 2.36 | 0.18 | 0.00 | FAIL (worse than release, 98% of resamples) |
| extractor trips dropped by minute 5 | 0.82 | 0.23 | - | ok |
| walkers called back before reaching their site by minute 15 | 28.00 | 46.55 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.32 | 1.18 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.86 | 2.27 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -0.70 | -2.88 | - | worse, within noise (74% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.90 | -3.38 | - | worse, within noise (74% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 3.14 | 5.55 | - | ok |
| nano turrets started beside two open nano frames | 4.05 | 3.68 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.90 | 6.26 | - | ok |
| basic plants framed by minute 6 | 1.18 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.42 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.23 | 0.18 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 217.73 | 86.82 | - | worse, within noise (89% of resamples) |
| constructors owed an escort that hold one (neg) | -0.52 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.62 | 0.43 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 212.38 | 134.90 | - | FAIL (worse than release, 98% of resamples) |
| economy metal with no gun reaching it | 0.28 | 0.10 | - | FAIL (worse than release, 95% of resamples) |
| gun metal guarding less than its cost | 0.52 | 0.50 | - | ok |
| raider repeat kills /10min | 10.34 | 6.44 | 0.00 | FAIL (worse than release, 98% of resamples) |
| their mex killed /10min (neg) | -7.74 | -12.14 | - | FAIL (worse than release, 94% of resamples) |
| their army / ours, 8-12 min | 0.52 | 1.17 | - | ok |
| lost per killed | 1.60 | 1.48 | - | ok |
| reclaimed / killed (neg) | -0.32 | -0.31 | - | ok |
| bare-hands minutes | 0.18 | 0.09 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -4.50 | - | FAIL (worse than release, 94% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.35 | 0.42 | - | ok |
| army joins fights late | 0.26 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 113.32 | 17.21 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 7.87 | 1.47 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.72 | 0.73 | - | ok |
| building metal killed beside an idle escort | 0.25 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.78 | 0.44 | 0.00 | worse, within noise (74% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.64 | 1.17 | 0.00 | worse, within noise (76% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.86 | 0.58 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.18 | 0.21 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.27 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.06 | 0.09 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.76 | 1.76 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 1.14 | 0.73 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.20 | 0.14 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.72 | 0.43 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.28 | 4.00 | - | ok |
| advanced constructor elections to repair or reclaim | 0.70 | 0.07 | - | FAIL (worse than release, 99% of resamples) |
| buildings killed unanswered | 0.10 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.07 | - | ok |
| army idle in our base while their army is in it | 0.22 | 0.31 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.08 | 0.15 | - | ok |
| -scouts and radar planes built /10min | -0.13 | -5.64 | - | FAIL (worse than release, 99% of resamples) |
| -army share in attack groups, min 10-20 | 0.18 | 0.22 | - | ok |
| -fighters guarding per bomber sortie | -0.27 | -0.59 | - | worse, within noise (66% of resamples) |
| minutes without a land lab | 0.07 | 0.01 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 9.73 | 7.50 | - | FAIL (worse than release, 91% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 66.00 | 73.87 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.59 | -6.77 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -710.00 | -420.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.27 | -9.20 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 8.73 | 7.32 | 0.00 | worse, within noise (63% of resamples) |
| share of started buildings dropped | 0.12 | 0.12 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.18 | 0.45 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.45 | 1.41 | - | ok |
| defence under half its target while buildings die | 0.32 | 0.17 | 0.00 | worse, within noise (90% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.19 | 0.60 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.31 | 0.36 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.06 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 13.14 | 10.60 | 0.00 | worse, within noise (68% of resamples) |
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
| air metal lost, share of air trade | 0.61 | 0.65 | - | ok |
| air kills worth less than the plane | 0.66 | 0.67 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.25 | 0.29 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.20 | 0.20 | 0.00 | ok, short of aim |
| ground given up share | 0.17 | 0.19 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.03 | -1.12 | - | ok |
| advanced lab copies before the gantry | 0.05 | 0.14 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.68 | - | ok |
| army share (neg) | 0.47 | 0.41 | - | ok |
| share of the game stalled on energy | 0.52 | 0.59 | - | ok |
| share of the first 4 minutes stalled on energy | 0.26 | 0.17 | - | worse, within noise (86% of resamples) |
| share of the game stalled on metal | 0.42 | 0.41 | - | ok |
| -log income at 20 | -4.12 | -4.32 | - | worse, within noise (46% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.17 | 0.00 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.05 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.14 | 1.14 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.91 | 48.65 | - | ok |
| same costly building started again unpaid /10min | 0.15 | 1.05 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.46 | 0.54 | - | FAIL (worse than release, 90% of resamples) |
| enemy buildings on our half, min 5-20 | 1.57 | 2.03 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -5.06 | -2.58 | - | ok |
| largest unit type, share of army metal | 0.31 | 0.31 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 829.17 | 704.17 | 0.00 | ok, short of aim |
| games won or ahead | 0.45 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (22)** over 22 games (22 of our seats, 22 release seats); 46 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
