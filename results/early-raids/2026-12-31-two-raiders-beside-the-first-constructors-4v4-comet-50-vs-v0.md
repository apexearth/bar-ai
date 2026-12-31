<!-- meta {"date": "2026-12-31", "topic": "early-raids", "title": "Two raiders beside the first constructors, 4v4 Comet +50 vs v0.5.30, 11 min (or2 on, oroff off)", "games": 16, "W": 0, "L": 0, "w": 6, "l": 10, "inc20": 0.81, "verdict": "Constructors killed by minute 5: 2.9 on, 6.1 off; by minute 8: 7.5 on, 10.4 off; extractors at minute 10: 30.1 on, 27.1 off. BARb hard still to run."} -->
# Two raiders beside the first constructors, 4v4 Comet +50 vs v0.5.30, 11 min (or2 on, oroff off)

- **Date:** 2026-12-31
- **Topic:** early-raids
- **Purpose:** The first raid meets a base with no fighting units; two Grunts or Pawns a seat, owed for two minutes from the first lab
- **Result:** 16 games: won 0, lost 0, timeouts ahead 6, behind 10; income at 20 min x0.81 ours/theirs
- **Verdict:** Constructors killed by minute 5: 2.9 on, 6.1 off; by minute 8: 7.5 on, 10.4 off; extractors at minute 10: 30.1 on, 27.1 off. BARb hard still to run.
- **Game build tested:** test-32305-b6ea122 (16 games) | **his lobby's build:** test-32409-40ec00b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.30-standard
- **Code:** Apex-v0.5.30-standard = `v0.5.30` (16 games); Apexunlock-lane-unlock-standard = `c19bc6326e+b08bf9a704f6` (4 games); Apexunlock-lane-unlock-standard = `c19bc6326e+f7a7c01b429e` (12 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 11 min
- **Runs:** matches/or2/cc4-s1, matches/or2/cc4-s2, matches/or2/cc4-s3, matches/or2/cc4-s4, matches/or2/cc4-s5, matches/or2/cc4-s6, matches/or2/cc4-s7, matches/or2/cc4-s8, matches/oroff/cc4-s1, matches/oroff/cc4-s2, matches/oroff/cc4-s3, matches/oroff/cc4-s4, matches/oroff/cc4-s5, matches/oroff/cc4-s6, matches/oroff/cc4-s7, matches/oroff/cc4-s8
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.30:standard --map Comet Catcher Remake 1.8 --per-side 4 --box-size 0.2 --sides Cortex,Cortex --handicap 50 --seed 1 --minutes 11 --modoption dev_stats=1 --ai-option apex_verbose=1 --ai-option-b apex_verbose=1 --out matches/or2/cc4-s1 --write-dir matches/_engine-or2-1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | 1 | 0 | w | 11.0 | x1.60 | c19bc6326e+f7a7c01b429e, v0.5.30 | `matches/or2/cc4-s1` |
| 1 | Comet Catcher Remake 1.8 | Cortex | 2 | 1 | l | 11.0 | x0.69 | c19bc6326e+f7a7c01b429e, v0.5.30 | `matches/or2/cc4-s2` |
| 2 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | w | 11.0 | x0.55 | c19bc6326e+f7a7c01b429e, v0.5.30 | `matches/or2/cc4-s3` |
| 3 | Comet Catcher Remake 1.8 | Armada | 4 | 1 | l | 11.0 | x1.28 | c19bc6326e+f7a7c01b429e, v0.5.30 | `matches/or2/cc4-s4` |
| 4 | Comet Catcher Remake 1.8 | Armada | 5 | 0 | l | 11.0 | x0.96 | c19bc6326e+f7a7c01b429e, v0.5.30 | `matches/or2/cc4-s5` |
| 5 | Comet Catcher Remake 1.8 | Armada | 6 | 1 | w | 11.0 | x1.07 | c19bc6326e+f7a7c01b429e, v0.5.30 | `matches/or2/cc4-s6` |
| 6 | Comet Catcher Remake 1.8 | Armada | 7 | 0 | w | 11.0 | x0.78 | c19bc6326e+f7a7c01b429e, v0.5.30 | `matches/or2/cc4-s7` |
| 7 | Comet Catcher Remake 1.8 | Armada | 8 | 1 | w | 11.0 | x1.18 | c19bc6326e+f7a7c01b429e, v0.5.30 | `matches/or2/cc4-s8` |
| 8 | Comet Catcher Remake 1.8 | Cortex | 1 | 0 | l | 11.0 | x0.99 | c19bc6326e+b08bf9a704f6, v0.5.30 | `matches/oroff/cc4-s1` |
| 9 | Comet Catcher Remake 1.8 | Cortex | 2 | 1 | l | 11.0 | x0.85 | c19bc6326e+b08bf9a704f6, v0.5.30 | `matches/oroff/cc4-s2` |
| 10 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | l | 11.0 | x0.67 | c19bc6326e+b08bf9a704f6, v0.5.30 | `matches/oroff/cc4-s3` |
| 11 | Comet Catcher Remake 1.8 | Armada | 4 | 1 | l | 11.0 | x0.39 | c19bc6326e+b08bf9a704f6, v0.5.30 | `matches/oroff/cc4-s4` |
| 12 | Comet Catcher Remake 1.8 | Armada | 5 | 0 | l | 11.0 | x0.48 | c19bc6326e+f7a7c01b429e, v0.5.30 | `matches/oroff/cc4-s5` |
| 13 | Comet Catcher Remake 1.8 | Armada | 6 | 1 | l | 11.0 | x0.91 | c19bc6326e+f7a7c01b429e, v0.5.30 | `matches/oroff/cc4-s6` |
| 14 | Comet Catcher Remake 1.8 | Armada | 7 | 0 | l | 11.0 | x0.62 | c19bc6326e+f7a7c01b429e, v0.5.30 | `matches/oroff/cc4-s7` |
| 15 | Comet Catcher Remake 1.8 | Armada | 8 | 1 | w | 11.0 | x0.78 | c19bc6326e+f7a7c01b429e, v0.5.30 | `matches/oroff/cc4-s8` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| commander walk before the first factory | 187.62 | 5.01 | 150.00 | FAIL (worse than release, 100% of resamples) |
| land factory told enough army, target under the army held | 0.00 | 0.00 | 0.15 | ok |
| army units that never leave home, made min 8-16 | 0.49 | 0.25 | - | FAIL (worse than release, 100% of resamples) |
| raid seconds in our base, min 4-20 | 13.91 | 0.16 | - | worse, within noise (80% of resamples) |
| light guns after m25 | - | - | 2.00 | n/a |
| eco seat ground towers before minute 17 | - | - | 5.00 | n/a |
| eco seat fusions by minute 15 | - | - | -4.00 | n/a |
| eco seat mobile aa metal | - | - | 1000.00 | n/a |
| own advanced lab before minute 13 beside a team one | - | - | 0.50 | n/a |
| eco seat second advanced cons given before minute 15 | - | - | 1.00 | n/a |
| eco seat gifts that left it under two advanced cons | - | 0.00 | 0.00 | n/a |
| army lost on a retreat walk | 0.69 | 0.67 | 0.40 | ok, short of aim |
| reclaim decisions per building | 1.93 | - | 1.20 | n/a |
| side metal spilled, whole game | 0.00 | 0.00 | 0.04 | ok |
| seat with no factory at minute 5 | 0.00 | 0.00 | 0.05 | ok |
| turret requests expired with no builder | 0.05 | 0.04 | 0.15 | ok |
| constructor metal lost ahead of the army | 155.31 | - | 400.00 | n/a |
| bomb salvos that are a second pass on the same target | - | - | 0.25 | n/a |
| bombers sent that never dropped on a target | - | - | 0.30 | n/a |
| big-blast unit metal lost retreating on our half | - | - | 5000.00 | n/a |
| furthest extractor ahead of the furthest gun | - | - | 500.00 | n/a |
| shelled min w/o dome | - | - | 2.00 | n/a |
| t2->1st moho (min) | 1.05 | 1.98 | - | ok |
| t2->4th moho (min) | 1.05 | 3.31 | 3.00 | ok |
| lab-job leaves/job | - | 0.00 | 0.00 | n/a |
| -income at T2 start | -27.10 | -20.21 | - | ok |
| adv plant frame x | - | 0.88 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.42 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.11 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.14 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 0.00 | 0.00 | 0.00 | ok |
| oldest plant order min | 0.94 | 0.93 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.06 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.41 | 0.55 | - | ok |
| com lost on their half | 0.00 | 0.03 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.06 | 0.00 | ok |
| commander lost with no energy for his D-gun | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.89 | 5.09 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.08 | 0.22 | - | FAIL (worse than release, 100% of resamples) |
| minute the commander first stood a quarter of the way out | 7.74 | 5.10 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 6.23 | 6.75 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 401.15 | 445.20 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.27 | 0.83 | - | FAIL (worse than release, 100% of resamples) |
| seconds the start stood with no gun after the commander left | 166.85 | 15.87 | - | FAIL (worse than release, 100% of resamples) |
| their gun-minutes on our ground by 20 | 4.38 | 0.00 | - | ok |
| their extractors on our ground at minute 10 | 3.06 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| constructor trips over a minute, min 0-10 | 7.11 | - | - | n/a |
| mex lost to ticks by 10 min | 0.09 | 0.09 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.47 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.39 | 0.19 | 0.00 | FAIL (worse than release, 99% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 651.48 | 580.00 | - | worse, within noise (83% of resamples) |
| second advanced plant framed before the first stood | 0.00 | 0.04 | 0.00 | ok |
| no anti-air standing when enemy air came | - | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.88 | 4.05 | - | ok |
| metal in ground guns at home by minute 5 | 143.44 | 408.12 | - | ok |
| radars and ground guns standing by minute 2 | 0.25 | 0.75 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -340.16 | -739.38 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 7.32 | 3.36 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of metal in plants by minute 10 | 0.07 | 0.09 | - | ok |
| kinds of plant built by minute 10 | 1.30 | 1.52 | - | ok |
| share of metal in build power by minute 20 | - | - | - | n/a |
| no anti-nuke built by minute 25 | - | - | - | n/a |
| advanced solar and nano metal started by minute 5 | 240.00 | 371.25 | - | ok |
| extractors short of the opponent at minute 5 | 3.94 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.50 | 1.77 | - | ok |
| walkers called back before reaching their site by minute 15 | 0.05 | 53.97 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.36 | 1.03 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.55 | 1.53 | - | worse, within noise (54% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.48 | - | ok |
| nano turrets started beside two open nano frames | 1.86 | 2.38 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.75 | 3.72 | - | ok |
| basic plants framed by minute 6 | 1.09 | 1.16 | - | ok |
| seats whose first plant is a hover platform | 0.00 | 0.00 | - | ok |
| minute the first plant stood | 1.02 | 0.34 | 1.00 | FAIL (worse than release, 100% of resamples) |
| front line standing in our own base | 0.00 | 1.00 | 0.10 | ok |
| attacks arriving a few units at a time | 0.24 | - | 0.30 | n/a |
| minutes with no radar standing (share of 3-25) | 0.61 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.02 | - | ok |
| buildings reclaimed and started again within 5 minutes | 4.05 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| basic ground constructors at minute 20 beside 5+ advanced air ones | - | - | - | n/a |
| basic solars started after our first fusion | - | 1.50 | - | n/a |
| metal overflowed by minute 20, share of metal made | 0.00 | 0.00 | - | ok |
| hands sent to a build that ended before they arrived, share | 0.18 | - | - | n/a |
| first two advanced plants started within two minutes | - | - | - | n/a |
| constructor metal the enemy killed on their half by minute 20 | 36.41 | 82.73 | - | ok |
| constructors and resurrection bots lost by minute 20, share of those made | 0.31 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| resurrection bots lost by minute 20, share of those made | 0.28 | 0.20 | - | ok |
| constructors, share of plant metal by minute 10 | 0.30 | 0.41 | - | ok |
| constructors made by minute 5, short of the opponent | 1.24 | 0.08 | - | FAIL (worse than release, 99% of resamples) |
| metal of buildings and constructors killed by minute 8 | 647.61 | 125.33 | - | FAIL (worse than release, 100% of resamples) |
| metal of buildings the foe's bombers killed by minute 26 beyond ours | 0.00 | 0.00 | - | ok |
| resurrection bots lost over the whole game, share of those made | 0.28 | 0.20 | 0.50 | ok |
| resurrection bots, share of plant metal by minute 20 | 0.15 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.51 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | 104.00 | - | n/a |
| economy metal with no gun reaching it | 0.44 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.61 | 0.58 | - | ok |
| raider repeat kills /10min | 2.25 | 1.20 | 0.00 | FAIL (worse than release, 97% of resamples) |
| their mex killed /10min (neg) | -3.92 | -6.69 | - | FAIL (worse than release, 98% of resamples) |
| their army / ours, 8-12 min | 0.49 | 0.92 | - | ok |
| lost per killed | 3.39 | 0.80 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.16 | -0.01 | - | ok |
| bare-hands minutes | 0.09 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -4.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.55 | 0.61 | - | ok |
| army joins fights late | 0.26 | 0.18 | - | FAIL (worse than release, 90% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.14 | 12.41 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.65 | 0.72 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.56 | 0.47 | 0.00 | FAIL (worse than release, 97% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.78 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.91 | 0.48 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.29 | 0.21 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.22 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | - | 0.00 | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | - | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.11 | 0.09 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.04 | 0.40 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.34 | 0.42 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 1.31 | 0.95 | - | ok |
| advanced constructor elections to repair or reclaim | 1.00 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.10 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.06 | - | ok |
| army metal standing far from every building of our side | 0.10 | 0.07 | - | ok |
| army metal standing in the middle of the map | 0.22 | 0.49 | - | ok |
| minute the army first reached the enemy start nearest its own | 9.57 | 3.98 | - | FAIL (worse than release, 100% of resamples) |
| share of army metal lost to enemy towers by minute 20 | 0.29 | 0.38 | - | ok |
| army idle in our base while their army is in it | 0.31 | 0.37 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | - | - | - | n/a |
| -scouts and radar planes built /10min | -3.28 | -5.03 | - | worse, within noise (82% of resamples) |
| -army share in attack groups, min 10-20 | 0.18 | 0.06 | - | ok |
| -fighters guarding per bomber sortie | - | - | - | n/a |
| minutes without a land lab | 0.15 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 9.92 | 13.78 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 104.78 | 73.90 | - | FAIL (worse than release, 100% of resamples) |
| basic extractors standing at minute 4 (neg) | -3.83 | -6.14 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -770.00 | -270.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.84 | -4.54 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 3.56 | 1.62 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.16 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.03 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.07 | 1.00 | - | ok |
| gantry metal in units under 30 s of income | - | - | - | n/a |
| ground army metal from advanced labs after the gantry | - | - | - | n/a |
| plant copies beyond one of each kind at the end, with a gantry | - | - | - | n/a |
| seats with no gantry unit in a 30+ minute game | - | - | 0.00 | n/a |
| gantry metal short of the opponent's (share) | - | - | - | n/a |
| basic generators and converters standing 10+ min after the first fusion | - | - | - | n/a |
| enemy metal killed by missile silos (share) | 0.00 | 0.00 | - | ok |
| opposing gantry metal per heavy gun standing at the end | - | - | - | n/a |
| defence under half its target while buildings die | 0.28 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.03 | 0.00 | 0.00 | ok, short of aim |
| old generators beside a fusion | - | - | 0.00 | n/a |
| nano turrets idle, minute 15 on | - | - | 0.00 | n/a |
| silos standing apart | - | - | 0.00 | n/a |
| energy bank full, metal short | 0.47 | 0.61 | 0.00 | ok, short of aim |
| minutes without a converter | -0.01 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| bombers parked | - | - | 0.00 | n/a |
| scouts all lost | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.80 | 19.59 | 0.00 | ok, short of aim |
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
| ground given up share | 0.03 | 0.01 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| constructors standing, minute 20 on | - | - | 10.00 | n/a |
| log peak cons per income | -0.99 | -0.90 | - | ok |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.02 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.73 | 0.70 | - | ok |
| army share (neg) | 0.52 | 0.48 | - | ok |
| share of the game stalled on energy | 0.24 | 0.26 | - | ok |
| share of the first 4 minutes stalled on energy | 0.02 | 0.09 | - | ok |
| share of the game stalled on metal | 0.13 | 0.21 | - | ok |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.27 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.12 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.11 | 0.62 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.51 | 0.48 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.48 | 0.51 | - | worse, within noise (51% of resamples) |
| enemy buildings on our half, min 5-20 | 0.61 | 0.08 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.17 | -2.23 | - | ok |
| largest unit type, share of army metal | 0.39 | 0.43 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 265.00 | 120.00 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 30.94 | 16.09 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.83 | 0.80 | - | ok |
| games won or ahead | 0.12 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (38)** over 8 games (64 of our seats, 64 release seats); 34 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
