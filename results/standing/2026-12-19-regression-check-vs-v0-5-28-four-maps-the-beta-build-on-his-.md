<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Regression check vs v0.5.28, four maps: the beta build on his lane", "games": 8, "W": 2, "L": 0, "w": 0, "l": 6, "inc20": 0.54, "verdict": "2 wins (Red Comet, at 19.4 and 10.6 min) / 6 behind, income at 20 min x0.54; today's build x1.00, 3 ahead / 5 behind."} -->
# Regression check vs v0.5.28, four maps: the beta build on his lane

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** He asked whether recent changes made the code worse. Today's committed build and the beta build on his lane (scripts 00:26, DLL 00:33, 12-19) each played 8 games vs v0.5.28 on the same four maps (Red Comet, Tangerine, Supreme Isthmus v1.8, Comet Catcher), Cortex, +0, 20 minutes, launched together.
- **Result:** 8 games: won 2, lost 0, timeouts ahead 0, behind 6; income at 20 min x0.54 ours/theirs
- **Verdict:** 2 wins (Red Comet, at 19.4 and 10.6 min) / 6 behind, income at 20 min x0.54; today's build x1.00, 3 ahead / 5 behind.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexbeta-lane-beta-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexbeta-lane-beta-standard = `6d98a2f2ef+16eae5016402` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexbeta:lane-beta:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | W | 19.36 | - | 3808f5663a+9d4856ba76ea, 6d98a2f2ef+16eae5016402 | `matches/20261219-173120-Apexbeta-lane-beta-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.53 | 3808f5663a+9d4856ba76ea, 6d98a2f2ef+16eae5016402 | `matches/20261219-173250-Apexbeta-lane-beta-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.61 | 3808f5663a+9d4856ba76ea, 6d98a2f2ef+16eae5016402 | `matches/20261219-173420-Apexbeta-lane-beta-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.49 | 3808f5663a+9d4856ba76ea, 6d98a2f2ef+16eae5016402 | `matches/20261219-173550-Apexbeta-lane-beta-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | W | 10.62 | - | 3808f5663a+9d4856ba76ea, 6d98a2f2ef+16eae5016402 | `matches/20261219-173720-Apexbeta-lane-beta-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.32 | 3808f5663a+9d4856ba76ea, 6d98a2f2ef+16eae5016402 | `matches/20261219-173850-Apexbeta-lane-beta-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.74 | 3808f5663a+9d4856ba76ea, 6d98a2f2ef+16eae5016402 | `matches/20261219-174021-Apexbeta-lane-beta-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.68 | 3808f5663a+9d4856ba76ea, 6d98a2f2ef+16eae5016402 | `matches/20261219-174151-Apexbeta-lane-beta-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 2.97 | 3.19 | - | ok |
| t2->4th moho (min) | 3.01 | 6.40 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.00 | 0.33 | 0.00 | ok |
| -income at T2 start | -29.64 | -29.53 | - | ok |
| adv plant frame x | - | 1.22 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.59 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.43 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.29 | 0.00 | ok |
| base lost /covered min | - | - | 0.00 | n/a |
| oldest plant order min | 1.73 | 2.35 | - | ok |
| no t2 by minute 20 | 0.17 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.12 | 0.62 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.25 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.25 | 3.50 | - | FAIL (worse than release, 99% of resamples) |
| mex lost to ticks by 10 min | 0.88 | 0.12 | 0.00 | worse, within noise (55% of resamples) |
| extractors with no turret reaching them | 0.42 | 0.27 | - | worse, within noise (74% of resamples) |
| outlying extractors with no turret | 0.56 | 0.33 | 0.00 | FAIL (worse than release, 98% of resamples) |
| metal spilled from a full bank | 0.01 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 193.47 | 408.52 | - | ok |
| second advanced plant framed before the first stood | 0.29 | 0.12 | 0.00 | worse, within noise (60% of resamples) |
| no anti-air standing when enemy air came | 0.00 | 0.60 | 0.00 | ok |
| ground guns at home by minute 5 | 1.50 | 1.88 | - | ok |
| metal in ground guns at home by minute 5 | 135.00 | 273.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.75 | 0.75 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -366.25 | -263.12 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 4.39 | 4.75 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 28.75 | 178.75 | - | ok |
| extractors short of the opponent at minute 5 | 3.88 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.62 | 0.12 | - | ok |
| walkers called back before reaching their site by minute 15 | 16.50 | 57.62 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.12 | 0.88 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 0.42 | 3.13 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -3.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -4.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 2.25 | 5.25 | - | ok |
| nano turrets started beside two open nano frames | 0.00 | 3.38 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 6.29 | 5.99 | - | ok |
| basic plants framed by minute 6 | 1.38 | 1.25 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.56 | 0.10 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.00 | 0.12 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 111.25 | 108.75 | - | ok |
| constructors owed an escort that hold one (neg) | -0.43 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.43 | 0.00 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | - | 147.50 | - | n/a |
| economy metal with no gun reaching it | 0.25 | 0.16 | - | ok |
| gun metal guarding less than its cost | 0.55 | 0.56 | - | ok |
| raider repeat kills /10min | 6.69 | 7.47 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -8.75 | -8.97 | - | ok |
| their army / ours, 8-12 min | 0.62 | 0.54 | - | ok |
| lost per killed | 1.28 | 1.69 | - | ok |
| reclaimed / killed (neg) | -0.28 | -0.20 | - | ok |
| bare-hands minutes | 0.00 | 0.25 | 0.00 | ok |
| mex done by 3 min (neg) | -3.50 | -5.50 | - | worse, within noise (72% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.01 | 0.00 | ok, short of aim |
| army lost outgunned | 0.30 | 0.50 | - | ok |
| army joins fights late | 0.27 | 0.17 | - | worse, within noise (70% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 150.43 | 9.25 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.83 | 3.40 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.84 | 0.78 | - | ok |
| building metal killed beside an idle escort | 0.22 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.58 | 0.14 | 0.00 | worse, within noise (82% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.85 | 0.49 | 0.00 | worse, within noise (60% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.85 | 0.69 | 0.00 | worse, within noise (77% of resamples) |
| tower frames started and never finished | 0.22 | 0.16 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.25 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.03 | 0.04 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 0.75 | 1.60 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 1.75 | 0.25 | 0.00 | FAIL (worse than release, 94% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.11 | 0.10 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.67 | 0.41 | 0.00 | FAIL (worse than release, 96% of resamples) |
| minutes until a lost extractor spot is retaken | 3.43 | 2.26 | - | worse, within noise (56% of resamples) |
| advanced constructor elections to repair or reclaim | 1.00 | 0.01 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.07 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.04 | 0.08 | - | ok |
| army idle in our base while their army is in it | 0.26 | 0.23 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.24 | 0.05 | - | ok |
| -scouts and radar planes built /10min | -3.00 | -7.57 | - | worse, within noise (88% of resamples) |
| -army share in attack groups, min 10-20 | 0.09 | 0.28 | - | worse, within noise (87% of resamples) |
| -fighters guarding per bomber sortie | -0.47 | -0.36 | - | ok |
| minutes without a land lab | 0.00 | 0.04 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 7.00 | 8.38 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 93.14 | 114.71 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.75 | -7.62 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1120.00 | -1195.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.11 | -9.41 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.75 | 4.00 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.08 | 0.09 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.00 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.50 | 1.12 | - | ok |
| defence under half its target while buildings die | 0.24 | 0.24 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.93 | 0.00 | ok |
| wiped bomber runs | 0.00 | 0.50 | 0.00 | ok |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 12.04 | 13.53 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.54 | 0.74 | - | ok |
| air kills worth less than the plane | 0.71 | 0.90 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -2.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.19 | 0.14 | 0.00 | worse, within noise (54% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.21 | 0.12 | 0.00 | worse, within noise (65% of resamples) |
| ground given up share | 0.20 | 0.15 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.54 | -1.11 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 98% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.65 | 0.76 | - | FAIL (worse than release, 92% of resamples) |
| army share (neg) | 0.40 | 0.38 | - | ok |
| share of the game stalled on energy | 0.47 | 0.48 | - | ok |
| share of the first 4 minutes stalled on energy | 0.28 | 0.18 | - | worse, within noise (72% of resamples) |
| share of the game stalled on metal | 0.39 | 0.36 | - | ok |
| -log income at 20 | -4.06 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 0.50 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.00 | 33.51 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.42 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.38 | 0.62 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 0.50 | 0.57 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.11 | -2.50 | - | ok |
| largest unit type, share of army metal | 0.40 | 0.27 | - | worse, within noise (89% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 139.75 | 533.33 | 0.00 | ok, short of aim |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (16)** over 8 games (8 of our seats, 8 release seats); 32 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
