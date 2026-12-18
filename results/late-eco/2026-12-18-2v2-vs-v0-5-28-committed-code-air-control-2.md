<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "2v2 vs v0.5.28, committed code (air control 2)", "games": 6, "W": 0, "L": 4, "w": 0, "l": 2, "inc20": 0.44, "verdict": "Fighters owed with no air plant 9.2 min per seat; air plants in 3 of 6 games"} -->
# 2v2 vs v0.5.28, committed code (air control 2)

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Second control for the late air plant: HEAD on lane nano, same six 2v2s
- **Result:** 6 games: won 0, lost 4, timeouts ahead 0, behind 2; income at 20 min x0.44 ours/theirs
- **Verdict:** Fighters owed with no air plant 9.2 min per seat; air plants in 3 of 6 games
- **Game build tested:** test-32279-1d0dc3b (6 games) | **his lobby's build:** test-32279-1d0dc3b
- **Ours:** Apexnano-lane-nano-standard
- **Opponents:** Apex-v0.5.28-standard
- **Code:** Apex-v0.5.28-standard = `3808f5663a+9d4856ba76ea` (6 games); Apexnano-lane-nano-standard = `084ff2ed33+16eae5016402` (6 games)
- **Maps:** All That Glitters v2.2.3, Supreme Isthmus v2.1
- **Sides:** Armada, Cortex; **bonus:** 50; **time cap:** 35 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexnano:lane-nano:standard --b Apex:v0.5.28:standard --map Supreme Isthmus v2.1 --minutes 35 --handicap 50 --speed 20 --sides Armada,Armada --per-side 2`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 31.6 | x0.10 | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-155457-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | All That Glitters v2.2.3 | Cortex | None | 0 | L | 31.63 | x0.52 | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-160412-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v2.1 | Cortex | None | 0 | l | 35.0 | x0.67 | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-161315-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | All That Glitters v2.2.3 | Armada | None | 0 | L | 33.04 | x0.38 | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-162659-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 4 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 35.0 | x1.02 | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-163623-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 5 | All That Glitters v2.2.3 | Cortex | None | 0 | L | 23.01 | x0.53 | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-164805-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.29 | 2.37 | - | worse, within noise (65% of resamples) |
| t2->4th moho (min) | 6.48 | 6.87 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.50 | 0.28 | 0.00 | worse, within noise (61% of resamples) |
| -income at T2 start | -44.72 | -53.59 | - | worse, within noise (69% of resamples) |
| adv plant frame x | 12.03 | 2.37 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.01 | 0.39 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.00 | 1.67 | 0.00 | ok |
| lone t2 con minutes | 0.60 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 4070.08 | 6.82 | 0.00 | FAIL (worse than release, 100% of resamples) |
| oldest plant order min | 3.12 | 3.86 | - | ok |
| no t2 by minute 20 | 0.25 | 0.00 | - | worse, within noise (78% of resamples) |
| frozen minutes | 1.33 | 0.00 | 0.00 | worse, within noise (64% of resamples) |
| com minutes on their half | 0.17 | 0.62 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.75 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| commander about-turns, minutes 0-10 | 6.33 | 3.50 | - | FAIL (worse than release, 100% of resamples) |
| mex lost to ticks by 10 min | 0.58 | 0.00 | 0.00 | worse, within noise (56% of resamples) |
| extractors with no turret reaching them | 0.47 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.55 | 0.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| metal spilled from a full bank | 0.00 | 0.02 | - | ok |
| mean metal banked, minutes 2 to 15 | 555.02 | 1224.67 | - | ok |
| second advanced plant framed before the first stood | 0.25 | 0.75 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.75 | 0.17 | 0.00 | FAIL (worse than release, 98% of resamples) |
| ground guns at home by minute 5 | 0.67 | 3.83 | - | ok |
| metal in ground guns at home by minute 5 | 65.83 | 461.25 | - | ok |
| radars and ground guns standing by minute 2 | 0.00 | 0.83 | 0.00 | ok |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -224.17 | -587.50 | - | FAIL (worse than release, 97% of resamples) |
| anti-nukes short of their volley for a minute | 0.80 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes past 30 with no anti-nuke | 3.40 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 4-12 with nothing raiding | 4.25 | 3.92 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 443.33 | 276.67 | - | worse, within noise (90% of resamples) |
| extractors short of the opponent at minute 5 | 5.25 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 4.08 | 0.25 | - | worse, within noise (68% of resamples) |
| walkers called back before reaching their site by minute 15 | 49.83 | 69.17 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.25 | 1.08 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.24 | 3.48 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -4.56 | -8.80 | - | worse, within noise (89% of resamples) |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -5.67 | -10.30 | - | worse, within noise (80% of resamples) |
| extractor upgrades started beside an open upgrade by 25 | 8.08 | 9.67 | - | ok |
| nano turrets started beside two open nano frames | 10.42 | 42.67 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.40 | 5.36 | - | ok |
| basic plants framed by minute 6 | 1.83 | 1.42 | - | worse, within noise (70% of resamples) |
| minutes with no radar standing (share of 3-25) | 0.63 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 1.33 | 2.00 | - | ok |
| constructors owed an escort that hold one (neg) | -0.33 | 0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.25 | 0.33 | 0.00 | worse, within noise (86% of resamples) |
| seconds a fusion takes to build | 105.50 | 118.79 | - | ok |
| economy metal with no gun reaching it | 0.28 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| gun metal guarding less than its cost | 0.44 | 0.48 | - | ok |
| raider repeat kills /10min | 15.57 | 5.57 | 0.00 | FAIL (worse than release, 100% of resamples) |
| their mex killed /10min (neg) | -8.63 | -16.52 | - | FAIL (worse than release, 99% of resamples) |
| their army / ours, 8-12 min | 0.49 | 0.48 | - | ok |
| lost per killed | 3.53 | 0.78 | - | FAIL (worse than release, 100% of resamples) |
| reclaimed / killed (neg) | -0.25 | -0.11 | - | ok |
| bare-hands minutes | 1.33 | 0.00 | 0.00 | worse, within noise (62% of resamples) |
| mex done by 3 min (neg) | -4.00 | -5.50 | - | worse, within noise (63% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.06 | 0.00 | ok, short of aim |
| army lost outgunned | 0.47 | 0.50 | - | ok |
| army joins fights late | 0.29 | 0.27 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 26.10 | 12.11 | - | worse, within noise (78% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 7.80 | 5.49 | 0.00 | worse, within noise (58% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.72 | 0.86 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 2.51 | 0.66 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 0.59 | 1.05 | 0.00 | ok, short of aim |
| unguarded extractors with no tower started beside them in 60 s | 0.87 | 0.71 | 0.00 | FAIL (worse than release, 92% of resamples) |
| tower frames started and never finished | 0.23 | 0.17 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.42 | 0.00 | 0.00 | ok, short of aim |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 7.20 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.13 | 0.02 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wind and solars standing past minute 25 beside fusion | 47.78 | 45.40 | 0.00 | worse, within noise (59% of resamples) |
| fusions standing at the first advanced fusion | 3.75 | 7.70 | - | ok |
| minutes with fighters owed and no air plant | 9.17 | 0.20 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 0.83 | 2.83 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | 14201.00 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.01 | 0.15 | - | worse, within noise (69% of resamples) |
| basic share of solar-type generator starts, minutes 8-20 | 0.64 | 0.30 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes until a lost extractor spot is retaken | 7.36 | 5.19 | - | FAIL (worse than release, 93% of resamples) |
| advanced constructor elections to repair or reclaim | 0.49 | 0.06 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.15 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.18 | 0.14 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.05 | - | ok |
| minutes without a land lab | 0.00 | 0.00 | 0.00 | ok |
| longest one-kind run from a T1 lab by minute 10 | 7.64 | 17.83 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 106.15 | 96.72 | - | worse, within noise (90% of resamples) |
| basic extractors standing at minute 4 (neg) | -5.25 | -9.00 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -3315.00 | -2507.50 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -9.71 | -9.24 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 14.08 | 16.50 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.14 | 0.05 | 0.00 | FAIL (worse than release, 97% of resamples) |
| minutes at 200+ metal income with no gantry | 1.17 | 3.83 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.58 | 2.08 | - | ok |
| defence under half its target while buildings die | 0.50 | 0.09 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.17 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 3.98 | 0.00 | 0.00 | FAIL (worse than release, 96% of resamples) |
| wiped bomber runs | 0.55 | 0.23 | 0.00 | FAIL (worse than release, 96% of resamples) |
| runs turned back | 0.00 | 0.17 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.18 | 2.19 | 0.00 | FAIL (worse than release, 95% of resamples) |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.53 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.00 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.87 | 0.63 | - | FAIL (worse than release, 100% of resamples) |
| air kills worth less than the plane | 0.83 | 0.54 | - | FAIL (worse than release, 100% of resamples) |
| strike wing size at first contact (neg) | -1.00 | -5.00 | - | FAIL (worse than release, 100% of resamples) |
| aircraft metal lost to fighters, none of ours near | 0.32 | 0.19 | 0.00 | FAIL (worse than release, 91% of resamples) |
| strike metal lost in known anti-air, wing outweighed | 0.14 | 0.14 | 0.00 | ok, short of aim |
| ground given up share | 0.32 | 0.25 | 0.00 | worse, within noise (63% of resamples) |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.18 | -1.24 | - | ok |
| advanced lab copies before the gantry | 0.08 | 1.00 | 0.00 | ok, short of aim |
| first gantry order minute | 31.00 | 22.09 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.58 | 0.58 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.62 | 0.64 | - | ok |
| army share (neg) | 0.49 | 0.44 | - | ok |
| share of the game stalled on energy | 0.47 | 0.30 | - | FAIL (worse than release, 93% of resamples) |
| share of the first 4 minutes stalled on energy | 0.05 | 0.15 | - | ok |
| share of the game stalled on metal | 0.23 | 0.15 | - | worse, within noise (60% of resamples) |
| -log income at 20 | -4.63 | -5.27 | - | FAIL (worse than release, 100% of resamples) |
| water-only weapons share against a fleet (neg) | 0.02 | 0.02 | - | ok |
| aircraft stop late | 0.33 | 0.00 | 0.00 | worse, within noise (73% of resamples) |
| air idle late, longest min | 8.68 | 7.75 | - | ok |
| heaviest units standing idle, longest min | 0.88 | 1.97 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.83 | 1.05 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.08 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.67 | 2.58 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | -1.00 | - | n/a |
| large sites open, seconds of income | 3.72 | 48.07 | - | ok |
| same costly building started again unpaid /10min | 0.75 | 2.45 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.43 | 0.56 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 2.29 | 0.86 | 0.00 | worse, within noise (85% of resamples) |
| their basic towers killed /10min (neg) | -1.58 | -7.52 | - | FAIL (worse than release, 100% of resamples) |
| largest unit type, share of army metal | 0.19 | 0.26 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1899.17 | 2031.67 | 0.00 | ok, short of aim |
| games won or ahead | 0.00 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (39)** over 6 games (12 of our seats, 12 release seats); 55 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
