<!-- meta {"date": "2026-12-19", "topic": "standing", "title": "Fix: saving ramp removed, constructors staked until replaced -- four opening maps", "games": 8, "W": 0, "L": 2, "w": 2, "l": 4, "inc20": 0.27, "verdict": "Worse on the opening maps: 2 of 8 ahead, 2 lost, x0.27, income at 10 min 26 vs 53 (today's code over 16 games: 6 ahead, 32 vs 42). Commander forward share 0.03 vs 0.24, unchanged."} -->
# Fix: saving ramp removed, constructors staked until replaced -- four opening maps

- **Date:** 2026-12-19
- **Topic:** standing
- **Purpose:** The same fix on the four maps where v0.5.28's opening is strongest, 20 min, +0.
- **Result:** 8 games: won 0, lost 2, timeouts ahead 2, behind 4; income at 20 min x0.27 ours/theirs
- **Verdict:** Worse on the opening maps: 2 of 8 ahead, 2 lost, x0.27, income at 10 min 26 vs 53 (today's code over 16 games: 6 ahead, 32 vs 42). Commander forward share 0.03 vs 0.24, unchanged.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexunlock-lane-unlock-standard = `c32a4afbd9+98086d9a2d25` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.08 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232121-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.43 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232251-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | L | 19.94 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232421-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.01 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232552-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | L | 19.91 | - | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232722-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.19 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-232852-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.47 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-233023-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.39 | 3808f5663a+9d4856ba76ea, c32a4afbd9+98086d9a2d25 | `matches/20261219-233254-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.84 | 3.55 | - | FAIL (worse than release, 99% of resamples) |
| t2->4th moho (min) | 6.40 | 4.89 | 3.00 | worse, within noise (61% of resamples) |
| lab-job leaves/job | 0.00 | 0.00 | 0.00 | ok |
| -income at T2 start | -35.39 | -47.47 | - | worse, within noise (76% of resamples) |
| adv plant frame x | - | 2.64 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.34 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.62 | 0.00 | ok |
| lone t2 con minutes | 0.00 | 0.00 | 0.00 | ok |
| base lost /covered min | - | 0.00 | 0.00 | n/a |
| oldest plant order min | 3.11 | 2.44 | - | ok |
| no t2 by minute 20 | 0.67 | - | - | n/a |
| frozen minutes | 0.25 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.19 | 3.00 | - | ok |
| com lost on their half | 0.12 | 0.00 | 0.00 | worse, within noise (67% of resamples) |
| commander lost anywhere | 0.25 | 0.00 | 0.00 | worse, within noise (87% of resamples) |
| commander about-turns, minutes 0-10 | 5.38 | 3.00 | - | FAIL (worse than release, 100% of resamples) |
| -commander forward share, min 4-10 | 0.01 | 0.30 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.25 | 0.12 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.55 | 0.28 | - | FAIL (worse than release, 97% of resamples) |
| outlying extractors with no turret | 0.71 | 0.34 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.02 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 237.70 | 737.41 | - | ok |
| second advanced plant framed before the first stood | 0.17 | 0.00 | 0.00 | worse, within noise (68% of resamples) |
| no anti-air standing when enemy air came | 0.25 | 0.67 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 0.25 | 1.38 | - | ok |
| metal in ground guns at home by minute 5 | 22.50 | 215.62 | - | ok |
| radars and ground guns standing by minute 2 | 0.12 | 0.62 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -290.00 | -365.62 | - | worse, within noise (56% of resamples) |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 5.25 | 3.62 | 0.00 | worse, within noise (78% of resamples) |
| advanced solar and nano metal started by minute 5 | 46.25 | 213.75 | - | ok |
| extractors short of the opponent at minute 5 | 5.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.62 | 0.00 | - | ok |
| walkers called back before reaching their site by minute 15 | 28.88 | 56.12 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.75 | 0.75 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.10 | 3.55 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | - | - | n/a |
| extractor upgrades started beside an open upgrade by 25 | 0.12 | 7.88 | - | ok |
| nano turrets started beside two open nano frames | 0.38 | 5.12 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 4.65 | 2.79 | - | worse, within noise (72% of resamples) |
| basic plants framed by minute 6 | 1.62 | 1.12 | - | worse, within noise (66% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.72 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.25 | 0.00 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 250.00 | 160.00 | - | worse, within noise (54% of resamples) |
| constructors owed an escort that hold one (neg) | -0.42 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.50 | 0.00 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | - | 168.00 | - | n/a |
| economy metal with no gun reaching it | 0.42 | 0.19 | - | FAIL (worse than release, 98% of resamples) |
| gun metal guarding less than its cost | 0.53 | 0.64 | - | ok |
| raider repeat kills /10min | 9.63 | 6.18 | 0.00 | worse, within noise (87% of resamples) |
| their mex killed /10min (neg) | -7.30 | -11.74 | - | worse, within noise (83% of resamples) |
| their army / ours, 8-12 min | 0.68 | 0.58 | - | ok |
| lost per killed | 3.15 | 0.87 | - | worse, within noise (84% of resamples) |
| reclaimed / killed (neg) | -0.27 | -0.16 | - | ok |
| bare-hands minutes | 0.50 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -3.00 | -5.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.32 | 0.41 | - | ok |
| army joins fights late | 0.22 | 0.23 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 44.38 | 13.12 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 7.13 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.71 | 0.90 | - | ok |
| building metal killed beside an idle escort | 0.27 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.33 | 0.49 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.06 | 1.25 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.72 | 0.00 | worse, within noise (88% of resamples) |
| tower frames started and never finished | 0.23 | 0.14 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.50 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.09 | 0.04 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 2.17 | 1.33 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.75 | 0.12 | 0.00 | worse, within noise (63% of resamples) |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.03 | 0.27 | - | worse, within noise (88% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.78 | 0.43 | 0.00 | FAIL (worse than release, 98% of resamples) |
| minutes until a lost extractor spot is retaken | 3.25 | 2.82 | - | ok |
| advanced constructor elections to repair or reclaim | - | 0.00 | - | n/a |
| buildings killed unanswered | 0.12 | 0.18 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.07 | 0.28 | 0.00 | ok, short of aim |
| army off the line | 0.09 | 0.08 | - | ok |
| army idle in our base while their army is in it | 0.18 | 0.40 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.00 | 0.12 | - | worse, within noise (54% of resamples) |
| -scouts and radar planes built /10min | -0.94 | -10.49 | - | FAIL (worse than release, 100% of resamples) |
| -army share in attack groups, min 10-20 | 0.10 | 0.21 | - | worse, within noise (89% of resamples) |
| -fighters guarding per bomber sortie | -0.10 | -0.39 | - | worse, within noise (61% of resamples) |
| minutes without a land lab | 0.07 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 5.38 | 7.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 95.85 | 117.38 | - | ok |
| basic extractors standing at minute 4 (neg) | -3.88 | -9.62 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1405.00 | -1160.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -12.44 | -10.44 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 5.25 | 4.38 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.13 | 0.05 | 0.00 | FAIL (worse than release, 93% of resamples) |
| minutes at 200+ metal income with no gantry | 0.00 | 0.25 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.60 | 1.00 | - | worse, within noise (54% of resamples) |
| defence under half its target while buildings die | 0.39 | 0.20 | 0.00 | worse, within noise (88% of resamples) |
| minutes 2-10 without a constructor | 0.25 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.76 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.00 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 20.94 | 11.52 | 0.00 | FAIL (worse than release, 90% of resamples) |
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
| air metal lost, share of air trade | 0.56 | 0.39 | - | worse, within noise (74% of resamples) |
| air kills worth less than the plane | 0.79 | 0.39 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -3.00 | - | FAIL (worse than release, 100% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.34 | 0.00 | 0.00 | FAIL (worse than release, 92% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.08 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| ground given up share | 0.22 | 0.20 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.91 | -1.05 | - | worse, within noise (59% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.00 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | worse, within noise (88% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.60 | 0.68 | - | worse, within noise (70% of resamples) |
| army share (neg) | 0.55 | 0.35 | - | ok |
| share of the game stalled on energy | 0.48 | 0.43 | - | worse, within noise (52% of resamples) |
| share of the first 4 minutes stalled on energy | 0.29 | 0.09 | - | FAIL (worse than release, 97% of resamples) |
| share of the game stalled on metal | 0.42 | 0.35 | - | worse, within noise (63% of resamples) |
| -log income at 20 | -4.12 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.00 | 0.02 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.00 | 1.12 | 0.00 | ok |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.21 | 38.74 | - | ok |
| same costly building started again unpaid /10min | 0.00 | 0.49 | 0.00 | ok |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.32 | 0.68 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 5.09 | 1.14 | 0.00 | FAIL (worse than release, 95% of resamples) |
| their basic towers killed /10min (neg) | -1.38 | -3.33 | - | FAIL (worse than release, 96% of resamples) |
| largest unit type, share of army metal | 0.35 | 0.28 | - | worse, within noise (69% of resamples) |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 358.61 | 583.33 | 0.00 | ok, short of aim |
| games won or ahead | 0.25 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (24)** over 8 games (8 of our seats, 8 release seats); 40 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
