<!-- meta {"date": "2026-12-25", "topic": "standing", "title": "Known tower fire priced into jobs; constructor sizing counts the extractor income we expect to keep", "games": 2, "W": 0, "L": 0, "w": 0, "l": 2, "inc20": 0.6, "verdict": "Tower fire: the reading was above zero once in 220 samples, so that pricing did not move a decision this game; no commander was lost in either game. Constructor sizing: the expected extractor feed fell from about 125 to 55 metal a second per seat, constructors at minute 8 55 against 62 (was 69 against 54), build power metal 10.4k against 9.8k (was 12.6k against 8.6k). Income at minute 10 178 against 198, then 147 against 295 at minute 14 as extractors fell 28 to 18. The gap opens in minutes 2-4: the release adds 15 extractors, we add one net (7 started, 6 lost to raiders) while starting 14 solars."} -->
# Known tower fire priced into jobs; constructor sizing counts the extractor income we expect to keep

- **Date:** 2026-12-25
- **Topic:** standing
- **Purpose:** A commander died walking to an extractor 64 from an enemy heavy laser tower, and we had 69 constructors to the release's 54 at minute 8 while metal-stalled. Game 1 charges a job the fire of known enemy buildings in reach; game 2 also weights each open extractor's income in the constructor sizing by its expected survival.
- **Result:** 2 games: won 0, lost 0, timeouts ahead 0, behind 2; income at 20 min x0.60 ours/theirs
- **Verdict:** Tower fire: the reading was above zero once in 220 samples, so that pricing did not move a decision this game; no commander was lost in either game. Constructor sizing: the expected extractor feed fell from about 125 to 55 metal a second per seat, constructors at minute 8 55 against 62 (was 69 against 54), build power metal 10.4k against 9.8k (was 12.6k against 8.6k). Income at minute 10 178 against 198, then 147 against 295 at minute 14 as extractors fell 28 to 18. The gap opens in minutes 2-4: the release adds 15 extractors, we add one net (7 started, 6 lost to raiders) while starting 14 solars.
- **Game build tested:** test-32305-b6ea122 (2 games) | **his lobby's build:** test-32362-9633836
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (2 games); Apexgant-lane-gant-standard = `306696489e+7c520ecd1e88` (1 games); Apexgant-lane-gant-standard = `306696489e+f8a88455f061` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 16 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b Apex:v0.5.28:standard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 16 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 16.0 | x0.80 | 306696489e+7c520ecd1e88, 3808f5663a+9d4856ba76ea | `matches/20261225-100551-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 16.0 | x0.45 | 306696489e+f8a88455f061, 3808f5663a+9d4856ba76ea | `matches/20261225-101516-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.39 | 2.91 | - | ok |
| t2->4th moho (min) | 4.50 | 5.89 | 3.00 | ok, short of aim |
| lab-job leaves/job | - | 0.23 | 0.00 | n/a |
| -income at T2 start | -21.94 | -9.89 | - | ok |
| adv plant frame x | - | 1.31 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.25 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.12 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.50 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | 25.00 | 0.00 | n/a |
| oldest plant order min | 2.14 | 2.17 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.38 | 2.31 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.12 | 0.00 | 0.00 | worse, within noise (76% of resamples) |
| commander about-turns, minutes 0-10 | 4.88 | 3.75 | - | worse, within noise (72% of resamples) |
| -commander forward share, min 4-10 | 0.10 | 0.21 | - | worse, within noise (76% of resamples) |
| minute the commander first stood a quarter of the way out | 8.40 | 5.29 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 6.38 | 9.50 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 720.83 | 684.09 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.00 | 0.75 | - | FAIL (worse than release, 100% of resamples) |
| seconds the start stood with no gun after the commander left | 21.12 | 0.00 | - | worse, within noise (80% of resamples) |
| their gun-minutes on our ground by 20 | 19.00 | 1.00 | - | worse, within noise (76% of resamples) |
| their extractors on our ground at minute 10 | 0.50 | 0.50 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 18.75 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.20 | 0.12 | - | ok |
| outlying extractors with no turret | 0.47 | 0.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 92.12 | 660.25 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.75 | 1.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 4.00 | 4.12 | - | ok |
| metal in ground guns at home by minute 5 | 412.50 | 436.88 | - | ok |
| radars and ground guns standing by minute 2 | 1.88 | 1.62 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -411.25 | -483.75 | - | worse, within noise (80% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.62 | 4.25 | 0.00 | worse, within noise (73% of resamples) |
| advanced solar and nano metal started by minute 5 | 345.00 | 363.75 | - | ok |
| extractors short of the opponent at minute 5 | 3.62 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 2.75 | 1.88 | - | ok |
| walkers called back before reaching their site by minute 15 | 39.25 | 89.25 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.12 | 0.75 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.95 | 2.20 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 1.00 | 1.00 | - | ok |
| nano turrets started beside two open nano frames | 1.38 | 4.62 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 6.35 | 6.28 | - | ok |
| basic plants framed by minute 6 | 1.00 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.26 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 60.00 | 198.12 | - | ok |
| constructors owed an escort that hold one (neg) | -0.61 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | 164.00 | 291.00 | - | ok |
| economy metal with no gun reaching it | 0.04 | 0.07 | - | ok |
| gun metal guarding less than its cost | 0.14 | 0.52 | - | ok |
| raider repeat kills /10min | 4.44 | 2.77 | 0.00 | worse, within noise (77% of resamples) |
| their mex killed /10min (neg) | -6.79 | -8.93 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 1.54 | 1.15 | - | worse, within noise (78% of resamples) |
| lost per killed | 2.63 | 0.63 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.40 | -0.16 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.60 | 0.52 | - | worse, within noise (75% of resamples) |
| army joins fights late | 0.25 | 0.26 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 12.86 | 18.04 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | 3.40 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.67 | 0.67 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.50 | 0.27 | 0.00 | worse, within noise (78% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.09 | 1.16 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.76 | 0.57 | 0.00 | worse, within noise (72% of resamples) |
| tower frames started and never finished | 0.19 | 0.19 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.38 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.01 | 0.09 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.50 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 0.62 | 0.12 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.01 | 0.37 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.46 | 0.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.84 | 1.58 | - | FAIL (worse than release, 100% of resamples) |
| advanced constructor elections to repair or reclaim | - | 0.05 | - | n/a |
| buildings killed unanswered | 0.06 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.10 | 0.14 | - | ok |
| army metal standing far from every building of our side | 0.02 | 0.11 | - | ok |
| army metal standing in the middle of the map | 0.06 | 0.32 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.73 | 3.54 | - | ok |
| share of army metal lost to enemy towers by minute 20 | 0.39 | 0.44 | - | ok |
| army idle in our base while their army is in it | 0.16 | 0.07 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.00 | - | ok |
| -scouts and radar planes built /10min | 0.00 | -0.27 | - | ok |
| -army share in attack groups, min 10-20 | 0.04 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | 0.00 | -0.25 | - | FAIL (worse than release, 100% of resamples) |
| minutes without a land lab | 0.26 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 12.00 | 11.50 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 74.29 | 76.99 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.38 | -6.25 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -560.00 | -140.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.26 | -3.87 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 5.12 | 2.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.13 | 0.05 | 0.00 | worse, within noise (74% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.12 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.36 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.31 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 25.72 | 24.95 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.46 | 0.66 | - | ok |
| air kills worth less than the plane | 0.67 | 0.66 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -3.00 | - | worse, within noise (64% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.18 | 0.27 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.00 | 0.00 | ok |
| ground given up share | 0.06 | 0.04 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.78 | -0.81 | - | ok |
| advanced lab copies before the gantry | 0.00 | - | 0.00 | n/a |
| first gantry order minute | 16.00 | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.12 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.61 | 0.64 | - | ok |
| army share (neg) | 0.35 | 0.36 | - | ok |
| share of the game stalled on energy | 0.78 | 0.36 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.16 | 0.13 | - | ok |
| share of the game stalled on metal | 0.71 | 0.26 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.25 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.38 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 30.89 | - | ok |
| same costly building started again unpaid /10min | 1.51 | 1.43 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.47 | 0.52 | - | worse, within noise (74% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.47 | 0.52 | - | worse, within noise (78% of resamples) |
| enemy buildings on our half, min 5-20 | 1.67 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their basic towers killed /10min (neg) | -2.34 | -6.34 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.35 | 0.35 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 295.54 | 357.14 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 258.31 | 49.55 | - | FAIL (worse than release, 100% of resamples) |
| gun metal with no construction turret in reach, min 10-20 | 0.62 | 0.83 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (22)** over 2 games (8 of our seats, 8 release seats); 33 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
