<!-- meta {"date": "2026-12-18", "topic": "late-eco", "title": "2v2 vs v0.5.28, old code (air control)", "games": 6, "W": 0, "L": 1, "w": 1, "l": 4, "inc20": 0.94, "verdict": "Control: fighters owed with no air plant 7.0 min per seat; no anti-air standing when air came 0.67"} -->
# 2v2 vs v0.5.28, old code (air control)

- **Date:** 2026-12-18
- **Topic:** late-eco
- **Purpose:** Baseline for the fighter-owed air plant: our air plants and fighters when their air comes, 2v2 Supreme Isthmus / All That Glitters at +50, 35 min
- **Result:** 6 games: won 0, lost 1, timeouts ahead 1, behind 4; income at 20 min x0.94 ours/theirs
- **Verdict:** Control: fighters owed with no air plant 7.0 min per seat; no anti-air standing when air came 0.67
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
| 0 | Supreme Isthmus v2.1 | Armada | None | 0 | l | 35.0 | x0.80 | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-090356-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 1 | All That Glitters v2.2.3 | Cortex | None | 0 | w | 35.0 | x2.76 | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-091445-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 2 | Supreme Isthmus v2.1 | Cortex | None | 0 | l | 35.0 | x0.91 | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-092600-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 3 | All That Glitters v2.2.3 | Armada | None | 0 | l | 35.0 | x0.71 | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-093527-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 4 | Supreme Isthmus v2.1 | Armada | None | 0 | L | 32.47 | x0.38 | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-094527-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |
| 5 | All That Glitters v2.2.3 | Cortex | None | 0 | l | 35.0 | x1.24 | 084ff2ed33+16eae5016402, 3808f5663a+9d4856ba76ea | `matches/20261218-095506-Apexnano-lane-nano-standard_vs_Apex-v0.5.28-standard` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 3.30 | 3.49 | - | ok |
| t2->4th moho (min) | 6.75 | 7.32 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.88 | 0.32 | 0.00 | FAIL (worse than release, 100% of resamples) |
| -income at T2 start | -37.19 | -55.20 | - | FAIL (worse than release, 100% of resamples) |
| adv plant frame x | 4.83 | 2.16 | 1.50 | FAIL (worse than release, 100% of resamples) |
| near-done /10k built | 0.00 | 0.29 | 0.00 | ok, short of aim |
| t2 cons given early | 0.00 | 0.00 | 0.00 | ok |
| supers before 4 moho | 0.08 | 1.92 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.17 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 44.44 | 69.86 | 0.00 | ok, short of aim |
| oldest plant order min | 3.19 | 3.83 | - | ok |
| no t2 by minute 20 | 0.00 | 0.00 | - | ok |
| frozen minutes | 0.50 | 0.17 | 0.00 | ok, short of aim |
| com minutes on their half | 0.42 | 0.17 | - | ok |
| com lost on their half | 0.00 | 0.00 | 0.00 | ok |
| commander lost anywhere | 0.33 | 0.08 | 0.00 | worse, within noise (85% of resamples) |
| commander about-turns, minutes 0-10 | 4.92 | 4.08 | - | ok |
| mex lost to ticks by 10 min | 0.58 | 0.08 | 0.00 | ok, short of aim |
| extractors with no turret reaching them | 0.35 | 0.15 | - | FAIL (worse than release, 100% of resamples) |
| outlying extractors with no turret | 0.40 | 0.21 | 0.00 | FAIL (worse than release, 94% of resamples) |
| metal spilled from a full bank | 0.01 | 0.01 | - | ok |
| mean metal banked, minutes 2 to 15 | 484.07 | 1085.61 | - | ok |
| second advanced plant framed before the first stood | 0.33 | 0.83 | 0.00 | ok, short of aim |
| no anti-air standing when enemy air came | 0.67 | 0.08 | 0.00 | FAIL (worse than release, 94% of resamples) |
| ground guns at home by minute 5 | 0.67 | 2.92 | - | ok |
| metal in ground guns at home by minute 5 | 57.50 | 342.50 | - | ok |
| radars and ground guns standing by minute 2 | 0.17 | 0.58 | 0.00 | ok, short of aim |
| enemy extractors and constructors killed by minute 10 (metal, neg) | -252.50 | -421.67 | - | worse, within noise (86% of resamples) |
| anti-nukes short of their volley for a minute | 0.75 | 0.25 | 0.00 | worse, within noise (83% of resamples) |
| minutes past 30 with no anti-nuke | 4.17 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 4-12 with nothing raiding | 3.08 | 5.33 | 0.00 | ok, short of aim |
| advanced solar and nano metal started by minute 5 | 401.67 | 268.33 | - | FAIL (worse than release, 97% of resamples) |
| extractors short of the opponent at minute 5 | 6.42 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| extractor trips dropped by minute 5 | 17.33 | 0.17 | - | FAIL (worse than release, 99% of resamples) |
| walkers called back before reaching their site by minute 15 | 34.33 | 92.67 | - | ok |
| radar and construction turrets placed before the fourth generator | 0.58 | 0.83 | - | ok |
| minutes of same-kind generator frames open beside a first by minute 20 | 1.02 | 3.17 | - | ok |
| upgraded extractors when the second advanced plant is framed (neg) | -11.00 | -6.58 | - | ok |
| extractor upgrades and fusions done when the second advanced plant is framed (neg) | -12.80 | -7.08 | - | ok |
| extractor upgrades started beside an open upgrade by 25 | 17.83 | 12.92 | - | worse, within noise (76% of resamples) |
| nano turrets started beside two open nano frames | 17.25 | 65.50 | - | ok |
| minutes advanced plant frames stood unfinished by minute 25 | 3.28 | 6.14 | - | ok |
| basic plants framed by minute 6 | 1.33 | 1.33 | - | ok |
| minutes with no radar standing (share of 3-25) | 0.47 | 0.05 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plants of ours sent for reclaim | 1.67 | 1.92 | - | ok |
| constructors owed an escort that hold one (neg) | -0.30 | -0.00 | - | ok |
| fusions short of the opponent at minute 20 | 1.25 | 1.17 | 0.00 | ok, short of aim |
| seconds a fusion takes to build | 109.71 | 105.64 | - | ok |
| economy metal with no gun reaching it | 0.29 | 0.08 | - | FAIL (worse than release, 99% of resamples) |
| gun metal guarding less than its cost | 0.55 | 0.50 | - | ok |
| raider repeat kills /10min | 11.96 | 9.58 | 0.00 | worse, within noise (68% of resamples) |
| their mex killed /10min (neg) | -12.53 | -15.16 | - | worse, within noise (65% of resamples) |
| their army / ours, 8-12 min | 0.44 | 0.48 | - | ok |
| lost per killed | 2.75 | 0.70 | - | FAIL (worse than release, 91% of resamples) |
| reclaimed / killed (neg) | -0.16 | -0.17 | - | ok |
| bare-hands minutes | 0.17 | 0.17 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -5.50 | - | FAIL (worse than release, 100% of resamples) |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.03 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.46 | 0.49 | - | ok |
| army joins fights late | 0.28 | 0.30 | - | ok |
| orders into 2x their strength, metal | - | - | - | n/a |
| orders into 2x their strength, orders | - | - | - | n/a |
| those groups lost per killed, 120 s | - | - | - | n/a |
| front base metal lost outnumbered /10min | - | - | - | n/a |
| front incursion to first order, s | - | - | - | n/a |
| defence lost, unreplaced in 3 min | - | - | - | n/a |
| defence elections dropped /10min | 22.48 | 18.50 | - | worse, within noise (63% of resamples) |
| army entering fights below 1:1 | - | - | - | n/a |
| army lost in fights entered below 1:1 | - | - | - | n/a |
| army near its largest body (neg) | - | - | - | n/a |
| adv air plant wanted, unbuilt min | 7.93 | 5.84 | 0.00 | worse, within noise (75% of resamples) |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.83 | 0.83 | - | ok |
| building metal killed beside an idle escort | - | - | 0.00 | n/a |
| generators reclaimed then bought again /10min | 5.76 | 0.57 | 0.00 | FAIL (worse than release, 100% of resamples) |
| converters reclaimed with no advanced one started /10min | 1.16 | 0.64 | 0.00 | FAIL (worse than release, 92% of resamples) |
| unguarded extractors with no tower started beside them in 60 s | 0.82 | 0.71 | 0.00 | worse, within noise (55% of resamples) |
| tower frames started and never finished | 0.21 | 0.19 | 0.00 | ok, short of aim |
| half-built frames left with nobody building | 0.83 | 0.00 | 0.00 | worse, within noise (83% of resamples) |
| share of advanced extractors the enemy killed | 0.00 | 0.00 | 0.00 | ok, short of aim |
| minutes their nuke silo stood with no anti-nuke of ours | 6.33 | - | 0.00 | n/a |
| share of energy spilled after minute 10 | 0.15 | 0.04 | 0.00 | FAIL (worse than release, 100% of resamples) |
| wind and solars standing past minute 25 beside fusion | 71.12 | 54.34 | 0.00 | FAIL (worse than release, 96% of resamples) |
| fusions standing at the first advanced fusion | 6.67 | 6.50 | - | ok |
| minutes with fighters owed and no air plant | 7.00 | 0.08 | 0.00 | FAIL (worse than release, 100% of resamples) |
| plant frames started within 90 s of another | 0.58 | 3.33 | 0.00 | ok, short of aim |
| building metal killed by long-range guns with no shield standing | 3201.25 | - | 0.00 | n/a |
| share of gun metal started in the middle of the map, minutes 10-20 (neg) | 0.09 | 0.15 | - | ok |
| basic share of solar-type generator starts, minutes 8-20 | 0.67 | 0.37 | 0.00 | FAIL (worse than release, 97% of resamples) |
| minutes until a lost extractor spot is retaken | 7.75 | 5.63 | - | worse, within noise (88% of resamples) |
| advanced constructor elections to repair or reclaim | 0.41 | 0.03 | - | FAIL (worse than release, 100% of resamples) |
| buildings killed unanswered | 0.11 | 0.10 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.14 | 0.22 | 0.00 | ok, short of aim |
| army off the line | 0.06 | 0.04 | - | ok |
| minutes without a land lab | 1.24 | 0.00 | 0.00 | worse, within noise (56% of resamples) |
| longest one-kind run from a T1 lab by minute 10 | 10.00 | 15.75 | - | ok |
| mean metal per army unit from T1 labs by minute 8 | 90.34 | 102.49 | - | ok |
| basic extractors standing at minute 4 (neg) | -4.42 | -9.08 | - | FAIL (worse than release, 100% of resamples) |
| army when the advanced lab starts (neg) | -1525.00 | -1945.00 | - | worse, within noise (56% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -8.92 | -8.51 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| frames left unfinished to decay | 11.08 | 24.25 | 0.00 | ok, short of aim |
| share of started buildings dropped | 0.07 | 0.06 | 0.00 | ok, short of aim |
| minutes at 200+ metal income with no gantry | 4.50 | 4.00 | 0.00 | ok, short of aim |
| advanced plants standing before the first gantry | 1.83 | 2.42 | - | ok |
| defence under half its target while buildings die | 0.39 | 0.11 | 0.00 | FAIL (worse than release, 100% of resamples) |
| minutes 2-10 without a constructor | 0.17 | 0.00 | 0.00 | ok, short of aim |
| minutes without a converter | 0.53 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.38 | 0.32 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 1.92 | 1.76 | 0.00 | ok, short of aim |
| waves collapsed on arrival | - | - | 0.00 | n/a |
| armed unit-s idle over 10 s | - | - | 0.00 | n/a |
| army metal-s idle, no enemy in reach | - | - | 0.00 | n/a |
| idle groups sent alone, metal lost in 120 s | - | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | - | - | - | n/a |
| enemy extractors+builders killed by min 12 (neg) | - | - | - | n/a |
| unit-min in enemy-held zones by min 10 (neg) | - | - | - | n/a |
| own extractors lost uncovered by min 12 | - | - | 0.00 | n/a |
| gun battery minutes on a target losing nothing | - | 0.42 | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | 0.33 | - | n/a |
| nuke missiles fired past a volley's plan | - | - | 0.00 | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| air metal lost, share of air trade | 0.79 | 0.67 | - | FAIL (worse than release, 95% of resamples) |
| air kills worth less than the plane | 0.68 | 0.60 | - | worse, within noise (66% of resamples) |
| strike wing size at first contact (neg) | -3.75 | -4.00 | - | ok |
| aircraft metal lost to fighters, none of ours near | 0.28 | 0.37 | 0.00 | ok, short of aim |
| strike metal lost in known anti-air, wing outweighed | 0.42 | 0.17 | 0.00 | FAIL (worse than release, 100% of resamples) |
| ground given up share | 0.28 | 0.29 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -1.34 | -1.27 | - | ok |
| advanced lab copies before the gantry | 0.17 | 0.58 | 0.00 | ok, short of aim |
| first gantry order minute | 34.00 | 24.68 | - | FAIL (worse than release, 100% of resamples) |
| ground cleared then not built on | 0.75 | 1.50 | 0.00 | ok, short of aim |
| T1 lab army share from minute 10 (neg) | 0.65 | 0.70 | - | ok |
| army share (neg) | 0.51 | 0.45 | - | ok |
| share of the game stalled on energy | 0.46 | 0.40 | - | worse, within noise (66% of resamples) |
| share of the first 4 minutes stalled on energy | 0.09 | 0.17 | - | ok |
| share of the game stalled on metal | 0.16 | 0.19 | - | ok |
| -log income at 20 | -5.25 | -5.18 | - | ok |
| water-only weapons share against a fleet (neg) | 0.03 | 0.02 | - | ok |
| aircraft stop late | 0.00 | 0.00 | 0.00 | ok |
| air idle late, longest min | 8.70 | 7.25 | - | ok |
| heaviest units standing idle, longest min | 0.69 | 1.63 | 0.00 | ok, short of aim |
| armed aircraft held at home, longest min | 0.64 | 1.39 | 0.00 | ok, short of aim |
| own advanced lab before min 8, team game | - | - | - | n/a |
| air plant before min 8, no enemy air seen | 0.00 | 0.08 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.25 | 1.42 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | 0.00 | - | n/a |
| large sites open, seconds of income | 4.97 | 52.03 | - | ok |
| same costly building started again unpaid /10min | 1.04 | 2.20 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | - | - | - | n/a |
| extractor share of the board, min 4-12 (neg) | 0.43 | 0.57 | - | FAIL (worse than release, 100% of resamples) |
| enemy buildings on our half, min 5-20 | 1.07 | 1.55 | 0.00 | ok, short of aim |
| their basic towers killed /10min (neg) | -3.41 | -5.25 | - | worse, within noise (70% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.23 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 3846.47 | 2561.76 | 0.00 | worse, within noise (82% of resamples) |
| games won or ahead | 0.17 | 0.50 | - | FAIL (does not beat the release) |

Contract: **FAIL (28)** over 6 games (12 of our seats, 12 release seats); 57 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.28 (run `python tools/anomaly.py build`)
```
