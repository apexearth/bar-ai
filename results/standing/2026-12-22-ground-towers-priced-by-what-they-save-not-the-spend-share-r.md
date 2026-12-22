<!-- meta {"date": "2026-12-22", "topic": "standing", "title": "Ground towers priced by what they save, not the spend share (reverted)", "games": 1, "W": 0, "L": 0, "w": 0, "l": 1, "inc20": 0.9, "verdict": "Towers m4 0 (before 1,530 metal), m8 2,115 vs BARb 5,685. Extractors m4/m6/m8/m12 18/29/40/62 vs BARb 24/30/41/52. Income m4 53/91, m6 70/102, m8 109/153, m10 97/181, m12 210/206. Lost 49 extractors and 14 solars m2-12 (prior game 34 extractors); BARb's base in our bottom third 9 buildings at m8. Same as 12-19; reverted. Labs/plants 3,390 metal at m4 vs BARb 1,510."} -->
# Ground towers priced by what they save, not the spend share (reverted)

- **Date:** 2026-12-22
- **Topic:** standing
- **Purpose:** His 12-22 choice: early towers keep us poor; price towers on prevented loss only
- **Result:** 1 games: won 0, lost 0, timeouts ahead 0, behind 1; income at 20 min x0.90 ours/theirs
- **Verdict:** Towers m4 0 (before 1,530 metal), m8 2,115 vs BARb 5,685. Extractors m4/m6/m8/m12 18/29/40/62 vs BARb 24/30/41/52. Income m4 53/91, m6 70/102, m8 109/153, m10 97/181, m12 210/206. Lost 49 extractors and 14 solars m2-12 (prior game 34 extractors); BARb's base in our bottom third 9 buildings at m8. Same as 12-19; reverted. Labs/plants 3,390 metal at m4 vs BARb 1,510.
- **Game build tested:** test-32305-b6ea122 (1 games) | **his lobby's build:** test-32305-b6ea122
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexgant-lane-gant-standard = `312125b1f0+91981ba813b5` (1 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 12 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 12 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 12.0 | x0.90 | 312125b1f0+91981ba813b5, ? | `matches/20261222-033354-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | - | - | - | n/a |
| t2->4th moho (min) | - | - | 3.00 | n/a |
| lab-job leaves/job | - | - | 0.00 | n/a |
| -income at T2 start | -25.05 | -49.25 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | - | - | 0.00 | n/a |
| lone t2 con minutes | - | - | 0.00 | n/a |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 1.99 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.12 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 8.50 | 5.00 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.09 | 0.09 | - | ok |
| minute the commander first stood a quarter of the way out | 8.08 | 4.58 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 6.75 | - | - | n/a |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 807.73 | 556.51 | - | FAIL (worse than release, 100% of resamples) |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.25 | 0.75 | - | FAIL (worse than release, 100% of resamples) |
| seconds the start stood with no gun after the commander left | 105.42 | 462.50 | - | ok |
| their gun-minutes on our ground by 20 | 4.00 | 0.00 | - | ok |
| their extractors on our ground at minute 10 | 0.00 | 0.00 | 0.00 | ok |
| constructor trips over a minute, min 0-10 | 10.75 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.31 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.55 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 258.54 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 1.00 | - | 0.00 | n/a |
| ground guns at home by minute 5 | 0.00 | 1.25 | - | ok |
| metal in ground guns at home by minute 5 | 0.00 | 112.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.00 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -225.00 | -637.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 6.75 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 172.50 | 437.50 | - | ok |
| extractors short of the opponent at minute 5 | 5.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.00 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 18.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.00 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.27 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | - | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.75 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 12.71 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.75 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.69 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 0.00 | 0.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.53 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.34 | 0.26 | - | ok |
| gun metal guarding less than its cost | 0.30 | 0.49 | - | ok |
| raider repeat kills /10min | 3.25 | 1.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -4.88 | -11.75 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.21 | - | - | n/a |
| lost per killed | 3.18 | 0.52 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | - | - | - | n/a |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.01 | 0.00 | FAIL (worse than release, 100% of resamples) |
| army lost outgunned | 0.45 | 0.61 | - | ok |
| army joins fights late | 0.23 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.92 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.60 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.42 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.00 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.83 | 0.42 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.22 | 0.17 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.25 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | - | - | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.00 | - | 0.00 | n/a |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | - | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.00 | 0.00 | 0.00 | ok |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.70 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 1.55 | 0.67 | - | ok |
| advanced constructor elections to repair or reclaim | - | - | - | n/a |
| buildings killed unanswered | 0.04 | 0.42 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.04 | 0.50 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.17 | - | ok |
| army metal standing far from every building of our side | 0.13 | 0.14 | - | ok |
| army metal standing in the middle of the map | 0.07 | 0.13 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.88 | 5.25 | - | ok |
| army idle in our base while their army is in it | 0.28 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | - | - | - | n/a |
| -scouts and radar planes built /10min | 0.00 | -0.75 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | - | - | n/a |
| -fighters guarding per bomber sortie | - | - | - | n/a |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 7.75 | 15.67 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 81.34 | 89.57 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.00 | -6.00 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1675.00 | -420.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.63 | -8.33 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 1.50 | 2.50 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.03 | 0.02 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.48 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | - | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 12.94 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | - | 0.73 | - | n/a |
| air kills worth less than the plane | - | - | - | n/a |
| strike wing size at first contact (neg) | - | - | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | 0.00 | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | 0.00 | 0.00 | n/a |
| ground given up share | 0.02 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.50 | -0.93 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.76 | 1.00 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.51 | 0.49 | - | ok |
| share of the game stalled on energy | 0.61 | 0.32 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.06 | 0.08 | - | ok |
| share of the game stalled on metal | 0.55 | 0.28 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.00 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | - | - | - | n/a |
| same costly building started again unpaid /10min | 0.50 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.49 | 0.50 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.47 | 0.52 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.75 | 0.00 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.38 | -3.50 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.26 | 0.60 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 820.00 | 120.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground guns placed before the first plant | 0.00 | - | 0.00 | n/a |
| gun metal lost to longer-ranged killers /10min | 78.12 | 161.25 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.53 | 0.75 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (34)** over 1 games (4 of our seats, 4 release seats); 15 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
