<!-- meta {"date": "2026-12-31", "topic": "early-raids", "title": "Lab-time split alone vs v0.5.30, 4v4 Comet +50, 40 min", "games": 4, "W": 0, "L": 3, "w": 0, "l": 1, "inc20": 0.48, "verdict": "0W 3L 1 time limit. Metal/s at minute 16 205 (204 without), at minute 20 371 (219 without); buildings lost by minute 8 not better. BARb hard on the Mac, 8 games a side: 4W 2D 2L against 5W 3D 0L without it, extractors at minute 8 32.6 against 39.6, home killed 1,517 against 908. Not kept."} -->
# Lab-time split alone vs v0.5.30, 4v4 Comet +50, 40 min

- **Date:** 2026-12-31
- **Topic:** early-raids
- **Purpose:** The split without the budget-hold change (40c87a9a)
- **Result:** 4 games: won 0, lost 3, timeouts ahead 0, behind 1; income at 20 min x0.48 ours/theirs
- **Verdict:** 0W 3L 1 time limit. Metal/s at minute 16 205 (204 without), at minute 20 371 (219 without); buildings lost by minute 8 not better. BARb hard on the Mac, 8 games a side: 4W 2D 2L against 5W 3D 0L without it, extractors at minute 8 32.6 against 39.6, home killed 1,517 against 908. Not kept.
- **Game build tested:** test-32305-b6ea122 (4 games) | **his lobby's build:** test-32409-40ec00b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.30-standard
- **Code:** Apex-v0.5.30-standard = `v0.5.30` (4 games); Apexunlock-lane-unlock-standard = `4385538cc0+db945fe2481f` (4 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** matches/csf/cc4-s1, matches/csf/cc4-s2, matches/csf/cc4-s3, matches/csf/cc4-s4
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.30:standard --map Comet Catcher Remake 1.8 --per-side 4 --box-size 0.2 --sides Cortex,Cortex --handicap 50 --seed 1 --minutes 40 --modoption dev_stats=1 --ai-option apex_verbose=1 --ai-option-b apex_verbose=1 --out matches/csf/cc4-s1 --write-dir matches/_engine-csf-1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | 1 | 0 | l | 40.0 | x0.93 | 4385538cc0+db945fe2481f, v0.5.30 | `matches/csf/cc4-s1` |
| 1 | Comet Catcher Remake 1.8 | Cortex | 2 | 1 | L | 34.65 | x0.29 | 4385538cc0+db945fe2481f, v0.5.30 | `matches/csf/cc4-s2` |
| 2 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | L | 29.7 | x0.29 | 4385538cc0+db945fe2481f, v0.5.30 | `matches/csf/cc4-s3` |
| 3 | Comet Catcher Remake 1.8 | Armada | 4 | 1 | L | 29.59 | x0.68 | 4385538cc0+db945fe2481f, v0.5.30 | `matches/csf/cc4-s4` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| commander walk before the first factory | 227.46 | 5.01 | 150.00 | FAIL (worse than release, 100% of resamples) |
| land factory told enough army, target under the army held | 0.00 | 0.00 | 0.15 | ok |
| army units that never leave home, made min 8-16 | 0.32 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| raid seconds in our base, min 4-20 | 77.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| light guns after m25 | 8.83 | 11.12 | 2.00 | ok, short of aim |
| eco seat ground towers before minute 17 | - | - | 5.00 | n/a |
| eco seat fusions by minute 15 | - | - | -4.00 | n/a |
| eco seat mobile aa metal | - | - | 1000.00 | n/a |
| own advanced lab before minute 13 beside a team one | 0.20 | 0.31 | 0.50 | ok |
| eco seat second advanced cons given before minute 15 | 0.00 | 2.33 | 1.00 | ok |
| eco seat gifts that left it under two advanced cons | 0.00 | 0.00 | 0.00 | ok |
| army lost on a retreat walk | 0.42 | 0.41 | 0.40 | ok, short of aim |
| reclaim decisions per building | 2.30 | 1.48 | 1.20 | worse, within noise (68% of resamples) |
| side metal spilled, whole game | 0.00 | 0.00 | 0.04 | ok |
| seat with no factory at minute 5 | 0.00 | 0.00 | 0.05 | ok |
| turret requests expired with no builder | 0.14 | 0.03 | 0.15 | FAIL (worse than release, 100% of resamples) |
| constructor metal lost ahead of the army | 2831.88 | - | 400.00 | n/a |
| bomb salvos that are a second pass on the same target | - | - | 0.25 | n/a |
| bombers sent that never dropped on a target | - | 1.00 | 0.30 | n/a |
| big-blast unit metal lost retreating on our half | - | - | 5000.00 | n/a |
| furthest extractor ahead of the furthest gun | 327.56 | 495.45 | 500.00 | ok |
| shelled min w/o dome | 4.99 | 0.00 | 2.00 | FAIL (worse than release, 100% of resamples) |
| t2->1st moho (min) | 2.31 | 2.37 | - | ok |
| t2->4th moho (min) | 6.46 | 7.66 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.86 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -21.71 | -42.67 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 1.74 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.44 | 0.00 | ok |
| t2 cons given early | 0.56 | 0.69 | 0.00 | ok, short of aim |
| supers before 4 moho | 0.00 | 1.62 | 0.00 | ok |
| lone t2 con minutes | 0.36 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 566.25 | 7.88 | 0.00 | worse, within noise (66% of resamples) |
| oldest plant order min | 3.30 | 4.28 | - | ok |
| no t2 by minute 20 | 0.38 | 0.00 | - | FAIL (worse than release, 98% of resamples) |
| frozen minutes | 2.38 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| com minutes on their half | 0.97 | 0.62 | - | ok |
| com lost on their half | 0.00 | 0.19 | 0.00 | ok |
| commander lost anywhere | 0.81 | 0.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander lost with no energy for his D-gun | 0.06 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| commander about-turns, minutes 0-10 | 7.50 | 5.00 | - | FAIL (worse than release, 95% of resamples) |
| -commander forward share, min 4-10 | 0.09 | 0.21 | - | FAIL (worse than release, 98% of resamples) |
| minute the commander first stood a quarter of the way out | 7.15 | 5.39 | - | worse, within noise (89% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 6.06 | 6.62 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 375.69 | 392.10 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.31 | 0.81 | - | FAIL (worse than release, 92% of resamples) |
| seconds the start stood with no gun after the commander left | 378.70 | 5.97 | - | FAIL (worse than release, 100% of resamples) |
| their gun-minutes on our ground by 20 | 86.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| their extractors on our ground at minute 10 | 3.50 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| constructor trips over a minute, min 0-10 | 5.62 | - | - | n/a |
| mex lost to ticks by 10 min | 0.06 | 0.12 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.45 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.37 | 0.18 | 0.00 | FAIL (worse than release, 96% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 521.17 | 469.86 | - | worse, within noise (60% of resamples) |
| second advanced plant framed before the first stood | 0.23 | 0.56 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.38 | 0.00 | 0.00 | worse, within noise (60% of resamples) |
| ground guns at home by minute 5 | 0.25 | 4.00 | - | ok |
| metal in ground guns at home by minute 5 | 21.88 | 430.31 | - | ok |
| radars and ground guns standing by minute 2 | 0.06 | 0.88 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -266.25 | -645.31 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 1.50 | 0.75 | 0.00 | ok, short of aim |
| minutes 4-12 with nothing raiding | 6.94 | 2.69 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of metal in plants by minute 10 | 0.07 | 0.06 | - | ok |
| kinds of plant built by minute 10 | 1.31 | 1.38 | - | ok |
| share of metal in build power by minute 20 | 0.26 | 0.29 | - | ok |
| no anti-nuke built by minute 25 | 0.50 | 0.31 | - | ok |
| advanced solar and nano metal started by minute 5 | 162.50 | 326.25 | - | ok |
| extractors short of the opponent at minute 5 | 2.38 | 0.88 | 0.00 | worse, within noise (70% of resamples) |
| extractor trips dropped by minute 5 | 2.44 | 2.06 | - | ok |
| walkers called back before reaching their site by minute 15 | 0.44 | 123.94 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.25 | 1.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 9.79 | 2.43 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -2.22 | -4.56 | - | worse, within noise (76% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -3.00 | -6.94 | - | FAIL (worse than release, 93% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 1.81 | 1.50 | - | ok |
| nano turrets started beside two open nano frames | 11.19 | 70.31 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.89 | 4.66 | - | ok |
| basic plants framed by minute 6 | 1.19 | 1.12 | - | ok |
| seats whose first plant is a hover platform | 0.00 | 0.00 | - | ok |
| minute the first plant stood | 1.09 | 0.34 | 1.00 | FAIL (worse than release, 100% of resamples) |
| front line standing in our own base | 0.21 | 1.00 | 0.10 | ok, short of aim |
| attacks arriving a few units at a time | 0.41 | - | 0.30 | n/a |
| minutes with no radar standing (share of 3-25) | 0.42 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.06 | 2.00 | - | ok |
| buildings reclaimed and started again within 5 minutes | 16.88 | 6.25 | - | FAIL (worse than release, 100% of resamples) |
| basic ground constructors at minute 20 beside 5+ advanced air ones | - | - | - | n/a |
| basic solars started after our first fusion | 0.86 | 0.12 | - | ok |
| metal overflowed by minute 20, share of metal made | 0.00 | 0.00 | - | ok |
| hands sent to a build that ended before they arrived, share | 0.23 | - | - | n/a |
| first two advanced plants started within two minutes | 0.50 | 0.14 | - | worse, within noise (67% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 119.06 | 740.31 | - | ok |
| constructors and resurrection bots lost by minute 20, share of those made | 0.59 | 0.39 | - | FAIL (worse than release, 100% of resamples) |
| resurrection bots lost by minute 20, share of those made | 0.76 | 0.57 | - | FAIL (worse than release, 100% of resamples) |
| constructors, share of plant metal by minute 10 | 0.27 | 0.41 | - | ok |
| constructors made by minute 5, short of the opponent | 1.94 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| metal of buildings and constructors killed by minute 8 | 667.00 | 117.19 | - | FAIL (worse than release, 100% of resamples) |
| resurrection bots lost over the whole game, share of those made | 1.03 | 0.73 | 0.50 | worse, within noise (75% of resamples) |
| resurrection bots, share of plant metal by minute 20 | 0.14 | 0.16 | - | ok |
| constructors owed an escort that hold one (neg) | -0.41 | -0.00 | - | ok |
| fusions short of the opponent at minute 20 | 2.31 | 0.56 | 0.00 | FAIL (worse than release, 91% of resamples) |
| seconds a fusion takes to build | 163.38 | 170.77 | - | ok |
| economy metal with no gun reaching it | 0.49 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.62 | 0.57 | - | ok |
| raider repeat kills /10min | 9.59 | 4.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.15 | -7.93 | - | ok |
| their army / ours, 8-12 min | 0.96 | 0.91 | - | ok |
| lost per killed | 3.46 | 0.81 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.22 | -0.16 | - | ok |
| bare-hands minutes | 3.62 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| mex done by 3 min (neg) | -3.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.07 | 0.00 | ok, short of aim |
| army lost outgunned | 0.71 | 0.59 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.23 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 10.20 | 12.97 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 4.00 | 8.38 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.63 | 0.84 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.25 | 1.37 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 3.04 | 2.36 | 0.00 | worse, within noise (63% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.94 | 0.60 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.30 | 0.24 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.81 | 0.00 | 0.00 | FAIL (worse than release, 94% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 1.17 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.12 | 0.02 | 0.00 | FAIL (worse than release, 97% of resamples) |
| wind and solars standing past minute 25 beside fusion | 37.06 | 28.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| fusions standing at the first advanced fusion | 3.83 | 2.44 | - | ok |
| minutes with fighters owed and no air plant | 8.50 | 0.23 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 1.00 | 1.31 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | 4195.12 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.07 | 0.37 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.21 | 0.32 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 9.62 | 8.73 | - | ok |
| advanced constructor elections to repair or reclaim | 0.61 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.11 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.14 | 0.14 | - | ok |
| army metal standing far from every building of our side | 0.05 | 0.13 | - | ok |
| army metal standing in the middle of the map | 0.11 | 0.25 | - | ok |
| minute the army first reached the enemy start nearest its own | 15.69 | 4.28 | - | FAIL (worse than release, 100% of resamples) |
| share of army metal lost to enemy towers by minute 20 | 0.21 | 0.35 | - | ok |
| army idle in our base while their army is in it | 0.20 | 0.32 | - | ok |
| planner offers of buildings we cannot build | 0.31 | 0.00 | 0.00 | ok, short of aim |
| -advanced share of gun metal after T2 | - | - | - | n/a |
| -scouts and radar planes built /10min | -14.21 | -35.08 | - | FAIL (worse than release, 100% of resamples) |
| -army share in attack groups, min 10-20 | 0.07 | 0.15 | - | worse, within noise (72% of resamples) |
| -fighters guarding per bomber sortie | -0.47 | -0.16 | - | ok |
| minutes without a land lab | 0.39 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 10.44 | 13.94 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 103.25 | 67.94 | - | FAIL (worse than release, 100% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.25 | -5.75 | - | FAIL (worse than release, 94% of resamples) |
| army when the advanced lab starts (neg) | -1150.00 | -1240.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.34 | -9.86 | - | worse, within noise (71% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 13.12 | 14.56 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.15 | 0.04 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes at 200+ metal income with no gantry | 0.25 | 2.25 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.75 | 2.19 | - | ok |
| gantry metal in units under 30 s of income | 0.11 | 0.42 | - | ok |
| ground army metal from advanced labs after the gantry | 0.19 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| plant copies beyond one of each kind at the end, with a gantry | 0.00 | 0.92 | - | ok |
| seats with no gantry unit in a 30+ minute game | 0.75 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| gantry metal short of the opponent's (share) | 0.92 | 0.38 | - | FAIL (worse than release, 100% of resamples) |
| basic generators and converters standing 10+ min after the first fusion | 1.00 | 3.44 | - | ok |
| enemy metal killed by missile silos (share) | 0.00 | 0.00 | - | ok |
| opposing gantry metal per heavy gun standing at the end | 30675.62 | 9184.38 | - | FAIL (worse than release, 100% of resamples) |
| defence under half its target while buildings die | 0.35 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.12 | 0.00 | 0.00 | ok, short of aim |
| old generators beside a fusion | 3.66 | 4.99 | 0.00 | ok, short of aim |
| nano turrets idle, minute 15 on | 0.35 | 0.30 | 0.00 | ok, short of aim |
| silos standing apart | - | 0.61 | 0.00 | n/a |
| energy bank full, metal short | 0.46 | 0.42 | 0.00 | ok, short of aim |
| minutes without a converter | 0.96 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.39 | 0.53 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| bombers parked | - | 0.13 | 0.00 | n/a |
| scouts all lost | - | - | 0.00 | n/a |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 4.77 | 2.18 | 0.00 | worse, within noise (66% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.50 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.89 | 0.64 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.82 | 0.49 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -7.00 | - | FAIL (worse than release, 100% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.11 | 0.37 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.14 | 0.14 | 0.00 | ok, short of aim |
| ground given up share | 0.22 | 0.12 | 0.00 | worse, within noise (87% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| constructors standing, minute 20 on | 11.01 | 51.90 | 10.00 | ok, short of aim |
| log peak cons per income | -1.50 | -1.45 | - | ok |
| advanced lab copies before the gantry | 0.12 | 0.69 | 0.00 | ok, short of aim |
| first gantry order minute | 31.00 | 24.58 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.50 | 0.25 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.71 | 0.63 | - | ok |
| army share (neg) | 0.39 | 0.38 | - | ok |
| share of the game stalled on energy | 0.49 | 0.58 | - | ok |
| share of the first 4 minutes stalled on energy | 0.03 | 0.05 | - | ok |
| share of the game stalled on metal | 0.30 | 0.43 | - | ok |
| -log income at 20 | -4.14 | -4.83 | - | FAIL (worse than release, 99% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 14.96 | 9.79 | - | FAIL (worse than release, 95% of resamples) |
| heaviest units standing idle, longest min | 1.29 | 2.15 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | - | 2.15 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.38 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.12 | 1.88 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | -0.25 | - | n/a |
| large sites open, seconds of income | 1.30 | 65.66 | - | ok |
| same costly building started again unpaid /10min | 1.50 | 1.75 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.50 | 0.48 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.48 | 0.51 | - | ok |
| enemy buildings on our half, min 5-20 | 2.44 | 0.11 | 0.00 | worse, within noise (76% of resamples) |
| their basic towers killed /10min (neg) | -2.63 | -8.30 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1559.82 | 728.57 | 0.00 | FAIL (worse than release, 99% of resamples) |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 651.20 | 120.40 | - | FAIL (worse than release, 100% of resamples) |
| gun metal with no construction turret in reach, min 10-20 | 0.84 | 0.82 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (63)** over 4 games (16 of our seats, 16 release seats); 69 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
