<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Bisect: 12-18 morning scripts (c367a495) on today's DLL, six maps", "games": 12, "W": 0, "L": 3, "w": 5, "l": 4, "inc20": 0.58, "verdict": "Bad: 5 of 12 ahead, 3 lost, x0.58. With b9ef02ff good, the first drop is 520b260d (nuke launch rate, inert in 25-minute games) or c367a495 itself; f87fe74b (x0.31) dropped further."} -->
# Bisect: 12-18 morning scripts (c367a495) on today's DLL, six maps

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Splitting the 9 commits between a283f17d (good) and f87fe74b (bad): the 12-18 10:45 planner commit (late air plants, economy by saving, the planner's site-safety test). 12-17 six maps, 25 min, +0.
- **Result:** 12 games: won 0, lost 3, timeouts ahead 5, behind 4; income at 20 min x0.58 ours/theirs
- **Verdict:** Bad: 5 of 12 ahead, 3 lost, x0.58. With b9ef02ff good, the first drop is 520b260d (nuke launch rate, inert in 25-minute games) or c367a495 itself; f87fe74b (x0.31) dropped further.
- **Game build tested:** test-32279-1d0dc3b (12 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (12 games); Apexnano-lane-nano-standard = `23ef664487` (12 games)
- **Maps:** Altair_Crossing_V4.1, Carrot Mountains v2.0, Comet Catcher Remake 1.8, Glacier Pass 1.2, Great Divide V1, Red Comet Remake 1.8
- **Sides:** Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 25 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.02 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-222403-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | w | 25.0 | x2.32 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-222533-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Altair_Crossing_V4.1 | Cortex | None | 0 | l | 25.0 | x0.57 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-222703-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | Glacier Pass 1.2 | Cortex | None | 0 | w | 25.0 | x0.23 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-222833-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x0.18 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-223003-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 5 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 25.0 | x0.34 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-223134-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 25.0 | x4.51 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-223304-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 7 | Great Divide V1 | Cortex | None | 0 | L | 16.25 | - | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-223434-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 8 | Altair_Crossing_V4.1 | Cortex | None | 0 | L | 13.12 | - | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-223608-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Cortex | None | 0 | l | 25.0 | x0.26 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-223735-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 10 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x0.64 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-223905-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 11 | Carrot Mountains v2.0 | Cortex | None | 0 | L | 24.83 | x0.29 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-224035-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.87 | 3.17 | - | FAIL (worse than release, 98% of resamples) |
| t2->4th moho (min) | 8.35 | 6.13 | 3.00 | worse, within noise (84% of resamples) |
| lab-job leaves/job | 0.00 | 0.33 | 0.00 | ok |
| -income at T2 start | -17.38 | -21.25 | - | worse, within noise (70% of resamples) |
| adv plant frame x | - | 1.45 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.11 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.60 | 0.00 | ok |
| lone t2 con minutes | 1.71 | 0.80 | 0.00 | ok, short of aim |
| base lost /covered min | 127.50 | 44.50 | 0.00 | ok, short of aim |
| oldest plant order min | 2.70 | 2.89 | - | ok |
| no t2 by minute 20 | 0.30 | 0.20 | - | ok |
| frozen minutes | 0.17 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.88 | 0.79 | - | ok |
| com lost on their half | 0.17 | 0.00 | 0.00 | worse, within noise (90% of resamples) |
| commander lost anywhere | 0.25 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| commander about-turns, minutes 0-10 | 4.92 | 3.17 | - | worse, within noise (89% of resamples) |
| -commander forward share, min 4-10 | 0.06 | 0.13 | - | worse, within noise (80% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.49 | 0.13 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.73 | 0.30 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.06 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 447.25 | 422.14 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.22 | 0.55 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.42 | 2.58 | - | ok |
| metal in ground guns at home by minute 5 | 46.25 | 300.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.67 | 1.08 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -530.83 | -376.67 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.58 | 6.67 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 57.50 | 130.83 | - | ok |
| extractors short of the opponent at minute 5 | 2.25 | 0.33 | 0.00 | worse, within noise (86% of resamples) |
| extractor trips dropped by minute 5 | 1.50 | 0.08 | - | worse, within noise (82% of resamples) |
| walkers called back before reaching their site by minute 15 | 13.58 | 39.83 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.33 | 1.42 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.21 | 1.74 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -0.22 | -0.50 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.22 | -1.00 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 2.75 | 4.50 | - | ok |
| nano turrets started beside two open nano frames | 1.83 | 3.92 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.02 | 4.36 | - | ok |
| basic plants framed by minute 6 | 1.67 | 1.08 | - | FAIL (worse than release, 90% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.12 | 0.23 | 0.00 | ok, short of aim |
| plants of ours sent for reclaim | 0.00 | 0.17 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 120.00 | 80.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.62 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.70 | 0.30 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 159.25 | 136.90 | - | ok |
| economy metal with no gun reaching it | 0.34 | 0.10 | - | FAIL (worse than release, 95% of resamples) |
| gun metal guarding less than its cost | 0.41 | 0.53 | - | ok |
| raider repeat kills /10min | 8.91 | 8.00 | 0.00 | worse, within noise (59% of resamples) |
| their mex killed /10min (neg) | -8.11 | -9.38 | - | ok |
| their army / ours, 8-12 min | 0.80 | 0.84 | - | ok |
| lost per killed | 2.32 | 1.32 | - | worse, within noise (82% of resamples) |
| reclaimed / killed (neg) | -0.31 | -0.34 | - | ok |
| bare-hands minutes | 0.17 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -4.00 | - | FAIL (worse than release, 98% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.05 | 0.00 | ok, short of aim |
| army lost outgunned | 0.35 | 0.40 | - | ok |
| army joins fights late | 0.26 | 0.20 | - | worse, within noise (54% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 5.40 | 11.60 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.10 | 3.50 | 0.00 | worse, within noise (71% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.64 | 0.70 | - | ok |
| building metal killed beside an idle escort | 0.28 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.73 | 0.50 | 0.00 | worse, within noise (54% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.90 | 0.83 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.64 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.30 | 0.18 | 0.00 | worse, within noise (66% of resamples) |
| half-built frames left with nobody building | 1.42 | 0.00 | 0.00 | FAIL (worse than release, 98% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.04 | 0.08 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.00 | 1.30 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 1.00 | 0.50 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.13 | 0.18 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.87 | 0.40 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 4.64 | 3.91 | - | ok |
| advanced constructor elections to repair or reclaim | 0.57 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.08 | 0.20 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.08 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.05 | - | ok |
| army idle in our base while their army is in it | 0.21 | 0.36 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.03 | 0.10 | - | ok |
| -scouts and radar planes built /10min | -0.95 | -0.17 | - | ok |
| -army share in attack groups, min 10-20 | 0.16 | 0.15 | - | ok |
| -fighters guarding per bomber sortie | -0.26 | -0.45 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 8.00 | 6.58 | - | worse, within noise (74% of resamples) |
| mean metal per army unit from T1 labs by minute 8 | 66.66 | 76.54 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.33 | -6.25 | - | FAIL (worse than release, 96% of resamples) |
| army when the advanced lab starts (neg) | -280.00 | -420.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -6.75 | -9.14 | - | FAIL (worse than release, 100% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 10.83 | 5.92 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of started buildings dropped | 0.32 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 1.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.30 | 1.33 | - | ok |
| defence under half its target while buildings die | 0.37 | 0.19 | 0.00 | worse, within noise (83% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 1.49 | 0.61 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.45 | 0.33 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.11 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 17.78 | 13.80 | 0.00 | FAIL (worse than release, 92% of resamples) |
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
| air metal lost, share of air trade | 0.68 | 0.69 | - | ok |
| air kills worth less than the plane | 0.73 | 0.79 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.20 | 0.07 | 0.00 | FAIL (worse than release, 90% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.21 | 0.26 | 0.00 | ok, short of aim |
| ground given up share | 0.16 | 0.17 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.21 | -0.92 | - | ok |
| advanced lab copies before the gantry | 0.00 | 0.18 | 0.00 | ok |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.00 | 0.42 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.78 | 0.65 | - | ok |
| army share (neg) | 0.50 | 0.40 | - | ok |
| share of the game stalled on energy | 0.46 | 0.50 | - | ok |
| share of the first 4 minutes stalled on energy | 0.27 | 0.12 | - | FAIL (worse than release, 97% of resamples) |
| share of the game stalled on metal | 0.38 | 0.38 | - | ok |
| -log income at 20 | -3.71 | -4.02 | - | worse, within noise (64% of resamples) |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.17 | 0.50 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 1.37 | 52.78 | - | ok |
| same costly building started again unpaid /10min | 0.50 | 0.59 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.47 | 0.53 | - | worse, within noise (74% of resamples) |
| enemy buildings on our half, min 5-20 | 1.32 | 1.30 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.35 | -2.71 | - | ok |
| largest unit type, share of army metal | 0.32 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 583.33 | 537.50 | 0.00 | ok, short of aim |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (19)** over 12 games (12 of our seats, 12 release seats); 42 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
