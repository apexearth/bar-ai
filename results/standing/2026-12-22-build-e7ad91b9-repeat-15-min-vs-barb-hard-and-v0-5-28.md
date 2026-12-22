<!-- meta {"date": "2026-12-22", "topic": "standing", "title": "Build e7ad91b9 repeat, 15 min vs BARb hard and v0.5.28", "games": 2, "W": 0, "L": 0, "w": 0, "l": 2, "inc20": 0.53, "verdict": "vs BARb: extractors m8 42/30, m14 52/51; income m8 123/112, m10 125/147, m14 144/183; army m14 34.4k/32.4k. vs v0.5.28: extractors m4 19/24, m10 42/53, m14 59/62; income m4 79/130, m10 108/164, m12 223/173, m14 199/178; army m14 36.4k/26.6k. Behind v0.5.28 to minute 10, ahead after; it built 8 buildings in our bottom third by m6."} -->
# Build e7ad91b9 repeat, 15 min vs BARb hard and v0.5.28

- **Date:** 2026-12-22
- **Topic:** standing
- **Purpose:** Check the lab and energy-price gains hold on a second game each
- **Result:** 2 games: won 0, lost 0, timeouts ahead 0, behind 2; income at 20 min x0.53 ours/theirs
- **Verdict:** vs BARb: extractors m8 42/30, m14 52/51; income m8 123/112, m10 125/147, m14 144/183; army m14 34.4k/32.4k. vs v0.5.28: extractors m4 19/24, m10 42/53, m14 59/62; income m4 79/130, m10 108/164, m12 223/173, m14 199/178; army m14 36.4k/26.6k. Behind v0.5.28 to minute 10, ahead after; it built 8 buildings in our bottom third by m6.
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
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.34 | 4a31d60f64+e66808ba634a, ? | `matches/20261222-042858-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.83 | 3808f5663a+9d4856ba76ea, 4a31d60f64+e66808ba634a | `matches/20261222-042918-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.53 | 2.78 | - | worse, within noise (76% of resamples) |
| t2->4th moho (min) | 3.83 | 2.86 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.37 | 0.00 | n/a |
| -income at T2 start | -26.75 | -33.22 | - | worse, within noise (72% of resamples) |
| adv plant frame x | - | 3.34 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.14 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.25 | 0.00 | ok |
| lone t2 con minutes | 0.80 | 0.50 | 0.00 | ok, short of aim |
| base lost /covered min | 40.50 | 16.67 | 0.00 | ok, short of aim |
| oldest plant order min | 3.13 | 1.44 | - | FAIL (worse than release, 100% of resamples) |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.25 | 0.00 | ok |
| com minutes on their half | 1.06 | 1.19 | - | ok |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (76% of resamples) |
| commander lost anywhere | 0.12 | 0.00 | 0.00 | worse, within noise (74% of resamples) |
| commander about-turns, minutes 0-10 | 5.62 | 4.50 | - | worse, within noise (73% of resamples) |
| -commander forward share, min 4-10 | 0.11 | 0.18 | - | worse, within noise (76% of resamples) |
| minute the commander first stood a quarter of the way out | 7.79 | 5.48 | - | worse, within noise (76% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 5.50 | 7.50 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 536.02 | 477.78 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.25 | 0.62 | - | worse, within noise (80% of resamples) |
| seconds the start stood with no gun after the commander left | 7.27 | 179.02 | - | ok |
| their gun-minutes on our ground by 20 | 19.00 | 5.00 | - | worse, within noise (73% of resamples) |
| their extractors on our ground at minute 10 | 1.50 | 0.00 | 0.00 | worse, within noise (72% of resamples) |
| constructor trips over a minute, min 0-10 | 8.12 | - | - | n/a |
| mex lost to ticks by 10 min | 0.25 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.19 | 0.16 | - | ok |
| outlying extractors with no turret | 0.30 | 0.24 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.04 | - | ok |
| mean metal banked, minutes 2 to 15 | 161.53 | 917.69 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 1.00 | 1.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 4.62 | 3.25 | - | worse, within noise (73% of resamples) |
| metal in ground guns at home by minute 5 | 481.88 | 331.88 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 2.50 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -358.75 | -446.25 | - | worse, within noise (74% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.25 | 5.00 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 201.25 | 300.00 | - | ok |
| extractors short of the opponent at minute 5 | 1.62 | 2.00 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 3.00 | 0.75 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 13.88 | 38.88 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.88 | 0.50 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.23 | 1.01 | - | worse, within noise (75% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.88 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 1.00 | 2.25 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 1.85 | 1.81 | - | ok |
| basic plants framed by minute 6 | 1.12 | 0.50 | - | worse, within noise (72% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.19 | 0.10 | 0.00 | ok, short of aim |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 30.00 | 90.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.77 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | 73.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.06 | 0.08 | - | ok |
| gun metal guarding less than its cost | 0.23 | 0.57 | - | ok |
| raider repeat kills /10min | 2.23 | 2.23 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -5.36 | -6.88 | - | ok |
| their army / ours, 8-12 min | 0.80 | 1.35 | - | ok |
| lost per killed | 2.53 | 1.21 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.21 | -0.10 | - | ok |
| bare-hands minutes | 0.00 | 0.50 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -1.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.17 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| army lost outgunned | 0.48 | 0.56 | - | ok |
| army joins fights late | 0.26 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.73 | 6.61 | - | worse, within noise (72% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.74 | 0.57 | - | FAIL (worse than release, 100% of resamples) |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.07 | 0.54 | 0.00 | worse, within noise (75% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.09 | 0.27 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.73 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.16 | 0.20 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.00 | 0.00 | 0.00 | ok |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.02 | 0.03 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.00 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.62 | 0.00 | 0.00 | worse, within noise (74% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.29 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.60 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.24 | 2.52 | - | ok |
| advanced constructor elections to repair or reclaim | 0.89 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.16 | 0.22 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.18 | 0.00 | ok, short of aim |
| army off the line | 0.12 | 0.22 | - | ok |
| army metal standing far from every building of our side | 0.07 | 0.09 | - | ok |
| army metal standing in the middle of the map | 0.05 | 0.35 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.98 | 5.62 | - | ok |
| army idle in our base while their army is in it | 0.26 | 0.41 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.00 | - | ok |
| -scouts and radar planes built /10min | -0.27 | -0.71 | - | ok |
| -army share in attack groups, min 10-20 | 0.04 | 0.00 | - | ok |
| -fighters guarding per bomber sortie | -0.04 | - | - | n/a |
| minutes without a land lab | 0.00 | 0.61 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 12.88 | 10.83 | - | worse, within noise (77% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 68.07 | 89.29 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.12 | -5.12 | - | ok |
| army when the advanced lab starts (neg) | -1120.00 | -840.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.49 | -8.57 | - | worse, within noise (76% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.62 | 3.12 | 0.00 | worse, within noise (72% of resamples) |
| share of started buildings dropped | 0.15 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.23 | 0.21 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.26 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.81 | 28.85 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.79 | 0.83 | - | ok |
| air kills worth less than the plane | 0.93 | 1.00 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.52 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.10 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.04 | 0.04 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.84 | -1.10 | - | worse, within noise (76% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.12 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.69 | 0.81 | - | worse, within noise (74% of resamples) |
| army share (neg) | 0.45 | 0.39 | - | ok |
| share of the game stalled on energy | 0.59 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.07 | 0.12 | - | ok |
| share of the game stalled on metal | 0.53 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.12 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.50 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 17.77 | - | ok |
| same costly building started again unpaid /10min | 0.71 | 0.18 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor share, team game, min 8-20 (neg) | 0.51 | 0.48 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.51 | 0.48 | - | ok |
| enemy buildings on our half, min 5-20 | 0.72 | 0.13 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.21 | -2.59 | - | ok |
| largest unit type, share of army metal | 0.31 | 0.42 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 296.43 | 200.00 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 105.80 | 113.84 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.75 | 0.75 | - | ok |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (18)** over 2 games (8 of our seats, 8 release seats); 36 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
