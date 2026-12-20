<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Three fixes: opening maps", "games": 15, "W": 1, "L": 1, "w": 5, "l": 8, "inc20": 0.62, "verdict": "Opening still short: income at 10 min 27.2 vs 47.9 (0.57; bar 1.00-1.32), 6 of 15 ahead, won 1, lost 1, x0.62. Supreme Isthmus carries most of it (ours 9-22 vs 45-87): an energy stall from minute 4 (91 s stalled by 5.5 min). One game failed to load."} -->
# Three fixes: opening maps

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Saving ramp removed, constructors staked until replaced, lab-assist energy charged once. Four opening maps, 20 min, +0, lanes plant and nano. Bar b9ef02ff: income at 10 min 1.00-1.32 ours/theirs, x0.98-1.04 at 20, 4/8 ahead.
- **Result:** 15 games: won 1, lost 1, timeouts ahead 5, behind 8; income at 20 min x0.62 ours/theirs
- **Verdict:** Opening still short: income at 10 min 27.2 vs 47.9 (0.57; bar 1.00-1.32), 6 of 15 ahead, won 1, lost 1, x0.62. Supreme Isthmus carries most of it (ours 9-22 vs 45-87): an energy stall from minute 4 (91 s stalled by 5.5 min). One game failed to load.
- **Game build tested:** test-32279-1d0dc3b (15 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard, Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (15 games); Apexnano-lane-nano-standard = `c32a4afbd9+181b63b07e71` (8 games); Apexplant-lane-plant-standard = `c32a4afbd9+181b63b07e71` (7 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | W | 19.14 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-011100-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.35 | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-011401-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.68 | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-011531-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.06 | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-011902-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.46 | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-012032-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.85 | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-012203-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.73 | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-012434-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 7 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 13.98 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-011100-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 8 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x2.05 | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-011230-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 9 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.15 | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-011401-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 10 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.49 | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-011531-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 11 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.46 | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-011902-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 12 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x3.16 | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-012032-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 13 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.05 | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-012203-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 14 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.29 | 3808f5663a+9d4856ba76ea, c32a4afbd9+181b63b07e71 | `matches/20261220-012434-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.21 | 3.44 | - | ok |
| t2->4th moho (min) | 3.42 | 4.54 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.25 | 0.00 | ok |
| -income at T2 start | -31.83 | -28.76 | - | ok |
| adv plant frame x | - | 1.80 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.26 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.80 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.27 | 0.00 | ok |
| base lost /covered min | 0.00 | 31.25 | 0.00 | ok |
| oldest plant order min | 1.93 | 2.75 | - | ok |
| no t2 by minute 20 | 0.31 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.03 | 1.20 | - | ok |
| com lost on their half | 0.07 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| commander lost anywhere | 0.07 | 0.07 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 5.67 | 2.93 | - | FAIL (worse than release, 98% of resamples) |
| -commander forward share, min 4-10 | 0.01 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.73 | 0.00 | 0.00 | worse, within noise (76% of resamples) |
| extractors with no turret reaching them | 0.61 | 0.29 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.75 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.03 | 0.03 | - | ok |
| mean metal banked, minutes 2 to 15 | 371.48 | 699.52 | - | ok |
| second advanced plant framed before the first stood | 0.23 | 0.13 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.33 | 0.33 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.67 | 1.40 | - | ok |
| metal in ground guns at home by minute 5 | 60.00 | 173.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.67 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -365.67 | -361.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.13 | 4.40 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 46.00 | 268.00 | - | ok |
| extractors short of the opponent at minute 5 | 4.73 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.40 | 0.20 | - | ok |
| walkers called back before reaching their site by minute 15 | 25.73 | 57.07 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.80 | 0.67 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.83 | 4.15 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 1.13 | 3.80 | - | ok |
| nano turrets started beside two open nano frames | 0.87 | 4.80 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 7.06 | 5.32 | - | worse, within noise (67% of resamples) |
| basic plants framed by minute 6 | 1.27 | 1.13 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.72 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 324.00 | 312.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.47 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.29 | 0.14 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 232.50 | 180.25 | - | FAIL (worse than release, 96% of resamples) |
| economy metal with no gun reaching it | 0.36 | 0.18 | - | FAIL (worse than release, 98% of resamples) |
| gun metal guarding less than its cost | 0.51 | 0.49 | - | ok |
| raider repeat kills /10min | 10.83 | 8.24 | 0.00 | worse, within noise (85% of resamples) |
| their mex killed /10min (neg) | -9.59 | -16.41 | - | FAIL (worse than release, 98% of resamples) |
| their army / ours, 8-12 min | 0.52 | 0.68 | - | ok |
| lost per killed | 1.54 | 1.47 | - | ok |
| reclaimed / killed (neg) | -0.27 | -0.19 | - | ok |
| bare-hands minutes | 0.13 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -5.00 | - | FAIL (worse than release, 97% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.30 | 0.42 | - | ok |
| army joins fights late | 0.24 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 87.93 | 13.19 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.91 | 1.02 | 0.00 | FAIL (worse than release, 98% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.80 | 0.77 | - | ok |
| building metal killed beside an idle escort | 0.24 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.38 | 0.19 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.47 | 0.63 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.90 | 0.72 | 0.00 | FAIL (worse than release, 98% of resamples) |
| tower frames started and never finished | 0.22 | 0.19 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.47 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.07 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.43 | 1.00 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.87 | 0.07 | 0.00 | FAIL (worse than release, 92% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.13 | 0.13 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.74 | 0.41 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.25 | 2.56 | - | ok |
| advanced constructor elections to repair or reclaim | 0.69 | 0.02 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.10 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.20 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.06 | - | ok |
| army idle in our base while their army is in it | 0.38 | 0.26 | - | worse, within noise (64% of resamples) |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.09 | - | ok |
| -scouts and radar planes built /10min | -2.87 | -8.89 | - | FAIL (worse than release, 100% of resamples) |
| -army share in attack groups, min 10-20 | 0.15 | 0.26 | - | worse, within noise (87% of resamples) |
| -fighters guarding per bomber sortie | -0.27 | -0.07 | - | ok |
| minutes without a land lab | 0.26 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 7.20 | 7.13 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 95.32 | 107.90 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.80 | -8.53 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1000.00 | -1260.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.95 | -9.76 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 5.53 | 5.07 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.11 | 0.07 | 0.00 | worse, within noise (57% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.60 | 1.40 | - | ok |
| defence under half its target while buildings die | 0.42 | 0.22 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes 2-10 without a constructor | 0.27 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.75 | 0.21 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.42 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 10.48 | 16.35 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.47 | 0.44 | - | ok |
| air kills worth less than the plane | 0.61 | 0.75 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -1.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.03 | 0.27 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.15 | 0.05 | 0.00 | worse, within noise (64% of resamples) |
| ground given up share | 0.23 | 0.20 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.57 | -1.07 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.07 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.70 | - | ok |
| army share (neg) | 0.45 | 0.35 | - | ok |
| share of the game stalled on energy | 0.42 | 0.42 | - | ok |
| share of the first 4 minutes stalled on energy | 0.27 | 0.16 | - | worse, within noise (89% of resamples) |
| share of the game stalled on metal | 0.36 | 0.31 | - | worse, within noise (54% of resamples) |
| -log income at 20 | -4.21 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.03 | - | worse, within noise (56% of resamples) |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.07 | 0.67 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.55 | 35.79 | - | ok |
| same costly building started again unpaid /10min | 0.37 | 0.46 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.40 | 0.60 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.40 | 1.51 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.22 | -2.65 | - | ok |
| largest unit type, share of army metal | 0.42 | 0.30 | - | FAIL (worse than release, 95% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 345.00 | 844.44 | 0.00 | ok, short of aim |
| games won or ahead | 0.40 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (25)** over 15 games (15 of our seats, 15 release seats); 43 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
