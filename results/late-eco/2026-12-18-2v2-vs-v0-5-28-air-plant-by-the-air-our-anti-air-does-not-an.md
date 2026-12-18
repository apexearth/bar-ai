<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "2v2 vs v0.5.28: air plant by the air our anti-air does not answer, likelier late", "games": 6, "W": 0, "L": 4, "w": 0, "l": 2, "inc20": 0.21, "verdict": "Fighters owed with no air plant 9.2 -> 6.3 min per seat; air plants in all 6 games, 5 of 6 first ones after minute 13; income ratio at 20 min median 0.48 vs control 0.45 (control 1: 0.86); kept, stacked with the next changes"} -->
# 2v2 vs v0.5.28: air plant by the air our anti-air does not answer, likelier late

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Fighter plant worth the fighters owed beyond what static AA answers (cover frac), plus one line at a chance rising from minute 15 to 30 (his 12-18), capped at the army share
- **Result:** 6 games: won 0, lost 4, timeouts ahead 0, behind 2; income at 20 min x0.21 ours/theirs
- **Verdict:** Fighters owed with no air plant 9.2 -> 6.3 min per seat; air plants in all 6 games, 5 of 6 first ones after minute 13; income ratio at 20 min median 0.48 vs control 0.45 (control 1: 0.86); kept, stacked with the next changes
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexplant-lane-plant-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexplant-lane-plant-standard = `9ddeadd3ed+5d2cf2a72f08` (6 games)
- **Maps:** All That Glitters v2.2.3, Supreme Isthmus v2.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexplant:lane-plant:standard --b Apex:v0.5.28:standard --map Supreme Isthmus v2.1 --minutes 35 --handicap 50 --speed 20 --sides Armada,Armada --per-side 2`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 27.87 | x0.14 | 3808f5663a+9d4856ba76ea, 9ddeadd3ed+5d2cf2a72f08 | `matches/20261218-155439-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 1 | All That Glitters v2.2.3 | Cortex | None | 0 | l | 35.0 | x0.70 | 3808f5663a+9d4856ba76ea, 9ddeadd3ed+5d2cf2a72f08 | `matches/20261218-160310-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v2.1 | Cortex | None | 0 | l | 35.0 | x0.44 | 3808f5663a+9d4856ba76ea, 9ddeadd3ed+5d2cf2a72f08 | `matches/20261218-161623-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 3 | All That Glitters v2.2.3 | Armada | None | 0 | L | 31.28 | x0.29 | 3808f5663a+9d4856ba76ea, 9ddeadd3ed+5d2cf2a72f08 | `matches/20261218-162901-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 4 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 21.36 | x0.02 | 3808f5663a+9d4856ba76ea, 9ddeadd3ed+5d2cf2a72f08 | `matches/20261218-163653-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |
| 5 | All That Glitters v2.2.3 | Cortex | None | 0 | L | 31.89 | x0.53 | 3808f5663a+9d4856ba76ea, 9ddeadd3ed+5d2cf2a72f08 | `matches/20261218-164101-Apexplant-lane-plant-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.76 | 2.69 | - | worse, within noise (84% of resamples) |
| t2->4th moho (min) | 6.35 | 6.94 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.88 | 0.15 | 0.00 | worse, within noise (87% of resamples) |
| -income at T2 start | -45.94 | -54.18 | - | worse, within noise (63% of resamples) |
| adv plant frame x | - | 1.88 | 1.50 | n/a |
| near-done /10k built | 0.01 | 0.41 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.17 | 0.00 | ok |
| lone t2 con minutes | 0.40 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | - | 14.29 | 0.00 | n/a |
| oldest plant order min | 3.12 | 3.50 | - | ok |
| no t2 by minute 20 | 0.17 | 0.00 | - | worse, within noise (67% of resamples) |
| frozen minutes | 0.33 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 0.25 | 0.12 | - | ok |
| com lost on their half | 0.08 | 0.00 | 0.00 | worse, within noise (65% of resamples) |
| commander lost anywhere | 0.67 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 5.08 | 2.83 | - | FAIL (worse than release, 97% of resamples) |
| mex lost to ticks by 10 min | 1.00 | 0.00 | 0.00 | worse, within noise (78% of resamples) |
| extractors with no turret reaching them | 0.48 | 0.16 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.59 | 0.23 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.01 | 0.03 | - | ok |
| mean metal banked, minutes 2 to 15 | 781.18 | 1335.57 | - | ok |
| second advanced plant framed before the first stood | 0.00 | 0.75 | 0.00 | ok |
| no anti-air standing when enemy air came | 0.58 | 0.17 | 0.00 | worse, within noise (82% of resamples) |
| ground guns at home by minute 5 | 0.67 | 3.83 | - | ok |
| metal in ground guns at home by minute 5 | 56.67 | 433.33 | - | ok |
| radars and ground guns standing by minute 2 | 0.08 | 0.67 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -223.33 | -882.08 | - | FAIL (worse than release, 100% of resamples) |
| anti-nukes short of their volley for a minute | 0.67 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| minutes past 30 with no anti-nuke | 1.75 | 0.00 | 0.00 | worse, within noise (77% of resamples) |
| minutes 4-12 with nothing raiding | 3.33 | 3.58 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 341.67 | 345.00 | - | ok |
| extractors short of the opponent at minute 5 | 4.33 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 5.00 | 0.17 | - | FAIL (worse than release, 90% of resamples) |
| walkers called back before reaching their site by minute 15 | 63.33 | 77.67 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.50 | 0.92 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.31 | 4.16 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -0.11 | -7.17 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -0.22 | -9.17 | - | FAIL (worse than release, 100% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 9.92 | 14.83 | - | ok |
| nano turrets started beside two open nano frames | 8.00 | 68.08 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.32 | 6.55 | - | ok |
| basic plants framed by minute 6 | 1.25 | 1.25 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.60 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 0.25 | 1.17 | - | ok |
| constructors owed an escort that hold one (neg) | -0.30 | -0.00 | - | ok |
| fusions short of the opponent at minute 20 | 2.42 | 0.25 | 0.00 | FAIL (worse than release, 100% of resamples) |
| seconds a fusion takes to build | 125.66 | 122.65 | - | ok |
| economy metal with no gun reaching it | 0.33 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.49 | 0.52 | - | ok |
| raider repeat kills /10min | 16.78 | 8.13 | 0.00 | FAIL (worse than release, 99% of resamples) |
| their mex killed /10min (neg) | -9.91 | -18.16 | - | FAIL (worse than release, 100% of resamples) |
| their army / ours, 8-12 min | 0.50 | 0.52 | - | ok |
| lost per killed | 2.74 | 0.81 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.19 | -0.15 | - | ok |
| bare-hands minutes | 0.83 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -6.00 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.54 | 0.48 | - | worse, within noise (54% of resamples) |
| army joins fights late | 0.30 | 0.28 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 25.32 | 10.00 | - | worse, within noise (89% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 5.20 | 3.17 | 0.00 | worse, within noise (83% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.71 | 0.89 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 3.26 | 0.75 | 0.00 | FAIL (worse than release, 98% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.43 | 0.39 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.81 | 0.72 | 0.00 | ok, short of aim |
| tower frames started and never finished | 0.25 | 0.18 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.58 | 0.00 | 0.00 | worse, within noise (54% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 4.50 | 0.00 | 0.00 | FAIL (worse than release, 99% of resamples) |
| share of energy spilled after minute 10 | 0.13 | 0.03 | 0.00 | worse, within noise (87% of resamples) |
| wind and solars standing past minute 25 beside fusion | 47.88 | 38.24 | 0.00 | FAIL (worse than release, 96% of resamples) |
| fusions standing at the first advanced fusion | 4.00 | 4.56 | - | ok |
| minutes with fighters owed and no air plant | 6.33 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 1.67 | 3.50 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | 3147.50 | 1560.00 | 0.00 | worse, within noise (61% of resamples) |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.08 | 0.11 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.65 | 0.41 | 0.00 | FAIL (worse than release, 97% of resamples) |
| minutes until a lost extractor spot is retaken | 6.83 | 5.38 | - | worse, within noise (71% of resamples) |
| advanced constructor elections to repair or reclaim | 0.52 | 0.05 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.13 | 0.09 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.09 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.08 | 0.04 | - | ok |
| minutes without a land lab | 0.99 | 0.00 | 0.00 | ok, short of aim |
| longest one-kind run from a T1 lab by minute 10 | 9.82 | 18.92 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 99.20 | 92.42 | - | worse, within noise (79% of resamples) |
| basic extractors standing at minute 4 (neg) | -5.50 | -8.42 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -2465.00 | -1455.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -11.56 | -7.51 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 11.42 | 15.83 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.11 | 0.05 | 0.00 | FAIL (worse than release, 94% of resamples) |
| minutes at 200+ metal income with no gantry | 2.00 | 8.50 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.82 | 3.75 | - | ok |
| defence under half its target while buildings die | 0.53 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 2.56 | 0.00 | 0.00 | FAIL (worse than release, 92% of resamples) |
| wiped bomber runs | 0.45 | 0.25 | 0.00 | worse, within noise (68% of resamples) |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 2.77 | 2.28 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | 0.00 | 0.38 | 0.00 | ok |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.04 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.80 | 0.53 | - | FAIL (worse than release, 95% of resamples) |
| air kills worth less than the plane | 0.54 | 0.55 | - | ok |
| strike wing size at first contact (neg) | -2.00 | -4.75 | - | worse, within noise (78% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.28 | 0.26 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.25 | 0.21 | 0.00 | ok, short of aim |
| ground given up share | 0.30 | 0.25 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.06 | -1.39 | - | FAIL (worse than release, 94% of resamples) |
| advanced lab copies before the gantry | 0.17 | 2.25 | 0.00 | ok, short of aim |
| first gantry order minute | 30.00 | 26.80 | - | worse, within noise (89% of resamples) |
| ground cleared then not built on | 0.33 | 0.83 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.66 | 0.58 | - | ok |
| army share (neg) | 0.48 | 0.40 | - | ok |
| share of the game stalled on energy | 0.47 | 0.31 | - | FAIL (worse than release, 94% of resamples) |
| share of the first 4 minutes stalled on energy | 0.07 | 0.15 | - | ok |
| share of the game stalled on metal | 0.15 | 0.13 | - | ok |
| -log income at 20 | -4.58 | -5.55 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | 0.01 | 0.01 | - | ok |
| aircraft stop late | - | 0.00 | 0.00 | n/a |
| air idle late, longest min | 7.59 | 7.22 | - | ok |
| heaviest units standing idle, longest min | 0.63 | 1.12 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.33 | 1.42 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.92 | 1.08 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | -1.00 | - | n/a |
| large sites open, seconds of income | 2.59 | 49.66 | - | ok |
| same costly building started again unpaid /10min | 0.63 | 2.27 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.42 | 0.58 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 3.44 | 0.95 | 0.00 | worse, within noise (79% of resamples) |
| their basic towers killed /10min (neg) | -1.89 | -8.37 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.22 | 0.22 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 2742.50 | 2387.33 | 0.00 | worse, within noise (80% of resamples) |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (34)** over 6 games (12 of our seats, 12 release seats); 55 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
