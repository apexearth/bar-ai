<!-- meta {"date": "2026-12-24", "topic": "standing", "title": "Commander fight estimate counts fire he cannot see (reverted)", "games": 1, "W": 0, "L": 0, "w": 0, "l": 1, "inc20": 0.38, "verdict": "The term was above zero in 2 samples, both at 4% health; no decision moved, so the change is reverted. The top-middle commander took an extractor job 1,000 past his start on their half and died there at minute 7.9; that trip's risk to the commander himself is the cost still missing. We lost 12,045 metal by minute 8 against 3,000."} -->
# Commander fight estimate counts fire he cannot see (reverted)

- **Date:** 2026-12-24
- **Topic:** standing
- **Purpose:** A commander died to a heavy tower out of his sight while his fight in sight read as won. Health lost faster than the enemies in sight can deal was added to the fight estimate.
- **Result:** 1 games: won 0, lost 0, timeouts ahead 0, behind 1; income at 20 min x0.38 ours/theirs
- **Verdict:** The term was above zero in 2 samples, both at 4% health; no decision moved, so the change is reverted. The top-middle commander took an extractor job 1,000 past his start on their half and died there at minute 7.9; that trip's risk to the commander himself is the cost still missing. We lost 12,045 metal by minute 8 against 3,000.
- **Game build tested:** test-32305-b6ea122 (1 games) | **his lobby's build:** test-32362-9633836
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (1 games); Apexgant-lane-gant-standard = `6e7b6e59f4+c1f3cefd209b` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 16 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b Apex:v0.5.28:standard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 16 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 16.0 | x0.38 | 3808f5663a+9d4856ba76ea, 6e7b6e59f4+c1f3cefd209b | `matches/20261225-092416-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.84 | 3.58 | - | FAIL (worse than release, 100% of resamples) |
| t2->4th moho (min) | 3.98 | 6.41 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.42 | 0.00 | ok |
| -income at T2 start | -31.71 | -16.33 | - | ok |
| adv plant frame x | - | 1.09 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.37 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 3.30 | 2.35 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 0.38 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.25 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 5.75 | 5.75 | - | ok |
| -commander forward share, min 4-10 | 0.10 | 0.07 | - | ok |
| minute the commander first stood a quarter of the way out | 7.38 | 5.58 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 6.50 | 5.75 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 631.74 | 475.30 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.25 | 0.75 | - | FAIL (worse than release, 100% of resamples) |
| seconds the start stood with no gun after the commander left | 0.00 | 0.00 | - | ok |
| their gun-minutes on our ground by 20 | 4.00 | 8.00 | - | ok |
| their extractors on our ground at minute 10 | 1.00 | 1.00 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 17.50 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.18 | 0.14 | - | ok |
| outlying extractors with no turret | 0.35 | 0.32 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 46.38 | 538.83 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.50 | 0.25 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 4.00 | 3.75 | - | ok |
| metal in ground guns at home by minute 5 | 677.50 | 442.50 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 2.25 | 2.00 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -270.00 | -672.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.00 | 5.50 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 402.50 | 277.50 | - | FAIL (worse than release, 100% of resamples) |
| extractors short of the opponent at minute 5 | 3.50 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 3.00 | 2.50 | - | ok |
| walkers called back before reaching their site by minute 15 | 25.00 | 111.00 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.25 | 1.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.10 | 1.30 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.75 | 0.25 | - | ok |
| nano turrets started beside two open nano frames | 1.25 | 4.00 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.14 | 8.21 | - | ok |
| basic plants framed by minute 6 | 1.00 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.63 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 270.00 | 240.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.63 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | - | 234.00 | - | n/a |
| economy metal with no gun reaching it | 0.03 | 0.08 | - | ok |
| gun metal guarding less than its cost | 0.14 | 0.46 | - | ok |
| raider repeat kills /10min | 2.32 | 1.96 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -5.65 | -7.86 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.64 | 1.00 | - | ok |
| lost per killed | 4.21 | 0.68 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.48 | -0.07 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.50 | -3.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.09 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| army lost outgunned | 0.40 | 0.53 | - | ok |
| army joins fights late | 0.25 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 12.77 | 23.21 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.64 | 0.70 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.54 | 0.71 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.00 | 1.43 | 0.00 | ok |
| unguarded extractors with no tower started beside them in 60 s | 0.70 | 0.58 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.30 | 0.25 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of advanced extractors the enemy killed | - | 0.00 | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.03 | 0.23 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.00 | 0.75 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 1.50 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.01 | 0.46 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.49 | 0.29 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.02 | 2.06 | - | ok |
| advanced constructor elections to repair or reclaim | 1.00 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.10 | 0.13 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.04 | 0.21 | 0.00 | ok, short of aim |
| army off the line | 0.12 | 0.27 | - | ok |
| army metal standing far from every building of our side | 0.05 | 0.07 | - | ok |
| army metal standing in the middle of the map | 0.05 | 0.56 | - | ok |
| minute the army first reached the enemy start nearest its own | 4.00 | 5.42 | - | ok |
| share of army metal lost to enemy towers by minute 20 | 0.58 | 0.42 | - | FAIL (worse than release, 100% of resamples) |
| army idle in our base while their army is in it | 0.20 | 0.19 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.18 | - | FAIL (worse than release, 100% of resamples) |
| -scouts and radar planes built /10min | -0.18 | -0.54 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | 0.00 | -0.17 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 9.75 | 8.50 | - | FAIL (worse than release, 100% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 73.96 | 83.06 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.50 | -6.50 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -770.00 | -140.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.80 | -4.70 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 6.50 | 3.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.24 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.30 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.73 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | - | 0.50 | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 24.43 | 41.70 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.63 | 0.49 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.33 | 0.57 | - | ok |
| strike wing size at first contact (neg) | -3.00 | -3.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.33 | 0.65 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.00 | 0.27 | 0.00 | ok |
| ground given up share | 0.05 | 0.03 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.95 | -0.59 | - | ok |
| advanced lab copies before the gantry | 0.00 | - | 0.00 | n/a |
| first gantry order minute | 16.00 | - | - | n/a |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.62 | 0.70 | - | FAIL (worse than release, 100% of resamples) |
| army share (neg) | 0.39 | 0.38 | - | ok |
| share of the game stalled on energy | 0.80 | 0.54 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.08 | 0.14 | - | ok |
| share of the game stalled on metal | 0.74 | 0.44 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.25 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.25 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.25 | 0.50 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.91 | 47.18 | - | ok |
| same costly building started again unpaid /10min | 1.34 | 1.61 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.49 | 0.50 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.49 | 0.50 | - | ok |
| enemy buildings on our half, min 5-20 | 1.29 | 0.41 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.79 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.35 | 0.36 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 78.12 | 317.86 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 58.59 | 0.00 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.63 | 0.81 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (33)** over 1 games (4 of our seats, 4 release seats); 32 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
