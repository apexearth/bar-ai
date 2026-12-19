<!-- meta {"date": "2026-12-19", "topic": "economy", "title": "Baseline rerun: today's code (a1af374a) again", "games": 8, "W": 0, "L": 0, "w": 3, "l": 5, "inc20": 0.59, "verdict": "Baseline: 3 ahead / 5 behind, x0.59; income at 10 min 29 vs 41. The first run's x1.00 (34 vs 42) was a lucky draw; over both runs today's code is 6 ahead / 10 behind, income at 10 min 32 vs 42."} -->
# Baseline rerun: today's code (a1af374a) again

- **Date:** 2026-12-19
- **Topic:** economy
- **Purpose:** The first run of today's code read x1.00 with one game at x10.89 while three changes since read x0.36-0.54; the same code run again sizes the noise. vs v0.5.28, four maps, +0, 20 min.
- **Result:** 8 games: won 0, lost 0, timeouts ahead 3, behind 5; income at 20 min x0.59 ours/theirs
- **Verdict:** Baseline: 3 ahead / 5 behind, x0.59; income at 10 min 29 vs 41. The first run's x1.00 (34 vs 42) was a lucky draw; over both runs today's code is 6 ahead / 10 behind, income at 10 min 32 vs 42.
- **Game build tested:** test-32279-1d0dc3b (8 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexunlock-lane-unlock-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (8 games); Apexunlock-lane-unlock-standard = `7bf49adf6d+97a7996238cd` (8 games)
- **Maps:** Comet Catcher Remake 1.8, Red Comet Remake 1.8, Supreme Isthmus v1.8, Tangerine_Remake 1.0
- **Sides:** Cortex; **bonus:** 0; **time cap:** 20 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexunlock:lane-unlock:standard --b Apex:v0.5.28:standard --map Red Comet Remake 1.8 --minutes 20 --handicap 0 --speed 20 --sides Cortex,Cortex`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.09 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-204846-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 1 | Tangerine_Remake 1.0 | Cortex | None | 0 | l | 20.0 | x0.72 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-205016-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v1.8 | Cortex | None | 0 | w | 20.0 | x5.89 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-205146-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 3 | Comet Catcher Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.30 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-205317-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 4 | Red Comet Remake 1.8 | Cortex | None | 0 | l | 20.0 | x0.32 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-205447-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 5 | Tangerine_Remake 1.0 | Cortex | None | 0 | w | 20.0 | x1.01 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-205618-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 6 | Supreme Isthmus v1.8 | Cortex | None | 0 | l | 20.0 | x0.28 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-205748-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |
| 7 | Comet Catcher Remake 1.8 | Cortex | None | 0 | w | 20.0 | x1.41 | 3808f5663a+9d4856ba76ea, 7bf49adf6d+97a7996238cd | `matches/20261219-205918-Apexunlock-lane-unlock-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.37 | 2.58 | - | worse, within noise (65% of resamples) |
| t2->4th moho (min) | 4.49 | 5.23 | 3.00 | ok, short of aim |
| lab-job leaves/job | 1.00 | 0.24 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -28.44 | -37.54 | - | worse, within noise (87% of resamples) |
| adv plant frame x | - | 1.20 | 1.50 | n/a |
| near-done /10k built | 0.00 | 0.30 | 0.00 | ok |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 0.43 | 0.00 | ok |
| lone t2 con minutes | 0.57 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | - | 25.00 | 0.00 | n/a |
| oldest plant order min | 3.10 | 3.16 | - | ok |
| no t2 by minute 20 | 0.12 | - | - | n/a |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 0.38 | 1.44 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.00 | 0.00 | 0.00 | ok |
| commander about-turns, minutes 0-10 | 6.25 | 4.00 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.12 | 0.12 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.41 | 0.27 | - | worse, within noise (67% of resamples) |
| outlying extractors with no turret | 0.52 | 0.34 | 0.00 | worse, within noise (72% of resamples) |
| metal spilled from a full bank | 0.00 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 345.11 | 595.97 | - | ok |
| second advanced plant framed before the first stood | 0.29 | 0.00 | 0.00 | FAIL (worse than release, 92% of resamples) |
| no anti-air standing when enemy air came | 0.33 | 1.00 | 0.00 | ok, short of aim |
| ground guns at home by minute 5 | 1.00 | 1.25 | - | ok |
| metal in ground guns at home by minute 5 | 90.00 | 138.75 | - | ok |
| radars and ground guns standing by minute 2 | 0.75 | 0.88 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -420.00 | -265.00 | - | ok |
| anti-nukes short of their volley for a minute | - | - | 0.00 | n/a |
| minutes past 30 with no anti-nuke | - | - | 0.00 | n/a |
| minutes 4-12 with nothing raiding | 3.50 | 5.00 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 0.00 | 231.25 | - | ok |
| extractors short of the opponent at minute 5 | 4.75 | 0.12 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 0.50 | 0.12 | - | ok |
| walkers called back before reaching their site by minute 15 | 17.12 | 66.62 | - | ok |
| radar and construction turrets placed before the fourth generator | 1.00 | 0.88 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.33 | 2.86 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | 0.00 | -4.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | 0.00 | -4.00 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 1.50 | 5.88 | - | ok |
| nano turrets started beside two open nano frames | 1.12 | 2.75 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 5.58 | 2.99 | - | worse, within noise (89% of resamples) |
| basic plants framed by minute 6 | 1.62 | 1.12 | - | worse, within noise (77% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.55 | 0.14 | 0.00 | FAIL (worse than release, 98% of resamples) |
| plants of ours sent for reclaim | 0.25 | 0.12 | - | ok |
| constructor metal the enemy killed on their half by minute 20 | 183.12 | 334.38 | - | ok |
| constructors owed an escort that hold one (neg) | -0.52 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 0.38 | 0.12 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 207.50 | 169.33 | - | worse, within noise (68% of resamples) |
| economy metal with no gun reaching it | 0.42 | 0.19 | - | worse, within noise (81% of resamples) |
| gun metal guarding less than its cost | 0.58 | 0.56 | - | ok |
| raider repeat kills /10min | 8.19 | 8.75 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -9.94 | -10.42 | - | ok |
| their army / ours, 8-12 min | 0.46 | 0.66 | - | ok |
| lost per killed | 1.00 | 1.60 | - | ok |
| reclaimed / killed (neg) | -0.23 | -0.27 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -3.00 | -5.00 | - | worse, within noise (90% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.25 | 0.43 | - | ok |
| army joins fights late | 0.25 | 0.19 | - | worse, within noise (61% of resamples) |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 121.38 | 20.62 | - | FAIL (worse than release, 100% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 2.37 | 2.00 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.88 | 0.78 | - | ok |
| building metal killed beside an idle escort | 0.18 | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 0.44 | 0.56 | 0.00 | ok, short of aim |
| converters reclaimed with no advanced one started /10min | 0.50 | 0.69 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.86 | 0.73 | 0.00 | worse, within noise (68% of resamples) |
| tower frames started and never finished | 0.20 | 0.17 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.38 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok |
| minutes their nuke silo stood with no anti-nuke of ours | - | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.12 | 0.10 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | - | - | 0.00 | n/a |
| fusions standing at the first advanced fusion | - | - | - | n/a |
| minutes with fighters owed and no air plant | 1.00 | 1.00 | 0.00 | ok, short of aim |
| plant frames started within 90 s of another | 0.50 | 0.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | - | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.12 | 0.26 | - | worse, within noise (65% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.73 | 0.45 | 0.00 | FAIL (worse than release, 99% of resamples) |
| minutes until a lost extractor spot is retaken | 4.01 | 2.11 | - | FAIL (worse than release, 96% of resamples) |
| advanced constructor elections to repair or reclaim | - | 0.01 | - | n/a |
| buildings killed unanswered | 0.19 | 0.15 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.13 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.10 | 0.05 | - | ok |
| army idle in our base while their army is in it | 0.40 | 0.60 | - | ok |
| planner offers of buildings we cannot build | 0.00 | 0.00 | 0.00 | ok |
| -advanced share of gun metal after T2 | 0.03 | 0.11 | - | ok |
| -scouts and radar planes built /10min | -2.75 | -6.11 | - | worse, within noise (76% of resamples) |
| -army share in attack groups, min 10-20 | 0.13 | 0.21 | - | worse, within noise (70% of resamples) |
| -fighters guarding per bomber sortie | -0.15 | -0.14 | - | ok |
| minutes without a land lab | 0.19 | 0.13 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 7.62 | 7.75 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 88.43 | 106.91 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.00 | -8.62 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1000.00 | -1202.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.65 | -10.89 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 4.88 | 5.88 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.06 | 0.05 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 0.00 | 0.25 | 0.00 | ok |
| advanced plants standing before the first gantry | 1.57 | 1.00 | - | worse, within noise (56% of resamples) |
| defence under half its target while buildings die | 0.30 | 0.28 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.25 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.00 | -0.03 | 0.00 | ok |
| wiped bomber runs | 0.33 | - | 0.00 | n/a |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | - | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 12.34 | 12.30 | 0.00 | ok, short of aim |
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
| air metal lost, share of air trade | 0.53 | 0.42 | - | worse, within noise (61% of resamples) |
| air kills worth less than the plane | 0.72 | 0.88 | - | ok |
| strike wing size at first contact (neg) | -1.00 | -1.50 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.23 | 0.33 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.19 | 0.00 | 0.00 | worse, within noise (73% of resamples) |
| ground given up share | 0.19 | 0.21 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.51 | -1.08 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab copies before the gantry | 0.00 | 0.12 | 0.00 | ok |
| first gantry order minute | 20.00 | 18.00 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.00 | 0.00 | 0.00 | ok |
| T1 lab army share from minute 10 (neg) | 0.61 | 0.54 | - | ok |
| army share (neg) | 0.41 | 0.31 | - | ok |
| share of the game stalled on energy | 0.50 | 0.46 | - | ok |
| share of the first 4 minutes stalled on energy | 0.26 | 0.13 | - | FAIL (worse than release, 94% of resamples) |
| share of the game stalled on metal | 0.43 | 0.35 | - | worse, within noise (66% of resamples) |
| -log income at 20 | -3.99 | - | - | n/a |
| water-only weapons share against a fleet (neg) | 0.03 | 0.04 | - | ok |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.33 | 0.00 | n/a |
| armed aircraft held at home, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.38 | 0.50 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 0.23 | 31.11 | - | ok |
| same costly building started again unpaid /10min | 0.25 | 0.97 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.39 | 0.61 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.20 | 1.02 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -2.56 | -3.68 | - | worse, within noise (69% of resamples) |
| largest unit type, share of army metal | 0.33 | 0.34 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 103.25 | 491.67 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (15)** over 8 games (8 of our seats, 8 release seats); 39 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
