<!-- meta {"date": "2026-12-22", "topic": "standing", "title": "Lane strips by nearest seat", "games": 3, "W": 0, "L": 0, "w": 1, "l": 2, "inc20": 0.55, "verdict": "Sideways drift 389 (prev 459, release 518); extractors short at m5 1.8 (prev 3.2); first out 8.7 FAIL; about-turns 7.9 FAIL. m12 income 89/201, 148/158, 87/209."} -->
# Lane strips by nearest seat

- **Date:** 2026-12-22
- **Topic:** standing
- **Purpose:** Each seat fortifies the line slots nearest its own start across the axis, instead of equal strips in seat order (second top seat was given the upper middle)
- **Result:** 3 games: won 0, lost 0, timeouts ahead 1, behind 2; income at 20 min x0.55 ours/theirs
- **Verdict:** Sideways drift 389 (prev 459, release 518); extractors short at m5 1.8 (prev 3.2); first out 8.7 FAIL; about-turns 7.9 FAIL. m12 income 89/201, 148/158, 87/209.
- **Game build tested:** test-32305-b6ea122 (3 games) | **his lobby's build:** test-32305-b6ea122
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** BARb-stable-hard
- **Code:** Apexgant-lane-gant-standard = `2ac78ede1f+5179bad89e7a` (3 games); BARb-stable-hard = `?` (3 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 15 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 15 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.41 | 2ac78ede1f+5179bad89e7a, ? | `matches/20261222-001058-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 15.0 | x1.04 | 2ac78ede1f+5179bad89e7a, ? | `matches/20261222-001118-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 2 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.39 | 2ac78ede1f+5179bad89e7a, ? | `matches/20261222-001138-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.35 | 3.63 | - | ok |
| t2->4th moho (min) | 2.95 | 3.63 | 3.00 | ok |
| lab-job leaves/job | 0.00 | - | 0.00 | n/a |
| -income at T2 start | -21.27 | -37.22 | - | worse, within noise (75% of resamples) |
| adv plant frame x | - | - | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.00 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.29 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 25.00 | - | 0.00 | n/a |
| oldest plant order min | 2.37 | - | - | n/a |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.17 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.25 | 0.00 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.08 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| commander about-turns, minutes 0-10 | 7.92 | 3.92 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.07 | 0.06 | - | ok |
| minute the commander first stood a quarter of the way out | 8.69 | 4.68 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 5.00 | - | - | n/a |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 389.07 | 517.60 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.17 | 0.75 | - | FAIL (worse than release, 100% of resamples) |
| seconds the start stood with no gun after the commander left | 0.00 | 457.50 | - | ok |
| their gun-minutes on our ground by 20 | 22.00 | 1.33 | - | FAIL (worse than release, 97% of resamples) |
| their extractors on our ground at minute 10 | 2.67 | 0.33 | 0.00 | worse, within noise (84% of resamples) |
| constructor trips over a minute, min 0-10 | 5.50 | - | - | n/a |
| mex lost to ticks by 10 min | 0.17 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.22 | 0.16 | - | ok |
| outlying extractors with no turret | 0.62 | 0.21 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 172.54 | - | - | n/a |
| second advanced plant framed before the first stood | 0.00 | - | 0.00 | n/a |
| no anti-air standing when enemy air came | 0.75 | 1.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 4.67 | 2.00 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 472.50 | 197.50 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 1.08 | 0.33 | 0.00 | FAIL (worse than release, 96% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -186.25 | -405.42 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 6.00 | - | 0.00 | n/a |
| advanced solar and nano metal started by minute 5 | 325.83 | 191.67 | - | FAIL (worse than release, 100% of resamples) |
| extractors short of the opponent at minute 5 | 1.83 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 19.08 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| radar and construction turrets placed before the fourth generator | 0.33 | 0.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.97 | 0.00 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.33 | 0.00 | - | ok |
| nano turrets started beside two open nano frames | 0.92 | 0.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 2.66 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.33 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.45 | - | 0.00 | n/a |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 108.33 | 48.33 | - | ok |
| constructors owed an escort that hold one (neg) | -0.72 | - | - | n/a |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | 205.00 | - | - | n/a |
| economy metal with no gun reaching it | 0.10 | 0.11 | - | ok |
| gun metal guarding less than its cost | 0.15 | 0.41 | - | ok |
| raider repeat kills /10min | 4.23 | 1.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -3.51 | -7.38 | - | FAIL (worse than release, 97% of resamples) |
| their army / ours, 8-12 min | 1.20 | - | - | n/a |
| lost per killed | 3.49 | 0.54 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.29 | -0.08 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.65 | 0.49 | - | worse, within noise (66% of resamples) |
| army joins fights late | 0.21 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 9.52 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.58 | - | - | n/a |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.65 | 0.24 | 0.00 | worse, within noise (84% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.18 | 0.06 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.91 | 0.49 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.19 | 0.15 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.00 | - | 0.00 | n/a |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.00 | 0.00 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.33 | - | 0.00 | n/a |
| plant frames started within 90 s of another | 0.50 | 0.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.08 | 0.11 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.85 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.61 | 2.18 | - | ok |
| advanced constructor elections to repair or reclaim | 1.00 | - | - | n/a |
| buildings killed unanswered | 0.09 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.33 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| army metal standing far from every building of our side | 0.18 | 0.12 | - | ok |
| army idle in our base while their army is in it | 0.31 | 0.66 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | - | - | n/a |
| -scouts and radar planes built /10min | -0.42 | -1.13 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | - | - | n/a |
| -fighters guarding per bomber sortie | -0.08 | - | - | n/a |
| minutes without a land lab | 0.00 | - | 0.00 | n/a |
| longest one-kind run from a T1 lab by minute 10 | 12.83 | 12.88 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 72.74 | 122.73 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.83 | -5.25 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -965.00 | -1450.00 | - | worse, within noise (78% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -7.92 | -8.57 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| frames left unfinished to decay | 3.58 | 2.42 | 0.00 | worse, within noise (56% of resamples) |
| share of started buildings dropped | 0.12 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.12 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.30 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.50 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 19.57 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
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
| air metal lost, share of air trade | 0.77 | 0.82 | - | ok |
| air kills worth less than the plane | 0.76 | 0.98 | - | ok |
| strike wing size at first contact (neg) | -1.50 | -1.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.22 | 0.23 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.23 | 0.00 | 0.00 | worse, within noise (75% of resamples) |
| ground given up share | 0.05 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.85 | -1.22 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.72 | 0.73 | - | ok |
| army share (neg) | 0.52 | 0.39 | - | ok |
| share of the game stalled on energy | 0.68 | 0.35 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.06 | 0.07 | - | ok |
| share of the game stalled on metal | 0.61 | 0.27 | - | FAIL (worse than release, 100% of resamples) |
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
| large sites open, seconds of income | 0.00 | 0.00 | - | ok |
| same costly building started again unpaid /10min | 0.18 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.47 | 0.51 | - | worse, within noise (75% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.46 | 0.53 | - | FAIL (worse than release, 96% of resamples) |
| enemy buildings on our half, min 5-20 | 1.65 | 0.17 | 0.00 | worse, within noise (64% of resamples) |
| their basic towers killed /10min (neg) | -1.19 | -4.82 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.35 | 0.36 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 317.86 | 389.29 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | - | 0.00 | n/a |
| gun metal lost to longer-ranged killers /10min | 115.18 | 10.71 | - | worse, within noise (61% of resamples) |
| gun metal with no construction turret in reach, min 10-20 | 0.45 | 0.67 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (31)** over 3 games (12 of our seats, 12 release seats); 28 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
