<!-- meta {"date": "2026-12-28", "topic": "early-game", "title": "4v4 Comet +0 vs BARb hard, the first eleven minutes: towers before the first raid", "games": 12, "W": 0, "L": 0, "w": 1, "l": 11, "inc20": 0.68, "verdict": "Baseline 3bba1e49 (a1, c1, a3, a4): towers at minute 4 4,2,4,2; finished units lost before minute 10 6.2, 5.6, 7.2, 6.2k for 4.3, 3.0, 2.5, 3.2k killed; income at minute 10 57, 85, 103, 66. Bank counted in the hands a list needs (b1-b4, not kept): towers 5,3,4,2; lost 5.0, 3.7, 6.3, 7.8k; income 63, 82, 66, 59. Unwatched window read at the prior (d1-d4, kept as 9ecf9100): towers 8,9,7,8; lost 3.7, 3.8, 4.3, 3.8k for 4.0, 4.1, 2.5, 5.5k killed; income 82, 61, 61, 93. All stopped at the cap by design; lost and killed are finished units with an enemy attacker, commanders left out, not the gadget's figure (trap S69)."} -->
# 4v4 Comet +0 vs BARb hard, the first eleven minutes: towers before the first raid

- **Date:** 2026-12-28
- **Topic:** early-game
- **Purpose:** Why the planner branch stands 2-5 light towers at minute 4 where v0.5.29 stands 10-19 and trades 1.7 to 1 before minute 10 where it trades even; three arms of four games, seeds 1-4, each stopped at minute 11
- **Result:** 12 games: won 0, lost 0, timeouts ahead 1, behind 11; income at 20 min x0.68 ours/theirs
- **Verdict:** Baseline 3bba1e49 (a1, c1, a3, a4): towers at minute 4 4,2,4,2; finished units lost before minute 10 6.2, 5.6, 7.2, 6.2k for 4.3, 3.0, 2.5, 3.2k killed; income at minute 10 57, 85, 103, 66. Bank counted in the hands a list needs (b1-b4, not kept): towers 5,3,4,2; lost 5.0, 3.7, 6.3, 7.8k; income 63, 82, 66, 59. Unwatched window read at the prior (d1-d4, kept as 9ecf9100): towers 8,9,7,8; lost 3.7, 3.8, 4.3, 3.8k for 4.0, 4.1, 2.5, 5.5k killed; income 82, 61, 61, 93. All stopped at the cap by design; lost and killed are finished units with an enemy attacker, commanders left out, not the gadget's figure (trap S69).
- **Game build tested:** test-32305-b6ea122 (12 games) | **his lobby's build:** test-32368-452d1d6
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexunlock-lane-unlock-standard = `3bba1e4915+11e42b2cde16` (4 games); Apexunlock-lane-unlock-standard = `3bba1e4915+acf8d4421b04` (4 games); Apexunlock-lane-unlock-standard = `f9e72ef18d+9381b90abe53` (4 games); BARb-stable-hard = `?` (12 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada/Cortex; **bonus:** 0; **time cap:** 11 min
- **Runs:** matches/eco/comet-4v4-a1, matches/eco/comet-4v4-a3, matches/eco/comet-4v4-a4, matches/eco/comet-4v4-b1, matches/eco/comet-4v4-b2, matches/eco/comet-4v4-b3, matches/eco/comet-4v4-b4, matches/eco/comet-4v4-c1, matches/eco/comet-4v4-d1, matches/eco/comet-4v4-d2, matches/eco/comet-4v4-d3, matches/eco/comet-4v4-d4
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --handicap 0 --seed 1 --minutes 11 --modoption dev_stats=1 --ai-option apex_verbose=1 --ai-option learned_army=0 --ai-option lanes=0 --out matches/eco/comet-4v4-a1 --write-dir matches/_engine-unlock`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada/Cortex | 1 | 0 | l | 11.0 | x0.49 | ?, f9e72ef18d+9381b90abe53 | `matches/eco/comet-4v4-a1` |
| 1 | Comet Catcher Remake 1.8 | Armada/Cortex | 2 | 0 | l | 11.0 | x0.89 | ?, f9e72ef18d+9381b90abe53 | `matches/eco/comet-4v4-c1` |
| 2 | Comet Catcher Remake 1.8 | Armada/Cortex | 3 | 0 | l | 11.0 | x0.37 | ?, f9e72ef18d+9381b90abe53 | `matches/eco/comet-4v4-a3` |
| 3 | Comet Catcher Remake 1.8 | Armada/Cortex | 4 | 0 | l | 11.0 | x0.55 | ?, f9e72ef18d+9381b90abe53 | `matches/eco/comet-4v4-a4` |
| 4 | Comet Catcher Remake 1.8 | Armada/Cortex | 1 | 0 | l | 11.0 | x0.57 | 3bba1e4915+acf8d4421b04, ? | `matches/eco/comet-4v4-b1` |
| 5 | Comet Catcher Remake 1.8 | Armada/Cortex | 2 | 0 | l | 11.0 | x0.91 | 3bba1e4915+acf8d4421b04, ? | `matches/eco/comet-4v4-b2` |
| 6 | Comet Catcher Remake 1.8 | Armada/Cortex | 3 | 0 | l | 11.0 | x0.54 | 3bba1e4915+acf8d4421b04, ? | `matches/eco/comet-4v4-b3` |
| 7 | Comet Catcher Remake 1.8 | Armada/Cortex | 4 | 0 | l | 11.0 | x0.47 | 3bba1e4915+acf8d4421b04, ? | `matches/eco/comet-4v4-b4` |
| 8 | Comet Catcher Remake 1.8 | Armada/Cortex | 1 | 0 | l | 11.0 | x0.69 | 3bba1e4915+11e42b2cde16, ? | `matches/eco/comet-4v4-d1` |
| 9 | Comet Catcher Remake 1.8 | Armada/Cortex | 2 | 0 | l | 11.0 | x0.97 | 3bba1e4915+11e42b2cde16, ? | `matches/eco/comet-4v4-d2` |
| 10 | Comet Catcher Remake 1.8 | Armada/Cortex | 3 | 0 | l | 11.0 | x0.68 | 3bba1e4915+11e42b2cde16, ? | `matches/eco/comet-4v4-d3` |
| 11 | Comet Catcher Remake 1.8 | Armada/Cortex | 4 | 0 | w | 11.0 | x2.04 | 3bba1e4915+11e42b2cde16, ? | `matches/eco/comet-4v4-d4` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | - | - | - | n/a |
| t2->4th moho (min) | - | - | 3.00 | n/a |
| lab-job leaves/job | 0.83 | - | 0.00 | n/a |
| -income at T2 start | -21.84 | -15.77 | - | ok |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | - | - | 0.00 | n/a |
| lone t2 con minutes | - | - | 0.00 | n/a |
| base lost /covered min | 25.00 | - | 0.00 | n/a |
| oldest plant order min | 1.32 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.21 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.53 | 0.00 | - | worse, within noise (48% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.02 | 0.00 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 5.52 | 3.44 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.10 | 0.09 | - | ok |
| minute the commander first stood a quarter of the way out | 8.09 | 6.46 | - | worse, within noise (86% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 5.60 | - | - | n/a |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 543.61 | 564.43 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.21 | 0.50 | - | worse, within noise (70% of resamples) |
| seconds the start stood with no gun after the commander left | 79.22 | 424.58 | - | ok |
| their gun-minutes on our ground by 20 | 5.83 | 1.67 | - | ok |
| their extractors on our ground at minute 10 | 1.50 | 0.17 | 0.00 | worse, within noise (70% of resamples) |
| constructor trips over a minute, min 0-10 | 6.35 | - | - | n/a |
| mex lost to ticks by 10 min | 0.04 | 0.06 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.37 | 0.23 | - | worse, within noise (86% of resamples) |
| outlying extractors with no turret | 0.50 | 0.30 | 0.00 | FAIL (worse than release, 98% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 295.88 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.92 | 0.80 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.56 | 1.85 | - | ok |
| metal in ground guns at home by minute 5 | 194.79 | 169.06 | - | ok |
| radars and ground guns standing by minute 2 | 0.33 | 0.48 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -149.48 | -517.08 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 7.79 | - | 0.00 | n/a |
| share of metal in plants by minute 10 | 0.12 | 0.08 | - | ok |
| kinds of plant built by minute 10 | 1.62 | 1.25 | - | ok |
| share of metal in build power by minute 20 | - | - | - | n/a |
| no anti-nuke built by minute 25 | - | - | - | n/a |
| advanced solar and nano metal started by minute 5 | 4.79 | 23.96 | - | ok |
| extractors short of the opponent at minute 5 | 1.60 | 1.69 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 3.21 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 2.35 | 0.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.08 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.75 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.27 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 0.43 | 0.00 | - | ok |
| basic plants framed by minute 6 | 1.29 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| seats whose first plant is a hover platform | 0.00 | - | - | n/a |
| minutes with no radar standing (share of 3-25) | 0.79 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| buildings reclaimed and started again within 5 minutes | 4.27 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic ground constructors at minute 20 beside 5+ advanced air ones | - | - | - | n/a |
| basic solars started after our first fusion | - | - | - | n/a |
| metal overflowed by minute 20, share of metal made | 0.00 | 0.00 | - | ok |
| hands sent to a build that ended before they arrived, share | 0.07 | - | - | n/a |
| first two advanced plants started within two minutes | - | - | - | n/a |
| constructor metal the enemy killed on their half by minute 20 | 20.62 | 15.52 | - | ok |
| constructors and resurrection bots lost by minute 20, share of those made | 0.27 | 0.14 | - | worse, within noise (78% of resamples) |
| resurrection bots lost by minute 20, share of those made | 0.28 | 0.17 | - | worse, within noise (52% of resamples) |
| resurrection bots, share of plant metal by minute 20 | 0.11 | 0.07 | - | FAIL (worse than release, 93% of resamples) |
| constructors owed an escort that hold one (neg) | -0.54 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.34 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.46 | 0.38 | - | ok |
| raider repeat kills /10min | 2.85 | 0.96 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -2.60 | -7.38 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.18 | - | - | n/a |
| lost per killed | 1.88 | 0.90 | - | FAIL (worse than release, 98% of resamples) |
| reclaimed / killed (neg) | -0.18 | -0.13 | - | ok |
| bare-hands minutes | 0.25 | 0.08 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.07 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| army lost outgunned | 0.63 | 0.60 | - | ok |
| army joins fights late | 0.21 | 0.23 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 0.60 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.57 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.50 | 0.25 | 0.00 | worse, within noise (59% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.42 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.89 | 0.51 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.33 | 0.18 | 0.00 | FAIL (worse than release, 98% of resamples) |
| half-built frames left with nobody building | 0.23 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | - | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.36 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.25 | 0.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.01 | 0.19 | - | FAIL (worse than release, 96% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.87 | 0.49 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 1.56 | 2.23 | - | ok |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.19 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.09 | 0.00 | ok, short of aim |
| army off the line | 0.15 | 0.14 | - | ok |
| army metal standing far from every building of our side | 0.07 | 0.17 | - | ok |
| army metal standing in the middle of the map | 0.04 | 0.14 | - | ok |
| minute the army first reached the enemy start nearest its own | 4.93 | 5.17 | - | ok |
| share of army metal lost to enemy towers by minute 20 | 0.22 | 0.24 | - | ok |
| army idle in our base while their army is in it | 0.11 | 0.19 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | - | - | n/a |
| -scouts and radar planes built /10min | -0.60 | -0.67 | - | ok |
| -army share in attack groups, min 10-20 | 0.01 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.05 | - | - | n/a |
| minutes without a land lab | 0.24 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 5.46 | 8.85 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 96.54 | 119.83 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.67 | -4.73 | - | ok |
| army when the advanced lab starts (neg) | -590.00 | -150.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.57 | -9.87 | - | FAIL (worse than release, 97% of resamples) |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.75 | 1.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.17 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| defence under half its target while buildings die | 0.23 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.08 | 0.25 | 0.00 | ok, short of aim |
| old generators beside a fusion | - | - | 0.00 | n/a |
| nano turrets idle, minute 15 on | - | - | 0.00 | n/a |
| silos standing apart | - | - | 0.00 | n/a |
| energy bank full, metal short | 0.04 | 0.08 | 0.00 | ok, short of aim |
| minutes without a converter | 0.46 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 10.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.79 | 0.89 | - | ok |
| air kills worth less than the plane | 0.52 | 0.77 | - | ok |
| strike wing size at first contact (neg) | -1.00 | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.17 | 0.36 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.08 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| ground given up share | 0.01 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| constructors standing, minute 20 on | - | - | 10.00 | n/a |
| log peak cons per income | -0.82 | -1.12 | - | FAIL (worse than release, 99% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.06 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | - | 0.70 | - | n/a |
| army share (neg) | 0.58 | 0.54 | - | ok |
| share of the game stalled on energy | 0.34 | 0.38 | - | ok |
| share of the first 4 minutes stalled on energy | 0.33 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.26 | 0.33 | - | ok |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.02 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.21 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.48 | 0.50 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.47 | 0.51 | - | worse, within noise (70% of resamples) |
| enemy buildings on our half, min 5-20 | 0.69 | 0.15 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -0.83 | -2.73 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.26 | 0.36 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 120.00 | 129.00 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | - | 0.00 | n/a |
| gun metal lost to longer-ranged killers /10min | 38.96 | 20.62 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.79 | 0.67 | - | worse, within noise (65% of resamples) |
| games won or ahead | 0.08 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (26)** over 12 games (48 of our seats, 48 release seats); 29 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
