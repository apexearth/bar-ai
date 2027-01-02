<!-- meta {"date": "2027-01-02", "topic": "opening", "title": "Tower target not cut by past attacks", "games": 2, "W": 0, "L": 0, "w": 0, "l": 2, "inc20": 1.02, "verdict": "No clear change: towers by minute 4 2 and 8 against 10 and 3; the defence row stays 5-7 points under from minute 4 to 8 either way. The cut is not the cause on this map."} -->
# Tower target not cut by past attacks

- **Date:** 2027-01-02
- **Topic:** opening
- **Purpose:** apex_def_measured=0 with push_army=1, 24 minutes, seeds 3-4
- **Result:** 2 games: won 0, lost 0, timeouts ahead 0, behind 2; income at 20 min x1.02 ours/theirs
- **Verdict:** No clear change: towers by minute 4 2 and 8 against 10 and 3; the defence row stays 5-7 points under from minute 4 to 8 either way. The cut is not the cause on this map.
- **Game build tested:** test-32305-b6ea122 (2 games) | **his lobby's build:** test-32409-40ec00b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.30-standard
- **Code:** Apex-v0.5.30-standard = `v0.5.30` (2 games); Apexunlock-lane-unlock-standard = `5d8a123351+8de27be610a8` (2 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** 50; **time cap:** 24 min
- **Runs:** matches/dmeas0/cc4-s3, matches/dmeas0/cc4-s4
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.30:standard --map Comet Catcher Remake 1.8 --per-side 4 --box-size 0.2 --sides Armada,Armada --handicap 50 --seed 3 --minutes 24 --modoption dev_stats=1 --ai-option apex_verbose=1 --ai-option-b apex_verbose=1 --ai-option apex_push_army=1 --ai-option apex_def_measured=0 --out matches/dmeas0/cc4-s3 --write-dir matches/_engine-dmeas0-3`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 3 | 0 | l | 24.0 | x0.62 | 5d8a123351+8de27be610a8, v0.5.30 | `matches/dmeas0/cc4-s3` |
| 1 | Comet Catcher Remake 1.8 | Armada | 4 | 1 | l | 24.0 | x1.69 | 5d8a123351+8de27be610a8, v0.5.30 | `matches/dmeas0/cc4-s4` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| constructors among the first advanced lab's first four units | 2.00 | 4.00 | - | ok |
| times a seat was moved to another lane, minutes 1 to 20 | 0.00 | - | - | n/a |
| share of the front lane that is also another seat's | 0.00 | - | - | n/a |
| busiest column of enemy ground units deep behind us, mean at a time | 0.72 | 0.24 | - | ok |
| attacks made by under a quarter of the side's army | 0.31 | - | - | n/a |
| commander walk before the first factory | 228.59 | 5.01 | 150.00 | FAIL (worse than release, 100% of resamples) |
| land factory told enough army, target under the army held | 0.00 | 0.00 | 0.15 | ok |
| army units that never leave home, made min 8-16 | 0.18 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| raid seconds in our base, min 4-20 | 6.25 | 0.00 | - | ok |
| light guns after m25 | - | - | 2.00 | n/a |
| eco seat ground towers before minute 17 | - | - | 5.00 | n/a |
| economy seat: army ordered while growing, k metal | - | - | 2.00 | n/a |
| eco seat fusions by minute 15 | - | - | -4.00 | n/a |
| economy seat's own buildings sold and built again, by min 15 | - | - | - | n/a |
| minute the economy seat's first advanced factory stood | - | - | - | n/a |
| eco seat mobile aa metal | - | - | 1000.00 | n/a |
| own advanced lab before minute 13 beside a team one | 0.33 | 0.33 | 0.50 | ok |
| eco seat second advanced cons given before minute 15 | 0.00 | 2.50 | 1.00 | ok |
| eco seat gifts that left it under two advanced cons | 0.00 | 0.00 | 0.00 | ok |
| army lost on a retreat walk | 0.40 | 0.56 | 0.40 | ok, short of aim |
| reclaim decisions per building | 2.78 | 1.38 | 1.20 | FAIL (worse than release, 100% of resamples) |
| side metal spilled, whole game | 0.00 | 0.00 | 0.04 | ok |
| seat with no factory at minute 5 | 0.00 | 0.00 | 0.05 | ok |
| turret requests expired with no builder | 0.02 | 0.04 | 0.15 | ok |
| constructor metal lost ahead of the army | 635.00 | - | 400.00 | n/a |
| bomb salvos that are a second pass on the same target | 0.28 | - | 0.25 | n/a |
| bombers sent that never dropped on a target | - | 1.00 | 0.30 | n/a |
| big-blast unit metal lost retreating on our half | - | - | 5000.00 | n/a |
| furthest extractor ahead of the furthest gun | 298.31 | 358.74 | 500.00 | ok |
| shelled min w/o dome | 2.99 | - | 2.00 | n/a |
| t2->1st moho (min) | 2.09 | 2.19 | - | ok |
| t2->4th moho (min) | 5.93 | 5.33 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.28 | 0.00 | n/a |
| -income at T2 start | -35.05 | -47.84 | - | worse, within noise (75% of resamples) |
| adv plant frame x | - | 1.18 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.31 | 0.00 | ok |
| t2 cons given early | 0.50 | 0.75 | 0.00 | ok, short of aim |
| supers before 4 moho | 0.17 | 1.25 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.67 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 0.60 | 2.08 | 0.00 | ok, short of aim |
| oldest plant order min | 2.42 | 2.24 | - | ok |
| no t2 by minute 20 | 0.25 | 0.00 | - | worse, within noise (74% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.06 | 0.50 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander lost with no energy for his D-gun | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 7.75 | 5.50 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.17 | 0.16 | - | ok |
| minute the commander first stood a quarter of the way out | 6.23 | 5.88 | - | ok |
| free extractor spots the commander walked past, minutes 1-8 | 6.50 | 5.75 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 422.08 | 335.37 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.62 | 0.62 | - | ok |
| seconds the start stood with no gun after the commander left | 321.02 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| their gun-minutes on our ground by 20 | 43.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| their extractors on our ground at minute 10 | 2.00 | 0.00 | 0.00 | worse, within noise (80% of resamples) |
| constructor trips over a minute, min 0-10 | 7.75 | - | - | n/a |
| mex lost to ticks by 10 min | 0.50 | 0.38 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.40 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.28 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 498.57 | 404.74 | - | FAIL (worse than release, 100% of resamples) |
| second advanced plant framed before the first stood | 0.00 | 0.38 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.12 | 0.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.12 | 4.50 | - | ok |
| metal in ground guns at home by minute 5 | 121.88 | 382.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.12 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -483.75 | -536.25 | - | worse, within noise (77% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 7.38 | 3.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of metal in plants by minute 10 | 0.04 | 0.10 | - | ok |
| kinds of plant built by minute 10 | 1.00 | 1.50 | - | ok |
| share of metal in build power by minute 20 | 0.23 | 0.25 | - | ok |
| no anti-nuke built by minute 25 | - | - | - | n/a |
| advanced solar and nano metal started by minute 5 | 160.00 | 406.25 | - | ok |
| extractors short of the opponent at minute 5 | 3.88 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.00 | 1.75 | - | ok |
| walkers called back before reaching their site by minute 15 | 0.00 | 119.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.12 | 1.12 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 11.97 | 1.84 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -4.17 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -5.50 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 1.62 | 2.88 | - | ok |
| nano turrets started beside two open nano frames | 5.12 | 12.50 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.97 | 4.53 | - | ok |
| basic plants framed by minute 6 | 1.00 | 1.12 | - | ok |
| seats whose first plant is a hover platform | 0.00 | 0.00 | - | ok |
| minute the first plant stood | 1.04 | 0.34 | 1.00 | FAIL (worse than release, 100% of resamples) |
| front line standing in our own base | 0.03 | 1.00 | 0.10 | ok |
| attacks arriving a few units at a time | 0.07 | - | 0.30 | n/a |
| minutes with no radar standing (share of 3-25) | 0.33 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.75 | 0.12 | - | worse, within noise (77% of resamples) |
| buildings reclaimed and started again within 5 minutes | 1.25 | 2.50 | - | ok |
| basic ground constructors at minute 20 beside 5+ advanced air ones | - | - | - | n/a |
| basic solars started after our first fusion | 0.00 | 0.00 | - | ok |
| metal overflowed by minute 20, share of metal made | 0.00 | 0.00 | - | ok |
| hands sent to a build that ended before they arrived, share | 0.19 | - | - | n/a |
| first two advanced plants started within two minutes | - | 0.33 | - | n/a |
| constructor metal the enemy killed on their half by minute 20 | 178.75 | 681.88 | - | ok |
| constructors and resurrection bots lost by minute 20, share of those made | 0.59 | 0.49 | - | worse, within noise (72% of resamples) |
| resurrection bots lost by minute 20, share of those made | 0.84 | 0.72 | - | worse, within noise (76% of resamples) |
| constructors, share of plant metal by minute 10 | 0.25 | 0.43 | - | ok |
| constructors made by minute 5, short of the opponent | 0.88 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| metal of buildings and constructors killed by minute 8 | 385.62 | 221.88 | - | ok |
| metal of buildings the foe's bombers killed by minute 26 beyond ours | 4716.75 | 55.00 | - | FAIL (worse than release, 100% of resamples) |
| resurrection bots lost over the whole game, share of those made | 0.88 | 0.74 | 0.50 | ok, short of aim |
| resurrection bots, share of plant metal by minute 20 | 0.13 | 0.16 | - | ok |
| constructors owed an escort that hold one (neg) | -0.52 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 3.00 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 168.11 | 166.65 | - | ok |
| economy metal with no gun reaching it | 0.37 | 0.12 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.52 | 0.51 | - | ok |
| raider repeat kills /10min | 4.78 | 3.77 | 0.00 | worse, within noise (76% of resamples) |
| their mex killed /10min (neg) | -9.35 | -6.39 | - | ok |
| their army / ours, 8-12 min | 0.86 | 1.17 | - | ok |
| lost per killed | 1.79 | 1.19 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.24 | -0.22 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -3.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.55 | 0.57 | - | ok |
| army joins fights late | 0.23 | 0.23 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.86 | 10.99 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 2.47 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.76 | 0.87 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.22 | 1.19 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.06 | 2.78 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.90 | 0.51 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.28 | 0.25 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.38 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.13 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.62 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 1.62 | 2.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | 1587.33 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.10 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.08 | 0.47 | 0.00 | ok, short of aim |
| minutes until a lost extractor spot is retaken | 5.06 | 4.18 | - | ok |
| advanced constructor elections to repair or reclaim | 0.79 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.04 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.02 | 0.20 | 0.00 | ok, short of aim |
| army off the line | 0.10 | 0.11 | - | ok |
| army metal standing far from every building of our side | 0.03 | 0.05 | - | ok |
| army metal standing in the middle of the map | 0.17 | 0.41 | - | ok |
| minute the army first reached the enemy start nearest its own | 15.27 | 3.25 | - | FAIL (worse than release, 100% of resamples) |
| share of army metal lost to enemy towers by minute 20 | 0.31 | 0.35 | - | ok |
| army idle in our base while their army is in it | 0.20 | 0.53 | - | ok |
| planner offers of buildings we cannot build | 0.12 | 0.00 | 0.00 | ok, short of aim |
| -advanced share of gun metal after T2 | - | - | - | n/a |
| -scouts and radar planes built /10min | -31.10 | -31.00 | - | ok |
| -army share in attack groups, min 10-20 | 0.13 | 0.19 | - | worse, within noise (74% of resamples) |
| -fighters guarding per bomber sortie | -0.56 | 0.00 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 11.38 | 9.00 | - | FAIL (worse than release, 100% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 110.58 | 81.05 | - | FAIL (worse than release, 100% of resamples) |
| basic extractors standing at minute 4 (neg) | -3.62 | -5.62 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2300.00 | -2705.00 | - | worse, within noise (79% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -10.90 | -12.06 | - | worse, within noise (50% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 11.88 | 7.62 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.13 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.25 | 0.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.12 | 1.62 | - | ok |
| gantry metal in units under 30 s of income | 0.67 | - | - | n/a |
| ground army metal from advanced labs after the gantry | - | - | - | n/a |
| plant copies beyond one of each kind at the end, with a gantry | 0.00 | 0.00 | - | ok |
| seats with no gantry unit in a 30+ minute game | - | - | 0.00 | n/a |
| gantry metal short of the opponent's (share) | - | 1.00 | - | n/a |
| basic generators and converters standing 10+ min after the first fusion | - | 7.00 | - | n/a |
| enemy metal killed by missile silos (share) | 0.00 | 0.00 | - | ok |
| opposing gantry metal per heavy gun standing at the end | - | 920.00 | - | n/a |
| defence under half its target while buildings die | 0.29 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| old generators beside a fusion | 21.00 | 5.97 | 0.00 | FAIL (worse than release, 100% of resamples) |
| nano turrets idle, minute 15 on | 0.00 | 0.25 | 0.00 | ok |
| silos standing apart | - | - | 0.00 | n/a |
| energy bank full, metal short | 0.76 | 0.46 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.67 | 0.61 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| bombers parked | - | - | 0.00 | n/a |
| scouts all lost | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.17 | 7.80 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.00 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.72 | 0.76 | - | ok |
| air kills worth less than the plane | 1.00 | 0.57 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -2.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.50 | 0.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.13 | 0.33 | 0.00 | ok, short of aim |
| ground given up share | 0.11 | 0.11 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| constructors standing, minute 20 on | 14.46 | 29.25 | 10.00 | ok, short of aim |
| log peak cons per income | -2.03 | -1.25 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.38 | 0.00 | ok |
| first gantry order minute | 22.00 | 22.00 | - | ok |
| ground cleared then not built on | 0.12 | 0.38 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.85 | 0.66 | - | ok |
| army share (neg) | 0.43 | 0.36 | - | ok |
| share of the game stalled on energy | 0.54 | 0.47 | - | worse, within noise (72% of resamples) |
| share of the first 4 minutes stalled on energy | 0.05 | 0.12 | - | ok |
| share of the game stalled on metal | 0.38 | 0.37 | - | ok |
| -log income at 20 | -4.38 | -4.79 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.00 | 1.00 | 0.00 | ok |
| armed aircraft held at home, longest min | - | 0.83 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.25 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.88 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.78 | 58.01 | - | ok |
| same costly building started again unpaid /10min | 1.69 | 1.59 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.49 | 0.50 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.49 | 0.50 | - | ok |
| enemy buildings on our half, min 5-20 | 1.16 | 0.42 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.81 | -8.22 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.24 | 0.21 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1272.73 | 1132.58 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 278.55 | 23.75 | - | FAIL (worse than release, 100% of resamples) |
| gun metal with no construction turret in reach, min 10-20 | 0.78 | 0.78 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (42)** over 2 games (8 of our seats, 8 release seats); 50 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
