<!-- meta {"date": "2026-12-22", "topic": "standing", "title": "Build 312125b1, 15 min: vs BARb hard and vs v0.5.28", "games": 2, "W": 0, "L": 0, "w": 0, "l": 2, "inc20": 0.36, "verdict": "Behind in both. vs BARb: extractors m4 13/22, m14 45/61; income m14 112/183; army m14 28.6k/34.0k. vs v0.5.28: extractors m4 16/29, m14 45/67; income m4 46/116, m14 128/276; army m14 27.0k/42.6k; v0.5.28 built 13 buildings with heavy towers in our bottom third by m8, unanswered."} -->
# Build 312125b1, 15 min: vs BARb hard and vs v0.5.28

- **Date:** 2026-12-22
- **Topic:** standing
- **Purpose:** Strength check of the committed front line + constructor sizing, one game each
- **Result:** 2 games: won 0, lost 0, timeouts ahead 0, behind 2; income at 20 min x0.36 ours/theirs
- **Verdict:** Behind in both. vs BARb: extractors m4 13/22, m14 45/61; income m14 112/183; army m14 28.6k/34.0k. vs v0.5.28: extractors m4 16/29, m14 45/67; income m4 46/116, m14 128/276; army m14 27.0k/42.6k; v0.5.28 built 13 buildings with heavy towers in our bottom third by m8, unanswered.
- **Game build tested:** test-32305-b6ea122 (2 games) | **his lobby's build:** test-32305-b6ea122
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** Apex-v0.5.28-standard, BARb-stable-hard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (1 games); Apexgant-lane-gant-standard = `2ac78ede1f+f215e434fb45` (2 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 15 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b BARb:stable:hard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 15 --speed 20 --write-dir matches/_engine-gant-a`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.85 | 2ac78ede1f+f215e434fb45, ? | `matches/20261222-025933-Apexgant-lane-gant-standard_vs_BARb-stable-hard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 15.0 | x0.15 | 2ac78ede1f+f215e434fb45, 3808f5663a+9d4856ba76ea | `matches/20261222-025952-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.62 | 2.04 | - | worse, within noise (68% of resamples) |
| t2->4th moho (min) | 2.62 | 3.16 | 3.00 | ok |
| lab-job leaves/job | 0.00 | 0.27 | 0.00 | ok |
| -income at T2 start | -25.66 | -38.04 | - | worse, within noise (72% of resamples) |
| adv plant frame x | - | 1.88 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.05 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.67 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 60.00 | 0.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.84 | 2.19 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.12 | 1.19 | - | ok |
| com lost on their half | 0.00 | 0.12 | 0.00 | ok |
| commander lost anywhere | 0.25 | 0.12 | 0.00 | worse, within noise (76% of resamples) |
| commander about-turns, minutes 0-10 | 8.75 | 5.12 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.10 | 0.16 | - | worse, within noise (74% of resamples) |
| minute the commander first stood a quarter of the way out | 8.98 | 4.52 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 5.38 | 7.25 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 565.59 | 571.10 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.12 | 0.88 | - | FAIL (worse than release, 100% of resamples) |
| seconds the start stood with no gun after the commander left | 0.00 | 221.51 | - | ok |
| their gun-minutes on our ground by 20 | 35.00 | 3.00 | - | FAIL (worse than release, 100% of resamples) |
| their extractors on our ground at minute 10 | 2.00 | 0.50 | 0.00 | worse, within noise (73% of resamples) |
| constructor trips over a minute, min 0-10 | 7.25 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.25 | 0.00 | ok |
| extractors with no turret reaching them | 0.19 | 0.14 | - | ok |
| outlying extractors with no turret | 0.53 | 0.29 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 211.88 | 530.44 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.50 | 0.12 | 0.00 | worse, within noise (74% of resamples) |
| ground guns at home by minute 5 | 4.12 | 3.12 | - | ok |
| metal in ground guns at home by minute 5 | 423.75 | 371.88 | - | ok |
| radars and ground guns standing by minute 2 | 0.88 | 0.88 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -375.00 | -416.25 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.12 | 3.50 | 0.00 | worse, within noise (69% of resamples) |
| advanced solar and nano metal started by minute 5 | 172.50 | 293.75 | - | ok |
| extractors short of the opponent at minute 5 | 5.00 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.75 | 0.38 | - | ok |
| walkers called back before reaching their site by minute 15 | 21.25 | 50.62 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.38 | 0.38 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.57 | 0.58 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 0.75 | - | ok |
| nano turrets started beside two open nano frames | 1.00 | 2.88 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.33 | 3.74 | - | ok |
| basic plants framed by minute 6 | 1.38 | 0.62 | - | worse, within noise (75% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.46 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 60.00 | 126.25 | - | ok |
| constructors owed an escort that hold one (neg) | -0.59 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | - | - | n/a |
| economy metal with no gun reaching it | 0.08 | 0.08 | - | ok |
| gun metal guarding less than its cost | 0.18 | 0.48 | - | ok |
| raider repeat kills /10min | 4.55 | 2.41 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.34 | -7.68 | - | ok |
| their army / ours, 8-12 min | 1.52 | 0.80 | - | FAIL (worse than release, 100% of resamples) |
| lost per killed | 1.82 | 0.98 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.53 | -0.16 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -2.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.05 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.69 | 0.45 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.28 | 0.24 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 8.66 | 10.45 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.27 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.64 | 0.61 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.54 | 0.54 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.00 | 0.18 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.69 | 0.60 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.23 | 0.22 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.12 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | - | 0.00 | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.01 | 0.00 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.50 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 0.50 | 0.12 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.22 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.69 | 0.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.72 | 2.06 | - | ok |
| advanced constructor elections to repair or reclaim | - | 0.00 | - | n/a |
| buildings killed unanswered | 0.05 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.20 | 0.00 | ok, short of aim |
| army off the line | 0.21 | 0.12 | - | worse, within noise (76% of resamples) |
| army metal standing far from every building of our side | 0.11 | 0.16 | - | ok |
| army metal standing in the middle of the map | 0.05 | 0.15 | - | ok |
| minute the army first reached the enemy start nearest its own | 4.23 | 5.35 | - | ok |
| army idle in our base while their army is in it | 0.16 | 0.27 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.00 | - | ok |
| -scouts and radar planes built /10min | -1.61 | -1.16 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | 0.14 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | 0.00 | 0.00 | - | ok |
| minutes without a land lab | 0.13 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 11.50 | 11.57 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 70.46 | 100.76 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.00 | -6.25 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -560.00 | -560.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -8.30 | -10.14 | - | worse, within noise (74% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 3.88 | 2.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.12 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.32 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.62 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 11.71 | 16.67 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.79 | 0.64 | - | worse, within noise (72% of resamples) |
| air kills worth less than the plane | 1.00 | 0.79 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | - | -3.50 | - | n/a |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.25 | 0.00 | 0.00 | worse, within noise (72% of resamples) |
| ground given up share | 0.05 | 0.02 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.98 | -0.97 | - | ok |
| advanced lab copies before the gantry | - | - | 0.00 | n/a |
| first gantry order minute | - | - | - | n/a |
| ground cleared then not built on | 0.25 | 0.38 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.68 | 0.65 | - | ok |
| army share (neg) | 0.44 | 0.42 | - | ok |
| share of the game stalled on energy | 0.82 | 0.48 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.02 | 0.07 | - | ok |
| share of the game stalled on metal | 0.76 | 0.34 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.17 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.12 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.75 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 10.74 | - | ok |
| same costly building started again unpaid /10min | 0.18 | 0.89 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.41 | 0.56 | - | FAIL (worse than release, 100% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.40 | 0.58 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.46 | 0.10 | 0.00 | worse, within noise (71% of resamples) |
| their basic towers killed /10min (neg) | -1.79 | -4.91 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.35 | 0.43 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 735.71 | 364.29 | 0.00 | worse, within noise (78% of resamples) |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 24.11 | 66.96 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.55 | 0.80 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (26)** over 2 games (8 of our seats, 8 release seats); 34 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
