<!-- meta {"date": "2026-12-19", "topic": "constructors", "title": "1v1 vs v0.5.28, four maps: extractor price with the hands lost per rebuy and guns held against the raid wave", "games": 8, "W": 0, "L": 0, "w": 0, "l": 8, "inc20": 0.41, "verdict": "Worse: income at minute 20 ours/theirs x0.50 over 8 games (27/88, 48/137, 95/118, 56/107, 40/60, 49/97, 84/186, 64/132) vs x0.82 the batch before (4 games) and x0.73 (8 games); extractors at 20 min 24-47 vs 30-57. Hand cost read 20-64 metal per extractor lost, small; the guarded-spot discount is the likely cause. Cover part removed."} -->
# 1v1 vs v0.5.28, four maps: extractor price with the hands lost per rebuy and guns held against the raid wave

- **Date:** 2026-12-19
- **Topic:** constructors
- **Purpose:** Extractor price given two missing costs: (1) each extractor death also costs the constructors lost on extractor errands, measured this game (metal of constructors whose last job was an extractor, per extractor lost); (2) a spot with a gun in reach keeps only what its guns hold against the raid wave, 1 - (1 - keep bare) x (1 - coverM/wave), the loss the guard price already uses (was: kept whole).
- **Result:** 8 games: won 0, lost 0, timeouts ahead 0, behind 8; income at 20 min x0.41 ours/theirs
- **Verdict:** Worse: income at minute 20 ours/theirs x0.50 over 8 games (27/88, 48/137, 95/118, 56/107, 40/60, 49/97, 84/186, 64/132) vs x0.82 the batch before (4 games) and x0.73 (8 games); extractors at 20 min 24-47 vs 30-57. Hand cost read 20-64 metal per extractor lost, small; the guarded-spot discount is the likely cause. Cover part removed.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexunlock-lane-unlock-standard = `2f65bd14bd+3104044e1b6e` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.26 | 2f65bd14bd+3104044e1b6e, 3808f5663a+9d4856ba76ea | `matches/20261219-155813-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.57 | 2f65bd14bd+3104044e1b6e, 3808f5663a+9d4856ba76ea | `matches/20261219-155943-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.60 | 2f65bd14bd+3104044e1b6e, 3808f5663a+9d4856ba76ea | `matches/20261219-160113-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.33 | 2f65bd14bd+3104044e1b6e, 3808f5663a+9d4856ba76ea | `matches/20261219-160243-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.49 | 2f65bd14bd+3104044e1b6e, 3808f5663a+9d4856ba76ea | `matches/20261219-160804-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.41 | 2f65bd14bd+3104044e1b6e, 3808f5663a+9d4856ba76ea | `matches/20261219-160934-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.49 | 2f65bd14bd+3104044e1b6e, 3808f5663a+9d4856ba76ea | `matches/20261219-161104-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.29 | 2f65bd14bd+3104044e1b6e, 3808f5663a+9d4856ba76ea | `matches/20261219-161234-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.86 | 3.21 | - | worse, within noise (66% of resamples) |
| t2->4th moho (min) | 4.69 | 6.49 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.29 | 0.00 | ok |
| -income at T2 start | -26.90 | -27.46 | - | ok |
| adv plant frame x | - | 1.57 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.37 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.50 | 0.00 | ok |
| lone t2 con minutes | 0.33 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 2.57 | 2.47 | - | ok |
| no t2 by minute 20 | 0.25 | - | - | n/a |
| frozen minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.00 | 1.06 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.88 | 3.62 | - | FAIL (worse than release, 96% of resamples) |
| mex lost to ticks by 10 min | 0.62 | 0.25 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.50 | 0.30 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.62 | 0.37 | 0.00 | FAIL (worse than release, 99% of resamples) |
| metal spilled from a full bank | 0.01 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 310.41 | 396.68 | - | ok |
| second advanced plant framed before the first stood | 0.25 | 0.12 | 0.00 | worse, within noise (67% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 1.00 | 0.00 | ok |
| ground guns at home by minute 5 | 0.75 | 1.25 | - | ok |
| metal in ground guns at home by minute 5 | 67.50 | 151.88 | - | ok |
| radars and ground guns standing by minute 2 | 0.50 | 0.75 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -308.12 | -423.75 | - | worse, within noise (73% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.88 | 4.12 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 46.25 | 306.25 | - | ok |
| extractors short of the opponent at minute 5 | 5.62 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 1.62 | 0.25 | - | worse, within noise (61% of resamples) |
| walkers called back before reaching their site by minute 15 | 21.88 | 65.62 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.12 | 1.00 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.80 | 2.52 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -0.33 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -0.67 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 1.25 | 9.38 | - | ok |
| nano turrets started beside two open nano frames | 0.50 | 3.75 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.97 | 6.26 | - | ok |
| basic plants framed by minute 6 | 1.12 | 1.12 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.49 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.12 | 0.12 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 105.00 | 542.50 | - | ok |
| constructors owed an escort that hold one (neg) | -0.44 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.62 | 0.12 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 366.00 | 166.60 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.38 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.50 | 0.53 | - | ok |
| raider repeat kills /10min | 8.06 | 9.38 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -10.00 | -10.69 | - | ok |
| their army / ours, 8-12 min | 0.52 | 0.64 | - | ok |
| lost per killed | 1.39 | 1.56 | - | ok |
| reclaimed / killed (neg) | -0.27 | -0.28 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -6.00 | - | FAIL (worse than release, 98% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.02 | 0.00 | ok, short of aim |
| army lost outgunned | 0.33 | 0.45 | - | ok |
| army joins fights late | 0.19 | 0.18 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 137.81 | 17.36 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 1.00 | 5.67 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.79 | 0.89 | - | ok |
| building metal killed beside an idle escort | 0.34 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.31 | 0.35 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.50 | 0.97 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.80 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.23 | 0.27 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.25 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.08 | 0.07 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.50 | 1.00 | 0.00 | worse, within noise (56% of resamples) |
| plant frames started within 90 s of another | 0.62 | 0.00 | 0.00 | worse, within noise (59% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.13 | 0.14 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.83 | 0.52 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.99 | 2.58 | - | worse, within noise (78% of resamples) |
| advanced constructor elections to repair or reclaim | 0.80 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.09 | 0.09 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.12 | 0.23 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.06 | - | ok |
| army idle in our base while their army is in it | 0.40 | 0.32 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.03 | - | ok |
| -scouts and radar planes built /10min | -1.81 | -7.85 | - | FAIL (worse than release, 99% of resamples) |
| -army share in attack groups, min 10-20 | 0.13 | 0.20 | - | worse, within noise (62% of resamples) |
| -fighters guarding per bomber sortie | 0.00 | -0.14 | - | ok |
| minutes without a land lab | 0.24 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 5.50 | 7.75 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 96.02 | 113.43 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.75 | -9.38 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1537.50 | -1032.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.41 | -7.87 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.62 | 5.88 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.11 | 0.05 | 0.00 | worse, within noise (74% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.25 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.29 | 1.38 | - | ok |
| defence under half its target while buildings die | 0.35 | 0.23 | 0.00 | worse, within noise (56% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.37 | 0.40 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.00 | 0.00 | 0.00 | ok |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 15.72 | 16.79 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.88 | 0.21 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.67 | 0.57 | - | worse, within noise (63% of resamples) |
| strike wing size at first contact (neg) | -1.50 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.00 | 0.00 | 0.00 | ok |
| strike metal lost in known anti-air, wing outweighed | 0.14 | 0.00 | 0.00 | worse, within noise (71% of resamples) |
| ground given up share | 0.27 | 0.16 | 0.00 | FAIL (worse than release, 90% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.34 | -1.21 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.62 | 0.64 | - | ok |
| army share (neg) | 0.38 | 0.34 | - | ok |
| share of the game stalled on energy | 0.52 | 0.48 | - | ok |
| share of the first 4 minutes stalled on energy | 0.36 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.43 | 0.42 | - | ok |
| -log income at 20 | -3.76 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.03 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.50 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 42.29 | - | ok |
| same costly building started again unpaid /10min | 0.06 | 1.11 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.36 | 0.64 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.41 | 0.21 | 0.00 | worse, within noise (63% of resamples) |
| their basic towers killed /10min (neg) | -1.94 | -2.99 | - | worse, within noise (70% of resamples) |
| largest unit type, share of army metal | 0.39 | 0.32 | - | worse, within noise (82% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 263.75 | 597.22 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (20)** over 8 games (8 of our seats, 8 release seats); 37 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
