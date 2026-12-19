<!-- meta {"date": "2026-12-19", "topic": "constructors", "title": "1v1 vs v0.5.28, four maps: extractor rebuy priced with the hands lost on extractor errands", "games": 4, "W": 0, "L": 1, "w": 0, "l": 3, "inc20": 0.69, "verdict": "No harm: income at minute 20 ours/theirs x0.80 (50/68, 61/81, 155/136, 38/92) vs x0.82 the batch before the change."} -->
# 1v1 vs v0.5.28, four maps: extractor rebuy priced with the hands lost on extractor errands

- **Date:** 2026-12-19
- **Topic:** constructors
- **Purpose:** Extractor rebuy priced with the constructors lost on extractor errands: per extractor lost this game, the metal of constructors whose last job was an extractor, added to each death's cost in PnBareKeep (the guarded-spot discount of the batch before removed).
- **Result:** 4 games: won 0, lost 1, timeouts ahead 0, behind 3; income at 20 min x0.69 ours/theirs
- **Verdict:** No harm: income at minute 20 ours/theirs x0.80 (50/68, 61/81, 155/136, 38/92) vs x0.82 the batch before the change. Comet Catcher lost at 19.4 min: army lead theirs from minute 10, income lead from 16; 22.4k lost in the last two minutes, commander caught 1,158 from home retreating at 8% health by 23 T1 units.
- **Game build tested:** test-32279-1d0dc3b (4 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (4 games); Apexunlock-lane-unlock-standard = `2f65bd14bd+c1b610ac8914` (4 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.90 | 2f65bd14bd+c1b610ac8914, 3808f5663a+9d4856ba76ea | `matches/20261219-161647-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.49 | 2f65bd14bd+c1b610ac8914, 3808f5663a+9d4856ba76ea | `matches/20261219-161817-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.75 | 2f65bd14bd+c1b610ac8914, 3808f5663a+9d4856ba76ea | `matches/20261219-161947-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | L | 19.4 | - | 2f65bd14bd+c1b610ac8914, 3808f5663a+9d4856ba76ea | `matches/20261219-162117-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.21 | 2.83 | - | ok |
| t2->4th moho (min) | 3.80 | 3.61 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | 0.37 | 0.00 | worse, within noise (45% of resamples) |
| -income at T2 start | -30.15 | -43.51 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | - | 1.78 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.13 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.50 | 0.00 | ok |
| lone t2 con minutes | 0.50 | 0.50 | 0.00 | ok, short of aim |
| base lost /covered min | - | 225.00 | 0.00 | n/a |
| oldest plant order min | 2.67 | 2.45 | - | ok |
| no t2 by minute 20 | 0.00 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.00 | 1.50 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.25 | 0.00 | 0.00 | worse, within noise (69% of resamples) |
| commander about-turns, minutes 0-10 | 6.75 | 2.00 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.25 | 0.00 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.51 | 0.24 | - | FAIL (worse than release, 96% of resamples) |
| outlying extractors with no turret | 0.58 | 0.30 | 0.00 | FAIL (worse than release, 95% of resamples) |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 380.80 | 636.36 | - | ok |
| second advanced plant framed before the first stood | 0.50 | 0.00 | 0.00 | FAIL (worse than release, 94% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.67 | 0.00 | ok |
| ground guns at home by minute 5 | 0.75 | 1.25 | - | ok |
| metal in ground guns at home by minute 5 | 67.50 | 138.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.25 | 0.50 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -365.00 | -167.50 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.25 | 5.00 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 115.00 | 277.50 | - | ok |
| extractors short of the opponent at minute 5 | 5.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.75 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 17.75 | 53.75 | - | ok |
| radar and construction turrets placed before the fourth generator | 2.75 | 0.75 | - | worse, within noise (71% of resamples) |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.91 | 3.38 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | 0.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 0.00 | 4.25 | - | ok |
| nano turrets started beside two open nano frames | 2.00 | 3.25 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 6.84 | 3.39 | - | worse, within noise (81% of resamples) |
| basic plants framed by minute 6 | 1.25 | 1.00 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.56 | 0.03 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.25 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 168.75 | 211.25 | - | ok |
| constructors owed an escort that hold one (neg) | -0.53 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.50 | 0.25 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 228.00 | 161.00 | - | FAIL (worse than release, 100% of resamples) |
| economy metal with no gun reaching it | 0.34 | 0.13 | - | FAIL (worse than release, 99% of resamples) |
| gun metal guarding less than its cost | 0.54 | 0.56 | - | ok |
| raider repeat kills /10min | 4.22 | 11.39 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -12.46 | -8.19 | - | ok |
| their army / ours, 8-12 min | 0.63 | 0.47 | - | ok |
| lost per killed | 1.77 | 2.72 | - | ok |
| reclaimed / killed (neg) | -0.29 | -0.31 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -6.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.41 | - | ok |
| army joins fights late | 0.26 | 0.25 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 121.72 | 14.44 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.63 | 2.27 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.74 | 0.89 | - | ok |
| building metal killed beside an idle escort | 0.12 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.38 | 0.56 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 1.15 | 0.97 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.82 | 0.69 | 0.00 | worse, within noise (64% of resamples) |
| tower frames started and never finished | 0.18 | 0.17 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.25 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | - | 0.00 | 0.00 | n/a |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.04 | 0.10 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.67 | 2.33 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 1.50 | 1.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.19 | 0.16 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.50 | 0.00 | FAIL (worse than release, 90% of resamples) |
| minutes until a lost extractor spot is retaken | 3.18 | 2.12 | - | worse, within noise (55% of resamples) |
| advanced constructor elections to repair or reclaim | - | 0.06 | - | n/a |
| buildings killed unanswered | 0.10 | 0.27 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.33 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.07 | - | ok |
| army idle in our base while their army is in it | 0.49 | 0.37 | - | worse, within noise (54% of resamples) |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.09 | 0.00 | - | ok |
| -scouts and radar planes built /10min | -3.75 | -4.58 | - | ok |
| -army share in attack groups, min 10-20 | 0.06 | 0.18 | - | worse, within noise (68% of resamples) |
| -fighters guarding per bomber sortie | -0.28 | -0.85 | - | worse, within noise (84% of resamples) |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 7.00 | 7.25 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 101.29 | 108.65 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.00 | -9.75 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1850.00 | -1717.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.14 | -11.14 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 6.50 | 5.25 | 0.00 | worse, within noise (57% of resamples) |
| share of started buildings dropped | 0.13 | 0.09 | 0.00 | worse, within noise (52% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.50 | 1.50 | - | ok |
| defence under half its target while buildings die | 0.22 | 0.32 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.33 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 7.12 | 15.62 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.55 | 0.63 | - | ok |
| air kills worth less than the plane | 0.76 | 0.91 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.15 | 0.26 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.33 | 0.11 | 0.00 | worse, within noise (67% of resamples) |
| ground given up share | 0.17 | 0.26 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.59 | -1.03 | - | worse, within noise (88% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.25 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | worse, within noise (73% of resamples) |
| ground cleared then not built on | 0.25 | 0.00 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.67 | 0.61 | - | ok |
| army share (neg) | 0.36 | 0.30 | - | ok |
| share of the game stalled on energy | 0.47 | 0.49 | - | ok |
| share of the first 4 minutes stalled on energy | 0.33 | 0.02 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on metal | 0.41 | 0.41 | - | ok |
| -log income at 20 | -3.92 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.08 | - | FAIL (worse than release, 100% of resamples) |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.50 | 1.00 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.37 | 28.95 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.69 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.37 | 0.63 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.68 | 1.14 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.57 | -1.81 | - | ok |
| largest unit type, share of army metal | 0.37 | 0.34 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 152.50 | 775.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.75 | 0.50 | - | ok |

Contract: **FAIL (17)** over 4 games (4 of our seats, 4 release seats); 37 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
