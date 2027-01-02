<!-- meta {"date": "2027-01-02", "topic": "opening", "title": "A tower carries the walk to it", "games": 6, "W": 0, "L": 0, "w": 3, "l": 3, "inc20": 0.91, "verdict": "Rejected. gwb (each hand at its own rate, 4 seeds): idle bank 555 to 210, towers at 4 min 4.2 to 6.0, but extractors at 4 min 18 to 14 and army at 8 min 7.0k to 5.9k: the walk out is also how the commander reaches the extractors he takes on the way."} -->
# A tower carries the walk to it

- **Date:** 2027-01-02
- **Topic:** opening
- **Purpose:** Early towers stood 1,442 from the start against 684 for v0.5.30, half of them by no extractor
- **Result:** 6 games: won 0, lost 0, timeouts ahead 3, behind 3; income at 20 min x0.91 ours/theirs
- **Verdict:** Rejected. gwb (each hand at its own rate, 4 seeds): idle bank 555 to 210, towers at 4 min 4.2 to 6.0, but extractors at 4 min 18 to 14 and army at 8 min 7.0k to 5.9k: the walk out is also how the commander reaches the extractors he takes on the way.
- **Game build tested:** test-32305-b6ea122 (6 games) | **his lobby's build:** test-32409-40ec00b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.30-standard
- **Code:** Apex-v0.5.30-standard = `v0.5.30` (6 games); Apexunlock-lane-unlock-standard = `f414c7d8da+c05065d3f060` (2 games); Apexunlock-lane-unlock-standard = `f414c7d8da+ea47f96b672f` (4 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** 50; **time cap:** 10 min
- **Runs:** matches/gwa/cc4-s3, matches/gwa/cc4-s4, matches/gwb/cc4-s3, matches/gwb/cc4-s4, matches/gwb/cc4-s5, matches/gwb/cc4-s6
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.30:standard --map Comet Catcher Remake 1.8 --per-side 4 --box-size 0.2 --sides Armada,Armada --handicap 50 --seed 3 --minutes 10 --modoption dev_stats=1 --ai-option apex_verbose=1 --ai-option-b apex_verbose=1 --ai-option apex_pn_hurry=1 --ai-option apex_gun_walk=1 --out matches/gwa/cc4-s3 --write-dir matches/_engine-gwa-3`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | w | 10.0 | x1.14 | f414c7d8da+c05065d3f060, v0.5.30 | `matches/gwa/cc4-s3` |
| 1 | Comet Catcher Remake 1.8 | Armada | 4 | 1 | w | 10.0 | x1.19 | f414c7d8da+c05065d3f060, v0.5.30 | `matches/gwa/cc4-s4` |
| 2 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | l | 10.0 | x0.70 | f414c7d8da+ea47f96b672f, v0.5.30 | `matches/gwb/cc4-s3` |
| 3 | Comet Catcher Remake 1.8 | Armada | 4 | 1 | w | 10.0 | x0.55 | f414c7d8da+ea47f96b672f, v0.5.30 | `matches/gwb/cc4-s4` |
| 4 | Comet Catcher Remake 1.8 | Armada | 5 | 0 | l | 10.0 | x1.23 | f414c7d8da+ea47f96b672f, v0.5.30 | `matches/gwb/cc4-s5` |
| 5 | Comet Catcher Remake 1.8 | Armada | 6 | 1 | l | 10.0 | x0.92 | f414c7d8da+ea47f96b672f, v0.5.30 | `matches/gwb/cc4-s6` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| constructors among the first advanced lab's first four units | 4.00 | 4.00 | - | ok |
| times a seat was moved to another lane, minutes 1 to 20 | 0.00 | - | - | n/a |
| share of the front lane that is also another seat's | 0.00 | - | - | n/a |
| busiest column of enemy ground units deep behind us, mean at a time | 0.89 | 0.15 | - | ok |
| attacks made by under a quarter of the side's army | 0.26 | - | - | n/a |
| commander walk before the first factory | 147.00 | 5.01 | 150.00 | FAIL (worse than release, 100% of resamples) |
| land factory told enough army, target under the army held | - | - | 0.15 | n/a |
| army units that never leave home, made min 8-16 | 0.58 | 0.39 | - | worse, within noise (85% of resamples) |
| raid seconds in our base, min 4-20 | 1.67 | 0.83 | - | ok |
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
| army lost on a retreat walk | 0.75 | 0.71 | 0.40 | ok, short of aim |
| reclaim decisions per building | - | - | 1.20 | n/a |
| side metal spilled, whole game | 0.00 | 0.01 | 0.04 | ok |
| seat with no factory at minute 5 | 0.00 | 0.00 | 0.05 | ok |
| turret requests expired with no builder | 0.03 | 0.07 | 0.15 | ok |
| constructor metal lost ahead of the army | 142.08 | - | 400.00 | n/a |
| bomb salvos that are a second pass on the same target | - | - | 0.25 | n/a |
| bombers sent that never dropped on a target | - | - | 0.30 | n/a |
| big-blast unit metal lost retreating on our half | - | - | 5000.00 | n/a |
| furthest extractor ahead of the furthest gun | - | - | 500.00 | n/a |
| shelled min w/o dome | - | - | 2.00 | n/a |
| t2->1st moho (min) | - | 1.99 | - | n/a |
| t2->4th moho (min) | - | 2.01 | 3.00 | n/a |
| lab-job leaves/job | - | 0.00 | 0.00 | n/a |
| -income at T2 start | -28.38 | -15.80 | - | ok |
| adv plant frame x | - | 1.29 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.04 | 0.00 | ok |
| supers before 4 moho | - | 0.25 | 0.00 | n/a |
| lone t2 con minutes | - | 0.00 | 0.00 | n/a |
| base lost /covered min | 12.50 | 0.00 | 0.00 | ok, short of aim |
| oldest plant order min | 0.96 | 0.90 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.06 | 0.08 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander lost with no energy for his D-gun | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 7.75 | 5.08 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.04 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| minute the commander first stood a quarter of the way out | 9.00 | 5.23 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 5.04 | 6.54 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 305.91 | 368.79 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.12 | 0.79 | - | FAIL (worse than release, 100% of resamples) |
| seconds the start stood with no gun after the commander left | 16.18 | 3.63 | - | ok |
| their gun-minutes on our ground by 20 | 1.33 | 0.00 | - | ok |
| their extractors on our ground at minute 10 | 1.33 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| constructor trips over a minute, min 0-10 | 6.33 | - | - | n/a |
| mex lost to ticks by 10 min | 0.25 | 0.12 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.45 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.65 | 0.15 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 510.40 | 643.65 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | - | - | 0.00 | n/a |
| ground guns at home by minute 5 | 1.88 | 4.25 | - | ok |
| metal in ground guns at home by minute 5 | 227.92 | 378.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.83 | 0.83 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -330.21 | -819.58 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 8.00 | 4.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of metal in plants by minute 10 | 0.07 | 0.26 | - | ok |
| kinds of plant built by minute 10 | 1.33 | 2.33 | - | ok |
| share of metal in build power by minute 20 | - | - | - | n/a |
| no anti-nuke built by minute 25 | - | - | - | n/a |
| advanced solar and nano metal started by minute 5 | 286.25 | 315.00 | - | ok |
| extractors short of the opponent at minute 5 | 3.46 | 0.29 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.29 | 1.58 | - | ok |
| walkers called back before reaching their site by minute 15 | 0.04 | 38.62 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.58 | 0.96 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 3.46 | 1.27 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.29 | - | ok |
| nano turrets started beside two open nano frames | 3.54 | 1.96 | - | worse, within noise (77% of resamples) |
| minutes advanced plant frames stood unfinished by minute 25 | 3.74 | 2.17 | - | worse, within noise (68% of resamples) |
| basic plants framed by minute 6 | 1.00 | 1.08 | - | ok |
| seats whose first plant is a hover platform | 0.00 | 0.00 | - | ok |
| minute the first plant stood | 0.90 | 0.34 | 1.00 | FAIL (worse than release, 100% of resamples) |
| front line standing in our own base | 0.00 | 1.00 | 0.10 | ok |
| attacks arriving a few units at a time | 0.30 | - | 0.30 | n/a |
| minutes with no radar standing (share of 3-25) | 0.23 | 0.04 | 0.00 | worse, within noise (88% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| buildings reclaimed and started again within 5 minutes | 0.50 | 0.17 | - | ok |
| basic ground constructors at minute 20 beside 5+ advanced air ones | - | - | - | n/a |
| basic solars started after our first fusion | - | - | - | n/a |
| metal overflowed by minute 20, share of metal made | 0.00 | 0.01 | - | ok |
| hands sent to a build that ended before they arrived, share | 0.14 | - | - | n/a |
| first two advanced plants started within two minutes | - | - | - | n/a |
| constructor metal the enemy killed on their half by minute 20 | 4.58 | 33.12 | - | ok |
| constructors and resurrection bots lost by minute 20, share of those made | 0.26 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| resurrection bots lost by minute 20, share of those made | 0.27 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| constructors, share of plant metal by minute 10 | 0.27 | 0.39 | - | ok |
| constructors made by minute 5, short of the opponent | 0.81 | 0.05 | - | FAIL (worse than release, 92% of resamples) |
| metal of buildings and constructors killed by minute 8 | 455.04 | 133.96 | - | FAIL (worse than release, 100% of resamples) |
| metal of buildings the foe's bombers killed by minute 26 beyond ours | 0.00 | 0.00 | - | ok |
| resurrection bots lost over the whole game, share of those made | 0.27 | 0.09 | 0.50 | ok |
| resurrection bots, share of plant metal by minute 20 | 0.15 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| constructors owed an escort that hold one (neg) | -0.53 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.34 | 0.09 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.49 | 0.51 | - | ok |
| raider repeat kills /10min | 2.10 | 0.73 | 0.00 | FAIL (worse than release, 99% of resamples) |
| their mex killed /10min (neg) | -3.72 | -6.68 | - | FAIL (worse than release, 96% of resamples) |
| their army / ours, 8-12 min | 0.78 | 0.72 | - | ok |
| lost per killed | 2.00 | 0.61 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | - | - | - | n/a |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -4.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.55 | 0.66 | - | ok |
| army joins fights late | 0.26 | 0.21 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 2.11 | 11.14 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.74 | 0.63 | - | worse, within noise (60% of resamples) |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.10 | 0.24 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.31 | 0.10 | 0.00 | worse, within noise (56% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.86 | 0.35 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.30 | 0.20 | 0.00 | worse, within noise (50% of resamples) |
| half-built frames left with nobody building | 0.21 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | - | 0.00 | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | - | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.12 | 0.08 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | - | - | - | n/a |
| basic share of solar-type generator starts, minutes 8-20 | 0.21 | 0.51 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 0.63 | 0.33 | - | ok |
| advanced constructor elections to repair or reclaim | - | 0.04 | - | n/a |
| buildings killed unanswered | 0.09 | 0.31 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.25 | 0.00 | ok, short of aim |
| army off the line | 0.02 | 0.05 | - | ok |
| army metal standing far from every building of our side | 0.17 | 0.08 | - | ok |
| army metal standing in the middle of the map | 0.22 | 0.52 | - | ok |
| minute the army first reached the enemy start nearest its own | 8.68 | 3.69 | - | FAIL (worse than release, 100% of resamples) |
| share of army metal lost to enemy towers by minute 20 | 0.34 | 0.34 | - | ok |
| army idle in our base while their army is in it | 0.27 | 0.24 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | - | - | - | n/a |
| -scouts and radar planes built /10min | -1.89 | -2.95 | - | worse, within noise (52% of resamples) |
| -army share in attack groups, min 10-20 | - | - | - | n/a |
| -fighters guarding per bomber sortie | - | - | - | n/a |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 8.29 | 13.38 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 118.89 | 81.49 | - | FAIL (worse than release, 100% of resamples) |
| basic extractors standing at minute 4 (neg) | -3.71 | -6.00 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1525.00 | -255.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.17 | -3.91 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 2.83 | 1.62 | 0.00 | worse, within noise (64% of resamples) |
| share of started buildings dropped | 0.19 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| defence under half its target while buildings die | 0.21 | 0.06 | 0.00 | FAIL (worse than release, 93% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| old generators beside a fusion | - | - | 0.00 | n/a |
| nano turrets idle, minute 15 on | - | - | 0.00 | n/a |
| silos standing apart | - | - | 0.00 | n/a |
| energy bank full, metal short | 0.33 | 0.67 | 0.00 | ok, short of aim |
| minutes without a converter | -0.01 | -0.04 | 0.00 | ok |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| bombers parked | - | - | 0.00 | n/a |
| scouts all lost | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 6.84 | 27.25 | 0.00 | ok, short of aim |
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
| log peak cons per income | -1.21 | -0.93 | - | ok |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.08 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | - | - | - | n/a |
| army share (neg) | 0.57 | 0.55 | - | ok |
| share of the game stalled on energy | 0.10 | 0.17 | - | ok |
| share of the first 4 minutes stalled on energy | 0.13 | 0.07 | - | worse, within noise (66% of resamples) |
| share of the game stalled on metal | 0.04 | 0.11 | - | ok |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.29 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | 0.46 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | 0.55 | 0.51 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.45 | 0.54 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.20 | 0.04 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -1.33 | -0.67 | - | ok |
| largest unit type, share of army metal | 0.38 | 0.42 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 150.00 | 0.00 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 8.85 | 22.14 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | - | - | - | n/a |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (29)** over 4 games (24 of our seats, 24 release seats); 27 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
