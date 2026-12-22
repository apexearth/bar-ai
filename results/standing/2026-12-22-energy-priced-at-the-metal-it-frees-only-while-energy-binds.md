<!-- meta {"date": "2026-12-22", "topic": "standing", "title": "Energy priced at the metal it frees only while energy binds", "games": 2, "W": 0, "L": 0, "w": 2, "l": 0, "inc20": 1.14, "verdict": "vs v0.5.28: income m8 135/142, m12 192/245, m14 220/235 (before 115/146, 146/290, 133/266); energy m14 4,535/7,349 (before 3,263/7,821); extractors m14 53/63. Still 35 plain solars to 12 advanced in m8-14 (it 11/21). vs BARb hard: extractors m4 22/19, m14 58/46; income m4 81/74, m8 109/129, m14 182/179. Energy price 0.014 in 94% of mid-game samples, 0.093 in 6%."} -->
# Energy priced at the metal it frees only while energy binds

- **Date:** 2026-12-22
- **Topic:** standing
- **Purpose:** Income stalled after minute 10 vs v0.5.28: half its energy, plain solars by the fifty to its advanced solars
- **Result:** 2 games: won 0, lost 0, timeouts ahead 2, behind 0; income at 20 min x1.14 ours/theirs
- **Verdict:** vs v0.5.28: income m8 135/142, m12 192/245, m14 220/235 (before 115/146, 146/290, 133/266); energy m14 4,535/7,349 (before 3,263/7,821); extractors m14 53/63. Still 35 plain solars to 12 advanced in m8-14 (it 11/21). vs BARb hard: extractors m4 22/19, m14 58/46; income m4 81/74, m8 109/129, m14 182/179. Energy price 0.014 in 94% of mid-game samples, 0.093 in 6%.
- **Game build tested:** test-32305-b6ea122 (2 games) | **his lobby's build:** test-32305-b6ea122
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (1 games); Apexgant-lane-gant-standard = `4a31d60f64+e66808ba634a` (2 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 15 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 15 --speed 20 --write-dir matches/_engine-gant-a`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 15.0 | x1.10 | 4a31d60f64+e66808ba634a, ? | `matches/20261222-041648-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 15.0 | x1.18 | 3808f5663a+9d4856ba76ea, 4a31d60f64+e66808ba634a | `matches/20261222-041708-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.42 | 3.23 | - | ok |
| t2->4th moho (min) | 3.52 | 3.99 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.21 | 0.00 | n/a |
| -income at T2 start | -32.66 | -32.66 | - | ok |
| adv plant frame x | - | 1.02 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.20 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.20 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 63.33 | 10.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.20 | 1.93 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.88 | 0.31 | - | worse, within noise (76% of resamples) |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.12 | 0.00 | 0.00 | worse, within noise (72% of resamples) |
| commander about-turns, minutes 0-10 | 7.00 | 4.25 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.10 | 0.14 | - | ok |
| minute the commander first stood a quarter of the way out | 7.33 | 6.10 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 6.75 | 8.25 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 594.84 | 599.77 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.50 | 0.62 | - | ok |
| seconds the start stood with no gun after the commander left | 0.00 | 178.57 | - | ok |
| their gun-minutes on our ground by 20 | 5.00 | 4.00 | - | ok |
| their extractors on our ground at minute 10 | 1.00 | 1.50 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 10.12 | - | - | n/a |
| mex lost to ticks by 10 min | 0.12 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.16 | 0.15 | - | ok |
| outlying extractors with no turret | 0.44 | 0.23 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 115.05 | 480.12 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 1.00 | 0.75 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 4.25 | 3.75 | - | ok |
| metal in ground guns at home by minute 5 | 620.00 | 451.88 | - | worse, within noise (73% of resamples) |
| radars and ground guns standing by minute 2 | 1.50 | 1.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -255.00 | -400.00 | - | worse, within noise (75% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.25 | 4.00 | 0.00 | worse, within noise (67% of resamples) |
| advanced solar and nano metal started by minute 5 | 402.50 | 386.25 | - | ok |
| extractors short of the opponent at minute 5 | 1.50 | 0.88 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 2.12 | 0.75 | - | worse, within noise (80% of resamples) |
| walkers called back before reaching their site by minute 15 | 14.75 | 39.12 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.50 | 0.38 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.36 | 0.57 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 1.38 | 0.25 | - | worse, within noise (74% of resamples) |
| nano turrets started beside two open nano frames | 1.12 | 1.38 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.79 | 3.26 | - | ok |
| basic plants framed by minute 6 | 1.12 | 0.50 | - | worse, within noise (77% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.17 | 0.02 | 0.00 | worse, within noise (68% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 45.00 | 150.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.71 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | 67.50 | 175.00 | - | ok |
| economy metal with no gun reaching it | 0.04 | 0.07 | - | ok |
| gun metal guarding less than its cost | 0.12 | 0.47 | - | ok |
| raider repeat kills /10min | 2.32 | 1.52 | 0.00 | worse, within noise (74% of resamples) |
| their mex killed /10min (neg) | -5.89 | -6.88 | - | ok |
| their army / ours, 8-12 min | 1.42 | 1.40 | - | ok |
| lost per killed | 2.74 | 0.87 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.49 | -0.22 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -1.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.55 | 0.55 | - | ok |
| army joins fights late | 0.28 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.55 | 8.48 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.47 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.69 | 0.86 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.71 | 0.09 | 0.00 | worse, within noise (73% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.18 | 0.45 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.77 | 0.49 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.20 | 0.19 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.25 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.01 | 0.10 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.25 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.12 | 0.12 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.25 | - | worse, within noise (78% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.67 | 0.21 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.08 | 2.64 | - | ok |
| advanced constructor elections to repair or reclaim | 0.79 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.04 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.07 | 0.21 | - | ok |
| army metal standing far from every building of our side | 0.09 | 0.07 | - | ok |
| army metal standing in the middle of the map | 0.10 | 0.21 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.62 | 3.88 | - | ok |
| army idle in our base while their army is in it | 0.15 | 0.25 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.00 | - | ok |
| -scouts and radar planes built /10min | -0.27 | -0.71 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | 0.29 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | -0.43 | - | - | n/a |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 14.38 | 11.00 | - | FAIL (worse than release, 100% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 71.26 | 97.67 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.50 | -5.00 | - | ok |
| army when the advanced lab starts (neg) | -950.00 | -1150.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.35 | -9.31 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 3.12 | 2.38 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.12 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.14 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.29 | 0.18 | 0.00 | worse, within noise (70% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.75 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 28.08 | 6.63 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.84 | 0.80 | - | ok |
| air kills worth less than the plane | - | 0.96 | - | n/a |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.10 | 0.50 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.29 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.04 | 0.02 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.97 | -0.86 | - | ok |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.38 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.49 | - | ok |
| army share (neg) | 0.41 | 0.39 | - | ok |
| share of the game stalled on energy | 0.65 | 0.47 | - | worse, within noise (74% of resamples) |
| share of the first 4 minutes stalled on energy | 0.08 | 0.16 | - | ok |
| share of the game stalled on metal | 0.62 | 0.35 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.12 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.75 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 15.19 | - | ok |
| same costly building started again unpaid /10min | 0.98 | 1.43 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.49 | 0.50 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.49 | 0.50 | - | ok |
| enemy buildings on our half, min 5-20 | 0.94 | 0.14 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.77 | -2.41 | - | ok |
| largest unit type, share of army metal | 0.36 | 0.37 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 614.29 | 357.14 | 0.00 | worse, within noise (77% of resamples) |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 100.45 | 81.70 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.51 | 0.71 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (16)** over 2 games (8 of our seats, 8 release seats); 33 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
