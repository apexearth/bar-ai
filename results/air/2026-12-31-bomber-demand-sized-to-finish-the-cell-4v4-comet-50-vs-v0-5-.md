<!-- meta {"date": "2026-12-31", "topic": "air", "title": "Bomber demand sized to finish the cell, 4v4 Comet +50 vs v0.5.30 (bfin)", "games": 4, "W": 0, "L": 4, "w": 0, "l": 0, "inc20": 0.21, "verdict": "0-4. The price rose tenfold, bombers made did not (18 a game, 22 before; theirs 103): our air plants are fewer, later and mostly lost. Unproven."} -->
# Bomber demand sized to finish the cell, 4v4 Comet +50 vs v0.5.30 (bfin)

- **Date:** 2026-12-31
- **Topic:** air
- **Purpose:** Bomber demand read 1-4 planes; does sizing it to finish the target make more bombers
- **Result:** 4 games: won 0, lost 4, timeouts ahead 0, behind 0; income at 20 min x0.21 ours/theirs
- **Verdict:** 0-4. The price rose tenfold, bombers made did not (18 a game, 22 before; theirs 103): our air plants are fewer, later and mostly lost. Unproven.
- **Game build tested:** test-32305-b6ea122 (4 games) | **his lobby's build:** test-32409-40ec00b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.30-standard
- **Code:** Apex-v0.5.30-standard = `v0.5.30` (4 games); Apexunlock-lane-unlock-standard = `c19bc6326e+69ebff250b5a` (4 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 40 min
- **Runs:** matches/bfin/cc4-s1, matches/bfin/cc4-s2, matches/bfin/cc4-s3, matches/bfin/cc4-s4
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.30:standard --map Comet Catcher Remake 1.8 --per-side 4 --box-size 0.2 --sides Cortex,Cortex --handicap 50 --seed 1 --minutes 40 --modoption dev_stats=1 --ai-option apex_verbose=1 --ai-option-b apex_verbose=1 --out matches/bfin/cc4-s1 --write-dir matches/_engine-bfin-1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | 1 | 0 | L | 27.79 | x0.14 | c19bc6326e+69ebff250b5a, v0.5.30 | `matches/bfin/cc4-s1` |
| 1 | Comet Catcher Remake 1.8 | Cortex | 2 | 1 | L | 28.27 | x0.31 | c19bc6326e+69ebff250b5a, v0.5.30 | `matches/bfin/cc4-s2` |
| 2 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | L | 30.24 | x0.50 | c19bc6326e+69ebff250b5a, v0.5.30 | `matches/bfin/cc4-s3` |
| 3 | Comet Catcher Remake 1.8 | Armada | 4 | 1 | L | 22.2 | x0.10 | c19bc6326e+69ebff250b5a, v0.5.30 | `matches/bfin/cc4-s4` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| commander walk before the first factory | 262.73 | 5.01 | 150.00 | FAIL (worse than release, 100% of resamples) |
| land factory told enough army, target under the army held | 0.00 | 0.00 | 0.15 | ok |
| army units that never leave home, made min 8-16 | 0.44 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| raid seconds in our base, min 4-20 | 143.12 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| light guns after m25 | - | 0.50 | 2.00 | n/a |
| eco seat ground towers before minute 17 | - | - | 5.00 | n/a |
| eco seat fusions by minute 15 | - | - | -4.00 | n/a |
| eco seat mobile aa metal | - | - | 1000.00 | n/a |
| own advanced lab before minute 13 beside a team one | 0.08 | 0.00 | 0.50 | ok |
| eco seat second advanced cons given before minute 15 | 0.00 | 0.00 | 1.00 | ok |
| eco seat gifts that left it under two advanced cons | 0.00 | 0.00 | 0.00 | ok |
| army lost on a retreat walk | 0.55 | 0.36 | 0.40 | ok, short of aim |
| reclaim decisions per building | 3.00 | 1.47 | 1.20 | FAIL (worse than release, 100% of resamples) |
| side metal spilled, whole game | 0.01 | 0.00 | 0.04 | ok |
| seat with no factory at minute 5 | 0.06 | 0.00 | 0.05 | worse, within noise (66% of resamples) |
| turret requests expired with no builder | 0.06 | 0.03 | 0.15 | ok |
| constructor metal lost ahead of the army | 1210.94 | - | 400.00 | n/a |
| bomb salvos that are a second pass on the same target | 0.18 | - | 0.25 | n/a |
| bombers sent that never dropped on a target | 0.48 | 1.00 | 0.30 | ok, short of aim |
| big-blast unit metal lost retreating on our half | - | - | 5000.00 | n/a |
| furthest extractor ahead of the furthest gun | - | 805.08 | 500.00 | n/a |
| shelled min w/o dome | 2.97 | - | 2.00 | n/a |
| t2->1st moho (min) | 2.01 | 2.32 | - | ok |
| t2->4th moho (min) | 7.21 | 5.86 | 3.00 | worse, within noise (60% of resamples) |
| lab-job leaves/job | 0.80 | 0.48 | 0.00 | worse, within noise (66% of resamples) |
| -income at T2 start | -23.66 | -53.45 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 1.18 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.54 | 0.00 | ok |
| t2 cons given early | 0.56 | 0.00 | 0.00 | FAIL (worse than release, 93% of resamples) |
| supers before 4 moho | 0.00 | 1.81 | 0.00 | ok |
| lone t2 con minutes | 0.67 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 2524.75 | 4.70 | 0.00 | worse, within noise (71% of resamples) |
| oldest plant order min | 2.75 | 3.22 | - | ok |
| no t2 by minute 20 | 0.62 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 1.62 | 0.00 | 0.00 | FAIL (worse than release, 94% of resamples) |
| com minutes on their half | 0.72 | 0.62 | - | ok |
| com lost on their half | 0.06 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| commander lost anywhere | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander lost with no energy for his D-gun | 0.06 | 0.00 | 0.00 | worse, within noise (66% of resamples) |
| commander about-turns, minutes 0-10 | 7.38 | 5.19 | - | FAIL (worse than release, 94% of resamples) |
| -commander forward share, min 4-10 | 0.13 | 0.18 | - | worse, within noise (61% of resamples) |
| minute the commander first stood a quarter of the way out | 7.50 | 5.38 | - | FAIL (worse than release, 96% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 6.75 | 6.81 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 576.56 | 424.02 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.31 | 0.75 | - | worse, within noise (87% of resamples) |
| seconds the start stood with no gun after the commander left | 340.34 | 27.45 | - | FAIL (worse than release, 100% of resamples) |
| their gun-minutes on our ground by 20 | 92.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| their extractors on our ground at minute 10 | 3.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| constructor trips over a minute, min 0-10 | 5.69 | - | - | n/a |
| mex lost to ticks by 10 min | 0.31 | 0.19 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.39 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.40 | 0.21 | 0.00 | FAIL (worse than release, 99% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 633.09 | 536.07 | - | worse, within noise (89% of resamples) |
| second advanced plant framed before the first stood | 0.00 | 0.69 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.56 | 0.06 | 0.00 | FAIL (worse than release, 93% of resamples) |
| ground guns at home by minute 5 | 0.62 | 3.75 | - | ok |
| metal in ground guns at home by minute 5 | 67.50 | 435.62 | - | ok |
| radars and ground guns standing by minute 2 | 0.12 | 0.81 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -328.75 | -882.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 1.50 | 0.50 | 0.00 | ok, short of aim |
| minutes 4-12 with nothing raiding | 7.00 | 2.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of metal in plants by minute 10 | 0.10 | 0.11 | - | ok |
| kinds of plant built by minute 10 | 1.38 | 1.88 | - | ok |
| share of metal in build power by minute 20 | 0.27 | 0.28 | - | ok |
| no anti-nuke built by minute 25 | 0.83 | 0.33 | - | FAIL (worse than release, 92% of resamples) |
| advanced solar and nano metal started by minute 5 | 280.00 | 295.00 | - | ok |
| extractors short of the opponent at minute 5 | 4.50 | 0.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.88 | 1.94 | - | ok |
| walkers called back before reaching their site by minute 15 | 0.38 | 104.25 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.19 | 1.06 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 5.88 | 2.10 | - | FAIL (worse than release, 97% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.36 | -2.14 | - | FAIL (worse than release, 95% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.36 | -3.14 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 0.50 | 2.81 | - | ok |
| nano turrets started beside two open nano frames | 7.06 | 28.69 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.63 | 6.32 | - | ok |
| basic plants framed by minute 6 | 1.19 | 1.19 | - | ok |
| seats whose first plant is a hover platform | 0.00 | 0.00 | - | ok |
| minute the first plant stood | 1.11 | 0.34 | 1.00 | FAIL (worse than release, 100% of resamples) |
| front line standing in our own base | 0.35 | 1.00 | 0.10 | ok, short of aim |
| attacks arriving a few units at a time | 0.44 | - | 0.30 | n/a |
| minutes with no radar standing (share of 3-25) | 0.63 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 1.00 | - | ok |
| buildings reclaimed and started again within 5 minutes | 13.94 | 3.44 | - | FAIL (worse than release, 100% of resamples) |
| basic ground constructors at minute 20 beside 5+ advanced air ones | - | - | - | n/a |
| basic solars started after our first fusion | 0.83 | 0.69 | - | ok |
| metal overflowed by minute 20, share of metal made | 0.00 | 0.00 | - | ok |
| hands sent to a build that ended before they arrived, share | 0.25 | - | - | n/a |
| first two advanced plants started within two minutes | - | 0.00 | - | n/a |
| constructor metal the enemy killed on their half by minute 20 | 35.00 | 501.88 | - | ok |
| constructors and resurrection bots lost by minute 20, share of those made | 0.74 | 0.33 | - | FAIL (worse than release, 100% of resamples) |
| resurrection bots lost by minute 20, share of those made | 0.81 | 0.51 | - | FAIL (worse than release, 100% of resamples) |
| constructors, share of plant metal by minute 10 | 0.36 | 0.41 | - | ok |
| constructors made by minute 5, short of the opponent | 1.44 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| metal of buildings and constructors killed by minute 8 | 1047.25 | 222.50 | - | FAIL (worse than release, 100% of resamples) |
| metal of buildings the foe's bombers killed by minute 26 beyond ours | 9539.75 | 447.88 | - | FAIL (worse than release, 100% of resamples) |
| resurrection bots lost over the whole game, share of those made | 1.06 | 0.53 | 0.50 | FAIL (worse than release, 100% of resamples) |
| resurrection bots, share of plant metal by minute 20 | 0.13 | 0.14 | - | ok |
| constructors owed an escort that hold one (neg) | -0.38 | -0.00 | - | ok |
| fusions short of the opponent at minute 20 | 3.27 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 218.70 | 133.56 | - | FAIL (worse than release, 93% of resamples) |
| economy metal with no gun reaching it | 0.41 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.59 | 0.57 | - | ok |
| raider repeat kills /10min | 8.78 | 2.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.69 | -8.64 | - | ok |
| their army / ours, 8-12 min | 0.66 | 0.72 | - | ok |
| lost per killed | 3.47 | 0.73 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.24 | -0.21 | - | ok |
| bare-hands minutes | 2.88 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| mex done by 3 min (neg) | -3.00 | -4.50 | - | FAIL (worse than release, 98% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.70 | 0.53 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.22 | 0.31 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.66 | 11.21 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.00 | 2.33 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.56 | 0.76 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.91 | 1.02 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 3.93 | 2.21 | 0.00 | FAIL (worse than release, 94% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.89 | 0.67 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.36 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| half-built frames left with nobody building | 0.44 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 3.83 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.18 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wind and solars standing past minute 25 beside fusion | 22.00 | 28.50 | 0.00 | ok, short of aim |
| fusions standing at the first advanced fusion | - | 2.64 | - | n/a |
| minutes with fighters owed and no air plant | 7.31 | 0.31 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 1.06 | 1.31 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | 4395.00 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.02 | 0.40 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.34 | 0.30 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 7.74 | 7.19 | - | ok |
| advanced constructor elections to repair or reclaim | 0.63 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.13 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.21 | 0.00 | ok, short of aim |
| army off the line | 0.16 | 0.14 | - | ok |
| army metal standing far from every building of our side | 0.08 | 0.13 | - | ok |
| army metal standing in the middle of the map | 0.08 | 0.22 | - | ok |
| minute the army first reached the enemy start nearest its own | 21.73 | 3.64 | - | FAIL (worse than release, 100% of resamples) |
| share of army metal lost to enemy towers by minute 20 | 0.13 | 0.30 | - | ok |
| army idle in our base while their army is in it | 0.16 | 0.17 | - | ok |
| planner offers of buildings we cannot build | 0.12 | 0.00 | 0.00 | ok, short of aim |
| -advanced share of gun metal after T2 | - | - | - | n/a |
| -scouts and radar planes built /10min | -7.57 | -34.98 | - | FAIL (worse than release, 100% of resamples) |
| -army share in attack groups, min 10-20 | 0.06 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | -0.16 | -0.11 | - | ok |
| minutes without a land lab | 1.49 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| longest one-kind run from a T1 lab by minute 10 | 9.13 | 13.88 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 95.93 | 71.58 | - | FAIL (worse than release, 100% of resamples) |
| basic extractors standing at minute 4 (neg) | -3.25 | -6.19 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -560.00 | -2135.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -6.97 | -12.12 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 10.75 | 8.69 | 0.00 | worse, within noise (71% of resamples) |
| share of started buildings dropped | 0.23 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.12 | 2.25 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.45 | 2.62 | - | ok |
| gantry metal in units under 30 s of income | - | 0.81 | - | n/a |
| ground army metal from advanced labs after the gantry | - | - | - | n/a |
| plant copies beyond one of each kind at the end, with a gantry | 0.00 | 0.56 | - | ok |
| seats with no gantry unit in a 30+ minute game | 1.00 | 0.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| gantry metal short of the opponent's (share) | 1.00 | - | - | n/a |
| basic generators and converters standing 10+ min after the first fusion | - | 2.56 | - | n/a |
| enemy metal killed by missile silos (share) | 0.00 | 0.00 | - | ok |
| opposing gantry metal per heavy gun standing at the end | 5250.00 | - | - | n/a |
| defence under half its target while buildings die | 0.44 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.25 | 0.00 | 0.00 | ok, short of aim |
| old generators beside a fusion | 0.62 | 6.92 | 0.00 | ok, short of aim |
| nano turrets idle, minute 15 on | 0.37 | 0.39 | 0.00 | ok, short of aim |
| silos standing apart | - | 0.00 | 0.00 | n/a |
| energy bank full, metal short | 0.42 | 0.39 | 0.00 | ok, short of aim |
| minutes without a converter | 1.22 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| wiped bomber runs | 0.53 | 0.32 | 0.00 | worse, within noise (68% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| bombers parked | - | 0.28 | 0.00 | n/a |
| scouts all lost | - | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.36 | 4.41 | 0.00 | worse, within noise (86% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.25 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.89 | 0.65 | - | FAIL (worse than release, 99% of resamples) |
| air kills worth less than the plane | 0.76 | 0.53 | - | FAIL (worse than release, 99% of resamples) |
| strike wing size at first contact (neg) | -1.50 | -6.00 | - | worse, within noise (72% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.26 | 0.23 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.16 | 0.08 | 0.00 | worse, within noise (78% of resamples) |
| ground given up share | 0.18 | 0.10 | 0.00 | worse, within noise (80% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| constructors standing, minute 20 on | 6.63 | 48.66 | 10.00 | ok |
| log peak cons per income | -1.35 | -1.24 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.69 | 0.00 | ok |
| first gantry order minute | 27.00 | 26.07 | - | ok |
| ground cleared then not built on | 0.38 | 0.31 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.75 | 0.68 | - | ok |
| army share (neg) | 0.46 | 0.38 | - | ok |
| share of the game stalled on energy | 0.44 | 0.44 | - | ok |
| share of the first 4 minutes stalled on energy | 0.01 | 0.11 | - | ok |
| share of the game stalled on metal | 0.22 | 0.34 | - | ok |
| -log income at 20 | -3.41 | -4.91 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | 9.82 | 10.22 | - | ok |
| heaviest units standing idle, longest min | - | 0.73 | 0.00 | n/a |
| armed aircraft held at home, longest min | 0.00 | 2.20 | 0.00 | ok |
| own advanced lab before min 8, team game | 0.00 | 0.25 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.31 | 1.56 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.64 | 53.66 | - | ok |
| same costly building started again unpaid /10min | 0.55 | 1.59 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.48 | 0.50 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.47 | 0.51 | - | worse, within noise (73% of resamples) |
| enemy buildings on our half, min 5-20 | 3.65 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their basic towers killed /10min (neg) | -1.37 | -7.96 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.31 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1427.14 | 728.64 | 0.00 | worse, within noise (80% of resamples) |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 201.12 | 26.06 | - | FAIL (worse than release, 100% of resamples) |
| gun metal with no construction turret in reach, min 10-20 | 0.81 | 0.82 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (67)** over 4 games (16 of our seats, 16 release seats); 66 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
