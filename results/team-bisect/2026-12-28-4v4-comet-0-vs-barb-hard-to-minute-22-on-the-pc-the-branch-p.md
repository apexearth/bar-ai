<!-- meta {"date": "2026-12-28", "topic": "team-bisect", "title": "4v4 Comet +0 vs BARb hard to minute 22 on the PC: the branch, planner off, army post off, unit worth 1, and v0.5.29", "games": 20, "W": 0, "L": 1, "w": 3, "l": 16, "inc20": 0.47, "verdict": "Planner off is worse (income at minute 22 ours/theirs 15/321, 195/176, 21/240, one seat set dead; finished lost/killed 143k/58k over four) than planner on (e 373/740 summed, 129k/85k; w 457/802, 127k/88k). v0.5.29: 463/618, 100k/69k. Army post off: flat. Unit worth 1: flat here and not repeated on the Mac. Four games an arm does not split e, w and a; the Mac 16-game calibration decides."} -->
# 4v4 Comet +0 vs BARb hard to minute 22 on the PC: the branch, planner off, army post off, unit worth 1, and v0.5.29

- **Date:** 2026-12-28
- **Topic:** team-bisect
- **Purpose:** Find whether the gap to v0.5.29 against BARb hard is the planner's or the rest of the branch's. Arms, four seeds each: e = 9ecf9100; n = the same with apex_planner=0; a = a temporary edit skipping the middle-line army post (not kept); w = ebd2c04a (unit worth back to 1); r = v0.5.29.
- **Result:** 20 games: won 0, lost 1, timeouts ahead 3, behind 16; income at 20 min x0.47 ours/theirs
- **Verdict:** Planner off is worse (income at minute 22 ours/theirs 15/321, 195/176, 21/240, one seat set dead; finished lost/killed 143k/58k over four) than planner on (e 373/740 summed, 129k/85k; w 457/802, 127k/88k). v0.5.29: 463/618, 100k/69k. Army post off: flat. Unit worth 1: flat here and not repeated on the Mac. Four games an arm does not split e, w and a; the Mac 16-game calibration decides.
- **Game build tested:** test-32305-b6ea122 (20 games) | **his lobby's build:** test-32368-452d1d6
- **Ours:** Apex-v0.5.29-standard, Apexunlock-lane-unlock-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apex-v0.5.29-standard = `fdba23af41` (4 games); Apexunlock-lane-unlock-standard = `22b32bdf7d+6a2fedbc26b6` (4 games); Apexunlock-lane-unlock-standard = `3bba1e4915+11e42b2cde16` (8 games); Apexunlock-lane-unlock-standard = `ebd2c04aaa+d082c4793cdf` (4 games); BARb-stable-hard = `?` (20 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada/Cortex; **bonus:** 0; **time cap:** 22 min
- **Runs:** matches/eco/comet-4v4-a1, matches/eco/comet-4v4-a2, matches/eco/comet-4v4-a3, matches/eco/comet-4v4-a4, matches/eco/comet-4v4-e1, matches/eco/comet-4v4-e2, matches/eco/comet-4v4-e3, matches/eco/comet-4v4-e4, matches/eco/comet-4v4-n1, matches/eco/comet-4v4-n2, matches/eco/comet-4v4-n3, matches/eco/comet-4v4-n4, matches/eco/comet-4v4-r1, matches/eco/comet-4v4-r2, matches/eco/comet-4v4-r3, matches/eco/comet-4v4-r4, matches/eco/comet-4v4-w1, matches/eco/comet-4v4-w2, matches/eco/comet-4v4-w3, matches/eco/comet-4v4-w4
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --handicap 0 --seed 1 --minutes 22 --modoption dev_stats=1 --ai-option apex_verbose=1 --ai-option learned_army=0 --ai-option lanes=0 --out matches/eco/comet-4v4-e1 --write-dir matches/_engine-unlock`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada/Cortex | 1 | 0 | l | 22.0 | x0.27 | 3bba1e4915+11e42b2cde16, ? | `matches/eco/comet-4v4-e1` |
| 1 | Comet Catcher Remake 1.8 | Armada/Cortex | 2 | 0 | w | 22.0 | x0.84 | 3bba1e4915+11e42b2cde16, ? | `matches/eco/comet-4v4-e2` |
| 2 | Comet Catcher Remake 1.8 | Armada/Cortex | 3 | 0 | l | 22.0 | x0.32 | 3bba1e4915+11e42b2cde16, ? | `matches/eco/comet-4v4-e3` |
| 3 | Comet Catcher Remake 1.8 | Armada/Cortex | 4 | 0 | l | 22.0 | x1.47 | 3bba1e4915+11e42b2cde16, ? | `matches/eco/comet-4v4-e4` |
| 4 | Comet Catcher Remake 1.8 | Armada/Cortex | 1 | 0 | l | 22.0 | x0.13 | 3bba1e4915+11e42b2cde16, ? | `matches/eco/comet-4v4-n1` |
| 5 | Comet Catcher Remake 1.8 | Armada/Cortex | 2 | 0 | w | 22.0 | x0.95 | 3bba1e4915+11e42b2cde16, ? | `matches/eco/comet-4v4-n2` |
| 6 | Comet Catcher Remake 1.8 | Armada/Cortex | 3 | 0 | l | 22.0 | x0.17 | 3bba1e4915+11e42b2cde16, ? | `matches/eco/comet-4v4-n3` |
| 7 | Comet Catcher Remake 1.8 | Armada/Cortex | 4 | 0 | L | 18.93 | - | 3bba1e4915+11e42b2cde16, ? | `matches/eco/comet-4v4-n4` |
| 8 | Comet Catcher Remake 1.8 | Armada/Cortex | 1 | 0 | l | 22.0 | x0.28 | 22b32bdf7d+6a2fedbc26b6, ? | `matches/eco/comet-4v4-a1` |
| 9 | Comet Catcher Remake 1.8 | Armada/Cortex | 2 | 0 | l | 22.0 | x0.50 | 22b32bdf7d+6a2fedbc26b6, ? | `matches/eco/comet-4v4-a2` |
| 10 | Comet Catcher Remake 1.8 | Armada/Cortex | 3 | 0 | l | 22.0 | x0.25 | 22b32bdf7d+6a2fedbc26b6, ? | `matches/eco/comet-4v4-a3` |
| 11 | Comet Catcher Remake 1.8 | Armada/Cortex | 4 | 0 | l | 22.0 | x0.41 | 22b32bdf7d+6a2fedbc26b6, ? | `matches/eco/comet-4v4-a4` |
| 12 | Comet Catcher Remake 1.8 | Armada/Cortex | 1 | 0 | l | 22.0 | x0.60 | ?, ebd2c04aaa+d082c4793cdf | `matches/eco/comet-4v4-w1` |
| 13 | Comet Catcher Remake 1.8 | Armada/Cortex | 2 | 0 | l | 22.0 | x0.30 | ?, ebd2c04aaa+d082c4793cdf | `matches/eco/comet-4v4-w2` |
| 14 | Comet Catcher Remake 1.8 | Armada/Cortex | 3 | 0 | l | 22.0 | x0.55 | ?, ebd2c04aaa+d082c4793cdf | `matches/eco/comet-4v4-w3` |
| 15 | Comet Catcher Remake 1.8 | Armada/Cortex | 4 | 0 | l | 22.0 | x0.66 | ?, ebd2c04aaa+d082c4793cdf | `matches/eco/comet-4v4-w4` |
| 16 | Comet Catcher Remake 1.8 | Armada/Cortex | 1 | 0 | l | 22.0 | x1.06 | ?, fdba23af41 | `matches/eco/comet-4v4-r1` |
| 17 | Comet Catcher Remake 1.8 | Armada/Cortex | 2 | 0 | l | 22.0 | x0.31 | ?, fdba23af41 | `matches/eco/comet-4v4-r2` |
| 18 | Comet Catcher Remake 1.8 | Armada/Cortex | 3 | 0 | w | 22.0 | x1.27 | ?, fdba23af41 | `matches/eco/comet-4v4-r3` |
| 19 | Comet Catcher Remake 1.8 | Armada/Cortex | 4 | 0 | l | 22.0 | x0.58 | ?, fdba23af41 | `matches/eco/comet-4v4-r4` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.72 | 3.86 | - | ok |
| t2->4th moho (min) | 5.16 | 4.16 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.67 | 0.59 | 0.00 | ok, short of aim |
| -income at T2 start | -21.73 | -29.54 | - | FAIL (worse than release, 92% of resamples) |
| adv plant frame x | 0.96 | 1.07 | 1.50 | ok |
| near-done /10k built | 0.12 | 0.01 | 0.00 | worse, within noise (53% of resamples) |
| t2 cons given early | 0.25 | 0.00 | 0.00 | ok, short of aim |
| supers before 4 moho | 0.00 | 0.02 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.03 | 0.00 | ok |
| base lost /covered min | 28.25 | 28.33 | 0.00 | ok, short of aim |
| oldest plant order min | 2.29 | 2.30 | - | ok |
| no t2 by minute 20 | 0.75 | 0.39 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 1.03 | 0.19 | 0.00 | ok, short of aim |
| com minutes on their half | 1.44 | 0.23 | - | FAIL (worse than release, 96% of resamples) |
| com lost on their half | 0.02 | 0.00 | 0.00 | ok, short of aim |
| commander lost anywhere | 0.16 | 0.02 | 0.00 | FAIL (worse than release, 92% of resamples) |
| commander about-turns, minutes 0-10 | 5.91 | 4.15 | - | FAIL (worse than release, 98% of resamples) |
| -commander forward share, min 4-10 | 0.10 | 0.11 | - | ok |
| minute the commander first stood a quarter of the way out | 8.54 | 6.92 | - | FAIL (worse than release, 95% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 4.75 | 3.75 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 464.62 | 499.41 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.20 | 0.45 | - | ok |
| seconds the start stood with no gun after the commander left | 24.52 | 311.14 | - | ok |
| their gun-minutes on our ground by 20 | 74.00 | 17.83 | - | FAIL (worse than release, 100% of resamples) |
| their extractors on our ground at minute 10 | 1.31 | 0.50 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 6.00 | - | - | n/a |
| mex lost to ticks by 10 min | 0.08 | 0.25 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.27 | 0.19 | - | ok |
| outlying extractors with no turret | 0.41 | 0.24 | 0.00 | FAIL (worse than release, 96% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 309.46 | 334.82 | - | ok |
| second advanced plant framed before the first stood | 0.04 | 0.00 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.94 | 0.45 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns at home by minute 5 | 1.64 | 1.23 | - | ok |
| metal in ground guns at home by minute 5 | 162.42 | 116.25 | - | ok |
| radars and ground guns standing by minute 2 | 0.91 | 0.42 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -102.19 | -396.93 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 7.77 | 7.81 | 0.00 | ok, short of aim |
| share of metal in plants by minute 10 | 0.11 | 0.08 | - | ok |
| kinds of plant built by minute 10 | 1.41 | 1.08 | - | ok |
| share of metal in build power by minute 20 | 0.23 | 0.17 | - | FAIL (worse than release, 93% of resamples) |
| no anti-nuke built by minute 25 | - | - | - | n/a |
| advanced solar and nano metal started by minute 5 | 23.44 | 18.02 | - | ok |
| extractors short of the opponent at minute 5 | 1.94 | 0.99 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.73 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 12.75 | 9.21 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.31 | 0.21 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.00 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -0.64 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.73 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.47 | 0.10 | - | ok |
| nano turrets started beside two open nano frames | 0.36 | 0.05 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 1.66 | 0.21 | - | FAIL (worse than release, 96% of resamples) |
| basic plants framed by minute 6 | 1.11 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| seats whose first plant is a hover platform | 0.00 | 0.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.59 | 0.24 | 0.00 | FAIL (worse than release, 99% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| buildings reclaimed and started again within 5 minutes | 12.97 | 0.54 | - | FAIL (worse than release, 100% of resamples) |
| basic ground constructors at minute 20 beside 5+ advanced air ones | - | 0.00 | - | n/a |
| basic solars started after our first fusion | 0.40 | 0.50 | - | ok |
| metal overflowed by minute 20, share of metal made | 0.00 | 0.00 | - | ok |
| hands sent to a build that ended before they arrived, share | 0.10 | - | - | n/a |
| first two advanced plants started within two minutes | - | - | - | n/a |
| constructor metal the enemy killed on their half by minute 20 | 160.86 | 82.24 | - | worse, within noise (76% of resamples) |
| constructors and resurrection bots lost by minute 20, share of those made | 0.69 | 0.32 | - | FAIL (worse than release, 100% of resamples) |
| resurrection bots lost by minute 20, share of those made | 0.78 | 0.57 | - | FAIL (worse than release, 96% of resamples) |
| resurrection bots, share of plant metal by minute 20 | 0.10 | 0.06 | - | worse, within noise (88% of resamples) |
| constructors owed an escort that hold one (neg) | -0.40 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.05 | 0.33 | 0.00 | FAIL (worse than release, 96% of resamples) |
| seconds a fusion takes to build | 260.40 | 174.50 | - | FAIL (worse than release, 98% of resamples) |
| economy metal with no gun reaching it | 0.20 | 0.10 | - | ok |
| gun metal guarding less than its cost | 0.33 | 0.51 | - | ok |
| raider repeat kills /10min | 4.85 | 1.34 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -3.16 | -8.12 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.46 | 1.27 | - | ok |
| lost per killed | 3.01 | 1.19 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.31 | -0.11 | - | ok |
| bare-hands minutes | 0.94 | 0.17 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -2.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.06 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.71 | 0.53 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.21 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.11 | 1.51 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.68 | 2.00 | 0.00 | worse, within noise (64% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.57 | 0.51 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.44 | 0.26 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 2.61 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.81 | 0.54 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.31 | 0.13 | 0.00 | FAIL (worse than release, 98% of resamples) |
| half-built frames left with nobody building | 0.25 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.06 | 0.01 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 3.10 | 3.67 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.36 | 0.03 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.02 | 0.20 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.58 | 0.37 | 0.00 | FAIL (worse than release, 92% of resamples) |
| minutes until a lost extractor spot is retaken | 5.28 | 3.84 | - | FAIL (worse than release, 94% of resamples) |
| advanced constructor elections to repair or reclaim | 0.43 | 0.18 | - | worse, within noise (81% of resamples) |
| buildings killed unanswered | 0.14 | 0.16 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.10 | 0.17 | 0.00 | ok, short of aim |
| army off the line | 0.19 | 0.16 | - | ok |
| army metal standing far from every building of our side | 0.06 | 0.11 | - | ok |
| army metal standing in the middle of the map | 0.10 | 0.19 | - | ok |
| minute the army first reached the enemy start nearest its own | 6.44 | 5.67 | - | ok |
| share of army metal lost to enemy towers by minute 20 | 0.17 | 0.26 | - | ok |
| army idle in our base while their army is in it | 0.22 | 0.20 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.23 | 0.24 | - | ok |
| -scouts and radar planes built /10min | -3.58 | -2.16 | - | ok |
| -army share in attack groups, min 10-20 | 0.01 | 0.02 | - | ok |
| -fighters guarding per bomber sortie | -0.15 | -0.33 | - | ok |
| minutes without a land lab | 1.36 | 1.77 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 6.92 | 9.63 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 99.31 | 116.16 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.61 | -3.81 | - | ok |
| army when the advanced lab starts (neg) | -1355.00 | -1860.00 | - | worse, within noise (77% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -11.67 | -13.66 | - | FAIL (worse than release, 93% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 6.91 | 4.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.16 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.02 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.13 | 1.00 | - | ok |
| gantry metal in units under 30 s of income | - | - | - | n/a |
| ground army metal from advanced labs after the gantry | - | - | - | n/a |
| plant copies beyond one of each kind at the end, with a gantry | - | 0.00 | - | n/a |
| seats with no gantry unit in a 30+ minute game | - | - | 0.00 | n/a |
| gantry metal short of the opponent's (share) | - | - | - | n/a |
| basic generators and converters standing 10+ min after the first fusion | - | - | - | n/a |
| enemy metal killed by missile silos (share) | 0.00 | 0.00 | - | ok |
| opposing gantry metal per heavy gun standing at the end | - | - | - | n/a |
| defence under half its target while buildings die | 0.31 | 0.24 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.66 | 0.96 | 0.00 | ok, short of aim |
| old generators beside a fusion | 3.00 | 8.67 | 0.00 | ok, short of aim |
| nano turrets idle, minute 15 on | 0.51 | - | 0.00 | n/a |
| silos standing apart | - | - | 0.00 | n/a |
| energy bank full, metal short | 0.32 | 0.30 | 0.00 | ok, short of aim |
| minutes without a converter | 0.88 | 0.68 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.54 | 0.60 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.39 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.86 | 0.68 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.67 | 0.86 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.20 | 0.22 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.10 | 0.12 | 0.00 | ok, short of aim |
| ground given up share | 0.08 | 0.06 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| constructors standing, minute 20 on | 8.52 | 13.49 | 10.00 | ok |
| log peak cons per income | -0.84 | -1.04 | - | FAIL (worse than release, 95% of resamples) |
| advanced lab copies before the gantry | 0.06 | 0.00 | 0.00 | ok, short of aim |
| first gantry order minute | 20.00 | 20.00 | - | ok |
| ground cleared then not built on | 0.28 | 0.00 | 0.00 | worse, within noise (63% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.74 | 0.74 | - | ok |
| army share (neg) | 0.53 | 0.43 | - | ok |
| share of the game stalled on energy | 0.48 | 0.49 | - | ok |
| share of the first 4 minutes stalled on energy | 0.29 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.40 | 0.44 | - | ok |
| -log income at 20 | -2.67 | -3.74 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | 0.06 | 0.00 | ok |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.19 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.03 | 0.04 | - | ok |
| air plant before min 8, no enemy air seen | 0.03 | 0.03 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 1.05 | 1.31 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 6.16 | 5.07 | - | ok |
| same costly building started again unpaid /10min | 0.45 | 1.28 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.45 | 0.52 | - | FAIL (worse than release, 98% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.45 | 0.52 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 2.89 | 0.52 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their basic towers killed /10min (neg) | -1.05 | -4.49 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.26 | 0.34 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 382.50 | 446.25 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.02 | 0.00 | 0.00 | ok, short of aim |
| gun metal lost to longer-ranged killers /10min | 80.04 | 40.31 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.64 | 0.77 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (46)** over 20 games (64 of our seats, 96 release seats); 55 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
