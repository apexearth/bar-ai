<!-- meta {"date": "2026-12-22", "topic": "standing", "title": "Income floored at what standing producers make (reverted)", "games": 4, "W": 0, "L": 0, "w": 0, "l": 4, "inc20": 0.65, "verdict": "Opening became extractor then lab at 0.2-0.4 min, no far solar. But energy ran dry in minutes 1-4 more often (bank under 10% in 3-6 of 32 samples, before 0-2), extractors m4 18/21 and 14/25, income m14 130/241 vs BARb and 130/318 vs v0.5.28 (build e7ad91b9: 144-182/179-183 and 199-220/178-235). BARb built 16 buildings in our bottom third. Reverted."} -->
# Income floored at what standing producers make (reverted)

- **Date:** 2026-12-22
- **Topic:** standing
- **Purpose:** Every seat's first move was a solar 700 out because engine income ramps from 0.4 E/s while the commander makes 30
- **Result:** 4 games: won 0, lost 0, timeouts ahead 0, behind 4; income at 20 min x0.65 ours/theirs
- **Verdict:** Opening became extractor then lab at 0.2-0.4 min, no far solar. But energy ran dry in minutes 1-4 more often (bank under 10% in 3-6 of 32 samples, before 0-2), extractors m4 18/21 and 14/25, income m14 130/241 vs BARb and 130/318 vs v0.5.28 (build e7ad91b9: 144-182/179-183 and 199-220/178-235). BARb built 16 buildings in our bottom third. Reverted.
- **Game build tested:** test-32305-b6ea122 (4 games) | **his lobby's build:** test-32305-b6ea122, test-32317-cc6cdd6
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (1 games); Apexgant-lane-gant-standard = `e7ad91b9bf+5ebd048188b4` (1 games); Apexgant-lane-gant-standard = `e7ad91b9bf+cf80f0046dbb` (3 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 15, 2 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 2 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 2.0 | x1.00 | ?, e7ad91b9bf+5ebd048188b4 | `matches/20261222-044011-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 2.0 | x0.93 | ?, e7ad91b9bf+cf80f0046dbb | `matches/20261222-044231-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.53 | ?, e7ad91b9bf+cf80f0046dbb | `matches/20261222-044329-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.36 | 3808f5663a+9d4856ba76ea, e7ad91b9bf+cf80f0046dbb | `matches/20261222-044349-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.92 | 1.76 | - | ok |
| t2->4th moho (min) | 1.92 | 1.76 | 3.00 | ok |
| lab-job leaves/job | 1.00 | 0.29 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -25.89 | -37.43 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 1.67 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.28 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 58.33 | 0.00 | 0.00 | ok, short of aim |
| oldest plant order min | 1.81 | 1.62 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.15 | 2.19 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 5.60 | 5.12 | - | ok |
| -commander forward share, min 4-10 | 0.11 | 0.17 | - | worse, within noise (65% of resamples) |
| minute the commander first stood a quarter of the way out | 6.92 | 4.69 | - | worse, within noise (70% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 4.20 | 7.75 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 599.03 | 639.90 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.38 | 0.88 | - | worse, within noise (72% of resamples) |
| seconds the start stood with no gun after the commander left | 0.00 | 204.11 | - | ok |
| their gun-minutes on our ground by 20 | 36.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| their extractors on our ground at minute 10 | 2.00 | 0.50 | 0.00 | worse, within noise (74% of resamples) |
| constructor trips over a minute, min 0-10 | 9.60 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.22 | 0.10 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.54 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 141.14 | 427.51 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.88 | 1.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 4.25 | 3.50 | - | ok |
| metal in ground guns at home by minute 5 | 448.12 | 379.38 | - | worse, within noise (60% of resamples) |
| radars and ground guns standing by minute 2 | 0.90 | 0.75 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -203.00 | -439.38 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.88 | 2.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| advanced solar and nano metal started by minute 5 | 276.00 | 403.75 | - | ok |
| extractors short of the opponent at minute 5 | 3.25 | 0.38 | 0.00 | worse, within noise (69% of resamples) |
| extractor trips dropped by minute 5 | 2.00 | 0.38 | - | worse, within noise (77% of resamples) |
| walkers called back before reaching their site by minute 15 | 18.30 | 49.38 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.40 | 0.12 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.28 | 0.48 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.10 | 0.50 | - | ok |
| nano turrets started beside two open nano frames | 0.60 | 2.75 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.80 | 2.46 | - | worse, within noise (79% of resamples) |
| basic plants framed by minute 6 | 1.20 | 0.50 | - | worse, within noise (73% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.35 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 15.00 | 60.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.67 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | 83.00 | 160.00 | - | ok |
| economy metal with no gun reaching it | 0.05 | 0.06 | - | ok |
| gun metal guarding less than its cost | 0.24 | 0.50 | - | ok |
| raider repeat kills /10min | 4.55 | 1.43 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -5.09 | -8.30 | - | worse, within noise (70% of resamples) |
| their army / ours, 8-12 min | 1.71 | 0.90 | - | FAIL (worse than release, 100% of resamples) |
| lost per killed | 2.09 | 0.93 | - | worse, within noise (86% of resamples) |
| reclaimed / killed (neg) | -0.43 | -0.15 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -1.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.03 | 0.00 | worse, within noise (57% of resamples) |
| army lost outgunned | 0.59 | 0.53 | - | worse, within noise (58% of resamples) |
| army joins fights late | 0.23 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 10.89 | 12.14 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.67 | 0.31 | - | FAIL (worse than release, 100% of resamples) |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.43 | 0.27 | 0.00 | FAIL (worse than release, 98% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.50 | 0.27 | 0.00 | worse, within noise (74% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.65 | 0.47 | 0.00 | worse, within noise (74% of resamples) |
| tower frames started and never finished | 0.22 | 0.19 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.10 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | - | 0.00 | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.02 | 0.03 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.75 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.10 | 0.12 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.01 | 0.26 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.57 | 0.20 | 0.00 | worse, within noise (71% of resamples) |
| minutes until a lost extractor spot is retaken | 2.88 | 2.92 | - | ok |
| advanced constructor elections to repair or reclaim | 0.90 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.09 | 0.07 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.21 | 0.18 | - | ok |
| army metal standing far from every building of our side | 0.06 | 0.14 | - | ok |
| army metal standing in the middle of the map | 0.06 | 0.32 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.65 | 3.88 | - | ok |
| army idle in our base while their army is in it | 0.27 | 0.05 | - | worse, within noise (75% of resamples) |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.00 | - | ok |
| -scouts and radar planes built /10min | 0.00 | -0.18 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | 0.00 | 0.00 | - | ok |
| minutes without a land lab | 0.21 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 10.12 | 13.43 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 72.65 | 101.36 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.75 | -5.62 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -560.00 | -1400.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.01 | -10.51 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 2.89 | 2.62 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.09 | 0.04 | 0.00 | worse, within noise (72% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.29 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.32 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.49 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.77 | 22.38 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.87 | 0.42 | - | worse, within noise (60% of resamples) |
| air kills worth less than the plane | 1.00 | 1.00 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.12 | 0.26 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.06 | 0.26 | 0.00 | ok, short of aim |
| ground given up share | 0.07 | 0.02 | 0.00 | worse, within noise (43% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.10 | -0.89 | - | ok |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.10 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.62 | - | ok |
| army share (neg) | 0.51 | 0.39 | - | ok |
| share of the game stalled on energy | 0.72 | 0.44 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.13 | 0.10 | - | ok |
| share of the game stalled on metal | 0.66 | 0.32 | - | FAIL (worse than release, 100% of resamples) |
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
| large sites open, seconds of income | 0.00 | 12.98 | - | ok |
| same costly building started again unpaid /10min | 0.27 | 0.71 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.46 | 0.52 | - | worse, within noise (73% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.45 | 0.54 | - | worse, within noise (72% of resamples) |
| enemy buildings on our half, min 5-20 | 1.78 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their basic towers killed /10min (neg) | -1.88 | -4.82 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.33 | 0.42 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 714.29 | 310.71 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 151.34 | 41.52 | - | worse, within noise (75% of resamples) |
| gun metal with no construction turret in reach, min 10-20 | 0.56 | 0.70 | - | ok |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (24)** over 4 games (10 of our seats, 8 release seats); 35 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
