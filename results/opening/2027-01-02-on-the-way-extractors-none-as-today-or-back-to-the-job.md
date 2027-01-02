<!-- meta {"date": "2027-01-02", "topic": "opening", "title": "On-the-way extractors: none, as today, or back to the job", "games": 8, "W": 0, "L": 0, "w": 1, "l": 7, "inc20": 0.62, "verdict": "Rejected both. None: extractors at 4 min 17.5 to 8.8, army at 10 min 11.1k to 6.7k. Going back: towers at 8 min 19.5 to 24.5, army 6.8k to 5.5k."} -->
# On-the-way extractors: none, as today, or back to the job

- **Date:** 2027-01-02
- **Topic:** opening
- **Purpose:** Whether the swaps (16 a game by minute 4) cost the opening its towers
- **Result:** 8 games: won 0, lost 0, timeouts ahead 1, behind 7; income at 20 min x0.62 ours/theirs
- **Verdict:** Rejected both. None: extractors at 4 min 17.5 to 8.8, army at 10 min 11.1k to 6.7k. Going back: towers at 8 min 19.5 to 24.5, army 6.8k to 5.5k.
- **Game build tested:** test-32305-b6ea122 (8 games) | **his lobby's build:** test-32409-40ec00b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.30-standard
- **Code:** Apex-v0.5.30-standard = `v0.5.30` (8 games); Apexunlock-lane-unlock-standard = `5d8a123351+6e5f9293308d` (8 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** 50; **time cap:** 10 min
- **Runs:** matches/res1/cc4-s3, matches/res1/cc4-s4, matches/res1/cc4-s5, matches/res1/cc4-s6, matches/resm1/cc4-s3, matches/resm1/cc4-s4, matches/resm1/cc4-s5, matches/resm1/cc4-s6
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.30:standard --map Comet Catcher Remake 1.8 --per-side 4 --box-size 0.2 --sides Armada,Armada --handicap 50 --seed 3 --minutes 10 --modoption dev_stats=1 --ai-option apex_verbose=1 --ai-option-b apex_verbose=1 --ai-option apex_com_resume=-1 --out matches/resm1/cc4-s3 --write-dir matches/_engine-resm1-3`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | l | 10.0 | x0.55 | 5d8a123351+6e5f9293308d, v0.5.30 | `matches/resm1/cc4-s3` |
| 1 | Comet Catcher Remake 1.8 | Armada | 4 | 1 | l | 10.0 | x0.28 | 5d8a123351+6e5f9293308d, v0.5.30 | `matches/resm1/cc4-s4` |
| 2 | Comet Catcher Remake 1.8 | Armada | 5 | 0 | l | 10.0 | x0.58 | 5d8a123351+6e5f9293308d, v0.5.30 | `matches/resm1/cc4-s5` |
| 3 | Comet Catcher Remake 1.8 | Armada | 6 | 1 | l | 10.0 | x0.73 | 5d8a123351+6e5f9293308d, v0.5.30 | `matches/resm1/cc4-s6` |
| 4 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | l | 10.0 | x1.03 | 5d8a123351+6e5f9293308d, v0.5.30 | `matches/res1/cc4-s3` |
| 5 | Comet Catcher Remake 1.8 | Armada | 4 | 1 | w | 10.0 | x0.74 | 5d8a123351+6e5f9293308d, v0.5.30 | `matches/res1/cc4-s4` |
| 6 | Comet Catcher Remake 1.8 | Armada | 5 | 0 | l | 10.0 | x0.58 | 5d8a123351+6e5f9293308d, v0.5.30 | `matches/res1/cc4-s5` |
| 7 | Comet Catcher Remake 1.8 | Armada | 6 | 1 | l | 10.0 | x0.73 | 5d8a123351+6e5f9293308d, v0.5.30 | `matches/res1/cc4-s6` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| constructors among the first advanced lab's first four units | - | 4.00 | - | n/a |
| times a seat was moved to another lane, minutes 1 to 20 | 0.00 | - | - | n/a |
| share of the front lane that is also another seat's | 0.01 | - | - | n/a |
| busiest column of enemy ground units deep behind us, mean at a time | 1.52 | 0.04 | - | worse, within noise (87% of resamples) |
| attacks made by under a quarter of the side's army | 0.42 | - | - | n/a |
| commander walk before the first factory | 179.46 | 5.01 | 150.00 | FAIL (worse than release, 100% of resamples) |
| land factory told enough army, target under the army held | - | - | 0.15 | n/a |
| army units that never leave home, made min 8-16 | 0.71 | 0.37 | - | FAIL (worse than release, 100% of resamples) |
| raid seconds in our base, min 4-20 | 19.69 | 0.00 | - | worse, within noise (89% of resamples) |
| light guns after m25 | - | - | 2.00 | n/a |
| eco seat ground towers before minute 17 | - | - | 5.00 | n/a |
| economy seat: army ordered while growing, k metal | - | - | 2.00 | n/a |
| eco seat fusions by minute 15 | - | - | -4.00 | n/a |
| economy seat's own buildings sold and built again, by min 15 | - | - | - | n/a |
| minute the economy seat's first advanced factory stood | - | - | - | n/a |
| eco seat mobile aa metal | - | - | 1000.00 | n/a |
| own advanced lab before minute 13 beside a team one | - | - | 0.50 | n/a |
| eco seat second advanced cons given before minute 15 | - | - | 1.00 | n/a |
| eco seat gifts that left it under two advanced cons | - | 0.00 | 0.00 | n/a |
| army lost on a retreat walk | 0.66 | 0.72 | 0.40 | ok, short of aim |
| reclaim decisions per building | - | - | 1.20 | n/a |
| side metal spilled, whole game | 0.01 | 0.01 | 0.04 | ok |
| seat with no factory at minute 5 | 0.03 | 0.00 | 0.05 | worse, within noise (72% of resamples) |
| turret requests expired with no builder | 0.10 | 0.04 | 0.15 | worse, within noise (55% of resamples) |
| constructor metal lost ahead of the army | 131.41 | - | 400.00 | n/a |
| bomb salvos that are a second pass on the same target | - | - | 0.25 | n/a |
| bombers sent that never dropped on a target | - | - | 0.30 | n/a |
| big-blast unit metal lost retreating on our half | - | - | 5000.00 | n/a |
| furthest extractor ahead of the furthest gun | - | - | 500.00 | n/a |
| shelled min w/o dome | - | - | 2.00 | n/a |
| t2->1st moho (min) | - | 2.16 | - | n/a |
| t2->4th moho (min) | - | 2.44 | 3.00 | n/a |
| lab-job leaves/job | - | 0.00 | 0.00 | n/a |
| -income at T2 start | -24.19 | -13.33 | - | ok |
| adv plant frame x | - | 0.90 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.90 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.12 | 0.00 | ok |
| supers before 4 moho | - | 0.25 | 0.00 | n/a |
| lone t2 con minutes | - | 0.00 | 0.00 | n/a |
| base lost /covered min | 12.50 | 0.00 | 0.00 | ok, short of aim |
| oldest plant order min | 0.98 | 0.89 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.06 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.66 | 0.47 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.03 | 0.03 | 0.00 | ok, short of aim |
| commander lost with no energy for his D-gun | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 7.00 | 4.75 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.11 | 0.20 | - | FAIL (worse than release, 94% of resamples) |
| minute the commander first stood a quarter of the way out | 5.82 | 5.58 | - | ok |
| free extractor spots the commander walked past, minutes 1-8 | 7.00 | 6.41 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 465.13 | 465.59 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.50 | 0.72 | - | ok |
| seconds the start stood with no gun after the commander left | 235.77 | 7.16 | - | FAIL (worse than release, 100% of resamples) |
| their gun-minutes on our ground by 20 | 0.25 | 0.00 | - | ok |
| their extractors on our ground at minute 10 | 2.75 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| constructor trips over a minute, min 0-10 | 6.47 | - | - | n/a |
| mex lost to ticks by 10 min | 0.09 | 0.31 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.55 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.54 | 0.21 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.01 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 670.33 | 532.54 | - | FAIL (worse than release, 94% of resamples) |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | - | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.81 | 4.59 | - | ok |
| metal in ground guns at home by minute 5 | 107.34 | 416.72 | - | ok |
| radars and ground guns standing by minute 2 | 0.06 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -294.06 | -815.16 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 8.00 | 3.54 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of metal in plants by minute 10 | 0.09 | 0.23 | - | ok |
| kinds of plant built by minute 10 | 1.25 | 2.25 | - | ok |
| share of metal in build power by minute 20 | - | - | - | n/a |
| no anti-nuke built by minute 25 | - | - | - | n/a |
| advanced solar and nano metal started by minute 5 | 131.25 | 218.12 | - | ok |
| extractors short of the opponent at minute 5 | 4.91 | 0.16 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.62 | 1.34 | - | ok |
| walkers called back before reaching their site by minute 15 | 0.03 | 38.78 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.16 | 1.03 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.07 | 1.46 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -3.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -3.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.59 | - | ok |
| nano turrets started beside two open nano frames | 2.31 | 2.28 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.06 | 3.33 | - | ok |
| basic plants framed by minute 6 | 1.12 | 1.06 | - | ok |
| seats whose first plant is a hover platform | 0.00 | 0.00 | - | ok |
| minute the first plant stood | 1.00 | 0.34 | 1.00 | FAIL (worse than release, 100% of resamples) |
| front line standing in our own base | 0.03 | 1.00 | 0.10 | ok |
| attacks arriving a few units at a time | 0.38 | - | 0.30 | n/a |
| minutes with no radar standing (share of 3-25) | 0.78 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| buildings reclaimed and started again within 5 minutes | 0.31 | 0.19 | - | ok |
| basic ground constructors at minute 20 beside 5+ advanced air ones | - | - | - | n/a |
| basic solars started after our first fusion | - | - | - | n/a |
| metal overflowed by minute 20, share of metal made | 0.01 | 0.01 | - | ok |
| hands sent to a build that ended before they arrived, share | 0.15 | - | - | n/a |
| first two advanced plants started within two minutes | - | - | - | n/a |
| constructor metal the enemy killed on their half by minute 20 | 10.31 | 44.69 | - | ok |
| constructors and resurrection bots lost by minute 20, share of those made | 0.36 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| resurrection bots lost by minute 20, share of those made | 0.37 | 0.23 | - | worse, within noise (70% of resamples) |
| constructors, share of plant metal by minute 10 | 0.33 | 0.42 | - | ok |
| constructors made by minute 5, short of the opponent | 1.59 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| metal of buildings and constructors killed by minute 8 | 803.84 | 99.53 | - | FAIL (worse than release, 100% of resamples) |
| metal of buildings the foe's bombers killed by minute 26 beyond ours | 0.00 | 0.00 | - | ok |
| resurrection bots lost over the whole game, share of those made | 0.37 | 0.23 | 0.50 | ok |
| resurrection bots, share of plant metal by minute 20 | 0.12 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.52 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.63 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.77 | 0.50 | - | FAIL (worse than release, 100% of resamples) |
| raider repeat kills /10min | 3.47 | 0.46 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -3.01 | -7.03 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.82 | 0.79 | - | ok |
| lost per killed | 2.82 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.24 | -0.01 | - | ok |
| bare-hands minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -2.00 | -4.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.01 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.64 | 0.59 | - | ok |
| army joins fights late | 0.23 | 0.20 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 4.21 | 11.27 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.65 | 0.68 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.00 | 0.16 | 0.00 | ok |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.08 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.92 | 0.44 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.29 | 0.18 | 0.00 | worse, within noise (68% of resamples) |
| half-built frames left with nobody building | 0.28 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | - | 0.00 | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | - | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.16 | 0.06 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | - | - | - | n/a |
| basic share of solar-type generator starts, minutes 8-20 | 0.65 | 0.37 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 0.48 | 0.35 | - | ok |
| advanced constructor elections to repair or reclaim | - | 0.03 | - | n/a |
| buildings killed unanswered | 0.14 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.05 | - | ok |
| army metal standing far from every building of our side | 0.07 | 0.10 | - | ok |
| army metal standing in the middle of the map | 0.20 | 0.54 | - | ok |
| minute the army first reached the enemy start nearest its own | 9.09 | 4.05 | - | FAIL (worse than release, 100% of resamples) |
| share of army metal lost to enemy towers by minute 20 | 0.21 | 0.39 | - | ok |
| army idle in our base while their army is in it | 0.22 | 0.65 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | - | - | - | n/a |
| -scouts and radar planes built /10min | -1.56 | -3.59 | - | worse, within noise (80% of resamples) |
| -army share in attack groups, min 10-20 | - | - | - | n/a |
| -fighters guarding per bomber sortie | - | - | - | n/a |
| minutes without a land lab | 0.19 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 7.69 | 11.12 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 114.10 | 81.63 | - | FAIL (worse than release, 100% of resamples) |
| basic extractors standing at minute 4 (neg) | -2.72 | -6.19 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -850.00 | -270.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.31 | -3.57 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 3.31 | 1.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.19 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| gantry metal in units under 30 s of income | - | - | - | n/a |
| ground army metal from advanced labs after the gantry | - | - | - | n/a |
| plant copies beyond one of each kind at the end, with a gantry | - | - | - | n/a |
| seats with no gantry unit in a 30+ minute game | - | - | 0.00 | n/a |
| gantry metal short of the opponent's (share) | - | - | - | n/a |
| basic generators and converters standing 10+ min after the first fusion | - | - | - | n/a |
| enemy metal killed by missile silos (share) | 0.00 | 0.00 | - | ok |
| opposing gantry metal per heavy gun standing at the end | - | - | - | n/a |
| defence under half its target while buildings die | 0.30 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.12 | 0.00 | 0.00 | ok, short of aim |
| old generators beside a fusion | - | - | 0.00 | n/a |
| nano turrets idle, minute 15 on | - | - | 0.00 | n/a |
| silos standing apart | - | - | 0.00 | n/a |
| energy bank full, metal short | 0.50 | 0.00 | 0.00 | worse, within noise (77% of resamples) |
| minutes without a converter | 0.07 | -0.01 | 0.00 | ok, short of aim |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| bombers parked | - | - | 0.00 | n/a |
| scouts all lost | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.09 | 25.09 | 0.00 | ok, short of aim |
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
| log peak cons per income | -1.07 | -0.99 | - | ok |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.03 | 0.03 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | - | - | - | n/a |
| army share (neg) | 0.63 | 0.54 | - | ok |
| share of the game stalled on energy | 0.22 | 0.13 | - | worse, within noise (84% of resamples) |
| share of the first 4 minutes stalled on energy | 0.05 | 0.06 | - | ok |
| share of the game stalled on metal | 0.10 | 0.11 | - | ok |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.31 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.06 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.03 | 0.47 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.33 | 0.56 | - | FAIL (worse than release, 100% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.40 | 0.58 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.45 | 0.13 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -0.50 | -0.50 | - | ok |
| largest unit type, share of army metal | 0.47 | 0.42 | - | worse, within noise (59% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 120.00 | 60.00 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 18.59 | 13.28 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | - | - | - | n/a |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (37)** over 4 games (32 of our seats, 32 release seats); 35 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
