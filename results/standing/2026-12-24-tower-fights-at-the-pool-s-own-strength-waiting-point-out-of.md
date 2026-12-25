<!-- meta {"date": "2026-12-24", "topic": "standing", "title": "Tower fights at the pool's own strength, waiting point out of fire it cannot beat", "games": 2, "W": 0, "L": 0, "w": 0, "l": 2, "inc20": 0.89, "verdict": "Game 1 (waiting point alone): no gain, 58% of lost army metal went to towers and we lost 3.79 per metal killed. Game 2 (both): towers passed over in 206 of 239 pick samples; lost per killed 0.51 against the release's 1.27; income at minute 14 241 against 254 (previous build 156 against 339); extractors alive at minute 12 35 against 34. One game each, 16 minutes, no winner. Rez bots are the next leak: about 34 lost by minute 12."} -->
# Tower fights at the pool's own strength, waiting point out of fire it cannot beat

- **Date:** 2026-12-24
- **Topic:** standing
- **Purpose:** Against v0.5.28 only 28 of 52 extractors built were alive at minute 12 and 4,800 metal of army died at their forward towers by minute 10. Game 1: the defend pool's waiting point skips metal clusters where fire beats the pool. Game 2: adds that a tower near our base is fought at the pool's own strength, not at the fourfold home odds kept for enemies that walk.
- **Result:** 2 games: won 0, lost 0, timeouts ahead 0, behind 2; income at 20 min x0.89 ours/theirs
- **Verdict:** Game 1 (waiting point alone): no gain, 58% of lost army metal went to towers and we lost 3.79 per metal killed. Game 2 (both): towers passed over in 206 of 239 pick samples; lost per killed 0.51 against the release's 1.27; income at minute 14 241 against 254 (previous build 156 against 339); extractors alive at minute 12 35 against 34. One game each, 16 minutes, no winner. Rez bots are the next leak: about 34 lost by minute 12.
- **Game build tested:** test-32305-b6ea122 (2 games) | **his lobby's build:** test-32362-9633836
- **Ours:** Apexgant-lane-gant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (2 games); Apexgant-lane-gant-standard = `46ebda7959+20d00caccaca` (1 games); Apexgant-lane-gant-standard = `46ebda7959+db8ecd1e2904` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Cortex; **bonus:** 50; **time cap:** 16 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgant:lane-gant:standard --b Apex:v0.5.28:standard --map Comet Catcher Remake 1.8 --per-side 4 --sides Cortex,Cortex --handicap 50 --minutes 16 --speed 20`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 16.0 | x0.79 | 3808f5663a+9d4856ba76ea, 46ebda7959+db8ecd1e2904 | `matches/20261225-075107-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |
| 1 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 16.0 | x0.99 | 3808f5663a+9d4856ba76ea, 46ebda7959+20d00caccaca | `matches/20261225-075944-Apexgant-lane-gant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.04 | 1.80 | - | ok |
| t2->4th moho (min) | 2.04 | 4.14 | 3.00 | ok |
| lab-job leaves/job | 1.00 | 0.42 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -31.60 | -24.57 | - | ok |
| adv plant frame x | - | 1.02 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.30 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.00 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | 129.75 | 0.00 | 0.00 | ok, short of aim |
| oldest plant order min | 2.87 | 1.72 | - | worse, within noise (74% of resamples) |
| no t2 by minute 20 | - | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.12 | 0.75 | - | ok |
| com lost on their half | 0.00 | 0.12 | 0.00 | ok |
| commander lost anywhere | 0.12 | 0.12 | 0.00 | ok, short of aim |
| commander about-turns, minutes 0-10 | 6.50 | 4.38 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.13 | 0.10 | - | ok |
| minute the commander first stood a quarter of the way out | 7.31 | 5.50 | - | FAIL (worse than release, 100% of resamples) |
| free extractor spots the commander walked past, minutes 1-8 | 7.50 | 8.50 | - | ok |
| commander's sideways distance from the line toward the enemy, minutes 1-10 | 682.54 | 722.63 | - | ok |
| share of seats whose commander went a quarter of the way out by minute 6 (neg) | 0.25 | 0.62 | - | worse, within noise (76% of resamples) |
| seconds the start stood with no gun after the commander left | 0.00 | 2.03 | - | ok |
| their gun-minutes on our ground by 20 | 6.00 | 8.00 | - | ok |
| their extractors on our ground at minute 10 | 0.50 | 2.00 | 0.00 | ok, short of aim |
| constructor trips over a minute, min 0-10 | 19.62 | - | - | n/a |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.21 | 0.10 | - | worse, within noise (80% of resamples) |
| outlying extractors with no turret | 0.32 | 0.23 | 0.00 | ok, short of aim |
| metal spilled from a full bank | 0.00 | 0.00 | - | ok |
| mean metal banked, minutes 2 to 15 | 79.47 | 539.72 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.14 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.62 | 0.25 | 0.00 | worse, within noise (67% of resamples) |
| ground guns at home by minute 5 | 4.38 | 4.12 | - | ok |
| metal in ground guns at home by minute 5 | 433.12 | 423.75 | - | ok |
| radars and ground guns standing by minute 2 | 2.12 | 1.88 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -462.50 | -528.75 | - | worse, within noise (76% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.75 | 4.62 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 391.25 | 196.25 | - | FAIL (worse than release, 100% of resamples) |
| extractors short of the opponent at minute 5 | 1.88 | 0.50 | 0.00 | worse, within noise (72% of resamples) |
| extractor trips dropped by minute 5 | 3.62 | 0.50 | - | FAIL (worse than release, 100% of resamples) |
| walkers called back before reaching their site by minute 15 | 31.25 | 105.75 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.62 | 1.12 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 4.67 | 1.30 | - | FAIL (worse than release, 100% of resamples) |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 1.12 | 1.38 | - | ok |
| nano turrets started beside two open nano frames | 1.88 | 1.88 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.56 | 7.33 | - | ok |
| basic plants framed by minute 6 | 1.00 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.48 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 193.75 | 123.12 | - | worse, within noise (74% of resamples) |
| constructors owed an escort that hold one (neg) | -0.69 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | - | - | 0.00 | n/a |
| seconds a fusion takes to build | 322.00 | 181.50 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.05 | 0.12 | - | ok |
| gun metal guarding less than its cost | 0.14 | 0.50 | - | ok |
| raider repeat kills /10min | 2.13 | 1.96 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -5.88 | -8.93 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.66 | 1.32 | - | ok |
| lost per killed | 2.94 | 0.59 | - | worse, within noise (75% of resamples) |
| reclaimed / killed (neg) | -0.21 | -0.19 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -4.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.08 | 0.07 | 0.00 | ok, short of aim |
| army lost outgunned | 0.53 | 0.59 | - | ok |
| army joins fights late | 0.27 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 14.61 | 16.25 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.81 | 0.76 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.59 | 0.54 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.27 | 0.71 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.76 | 0.42 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.23 | 0.30 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.12 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.01 | 0.23 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.17 | 1.50 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.88 | 0.75 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.02 | 0.30 | - | FAIL (worse than release, 100% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.50 | 0.19 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 2.64 | 2.57 | - | ok |
| advanced constructor elections to repair or reclaim | 1.00 | 0.11 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.07 | 0.11 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.04 | 0.21 | 0.00 | ok, short of aim |
| army off the line | 0.22 | 0.22 | - | ok |
| army metal standing far from every building of our side | 0.04 | 0.07 | - | ok |
| army metal standing in the middle of the map | 0.10 | 0.40 | - | ok |
| minute the army first reached the enemy start nearest its own | 4.12 | 3.62 | - | ok |
| share of army metal lost to enemy towers by minute 20 | 0.44 | 0.35 | - | worse, within noise (72% of resamples) |
| army idle in our base while their army is in it | 0.26 | 0.19 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.00 | - | ok |
| -scouts and radar planes built /10min | -0.27 | 0.00 | - | ok |
| -army share in attack groups, min 10-20 | 0.05 | 0.05 | - | ok |
| -fighters guarding per bomber sortie | 0.00 | 0.00 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 12.50 | 7.88 | - | FAIL (worse than release, 100% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 69.62 | 79.58 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.12 | -6.00 | - | worse, within noise (75% of resamples) |
| army when the advanced lab starts (neg) | -550.00 | -350.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -7.27 | -7.16 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 3.50 | 3.25 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.12 | 0.07 | 0.00 | worse, within noise (78% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.00 | 1.25 | - | ok |
| defence under half its target while buildings die | 0.28 | 0.23 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | -0.10 | 0.00 | ok |
| wiped bomber runs | - | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 20.44 | 25.18 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.43 | 0.40 | - | ok |
| air kills worth less than the plane | 0.60 | 0.64 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.25 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 1.00 | 0.50 | 0.00 | worse, within noise (64% of resamples) |
| ground given up share | 0.04 | 0.04 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.76 | -0.82 | - | ok |
| advanced lab copies before the gantry | 0.00 | - | 0.00 | n/a |
| first gantry order minute | 16.00 | - | - | n/a |
| ground cleared then not built on | 0.25 | 0.50 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.64 | 0.61 | - | ok |
| army share (neg) | 0.38 | 0.34 | - | ok |
| share of the game stalled on energy | 0.74 | 0.43 | - | FAIL (worse than release, 100% of resamples) |
| share of the first 4 minutes stalled on energy | 0.10 | 0.15 | - | ok |
| share of the game stalled on metal | 0.70 | 0.28 | - | FAIL (worse than release, 100% of resamples) |
| -log income at 20 | - | - | - | n/a |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.00 | 0.25 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.75 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 38.88 | - | ok |
| same costly building started again unpaid /10min | 2.30 | 1.61 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor share, team game, min 8-20 (neg) | 0.49 | 0.51 | - | ok |
| extractor share of the board, min 4-12 (neg) | 0.48 | 0.52 | - | worse, within noise (74% of resamples) |
| enemy buildings on our half, min 5-20 | 0.86 | 0.41 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.97 | -2.50 | - | ok |
| largest unit type, share of army metal | 0.40 | 0.37 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 460.71 | 435.71 | 0.00 | ok, short of aim |
| ground guns placed before the first plant | 0.00 | 0.00 | 0.00 | ok |
| gun metal lost to longer-ranged killers /10min | 68.64 | 65.62 | - | ok |
| gun metal with no construction turret in reach, min 10-20 | 0.41 | 0.84 | - | ok |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (19)** over 2 games (8 of our seats, 8 release seats); 35 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
