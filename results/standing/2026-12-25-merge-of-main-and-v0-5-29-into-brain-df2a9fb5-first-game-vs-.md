<!-- meta {"date": "2026-12-25", "topic": "standing", "title": "Merge of main and v0.5.29 into brain (df2a9fb5), first game vs v0.5.28", "games": 1, "W": 0, "L": 0, "w": 0, "l": 1, "inc20": 0.39, "verdict": "Compiles and plays, 0 script errors; behind as before the merge: income 137/144 at minute 8, 187/222 at 12, 174/684 at 24; live extractors 32 at minute 8 falling to 12 at 24"} -->
# Merge of main and v0.5.29 into brain (df2a9fb5), first game vs v0.5.28

- **Date:** 2026-12-25
- **Topic:** standing
- **Purpose:** Confirm the merged scripts and DLL compile and play a full 4v4 Comet game
- **Result:** 1 games: won 0, lost 0, timeouts ahead 0, behind 1; income at 20 min x0.39 ours/theirs
- **Verdict:** Compiles and plays, 0 script errors; behind as before the merge: income 137/144 at minute 8, 187/222 at 12, 174/684 at 24; live extractors 32 at minute 8 falling to 12 at 24
- **Game build tested:** test-32305-b6ea122 (1 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (1 games); Apexunlock-lane-unlock-standard = `308e32fcab+823b62ad543c` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 25 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.39 | 308e32fcab+823b62ad543c, 3808f5663a+9d4856ba76ea | `matches/20261225-203801-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 5.38 | 3.04 | - | FAIL (worse than release, 100% of resamples) |
| t2->4th moho (min) | 9.86 | 4.99 | 3.00 | FAIL (worse than release, 100% of resamples) |
| lab-job leaves/job | - | 0.42 | 0.00 | n/a |
| -income at T2 start | -27.62 | -59.09 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 1.44 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.21 | 0.00 | ok |
| t2 cons given early | 1.25 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 0.00 | 0.75 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 791.25 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| oldest plant order min | 2.25 | 4.36 | - | ok |
| no t2 by minute 20 | 0.50 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| frozen minutes | 1.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| com minutes on their half | 1.12 | 1.12 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.25 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 6.25 | 6.25 | - | ok |
| -commander forward share, min 4-10 | 0.17 | 0.09 | - | ok |
| minute the commander first stood a quarter of the way out | 4.62 | 7.08 | - | ok |
| free extractor spots the commander walked past, minutes 1-8 | 7.25 | 5.25 | - | FAIL (worse than release, 100% of resamples) |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 652.86 | 398.99 | - | FAIL (worse than release, 100% of resamples) |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.75 | 0.50 | - | ok |
| seconds the start stood with no gun after the commander left | 8.64 | 0.00 | - | ok |
| their gun-minutes on our ground by 20 | 156.00 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| their extractors on our ground at minute 10 | 1.00 | 1.00 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 10.25 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.15 | 0.11 | - | ok |
| outlying extractors with no turret | 0.39 | 0.27 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 40.57 | 431.64 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.25 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.00 | 0.00 | 0.00 | ok |
| ground guns at home by minute 5 | 5.25 | 4.75 | - | ok |
| metal in ground guns at home by minute 5 | 551.25 | 682.50 | - | ok |
| radars and ground guns standing by minute 2 | 3.25 | 2.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -295.00 | -387.50 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 7.00 | 5.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| advanced solar and nano metal started by minute 5 | 380.00 | 462.50 | - | ok |
| extractors short of the opponent at minute 5 | 4.75 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.75 | 0.75 | - | ok |
| walkers called back before reaching their site by minute 15 | 20.00 | 103.50 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.50 | 1.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 5.60 | 1.73 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | -2.67 | -6.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -3.00 | -7.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 2.25 | 3.00 | - | ok |
| nano turrets started beside two open nano frames | 2.50 | 14.25 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 6.09 | 2.66 | - | FAIL (worse than release, 100% of resamples) |
| basic plants framed by minute 6 | 1.00 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.56 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 60.00 | 276.25 | - | ok |
| constructors owed an escort that hold one (neg) | -0.44 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.50 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 257.50 | 125.33 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.04 | 0.04 | - | ok |
| gun metal guarding less than its cost | 0.12 | 0.49 | - | ok |
| raider repeat kills /10min | 4.69 | 3.23 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -6.15 | -6.77 | - | ok |
| their army / ours, 8-12 min | 0.86 | 1.01 | - | ok |
| lost per killed | 3.57 | 0.82 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.26 | -0.16 | - | ok |
| bare-hands minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -4.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.11 | 0.06 | 0.00 | FAIL (worse than release, 100% of resamples) |
| army lost outgunned | 0.57 | 0.55 | - | ok |
| army joins fights late | 0.28 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 12.50 | 12.81 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.47 | 0.72 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.15 | 0.83 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.52 | 2.81 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.69 | 0.60 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.24 | 0.17 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.00 | 0.00 | 0.00 | ok |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 4.00 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.11 | 0.06 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 5.50 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 0.75 | 0.50 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | 600.00 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.00 | 0.01 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.53 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 6.73 | 6.27 | - | ok |
| advanced constructor elections to repair or reclaim | 0.58 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.11 | 0.27 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.39 | 0.00 | ok, short of aim |
| army off the line | 0.20 | 0.21 | - | ok |
| army metal standing far from every building of our side | 0.03 | 0.06 | - | ok |
| army metal standing in the middle of the map | 0.01 | 0.20 | - | ok |
| minute the army first reached the enemy start nearest its own | 3.75 | 2.50 | - | FAIL (worse than release, 100% of resamples) |
| share of army metal lost to enemy towers by minute 20 | 0.42 | 0.57 | - | ok |
| army idle in our base while their army is in it | 0.13 | 0.28 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.47 | 0.27 | - | ok |
| -scouts and radar planes built /10min | -4.17 | -1.77 | - | ok |
| -army share in attack groups, min 10-20 | 0.02 | 0.24 | - | FAIL (worse than release, 100% of resamples) |
| -fighters guarding per bomber sortie | 0.00 | -0.09 | - | ok |
| minutes without a land lab | 0.14 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 8.25 | 10.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 73.62 | 84.98 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.25 | -6.00 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -630.00 | -1135.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.01 | -13.17 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 6.75 | 4.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.06 | 0.05 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 1.50 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.50 | 1.50 | - | ok |
| gantry metal in units under 30 s of income | - | - | - | n/a |
| ground army metal from advanced labs after the gantry | - | - | - | n/a |
| plant copies beyond one of each kind at the end, with a gantry | 0.00 | - | - | n/a |
| seats with no gantry unit in a 30+ minute game | - | - | 0.00 | n/a |
| gantry metal short of the opponent's (share) | - | - | - | n/a |
| basic generators and converters standing 10+ min after the first fusion | 9.00 | - | - | n/a |
| enemy metal killed by missile silos (share) | 0.00 | 0.00 | - | ok |
| opposing gantry metal per heavy gun standing at the end | - | - | - | n/a |
| defence under half its target while buildings die | 0.26 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | - | 0.50 | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 4.94 | 7.89 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.00 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.89 | 0.83 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.67 | 0.64 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -3.50 | - | FAIL (worse than release, 100% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.10 | 0.17 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.72 | 0.14 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.11 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.98 | -0.88 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.25 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.75 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.70 | 0.59 | - | ok |
| army share (neg) | 0.35 | 0.35 | - | ok |
| share of the game stalled on energy | 0.77 | 0.61 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.17 | 0.21 | - | ok |
| share of the game stalled on metal | 0.65 | 0.52 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | -2.71 | -4.61 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.17 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.25 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.25 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.00 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 7.09 | 51.15 | - | ok |
| same costly building started again unpaid /10min | 0.94 | 2.40 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.42 | 0.56 | - | FAIL (worse than release, 100% of resamples) |
| extractor share of the board, min 4-12 (neg) | 0.43 | 0.55 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 5.07 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their basic towers killed /10min (neg) | -0.94 | -7.29 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.32 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 360.42 | 494.38 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 271.88 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| gun metal with no construction turret in reach, min 10-20 | 0.52 | 0.83 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (51)** over 1 games (4 of our seats, 4 release seats); 37 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.29 (run `python tools/anomaly.py build`)
```
