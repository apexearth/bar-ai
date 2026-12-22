<!-- meta {"date": "2026-12-22", "topic": "standing", "title": "First-lab diagnostics, 2-3 min games (bank in target, ground target, ladder traces)", "games": 7, "W": 0, "L": 0, "w": 1, "l": 6, "inc20": 0.87, "verdict": "Bank in target: target 12->16 m/s, lab still 0.4-0.9 min. Ground target: did not bind (7-48 m/s of open ground per seat). Ladder trace: lab path fed constructors the whole metal flow, extractors after it 100-190 s each; planner snapshot read 0.5 m/s at 15 s against 2.0 live. Fixed both; 2 of 4 labs at 0.3 min."} -->
# First-lab diagnostics, 2-3 min games (bank in target, ground target, ladder traces)

- **Date:** 2026-12-22
- **Topic:** standing
- **Purpose:** Find why the lab lost to the commander's extractors
- **Result:** 7 games: won 0, lost 0, timeouts ahead 1, behind 6; income at 20 min x0.87 ours/theirs
- **Verdict:** Bank in target: target 12->16 m/s, lab still 0.4-0.9 min. Ground target: did not bind (7-48 m/s of open ground per seat). Ladder trace: lab path fed constructors the whole metal flow, extractors after it 100-190 s each; planner snapshot read 0.5 m/s at 15 s against 2.0 live. Fixed both; 2 of 4 labs at 0.3 min.
- **Game build tested:** test-32305-b6ea122 (7 games) | **his lobby's build:** test-32305-b6ea122
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexgant-lane-gant-standard = `312125b1f0+147e770f3a78` (1 games); Apexgant-lane-gant-standard = `312125b1f0+2422b57d778a` (1 games); Apexgant-lane-gant-standard = `312125b1f0+29a014eb5dc9` (1 games); Apexgant-lane-gant-standard = `312125b1f0+558b66e22e64` (1 games); Apexgant-lane-gant-standard = `312125b1f0+b2d858e4ae80` (1 games); Apexgant-lane-gant-standard = `312125b1f0+e8c5c9e581f6` (1 games); Apexgant-lane-gant-standard = `312125b1f0+fd79206a79c1` (1 games); BARb-stable-hard = `?` (7 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 2, 3 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 3 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 3.0 | x0.74 | 312125b1f0+147e770f3a78, ? | `matches/20261222-034221-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 3.0 | x0.80 | 312125b1f0+29a014eb5dc9, ? | `matches/20261222-034736-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 3.0 | x1.00 | 312125b1f0+558b66e22e64, ? | `matches/20261222-034943-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 2.0 | x0.72 | 312125b1f0+e8c5c9e581f6, ? | `matches/20261222-035144-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 2.0 | x0.93 | 312125b1f0+b2d858e4ae80, ? | `matches/20261222-035423-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 5 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 2.0 | x0.93 | 312125b1f0+2422b57d778a, ? | `matches/20261222-035643-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 6 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 2.0 | x1.00 | 312125b1f0+fd79206a79c1, ? | `matches/20261222-035917-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | - | - | - | n/a |
| t2->4th moho (min) | - | - | 3.00 | n/a |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | - | - | - | n/a |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | - | - | 0.00 | n/a |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | - | - | 0.00 | n/a |
| lone t2 con minutes | - | - | 0.00 | n/a |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 0.52 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 1.88 | 0.67 | - | worse, within noise (73% of resamples) |
| -commander forward share, min 4-10 | - | - | - | n/a |
| minute the commander first stood a quarter of the way out | 9.32 | 8.10 | - | worse, within noise (62% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 2.62 | - | - | n/a |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 260.13 | 450.21 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.08 | 0.25 | - | ok |
| seconds the start stood with no gun after the commander left | 156.22 | 473.75 | - | ok |
| their gun-minutes on our ground by 20 | 0.00 | 0.00 | - | ok |
| their extractors on our ground at minute 10 | 0.00 | 0.00 | 0.00 | ok |
| constructor trips over a minute, min 0-10 | 0.06 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | - | - | - | n/a |
| outlying extractors with no turret | - | - | 0.00 | n/a |
| metal spilled from a full bank | 0.01 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | - | - | - | n/a |
| second advanced plant framed before the first stood | - | - | 0.00 | n/a |
| no anti-air standing when enemy air came | - | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.92 | 0.08 | - | ok |
| metal in ground guns at home by minute 5 | 82.50 | 7.50 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 1.31 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -12.50 | -16.67 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | - | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 43.12 | 0.00 | - | ok |
| extractors short of the opponent at minute 5 | 0.83 | 0.83 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 0.75 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 0.12 | 0.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.75 | 0.00 | - | worse, within noise (85% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.01 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.00 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 0.00 | 0.00 | - | ok |
| basic plants framed by minute 6 | 1.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | - | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.38 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | - | - | - | n/a |
| gun metal guarding less than its cost | - | - | - | n/a |
| raider repeat kills /10min | - | - | 0.00 | n/a |
| their mex killed /10min (neg) | - | - | - | n/a |
| their army / ours, 8-12 min | - | - | - | n/a |
| lost per killed | 0.00 | 0.00 | - | ok |
| reclaimed / killed (neg) | - | - | - | n/a |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | - | - | 0.00 | n/a |
| army lost outgunned | 0.33 | 1.00 | - | ok |
| army joins fights late | 0.20 | 0.07 | - | worse, within noise (88% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | - | - | - | n/a |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | - | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.94 | 0.42 | 0.00 | worse, within noise (68% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.00 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.57 | 0.68 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.34 | 0.17 | 0.00 | worse, within noise (76% of resamples) |
| half-built frames left with nobody building | 0.00 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | - | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.00 | 0.00 | 0.00 | ok |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | - | - | - | n/a |
| basic share of solar-type generator starts, minutes 8-20 | - | - | 0.00 | n/a |
| minutes until a lost extractor spot is retaken | - | - | - | n/a |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | - | - | 0.00 | n/a |
| costly building metal lost with the army away | - | - | 0.00 | n/a |
| army off the line | - | - | - | n/a |
| army metal standing far from every building of our side | - | - | - | n/a |
| army metal standing in the middle of the map | - | - | - | n/a |
| minute the army first reached the enemy start nearest its own | 2.71 | 2.58 | - | ok |
| army idle in our base while their army is in it | - | - | - | n/a |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | - | - | - | n/a |
| -scouts and radar planes built /10min | - | - | - | n/a |
| -army share in attack groups, min 10-20 | - | - | - | n/a |
| -fighters guarding per bomber sortie | - | - | - | n/a |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 3.38 | 3.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 43.00 | 43.00 | - | ok |
| basic extractors standing at minute 4 (neg) | - | - | - | n/a |
| army when the advanced lab starts (neg) | - | - | - | n/a |
| advanced lab start minute, non-economy seats (neg) | - | - | - | n/a |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 0.67 | 0.14 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.08 | 0.02 | 0.00 | FAIL (worse than release, 93% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | - | - | - | n/a |
| defence under half its target while buildings die | - | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | - | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | - | - | 0.00 | n/a |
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
| air metal lost, share of air trade | - | - | - | n/a |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | - | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | - | 0.00 | n/a |
| ground given up share | - | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.96 | -1.76 | - | ok |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | - | - | - | n/a |
| army share (neg) | 0.79 | 0.77 | - | ok |
| share of the game stalled on energy | - | - | - | n/a |
| share of the first 4 minutes stalled on energy | - | - | - | n/a |
| share of the game stalled on metal | - | - | - | n/a |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | - | - | 0.00 | n/a |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.00 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | - | - | - | n/a |
| enemy buildings on our half, min 5-20 | - | - | 0.00 | n/a |
| their basic towers killed /10min (neg) | - | - | - | n/a |
| largest unit type, share of army metal | - | - | - | n/a |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | - | - | 0.00 | n/a |
| ground guns placed before the first plant | 0.00 | - | 0.00 | n/a |
| gun metal lost to longer-ranged killers /10min | - | - | - | n/a |
| gun metal with no construction turret in reach, min 10-20 | - | - | - | n/a |
| games won or ahead | 0.71 | 0.50 | - | ok |

Contract: **FAIL (4)** over 7 games (16 of our seats, 12 release seats); 7 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
