<!-- meta {"date": "2026-12-25", "topic": "standing", "title": "Nano turret pays its own bill from the bank that feeds it; generator's saved seconds measured against the plan", "games": 2, "W": 0, "L": 0, "w": 0, "l": 2, "inc20": 0.54, "verdict": "Game 1: no turret read as fed in minutes 1-3, extractors alive at minute 4 22 against 21 (was 14 against 24), then 16 solars in minutes 4-6 and 23 against 32 at minute 6. Game 2: extractor starts in minutes 2-8 28 against 27, alive at minute 10 35 against 33, income 151 against 174. Still behind from minute 10: income 150 against 233 at minute 12, energy income 3,079 against 4,741 at minute 10; the release has 15 advanced solars and 20 converters by minute 8 to our 4 and 8, and we still started 33 plain solars."} -->
# Nano turret pays its own bill from the bank that feeds it; generator's saved seconds measured against the plan

- **Date:** 2026-12-25
- **Topic:** standing
- **Purpose:** In minutes 2-6 the release added 26 extractors to our 8 while we started 30 solars and 9 construction turrets on full energy storage. Game 1: a turret's own cost comes off the bank that is counted as feeding it. Game 2: the time a building saves the open work is measured against the plan's time, not against the short wait.
- **Result:** 2 games: won 0, lost 0, timeouts ahead 0, behind 2; income at 20 min x0.54 ours/theirs
- **Verdict:** Game 1: no turret read as fed in minutes 1-3, extractors alive at minute 4 22 against 21 (was 14 against 24), then 16 solars in minutes 4-6 and 23 against 32 at minute 6. Game 2: extractor starts in minutes 2-8 28 against 27, alive at minute 10 35 against 33, income 151 against 174. Still behind from minute 10: income 150 against 233 at minute 12, energy income 3,079 against 4,741 at minute 10; the release has 15 advanced solars and 20 converters by minute 8 to our 4 and 8, and we still started 33 plain solars.
- **Game build tested:** test-32305-b6ea122 (2 games) | **his lobby's build:** test-32362-9633836
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (2 games); Apexgant-lane-gant-standard = `e69e20db27+5b83c61a5266` (1 games); Apexgant-lane-gant-standard = `e69e20db27+aeb48656b231` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 16 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b Apex:v0.5.28:standard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 16 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 16.0 | x0.56 | 3808f5663a+9d4856ba76ea, e69e20db27+aeb48656b231 | `matches/20261225-102617-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 16.0 | x0.52 | 3808f5663a+9d4856ba76ea, e69e20db27+5b83c61a5266 | `matches/20261225-103503-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.86 | 1.43 | - | FAIL (worse than release, 100% of resamples) |
| t2->4th moho (min) | 2.71 | 1.43 | 3.00 | worse, within noise (72% of resamples) |
| lab-job leaves/job | 0.50 | 0.50 | 0.00 | ok, short of aim |
| -income at T2 start | -23.66 | -28.97 | - | worse, within noise (76% of resamples) |
| adv plant frame x | - | 1.98 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.60 | 0.00 | ok |
| t2 cons given early | 0.25 | 0.00 | 0.00 | ok, short of aim |
| supers before 4 moho | 0.00 | 0.20 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 0.00 | 0.00 | 0.00 | ok |
| oldest plant order min | 2.78 | 2.29 | - | ok |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.19 | 1.06 | - | ok |
| com lost on their half | 0.00 | 0.12 | 0.00 | ok |
| commander lost anywhere | 0.38 | 0.12 | 0.00 | worse, within noise (75% of resamples) |
| commander about-turns, minutes 0-10 | 6.75 | 6.50 | - | ok |
| -commander forward share, min 4-10 | 0.13 | 0.09 | - | ok |
| minute the commander first stood a quarter of the way out | 7.58 | 7.08 | - | ok |
| free extractor spots the commander walked past, minutes 1-8 | 6.12 | 6.75 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 610.72 | 478.10 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.25 | 0.38 | - | ok |
| seconds the start stood with no gun after the commander left | 0.00 | 0.00 | - | ok |
| their gun-minutes on our ground by 20 | 5.00 | 14.00 | - | ok |
| their extractors on our ground at minute 10 | 0.50 | 3.00 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 9.88 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.16 | 0.14 | - | ok |
| outlying extractors with no turret | 0.38 | 0.22 | 0.00 | worse, within noise (74% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 165.26 | 489.42 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.38 | 0.25 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 6.25 | 3.50 | - | FAIL (worse than release, 100% of resamples) |
| metal in ground guns at home by minute 5 | 628.12 | 354.38 | - | FAIL (worse than release, 100% of resamples) |
| radars and ground guns standing by minute 2 | 2.62 | 1.88 | 0.00 | worse, within noise (76% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -366.25 | -487.50 | - | worse, within noise (80% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.62 | 5.38 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 86.25 | 410.00 | - | ok |
| extractors short of the opponent at minute 5 | 1.62 | 1.00 | 0.00 | ok, short of aim |
| extractor trips dropped by minute 5 | 1.75 | 0.88 | - | ok |
| walkers called back before reaching their site by minute 15 | 27.00 | 110.50 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.62 | 0.88 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 3.74 | 1.86 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.50 | 1.50 | - | ok |
| nano turrets started beside two open nano frames | 0.62 | 5.12 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.09 | 2.47 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.50 | 1.00 | - | FAIL (worse than release, 100% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.29 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.50 | 0.00 | - | worse, within noise (75% of resamples) |
| constructor metal the enemy killed on their half by minute 20 | 90.00 | 135.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.62 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | 421.00 | 174.00 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.05 | 0.05 | - | ok |
| gun metal guarding less than its cost | 0.21 | 0.44 | - | ok |
| raider repeat kills /10min | 4.51 | 2.68 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -7.20 | -7.59 | - | ok |
| their army / ours, 8-12 min | 1.09 | 1.25 | - | ok |
| lost per killed | 1.95 | 0.72 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.19 | -0.13 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -3.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.58 | 0.58 | - | ok |
| army joins fights late | 0.24 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 7.56 | 19.73 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.61 | 0.64 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.51 | 0.71 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.33 | 1.79 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.70 | 0.60 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.20 | 0.27 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.00 | 0.00 | 0.00 | ok |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.05 | 0.18 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 3.12 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 0.50 | 0.38 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.38 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.49 | 0.32 | 0.00 | worse, within noise (72% of resamples) |
| minutes until a lost extractor spot is retaken | 2.96 | 2.35 | - | ok |
| advanced constructor elections to repair or reclaim | 0.71 | 0.04 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.20 | 0.07 | 0.00 | worse, within noise (72% of resamples) |
| costly building metal lost with the army away | 0.15 | 0.07 | 0.00 | ok, short of aim |
| army off the line | 0.18 | 0.24 | - | ok |
| army metal standing far from every building of our side | 0.03 | 0.09 | - | ok |
| army metal standing in the middle of the map | 0.12 | 0.43 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.08 | 4.10 | - | ok |
| share of army metal lost to enemy towers by minute 20 | 0.37 | 0.38 | - | ok |
| army idle in our base while their army is in it | 0.30 | 0.10 | - | worse, within noise (76% of resamples) |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.03 | - | ok |
| -scouts and radar planes built /10min | -1.24 | -0.36 | - | ok |
| -army share in attack groups, min 10-20 | 0.00 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | 0.00 | 0.00 | - | ok |
| minutes without a land lab | 0.00 | 0.17 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 6.50 | 10.62 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 77.79 | 78.73 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.38 | -5.62 | - | ok |
| army when the advanced lab starts (neg) | -420.00 | -622.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.82 | -9.43 | - | worse, within noise (78% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 3.50 | 2.50 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.10 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.29 | 1.00 | - | ok |
| defence under half its target while buildings die | 0.33 | 0.13 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | 0.00 | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 8.50 | 32.61 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.00 | 0.51 | - | ok |
| air kills worth less than the plane | 0.80 | 0.69 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | - | -3.25 | - | n/a |
| aircraft metal lost to fighters, none of ours near | - | 0.00 | 0.00 | n/a |
| strike metal lost in known anti-air, wing outweighed | - | 0.06 | 0.00 | n/a |
| ground given up share | 0.10 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.65 | -0.68 | - | ok |
| advanced lab copies before the gantry | 0.00 | - | 0.00 | n/a |
| first gantry order minute | 16.00 | - | - | n/a |
| ground cleared then not built on | 0.12 | 0.50 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.61 | 0.65 | - | ok |
| army share (neg) | 0.36 | 0.37 | - | ok |
| share of the game stalled on energy | 0.82 | 0.52 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.05 | 0.22 | - | ok |
| share of the game stalled on metal | 0.76 | 0.44 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.38 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.12 | 0.62 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.49 | 37.10 | - | ok |
| same costly building started again unpaid /10min | 2.13 | 1.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor share, team game, min 8-20 (neg) | 0.50 | 0.48 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.50 | 0.49 | - | ok |
| enemy buildings on our half, min 5-20 | 0.61 | 0.29 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.83 | -4.73 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.30 | 0.31 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 555.36 | 535.71 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 208.76 | 92.41 | - | worse, within noise (78% of resamples) |
| gun metal with no construction turret in reach, min 10-20 | 0.69 | 0.77 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (23)** over 2 games (8 of our seats, 8 release seats); 33 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
