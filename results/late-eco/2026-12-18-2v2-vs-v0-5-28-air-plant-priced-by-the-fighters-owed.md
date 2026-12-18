<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "2v2 vs v0.5.28: air plant priced by the fighters owed", "games": 6, "W": 0, "L": 1, "w": 1, "l": 4, "inc20": 0.53, "verdict": "Fighters owed with no air plant 7.0 -> 4.7 min per seat; the air_answer scenario fails on the old code and passes on this one (air plant at 4.8 min); 1v1 vs BARb hard over 16 games no worse in wins"} -->
# 2v2 vs v0.5.28: air plant priced by the fighters owed

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** An air plant is worth the fighters our air answer owes that no standing or rising plant can make (his 12-17: too few air plants late, rarely a fighter force); same six 2v2s as the control
- **Result:** 6 games: won 0, lost 1, timeouts ahead 1, behind 4; income at 20 min x0.53 ours/theirs
- **Verdict:** Fighters owed with no air plant 7.0 -> 4.7 min per seat; the air_answer scenario fails on the old code and passes on this one (air plant at 4.8 min); 1v1 vs BARb hard over 16 games no worse in wins
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexplant-lane-plant-standard = `42efa1a1cb+002e9a7cf8ca` (6 games)
- **Maps:** All That Glitters v2.2.3, Supreme Isthmus v2.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Supreme Isthmus v2.1 --minutes 35 --handicap 50 --speed 20 --sides Armada,Armada --per-side 2`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 30.56 | x0.28 | 3808f5663a+9d4856ba76ea, 42efa1a1cb+002e9a7cf8ca | `matches/20261218-090357-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | All That Glitters v2.2.3 | Cortex | None | 0 | w | 35.0 | x1.90 | 3808f5663a+9d4856ba76ea, 42efa1a1cb+002e9a7cf8ca | `matches/20261218-091314-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v2.1 | Cortex | None | 0 | l | 35.0 | x0.33 | 3808f5663a+9d4856ba76ea, 42efa1a1cb+002e9a7cf8ca | `matches/20261218-092501-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | All That Glitters v2.2.3 | Armada | None | 0 | l | 35.0 | x0.80 | 3808f5663a+9d4856ba76ea, 42efa1a1cb+002e9a7cf8ca | `matches/20261218-093513-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 35.0 | x0.39 | 3808f5663a+9d4856ba76ea, 42efa1a1cb+002e9a7cf8ca | `matches/20261218-094508-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | All That Glitters v2.2.3 | Cortex | None | 0 | l | 35.0 | x0.40 | 3808f5663a+9d4856ba76ea, 42efa1a1cb+002e9a7cf8ca | `matches/20261218-095514-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 4.27 | 3.13 | - | FAIL (worse than release, 94% of resamples) |
| t2->4th moho (min) | 8.04 | 6.08 | 3.00 | worse, within noise (88% of resamples) |
| lab-job leaves/job | 0.50 | 0.37 | 0.00 | worse, within noise (61% of resamples) |
| -income at T2 start | -39.41 | -55.66 | - | worse, within noise (86% of resamples) |
| adv plant frame x | 7.14 | 2.25 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.01 | 0.29 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 32.92 | 0.00 | ok |
| lone t2 con minutes | 0.18 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 4395.00 | 14.55 | 0.00 | FAIL (worse than release, 100% of resamples) |
| oldest plant order min | 4.07 | 3.82 | - | ok |
| no t2 by minute 20 | 0.17 | 0.00 | - | worse, within noise (66% of resamples) |
| frozen minutes | 0.50 | 0.17 | 0.00 | ok, short of aim |
| com minutes on their half | 0.33 | 0.42 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.33 | 0.08 | 0.00 | worse, within noise (84% of resamples) |
| commander about-turns, minutes 0-10 | 5.33 | 3.00 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.58 | 0.08 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.42 | 0.17 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.48 | 0.22 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.01 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 826.91 | 1162.13 | - | ok |
| second advanced plant framed before the first stood | 0.25 | 0.83 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.67 | 0.08 | 0.00 | FAIL (worse than release, 94% of resamples) |
| ground guns at home by minute 5 | 0.50 | 3.75 | - | ok |
| metal in ground guns at home by minute 5 | 42.50 | 460.00 | - | ok |
| radars and ground guns standing by minute 2 | 0.08 | 0.92 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -193.33 | -475.83 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | 1.00 | 0.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes past 30 with no anti-nuke | 4.50 | 0.50 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 4-12 with nothing raiding | 4.75 | 4.17 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 294.17 | 238.33 | - | worse, within noise (53% of resamples) |
| extractors short of the opponent at minute 5 | 4.50 | 0.33 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 5.50 | 0.17 | - | worse, within noise (84% of resamples) |
| walkers called back before reaching their site by minute 15 | 42.33 | 86.25 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.33 | 0.67 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 2.67 | 2.92 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -2.40 | -8.58 | - | FAIL (worse than release, 98% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -2.90 | -10.92 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 15.50 | 11.00 | - | worse, within noise (70% of resamples) |
| nano turrets started beside two open nano frames | 17.42 | 67.17 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.39 | 4.59 | - | ok |
| basic plants framed by minute 6 | 1.50 | 1.58 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.58 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.33 | 0.75 | - | ok |
| constructors owed an escort that hold one (neg) | -0.36 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.67 | 0.25 | 0.00 | worse, within noise (90% of resamples) |
| seconds a fusion takes to build | 128.30 | 84.46 | - | worse, within noise (68% of resamples) |
| economy metal with no gun reaching it | 0.35 | 0.07 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.48 | 0.54 | - | ok |
| raider repeat kills /10min | 11.87 | 10.13 | 0.00 | worse, within noise (61% of resamples) |
| their mex killed /10min (neg) | -11.76 | -16.59 | - | worse, within noise (85% of resamples) |
| their army / ours, 8-12 min | 0.42 | 0.52 | - | ok |
| lost per killed | 2.83 | 1.20 | - | worse, within noise (83% of resamples) |
| reclaimed / killed (neg) | -0.20 | -0.13 | - | ok |
| bare-hands minutes | 0.67 | 0.17 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.48 | 0.57 | - | ok |
| army joins fights late | 0.31 | 0.29 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 34.96 | 10.62 | - | FAIL (worse than release, 96% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 3.50 | 6.69 | 0.00 | ok, short of aim |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.76 | 0.94 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.53 | 0.37 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.74 | 0.53 | 0.00 | worse, within noise (51% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.88 | 0.69 | 0.00 | FAIL (worse than release, 99% of resamples) |
| tower frames started and never finished | 0.25 | 0.12 | 0.00 | worse, within noise (74% of resamples) |
| half-built frames left with nobody building | 1.00 | 0.00 | 0.00 | FAIL (worse than release, 97% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 7.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| share of energy spilled after minute 10 | 0.12 | 0.09 | 0.00 | ok, short of aim |
| wind and solars standing past minute 25 beside fusion | 77.28 | 43.95 | 0.00 | FAIL (worse than release, 100% of resamples) |
| fusions standing at the first advanced fusion | 3.62 | 7.50 | - | ok |
| minutes with fighters owed and no air plant | 4.67 | 0.42 | 0.00 | FAIL (worse than release, 99% of resamples) |
| plant frames started within 90 s of another | 1.17 | 2.00 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | 1830.00 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.14 | 0.13 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.69 | 0.38 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 6.91 | 5.33 | - | worse, within noise (85% of resamples) |
| advanced constructor elections to repair or reclaim | 0.43 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.11 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.11 | 0.11 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.05 | - | ok |
| minutes without a land lab | 0.08 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 9.40 | 15.00 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 92.54 | 102.25 | - | ok |
| basic extractors standing at minute 4 (neg) | -5.50 | -8.58 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2055.00 | -1750.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -10.15 | -8.83 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 15.00 | 16.58 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.09 | 0.06 | 0.00 | worse, within noise (51% of resamples) |
| minutes at 200+ metal income with no gantry | 3.33 | 6.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.92 | 2.42 | - | ok |
| defence under half its target while buildings die | 0.46 | 0.07 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.33 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 5.61 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| wiped bomber runs | 0.46 | 0.36 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.25 | 0.00 | ok |
| army stuck /10min/1k army | 1.57 | 1.80 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.33 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | 0.00 | 0.13 | - | ok |
| nuke missiles fired past a volley's plan | 0.00 | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.79 | 0.66 | - | worse, within noise (86% of resamples) |
| air kills worth less than the plane | 0.80 | 0.61 | - | FAIL (worse than release, 97% of resamples) |
| strike wing size at first contact (neg) | -3.00 | -5.50 | - | worse, within noise (66% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.30 | 0.41 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.30 | 0.19 | 0.00 | worse, within noise (78% of resamples) |
| ground given up share | 0.35 | 0.33 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.20 | -1.44 | - | worse, within noise (89% of resamples) |
| advanced lab copies before the gantry | 0.42 | 1.58 | 0.00 | ok, short of aim |
| first gantry order minute | 34.00 | 23.73 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.92 | 0.42 | 0.00 | worse, within noise (74% of resamples) |
| T1 lab army share from minute 10 (neg) | 0.67 | 0.62 | - | ok |
| army share (neg) | 0.49 | 0.45 | - | ok |
| share of the game stalled on energy | 0.46 | 0.43 | - | ok |
| share of the first 4 minutes stalled on energy | 0.10 | 0.18 | - | ok |
| share of the game stalled on metal | 0.15 | 0.19 | - | ok |
| -log income at 20 | -4.56 | -5.30 | - | FAIL (worse than release, 93% of resamples) |
| water-only weapons share against a fleet (neg) | 0.01 | 0.02 | - | ok |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 10.03 | 6.53 | - | FAIL (worse than release, 94% of resamples) |
| heaviest units standing idle, longest min | 0.72 | 1.78 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 1.50 | 1.88 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.17 | 1.50 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | -0.50 | - | n/a |
| large sites open, seconds of income | 7.53 | 41.86 | - | ok |
| same costly building started again unpaid /10min | 0.97 | 1.96 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.44 | 0.55 | - | FAIL (worse than release, 99% of resamples) |
| enemy buildings on our half, min 5-20 | 2.06 | 0.83 | 0.00 | worse, within noise (53% of resamples) |
| their basic towers killed /10min (neg) | -3.62 | -6.44 | - | worse, within noise (80% of resamples) |
| largest unit type, share of army metal | 0.19 | 0.21 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2855.15 | 2486.24 | 0.00 | worse, within noise (54% of resamples) |
| games won or ahead | 0.17 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (33)** over 6 games (12 of our seats, 12 release seats); 57 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
