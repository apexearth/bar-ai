<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Diagnostic: c367a495 without its economy saving ramp, six maps", "games": 12, "W": 3, "L": 0, "w": 6, "l": 3, "inc20": 1.28, "verdict": "Culprit found: 9 of 12 ahead (won 3, lost 0), x1.28 -- b9ef02ff's level exactly. The economy saving ramp is c367a495's whole drop."} -->
# Diagnostic: c367a495 without its economy saving ramp, six maps

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** Does the ramp account for c367a495's whole drop from b9ef02ff? c367a495 with the ramp off, 12-17 six maps, 25 min, +0.
- **Result:** 12 games: won 3, lost 0, timeouts ahead 6, behind 3; income at 20 min x1.28 ours/theirs
- **Verdict:** Culprit found: 9 of 12 ahead (won 3, lost 0), x1.28 -- b9ef02ff's level exactly. The economy saving ramp is c367a495's whole drop.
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
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 25.0 | x2.04 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-224734-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | Great Divide V1 | Cortex | None | 0 | w | 25.0 | x0.71 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-224904-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Altair_Crossing_V4.1 | Cortex | None | 0 | W | 16.05 | - | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-225035-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | Glacier Pass 1.2 | Cortex | None | 0 | W | 12.04 | - | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-225205-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 4 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 25.0 | x1.17 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-225335-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 5 | Carrot Mountains v2.0 | Cortex | None | 0 | l | 25.0 | x0.91 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-225506-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 6 | Red Comet Remake 1.8 | Cortex | None | 0 | w | 25.0 | x1.14 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-225837-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 7 | Great Divide V1 | Cortex | None | 0 | w | 25.0 | x1.04 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-230107-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 8 | Altair_Crossing_V4.1 | Cortex | None | 0 | l | 25.0 | x0.64 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-230239-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 9 | Glacier Pass 1.2 | Cortex | None | 0 | W | 19.43 | - | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-230409-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 10 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 25.0 | x4.09 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-230540-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 11 | Carrot Mountains v2.0 | Cortex | None | 0 | w | 25.0 | x1.88 | 23ef664487, 3808f5663a+9d4856ba76ea | `matches/20261219-230811-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.14 | 4.73 | - | ok |
| t2->4th moho (min) | 6.73 | 8.25 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | 0.42 | 0.00 | ok, short of aim |
| -income at T2 start | -26.40 | -22.65 | - | ok |
| adv plant frame x | 5.04 | 2.13 | 1.50 | FAIL (worse than release, 96% of resamples) |
| near-done /10k built | 0.00 | 0.22 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.50 | 0.00 | ok |
| lone t2 con minutes | 0.20 | 1.40 | 0.00 | ok, short of aim |
| base lost /covered min | - | 120.54 | 0.00 | n/a |
| oldest plant order min | 2.95 | 3.23 | - | ok |
| no t2 by minute 20 | 0.11 | 0.00 | - | worse, within noise (48% of resamples) |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 1.00 | 1.12 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.17 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 4.25 | 3.83 | - | ok |
| -commander forward share, min 4-10 | 0.10 | 0.19 | - | worse, within noise (76% of resamples) |
| mex lost to ticks by 10 min | 0.00 | 0.00 | 0.00 | ok |
| extractors with no turret reaching them | 0.58 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.74 | 0.26 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.03 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 445.51 | 424.71 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.00 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.22 | 0.58 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.50 | 2.83 | - | ok |
| metal in ground guns at home by minute 5 | 45.00 | 348.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 1.08 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -306.67 | -532.50 | - | FAIL (worse than release, 94% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.17 | 5.33 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 322.50 | 119.17 | - | FAIL (worse than release, 100% of resamples) |
| extractors short of the opponent at minute 5 | 2.17 | 0.67 | 0.00 | worse, within noise (64% of resamples) |
| extractor trips dropped by minute 5 | 0.67 | 0.25 | - | ok |
| walkers called back before reaching their site by minute 15 | 26.58 | 40.75 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.25 | 1.33 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.92 | 1.48 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -2.17 | -3.00 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.50 | -3.67 | - | worse, within noise (46% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 8.42 | 3.17 | - | FAIL (worse than release, 98% of resamples) |
| nano turrets started beside two open nano frames | 2.00 | 1.17 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.01 | 5.12 | - | ok |
| basic plants framed by minute 6 | 1.00 | 1.08 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.52 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.17 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 340.00 | 139.17 | - | FAIL (worse than release, 97% of resamples) |
| constructors owed an escort that hold one (neg) | -0.61 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.20 | 0.60 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 245.10 | 228.90 | - | ok |
| economy metal with no gun reaching it | 0.42 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.52 | 0.43 | - | ok |
| raider repeat kills /10min | 9.54 | 8.11 | 0.00 | worse, within noise (66% of resamples) |
| their mex killed /10min (neg) | -8.55 | -13.84 | - | FAIL (worse than release, 96% of resamples) |
| their army / ours, 8-12 min | 0.47 | 1.26 | - | ok |
| lost per killed | 1.60 | 1.58 | - | ok |
| reclaimed / killed (neg) | -0.37 | -0.30 | - | ok |
| bare-hands minutes | 0.00 | 0.50 | 0.00 | ok |
| mex done by 3 min (neg) | -4.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.35 | 0.49 | - | ok |
| army joins fights late | 0.28 | 0.20 | - | worse, within noise (82% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 2.91 | 14.62 | - | ok |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.43 | 1.47 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.72 | 0.67 | - | ok |
| building metal killed beside an idle escort | 0.24 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 1.32 | 1.01 | 0.00 | worse, within noise (60% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.11 | 1.30 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.96 | 0.57 | 0.00 | FAIL (worse than release, 100% of resamples) |
| tower frames started and never finished | 0.22 | 0.23 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.83 | 0.00 | 0.00 | worse, within noise (84% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.07 | 0.11 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.22 | 1.17 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.83 | 0.92 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.31 | 0.10 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.76 | 0.49 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 3.75 | 3.93 | - | ok |
| advanced constructor elections to repair or reclaim | 0.56 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.08 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.15 | 0.00 | ok, short of aim |
| army off the line | 0.10 | 0.07 | - | ok |
| army idle in our base while their army is in it | 0.29 | 0.25 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.21 | 0.07 | - | ok |
| -scouts and radar planes built /10min | -1.15 | -2.78 | - | worse, within noise (59% of resamples) |
| -army share in attack groups, min 10-20 | 0.21 | 0.16 | - | ok |
| -fighters guarding per bomber sortie | -0.26 | -0.11 | - | ok |
| minutes without a land lab | 0.00 | 0.01 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 9.17 | 9.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 66.69 | 71.24 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.33 | -6.83 | - | worse, within noise (84% of resamples) |
| army when the advanced lab starts (neg) | -630.00 | -280.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.13 | -7.95 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 6.83 | 7.67 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.13 | 0.13 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.67 | 0.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.27 | 1.45 | - | ok |
| defence under half its target while buildings die | 0.41 | 0.22 | 0.00 | FAIL (worse than release, 94% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.90 | 0.00 | ok |
| wiped bomber runs | 0.25 | 0.43 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | 0.00 | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.99 | 8.04 | 0.00 | worse, within noise (60% of resamples) |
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
| air metal lost, share of air trade | 0.57 | 0.77 | - | ok |
| air kills worth less than the plane | 0.69 | 0.81 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.25 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.18 | 0.34 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.14 | 0.39 | 0.00 | ok, short of aim |
| ground given up share | 0.16 | 0.20 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.08 | -1.27 | - | worse, within noise (68% of resamples) |
| advanced lab copies before the gantry | 0.09 | 0.55 | 0.00 | ok, short of aim |
| first gantry order minute | 24.00 | 24.00 | - | ok |
| ground cleared then not built on | 0.08 | 0.17 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.76 | 0.71 | - | ok |
| army share (neg) | 0.48 | 0.41 | - | ok |
| share of the game stalled on energy | 0.43 | 0.68 | - | ok |
| share of the first 4 minutes stalled on energy | 0.13 | 0.16 | - | ok |
| share of the game stalled on metal | 0.32 | 0.55 | - | ok |
| -log income at 20 | -4.26 | -3.95 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | 0.17 | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.08 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.83 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 2.01 | 45.14 | - | ok |
| same costly building started again unpaid /10min | 0.30 | 0.28 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.53 | 0.47 | - | ok |
| enemy buildings on our half, min 5-20 | 0.69 | 2.26 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -5.41 | -1.65 | - | ok |
| largest unit type, share of army metal | 0.30 | 0.29 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 604.17 | 495.83 | 0.00 | ok, short of aim |
| games won or ahead | 0.75 | 0.50 | - | ok |

Contract: **FAIL (14)** over 12 games (12 of our seats, 12 release seats); 39 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
