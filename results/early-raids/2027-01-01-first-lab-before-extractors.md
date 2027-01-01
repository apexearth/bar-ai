<!-- meta {"date": "2027-01-01", "topic": "early-raids", "title": "First lab before extractors", "games": 16, "W": 0, "L": 0, "w": 9, "l": 7, "inc20": 0.88, "verdict": "Ahead at this length. On / off: fighters by minute 2 8.1 / 3.6, extractors killed by minute 5 2.5 / 5.2, constructors killed 2.8 / 5.4, extractors at minute 8 32 / 28, metal at minute 8 151 / 128. Full games still to play."} -->
# First lab before extractors

- **Date:** 2027-01-01
- **Topic:** early-raids
- **Purpose:** Does starting the first lab at 4 s instead of about 60 s stop the early raids without costing economy? 4v4 Comet +50 vs v0.5.30, 9 minutes, 8 seeds an arm (lfon on, lfoff off).
- **Result:** 16 games: won 0, lost 0, timeouts ahead 9, behind 7; income at 20 min x0.88 ours/theirs
- **Verdict:** Ahead at this length. On / off: fighters by minute 2 8.1 / 3.6, extractors killed by minute 5 2.5 / 5.2, constructors killed 2.8 / 5.4, extractors at minute 8 32 / 28, metal at minute 8 151 / 128. Full games still to play.
- **Game build tested:** test-32305-b6ea122 (16 games) | **his lobby's build:** test-32409-40ec00b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.30-standard
- **Code:** Apex-v0.5.30-standard = `v0.5.30` (16 games); Apexunlock-lane-unlock-standard = `1c6cd6358d+ed07109e8b62` (16 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 9 min
- **Runs:** matches/lfoff/cc4-s1, matches/lfoff/cc4-s2, matches/lfoff/cc4-s3, matches/lfoff/cc4-s4, matches/lfoff/cc4-s5, matches/lfoff/cc4-s6, matches/lfoff/cc4-s7, matches/lfoff/cc4-s8, matches/lfon/cc4-s1, matches/lfon/cc4-s2, matches/lfon/cc4-s3, matches/lfon/cc4-s4, matches/lfon/cc4-s5, matches/lfon/cc4-s6, matches/lfon/cc4-s7, matches/lfon/cc4-s8
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.30:standard --map Comet Catcher Remake 1.8 --per-side 4 --box-size 0.2 --sides Cortex,Cortex --handicap 50 --seed 1 --minutes 9 --modoption dev_stats=1 --ai-option apex_verbose=1 --ai-option-b apex_verbose=1 --ai-option apex_lab_first=1 --out matches/lfon/cc4-s1 --write-dir matches/_engine-lfon-1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | 1 | 0 | w | 9.0 | x0.93 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfon/cc4-s1` |
| 1 | Comet Catcher Remake 1.8 | Cortex | 2 | 1 | w | 9.0 | x0.86 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfon/cc4-s2` |
| 2 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | w | 9.0 | x0.89 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfon/cc4-s3` |
| 3 | Comet Catcher Remake 1.8 | Armada | 4 | 1 | w | 9.0 | x1.07 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfon/cc4-s4` |
| 4 | Comet Catcher Remake 1.8 | Armada | 5 | 0 | l | 9.0 | x0.84 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfon/cc4-s5` |
| 5 | Comet Catcher Remake 1.8 | Armada | 6 | 1 | l | 9.0 | x0.73 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfon/cc4-s6` |
| 6 | Comet Catcher Remake 1.8 | Armada | 7 | 0 | l | 9.0 | x0.88 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfon/cc4-s7` |
| 7 | Comet Catcher Remake 1.8 | Armada | 8 | 1 | w | 9.0 | x1.82 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfon/cc4-s8` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 1 | 0 | w | 9.0 | x0.86 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfoff/cc4-s1` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2 | 1 | w | 9.0 | x1.27 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfoff/cc4-s2` |
| 10 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | l | 9.0 | x0.49 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfoff/cc4-s3` |
| 11 | Comet Catcher Remake 1.8 | Armada | 4 | 1 | w | 9.0 | x1.13 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfoff/cc4-s4` |
| 12 | Comet Catcher Remake 1.8 | Armada | 5 | 0 | l | 9.0 | x0.45 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfoff/cc4-s5` |
| 13 | Comet Catcher Remake 1.8 | Armada | 6 | 1 | l | 9.0 | x0.91 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfoff/cc4-s6` |
| 14 | Comet Catcher Remake 1.8 | Armada | 7 | 0 | l | 9.0 | x0.73 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfoff/cc4-s7` |
| 15 | Comet Catcher Remake 1.8 | Armada | 8 | 1 | w | 9.0 | x0.96 | 1c6cd6358d+ed07109e8b62, v0.5.30 | `matches/lfoff/cc4-s8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| commander walk before the first factory | 20.54 | 5.01 | 150.00 | ok |
| land factory told enough army, target under the army held | - | - | 0.15 | n/a |
| army units that never leave home, made min 8-16 | 0.76 | 0.59 | - | worse, within noise (80% of resamples) |
| raid seconds in our base, min 4-20 | 5.47 | 0.00 | - | ok |
| light guns after m25 | - | - | 2.00 | n/a |
| eco seat ground towers before minute 17 | - | - | 5.00 | n/a |
| eco seat fusions by minute 15 | - | - | -4.00 | n/a |
| eco seat mobile aa metal | - | - | 1000.00 | n/a |
| own advanced lab before minute 13 beside a team one | - | - | 0.50 | n/a |
| eco seat second advanced cons given before minute 15 | - | - | 1.00 | n/a |
| eco seat gifts that left it under two advanced cons | - | - | 0.00 | n/a |
| army lost on a retreat walk | 0.67 | 0.71 | 0.40 | ok, short of aim |
| reclaim decisions per building | 2.31 | - | 1.20 | n/a |
| side metal spilled, whole game | 0.01 | 0.00 | 0.04 | ok |
| seat with no factory at minute 5 | 0.02 | 0.00 | 0.05 | worse, within noise (69% of resamples) |
| turret requests expired with no builder | 0.05 | 0.04 | 0.15 | ok |
| constructor metal lost ahead of the army | 95.62 | - | 400.00 | n/a |
| bomb salvos that are a second pass on the same target | - | - | 0.25 | n/a |
| bombers sent that never dropped on a target | - | - | 0.30 | n/a |
| big-blast unit metal lost retreating on our half | - | - | 5000.00 | n/a |
| furthest extractor ahead of the furthest gun | - | - | 500.00 | n/a |
| shelled min w/o dome | - | - | 2.00 | n/a |
| t2->1st moho (min) | - | 0.62 | - | n/a |
| t2->4th moho (min) | - | 0.62 | 3.00 | n/a |
| lab-job leaves/job | - | 0.00 | 0.00 | n/a |
| -income at T2 start | -23.66 | -12.47 | - | ok |
| adv plant frame x | - | 1.03 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.07 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | - | 0.00 | 0.00 | n/a |
| lone t2 con minutes | - | 0.00 | 0.00 | n/a |
| base lost /covered min | 0.00 | 0.00 | 0.00 | ok |
| oldest plant order min | 0.98 | 0.80 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.03 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.18 | 0.34 | - | ok |
| com lost on their half | 0.02 | 0.00 | 0.00 | ok, short of aim |
| commander lost anywhere | 0.02 | 0.00 | 0.00 | ok, short of aim |
| commander lost with no energy for his D-gun | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.89 | 4.47 | - | FAIL (worse than release, 91% of resamples) |
| -commander forward share, min 4-10 | 0.10 | 0.20 | - | FAIL (worse than release, 94% of resamples) |
| minute the commander first stood a quarter of the way out | 7.39 | 5.25 | - | FAIL (worse than release, 98% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 6.14 | 6.55 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 389.64 | 414.61 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.38 | 0.75 | - | FAIL (worse than release, 90% of resamples) |
| seconds the start stood with no gun after the commander left | 162.19 | 7.24 | - | FAIL (worse than release, 100% of resamples) |
| their gun-minutes on our ground by 20 | 1.38 | 0.00 | - | ok |
| their extractors on our ground at minute 10 | 1.81 | 0.00 | 0.00 | FAIL (worse than release, 93% of resamples) |
| constructor trips over a minute, min 0-10 | 5.70 | - | - | n/a |
| mex lost to ticks by 10 min | 0.08 | 0.12 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.56 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.45 | 0.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.01 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 706.33 | 656.44 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | - | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.89 | 4.11 | - | ok |
| metal in ground guns at home by minute 5 | 105.94 | 407.11 | - | ok |
| radars and ground guns standing by minute 2 | 0.50 | 0.80 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -203.44 | -534.06 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 7.83 | 4.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of metal in plants by minute 10 | - | - | - | n/a |
| kinds of plant built by minute 10 | - | - | - | n/a |
| share of metal in build power by minute 20 | - | - | - | n/a |
| no anti-nuke built by minute 25 | - | - | - | n/a |
| advanced solar and nano metal started by minute 5 | 259.38 | 340.31 | - | ok |
| extractors short of the opponent at minute 5 | 3.59 | 0.47 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.36 | 1.61 | - | ok |
| walkers called back before reaching their site by minute 15 | 0.00 | 22.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.23 | 0.97 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.57 | 1.06 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.12 | - | ok |
| nano turrets started beside two open nano frames | 3.05 | 1.14 | - | FAIL (worse than release, 100% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.20 | 2.73 | - | ok |
| basic plants framed by minute 6 | 1.03 | 1.12 | - | ok |
| seats whose first plant is a hover platform | 0.00 | 0.00 | - | ok |
| minute the first plant stood | 0.71 | 0.34 | 1.00 | FAIL (worse than release, 100% of resamples) |
| front line standing in our own base | 0.00 | 1.00 | 0.10 | ok |
| attacks arriving a few units at a time | 0.30 | - | 0.30 | n/a |
| minutes with no radar standing (share of 3-25) | 0.71 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.02 | - | ok |
| buildings reclaimed and started again within 5 minutes | 4.64 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| basic ground constructors at minute 20 beside 5+ advanced air ones | - | - | - | n/a |
| basic solars started after our first fusion | - | - | - | n/a |
| metal overflowed by minute 20, share of metal made | 0.01 | 0.00 | - | ok |
| hands sent to a build that ended before they arrived, share | 0.13 | - | - | n/a |
| first two advanced plants started within two minutes | - | - | - | n/a |
| constructor metal the enemy killed on their half by minute 20 | 17.19 | 17.50 | - | ok |
| constructors and resurrection bots lost by minute 20, share of those made | 0.18 | 0.03 | - | FAIL (worse than release, 94% of resamples) |
| resurrection bots lost by minute 20, share of those made | 0.09 | 0.03 | - | ok |
| constructors, share of plant metal by minute 10 | 0.31 | 0.43 | - | ok |
| constructors made by minute 5, short of the opponent | 0.91 | 0.21 | - | worse, within noise (88% of resamples) |
| metal of buildings and constructors killed by minute 8 | 447.97 | 135.64 | - | worse, within noise (90% of resamples) |
| metal of buildings the foe's bombers killed by minute 26 beyond ours | 0.00 | 0.00 | - | ok |
| resurrection bots lost over the whole game, share of those made | 0.09 | 0.03 | 0.50 | ok |
| resurrection bots, share of plant metal by minute 20 | 0.12 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.57 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.58 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.69 | 0.48 | - | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 1.66 | 0.47 | 0.00 | FAIL (worse than release, 99% of resamples) |
| their mex killed /10min (neg) | -2.75 | -5.02 | - | worse, within noise (71% of resamples) |
| their army / ours, 8-12 min | 0.68 | 0.86 | - | ok |
| lost per killed | 2.04 | 0.31 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | - | 0.00 | - | n/a |
| bare-hands minutes | 0.03 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -4.00 | - | worse, within noise (90% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.53 | 0.64 | - | ok |
| army joins fights late | 0.23 | 0.17 | - | worse, within noise (68% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 2.95 | 9.53 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.74 | 0.65 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.30 | 0.23 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.91 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.91 | 0.39 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.27 | 0.16 | 0.00 | worse, within noise (68% of resamples) |
| half-built frames left with nobody building | 0.39 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | - | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.12 | 0.11 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | - | - | - | n/a |
| basic share of solar-type generator starts, minutes 8-20 | 0.39 | 0.49 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 0.68 | 0.37 | - | ok |
| advanced constructor elections to repair or reclaim | - | 0.01 | - | n/a |
| buildings killed unanswered | 0.12 | 0.19 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.03 | 0.08 | - | ok |
| army metal standing far from every building of our side | 0.10 | 0.09 | - | ok |
| army metal standing in the middle of the map | 0.24 | 0.46 | - | ok |
| minute the army first reached the enemy start nearest its own | 8.18 | 4.65 | - | FAIL (worse than release, 100% of resamples) |
| share of army metal lost to enemy towers by minute 20 | 0.31 | 0.39 | - | ok |
| army idle in our base while their army is in it | 0.33 | 0.33 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | - | - | - | n/a |
| -scouts and radar planes built /10min | -1.17 | -1.54 | - | ok |
| -army share in attack groups, min 10-20 | - | - | - | n/a |
| -fighters guarding per bomber sortie | - | - | - | n/a |
| minutes without a land lab | 0.04 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 8.70 | 11.25 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 109.83 | 76.11 | - | FAIL (worse than release, 100% of resamples) |
| basic extractors standing at minute 4 (neg) | -3.97 | -6.02 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -640.00 | -270.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -5.88 | -3.82 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 2.98 | 1.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.20 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.06 | 1.07 | - | ok |
| gantry metal in units under 30 s of income | - | - | - | n/a |
| ground army metal from advanced labs after the gantry | - | - | - | n/a |
| plant copies beyond one of each kind at the end, with a gantry | - | - | - | n/a |
| seats with no gantry unit in a 30+ minute game | - | - | 0.00 | n/a |
| gantry metal short of the opponent's (share) | - | - | - | n/a |
| basic generators and converters standing 10+ min after the first fusion | - | - | - | n/a |
| enemy metal killed by missile silos (share) | 0.00 | 0.00 | - | ok |
| opposing gantry metal per heavy gun standing at the end | - | - | - | n/a |
| defence under half its target while buildings die | 0.22 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.16 | 0.00 | 0.00 | ok, short of aim |
| old generators beside a fusion | - | - | 0.00 | n/a |
| nano turrets idle, minute 15 on | - | - | 0.00 | n/a |
| silos standing apart | - | - | 0.00 | n/a |
| energy bank full, metal short | - | - | 0.00 | n/a |
| minutes without a converter | 0.14 | 0.06 | 0.00 | ok, short of aim |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| bombers parked | - | - | 0.00 | n/a |
| scouts all lost | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 6.23 | 22.87 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | - | - | - | n/a |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | - | 0.00 | n/a |
| ground given up share | - | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| constructors standing, minute 20 on | - | - | 10.00 | n/a |
| log peak cons per income | -1.18 | -1.00 | - | ok |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | - | - | - | n/a |
| army share (neg) | 0.58 | 0.53 | - | ok |
| share of the game stalled on energy | 0.12 | 0.09 | - | ok |
| share of the first 4 minutes stalled on energy | 0.11 | 0.10 | - | ok |
| share of the game stalled on metal | 0.07 | 0.05 | - | ok |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.27 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.03 | 0.16 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.48 | 0.51 | - | worse, within noise (60% of resamples) |
| enemy buildings on our half, min 5-20 | 0.34 | 0.06 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | - | - | - | n/a |
| largest unit type, share of army metal | 0.43 | 0.42 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 150.00 | 0.00 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 6.64 | 6.74 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | - | - | - | n/a |
| games won or ahead | 0.38 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (31)** over 8 games (64 of our seats, 64 release seats); 33 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```

## Full games (Mac, 45 minutes, 8 seeds an arm): dropped

The lead above did not last. On / off, wins-draws-losses: 0-2-6 / 0-1-7. Ours against theirs, on / off: metal at minute 8
124/144, 137/147; at minute 20 308/547, 379/502; extractors at minute 15 28/39, 33/37; extractors killed by minute 5
3.6/1.6, 4.9/0.5; constructors killed 2.8/0.2, 3.5/0.0.

The off arm is the same code that went 2-2-4 on the same seeds a day before: 2-3-11 over both runs. A difference of two
games in eight is noise on this setup; read income and extractors.
