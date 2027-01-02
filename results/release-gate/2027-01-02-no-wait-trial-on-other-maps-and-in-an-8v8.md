<!-- meta {"date": "2027-01-02", "topic": "release-gate", "title": "No-wait trial on other maps and in an 8v8", "games": 5, "W": 2, "L": 0, "w": 2, "l": 1, "inc20": 1.78, "verdict": "No errors. 4v4: 2 won, 0 lost, 2 at the limit (Isthmus ahead on income, Kings Assault behind). 8v8 ahead on income at 10, 20 and 22 minutes. One game a map."} -->
# No-wait trial on other maps and in an 8v8

- **Date:** 2027-01-02
- **Topic:** release-gate
- **Purpose:** apex_pn_hurry=1 vs v0.5.30, +50: Isthmus, Geyser Plains, Kings Assault, Charlie in the Hills 4v4 (30 min), Scylla 8v8 (22 min)
- **Result:** 5 games: won 2, lost 0, timeouts ahead 2, behind 1; income at 20 min x1.78 ours/theirs
- **Verdict:** No errors. 4v4: 2 won, 0 lost, 2 at the limit (Isthmus ahead on income, Kings Assault behind). 8v8 ahead on income at 10, 20 and 22 minutes. One game a map.
- **Game build tested:** test-32305-b6ea122 (5 games) | **his lobby's build:** test-32409-40ec00b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.30-standard
- **Code:** Apex-v0.5.30-standard = `v0.5.30` (5 games); Apexunlock-lane-unlock-standard = `c9dc2946f6+85eda36a8b5a` (1 games); Apexunlock-lane-unlock-standard = `f414c7d8da+199eece8c3c6` (4 games)
- **Maps:** Charlie In The Hills Remake v1.1.1, Geyser Plains BAR v1.2.1, Kings Assault v1.3, Scylla and Charybdis 1.1, Supreme Isthmus v2.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 22, 30 min
- **Runs:** matches/h8/sc1, matches/hmaps/ch4, matches/hmaps/gp2, matches/hmaps/is1, matches/hmaps/ka3
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.30:standard --map Supreme Isthmus v2.1 --per-side 4 --boxes trbl --box-size 0.45 --sides Cortex,Cortex --handicap 50 --seed 1 --minutes 30 --modoption dev_stats=1 --ai-option apex_verbose=1 --ai-option-b apex_verbose=1 --ai-option apex_pn_hurry=1 --out matches/hmaps/is1 --write-dir matches/_engine-hmaps-is1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Cortex | 1 | 0 | w | 30.0 | x2.23 | f414c7d8da+199eece8c3c6, v0.5.30 | `matches/hmaps/is1` |
| 1 | Geyser Plains BAR v1.2.1 | Cortex | 2 | 1 | W | 28.7 | x3.42 | f414c7d8da+199eece8c3c6, v0.5.30 | `matches/hmaps/gp2` |
| 2 | Kings Assault v1.3 | Armada | 3 | 0 | l | 30.0 | x1.15 | f414c7d8da+199eece8c3c6, v0.5.30 | `matches/hmaps/ka3` |
| 3 | Charlie In The Hills Remake v1.1.1 | Armada | 4 | 1 | W | 12.11 | - | f414c7d8da+199eece8c3c6, v0.5.30 | `matches/hmaps/ch4` |
| 4 | Scylla and Charybdis 1.1 | Cortex | 1 | 0 | w | 22.0 | x1.14 | c9dc2946f6+85eda36a8b5a, v0.5.30 | `matches/h8/sc1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| constructors among the first advanced lab's first four units | 3.00 | 3.50 | - | ok |
| times a seat was moved to another lane, minutes 1 to 20 | 0.00 | - | - | n/a |
| share of the front lane that is also another seat's | 0.05 | - | - | n/a |
| busiest column of enemy ground units deep behind us, mean at a time | 0.95 | 1.73 | - | ok |
| attacks made by under a quarter of the side's army | 0.52 | - | - | n/a |
| commander walk before the first factory | 329.40 | 96.84 | 150.00 | FAIL (worse than release, 93% of resamples) |
| land factory told enough army, target under the army held | 0.00 | 0.03 | 0.15 | ok |
| army units that never leave home, made min 8-16 | 0.24 | 0.08 | - | worse, within noise (86% of resamples) |
| raid seconds in our base, min 4-20 | 7.92 | 37.08 | - | ok |
| light guns after m25 | - | - | 2.00 | n/a |
| eco seat ground towers before minute 17 | 8.00 | 0.00 | 5.00 | FAIL (worse than release, 100% of resamples) |
| economy seat: army ordered while growing, k metal | 0.09 | 6.54 | 2.00 | ok |
| eco seat fusions by minute 15 | 0.00 | -0.50 | -4.00 | FAIL (worse than release, 100% of resamples) |
| economy seat's own buildings sold and built again, by min 15 | 13.00 | 3.00 | - | FAIL (worse than release, 100% of resamples) |
| minute the economy seat's first advanced factory stood | 13.44 | 7.07 | - | FAIL (worse than release, 100% of resamples) |
| eco seat mobile aa metal | 0.00 | 0.00 | 1000.00 | ok |
| own advanced lab before minute 13 beside a team one | 0.40 | 0.07 | 0.50 | worse, within noise (69% of resamples) |
| eco seat second advanced cons given before minute 15 | 0.20 | 3.17 | 1.00 | ok |
| eco seat gifts that left it under two advanced cons | 0.00 | 3.50 | 0.00 | ok |
| army lost on a retreat walk | 0.40 | 0.50 | 0.40 | ok, short of aim |
| reclaim decisions per building | 2.06 | 1.50 | 1.20 | ok, short of aim |
| side metal spilled, whole game | 0.00 | 0.17 | 0.04 | ok |
| seat with no factory at minute 5 | 0.04 | 0.17 | 0.05 | ok |
| turret requests expired with no builder | 0.05 | 0.08 | 0.15 | ok |
| constructor metal lost ahead of the army | 1665.42 | - | 400.00 | n/a |
| bomb salvos that are a second pass on the same target | 0.22 | - | 0.25 | n/a |
| bombers sent that never dropped on a target | 0.45 | 1.00 | 0.30 | ok, short of aim |
| big-blast unit metal lost retreating on our half | - | - | 5000.00 | n/a |
| furthest extractor ahead of the furthest gun | 246.25 | 469.50 | 500.00 | ok |
| shelled min w/o dome | 2.15 | - | 2.00 | n/a |
| t2->1st moho (min) | 2.47 | 2.91 | - | ok |
| t2->4th moho (min) | 7.20 | 4.78 | 3.00 | worse, within noise (56% of resamples) |
| lab-job leaves/job | 0.00 | 0.50 | 0.00 | ok |
| -income at T2 start | -33.78 | -32.35 | - | ok |
| adv plant frame x | - | 1.42 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.44 | 0.00 | ok |
| t2 cons given early | 0.46 | 1.17 | 0.00 | ok, short of aim |
| supers before 4 moho | 0.00 | 1.82 | 0.00 | ok |
| lone t2 con minutes | 0.29 | 0.12 | 0.00 | ok, short of aim |
| base lost /covered min | 12.80 | 31.54 | 0.00 | ok, short of aim |
| oldest plant order min | 2.40 | 3.04 | - | ok |
| no t2 by minute 20 | 0.10 | 0.15 | - | ok |
| frozen minutes | 0.58 | 1.25 | 0.00 | ok, short of aim |
| com minutes on their half | 0.92 | 0.38 | - | worse, within noise (65% of resamples) |
| com lost on their half | 0.00 | 0.04 | 0.00 | ok |
| commander lost anywhere | 0.04 | 0.33 | 0.00 | ok, short of aim |
| commander lost with no energy for his D-gun | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.50 | 5.38 | - | worse, within noise (54% of resamples) |
| -commander forward share, min 4-10 | 0.10 | 0.09 | - | ok |
| minute the commander first stood a quarter of the way out | 6.52 | 6.19 | - | ok |
| free extractor spots the commander walked past, minutes 1-8 | 6.17 | 4.88 | - | worse, within noise (70% of resamples) |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 494.96 | 400.07 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.50 | 0.58 | - | ok |
| seconds the start stood with no gun after the commander left | 366.68 | 84.79 | - | FAIL (worse than release, 100% of resamples) |
| their gun-minutes on our ground by 20 | 23.00 | 13.00 | - | ok |
| their extractors on our ground at minute 10 | 1.33 | 3.67 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 8.79 | - | - | n/a |
| mex lost to ticks by 10 min | 0.04 | 0.17 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.49 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.61 | 0.26 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.17 | - | ok |
| mean metal banked, minutes 2 to 15 | 506.31 | 458.81 | - | ok |
| second advanced plant framed before the first stood | 0.32 | 0.35 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.60 | 0.50 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.54 | 2.85 | - | ok |
| metal in ground guns at home by minute 5 | 67.29 | 331.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.08 | 0.62 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -199.58 | -233.75 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | 0.00 | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.96 | 4.17 | 0.00 | worse, within noise (74% of resamples) |
| share of metal in plants by minute 10 | 0.11 | 0.09 | - | ok |
| kinds of plant built by minute 10 | 1.75 | 1.62 | - | ok |
| share of metal in build power by minute 20 | 0.22 | 0.31 | - | ok |
| no anti-nuke built by minute 25 | 0.50 | 0.67 | - | ok |
| advanced solar and nano metal started by minute 5 | 280.83 | 342.92 | - | ok |
| extractors short of the opponent at minute 5 | 3.35 | 0.80 | 0.00 | FAIL (worse than release, 97% of resamples) |
| extractor trips dropped by minute 5 | 2.21 | 2.33 | - | ok |
| walkers called back before reaching their site by minute 15 | 0.12 | 62.92 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.62 | 0.79 | - | worse, within noise (61% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 6.57 | 0.82 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -1.17 | -1.29 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -1.33 | -1.57 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 2.50 | 1.96 | - | ok |
| nano turrets started beside two open nano frames | 13.50 | 11.08 | - | worse, within noise (60% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 5.19 | 4.13 | - | worse, within noise (56% of resamples) |
| basic plants framed by minute 6 | 1.29 | 0.96 | - | worse, within noise (63% of resamples) |
| seats whose first plant is a hover platform | 0.00 | 0.00 | - | ok |
| minute the first plant stood | 1.10 | 1.30 | 1.00 | ok, short of aim |
| front line standing in our own base | 0.04 | 1.00 | 0.10 | ok |
| attacks arriving a few units at a time | 0.27 | - | 0.30 | n/a |
| minutes with no radar standing (share of 3-25) | 0.56 | 0.29 | 0.00 | FAIL (worse than release, 93% of resamples) |
| plants of ours sent for reclaim | 1.29 | 0.50 | - | worse, within noise (67% of resamples) |
| buildings reclaimed and started again within 5 minutes | 2.46 | 2.96 | - | ok |
| basic ground constructors at minute 20 beside 5+ advanced air ones | 7.00 | 6.00 | - | ok |
| basic solars started after our first fusion | 0.13 | 0.06 | - | ok |
| metal overflowed by minute 20, share of metal made | 0.00 | 0.17 | - | ok |
| hands sent to a build that ended before they arrived, share | 0.22 | - | - | n/a |
| first two advanced plants started within two minutes | 0.75 | 0.38 | - | worse, within noise (72% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 196.25 | 262.50 | - | ok |
| constructors and resurrection bots lost by minute 20, share of those made | 0.42 | 0.42 | - | ok |
| resurrection bots lost by minute 20, share of those made | 0.69 | 0.61 | - | ok |
| constructors, share of plant metal by minute 10 | 0.28 | 0.40 | - | ok |
| military spending short of its target, share of all spending | 0.16 | 0.21 | - | ok |
| commander idle in the first four minutes, seconds a minute | 0.85 | 0.19 | - | ok |
| constructors made by minute 5, short of the opponent | 1.28 | 0.15 | - | worse, within noise (89% of resamples) |
| metal of buildings and constructors killed by minute 8 | 371.04 | 165.00 | - | worse, within noise (58% of resamples) |
| metal of buildings the foe's bombers killed by minute 26 beyond ours | 1714.04 | 1089.55 | - | worse, within noise (81% of resamples) |
| resurrection bots lost over the whole game, share of those made | 0.71 | 0.81 | 0.50 | ok, short of aim |
| resurrection bots, share of plant metal by minute 20 | 0.10 | 0.13 | - | ok |
| constructors owed an escort that hold one (neg) | -0.73 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.74 | 1.25 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 158.69 | 178.36 | - | ok |
| economy metal with no gun reaching it | 0.47 | 0.27 | - | worse, within noise (85% of resamples) |
| gun metal guarding less than its cost | 0.51 | 0.51 | - | ok |
| raider repeat kills /10min | 1.70 | 3.67 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -5.46 | -2.86 | - | ok |
| their army / ours, 8-12 min | 0.28 | 1.40 | - | ok |
| lost per killed | 1.77 | 2.15 | - | ok |
| reclaimed / killed (neg) | -0.23 | -0.23 | - | ok |
| bare-hands minutes | 0.58 | 1.08 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.52 | 0.75 | - | ok |
| army joins fights late | 0.24 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.06 | 7.86 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.00 | 5.36 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.72 | 0.85 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.25 | 0.62 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.23 | 1.28 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.87 | 0.65 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.27 | 0.24 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.88 | 0.00 | 0.00 | worse, within noise (84% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 0.50 | 3.00 | 0.00 | ok, short of aim |
| share of energy spilled after minute 10 | 0.04 | 0.21 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | 63.72 | 28.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| fusions standing at the first advanced fusion | 4.67 | 1.50 | - | FAIL (worse than release, 100% of resamples) |
| minutes with fighters owed and no air plant | 4.25 | 2.37 | 0.00 | worse, within noise (68% of resamples) |
| plant frames started within 90 s of another | 1.00 | 0.96 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | 705.00 | 3462.50 | 0.00 | ok, short of aim |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.18 | 0.26 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.42 | 0.51 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 6.29 | 5.75 | - | ok |
| advanced constructor elections to repair or reclaim | 0.68 | 0.06 | - | FAIL (worse than release, 93% of resamples) |
| buildings killed unanswered | 0.19 | 0.19 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.19 | 0.20 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.13 | - | ok |
| army metal standing far from every building of our side | 0.07 | 0.07 | - | ok |
| army metal standing in the middle of the map | 0.21 | 0.25 | - | ok |
| minute the army first reached the enemy start nearest its own | 13.05 | 5.48 | - | FAIL (worse than release, 95% of resamples) |
| share of army metal lost to enemy towers by minute 20 | 0.38 | 0.29 | - | worse, within noise (64% of resamples) |
| army idle in our base while their army is in it | 0.49 | 0.44 | - | ok |
| planner offers of buildings we cannot build | 0.04 | 0.00 | 0.00 | ok, short of aim |
| -advanced share of gun metal after T2 | - | - | - | n/a |
| -scouts and radar planes built /10min | -21.75 | -8.82 | - | ok |
| -army share in attack groups, min 10-20 | 0.14 | 0.11 | - | ok |
| -fighters guarding per bomber sortie | -0.46 | -0.04 | - | ok |
| minutes without a land lab | 0.72 | 0.08 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 13.17 | 13.70 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 88.51 | 64.99 | - | FAIL (worse than release, 100% of resamples) |
| basic extractors standing at minute 4 (neg) | -4.12 | -5.35 | - | FAIL (worse than release, 92% of resamples) |
| army when the advanced lab starts (neg) | -1190.00 | -1232.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.58 | -11.96 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 9.17 | 7.67 | 0.00 | worse, within noise (75% of resamples) |
| share of started buildings dropped | 0.10 | 0.15 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.58 | 0.20 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.64 | 1.74 | - | ok |
| gantry metal in units under 30 s of income | 0.52 | 0.67 | - | ok |
| ground army metal from advanced labs after the gantry | 0.51 | - | - | n/a |
| plant copies beyond one of each kind at the end, with a gantry | 0.78 | 1.00 | - | ok |
| seats with no gantry unit in a 30+ minute game | 0.50 | - | 0.00 | n/a |
| gantry metal short of the opponent's (share) | 0.38 | 0.88 | - | ok |
| basic generators and converters standing 10+ min after the first fusion | 16.17 | 1.40 | - | FAIL (worse than release, 100% of resamples) |
| enemy metal killed by missile silos (share) | 0.00 | 0.00 | - | ok |
| opposing gantry metal per heavy gun standing at the end | 2937.50 | 11807.50 | - | ok |
| defence under half its target while buildings die | 0.12 | 0.08 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.17 | 1.67 | 0.00 | ok, short of aim |
| old generators beside a fusion | 35.51 | 7.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| nano turrets idle, minute 15 on | 0.27 | 0.24 | 0.00 | ok, short of aim |
| silos standing apart | 0.50 | - | 0.00 | n/a |
| energy bank full, metal short | 0.46 | 0.32 | 0.00 | worse, within noise (73% of resamples) |
| minutes without a converter | 0.05 | 0.06 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.21 | 0.28 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| bombers parked | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| scouts all lost | - | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.75 | 7.86 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 1.42 | 0.17 | 0.00 | ok, short of aim |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.77 | 0.85 | - | ok |
| air kills worth less than the plane | 0.53 | 0.75 | - | ok |
| strike wing size at first contact (neg) | -7.00 | -3.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.14 | 0.42 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.22 | 0.17 | 0.00 | ok, short of aim |
| ground given up share | 0.17 | 0.09 | 0.00 | worse, within noise (63% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| constructors standing, minute 20 on | 18.19 | 31.06 | 10.00 | ok, short of aim |
| log peak cons per income | -1.69 | -1.08 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.10 | 0.00 | ok |
| first gantry order minute | 28.00 | 22.93 | - | worse, within noise (50% of resamples) |
| ground cleared then not built on | 0.04 | 0.29 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.79 | 0.69 | - | ok |
| army share (neg) | 0.44 | 0.43 | - | ok |
| share of the game stalled on energy | 0.43 | 0.53 | - | ok |
| share of the first 4 minutes stalled on energy | 0.07 | 0.12 | - | ok |
| share of the game stalled on metal | 0.29 | 0.45 | - | ok |
| -log income at 20 | -4.68 | -4.44 | - | ok |
| water-only weapons share against a fleet (neg) | 0.00 | 0.01 | - | ok |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 7.73 | 8.44 | - | ok |
| heaviest units standing idle, longest min | 0.94 | 1.46 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.47 | 1.19 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | 0.00 | 0.21 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.25 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 2.46 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.18 | 65.89 | - | ok |
| same costly building started again unpaid /10min | 0.83 | 1.20 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.59 | 0.39 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.57 | 0.41 | - | ok |
| enemy buildings on our half, min 5-20 | 0.50 | 1.56 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.27 | -2.29 | - | ok |
| largest unit type, share of army metal | 0.25 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1124.32 | 637.50 | 0.00 | worse, within noise (67% of resamples) |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 66.11 | 242.25 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.77 | 0.71 | - | ok |
| games won or ahead | 0.80 | 0.50 | - | ok |

Contract: **FAIL (22)** over 5 games (24 of our seats, 24 release seats); 68 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
