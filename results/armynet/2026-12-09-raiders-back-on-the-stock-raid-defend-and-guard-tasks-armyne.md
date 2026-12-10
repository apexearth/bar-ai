<!-- meta {"date": "2026-12-09", "topic": "armynet", "title": "Raiders back on the stock raid, defend and guard tasks (armynet_scout_attr 1) against the installed v0.5.25, Flats 4v4: a measurement, not a candidate", "games": 5, "W": 0, "L": 0, "w": 4, "l": 1, "inc20": 1.02, "verdict": "Raiders moved as intended: 1.73 raider-units a seat-minute on the stock raid task in the first 12 minutes (installed 0). All four early-raid lines better: enemy extractors and builders killed by minute 8 1.44 vs 1.12 and by minute 12 4.38 vs 3.12 a seat; minutes in enemy-held zones by minute 10 0.59 vs 0.29; own extractors lost uncovered by minute 12 0.75 vs 1.06. Buildings killed over the four games level (150,042 vs 151,823). Army level at minute 8 (2,930 vs 2,868 a side) and higher at 12 (6,699 vs 5,151); extractors held at 8 and 12: 61 vs 58 and 98 vs 90 a side. Contract FAILs: advanced lab earlier on non-economy seats (12.7 vs 15.0 min) and army share. Against BARb the raid seats killed 8.25 enemy extractors and builders a seat by minute 12 (installed 3.75)."} -->
# Raiders back on the stock raid, defend and guard tasks (armynet_scout_attr 1) against the installed v0.5.25, Flats 4v4: a measurement, not a candidate

- **Date:** 2026-12-09
- **Topic:** armynet
- **Purpose:** Fable L112/L114. The installed v0.5.25 with armynet_scout_attr=1 (armpw, corak and corgator off the zone model, back on the stock tasks; nothing else changed, helper and model as installed) against a byte copy of the installed build, seeds 1-2, sides swapped, speed 4, build 32189; plus one game each against BARb hard. His word (L114): no rule-side stopgap, the model is to be made strong first. So this is filed as the baseline the model has to beat on the four early-raid lines, and the lane is dropped.
- **Result:** 5 games: won 0, lost 0, timeouts ahead 4, behind 1; income at 20 min x1.02 ours/theirs
- **Verdict:** Raiders moved as intended: 1.73 raider-units a seat-minute on the stock raid task in the first 12 minutes (installed 0). All four early-raid lines better: enemy extractors and builders killed by minute 8 1.44 vs 1.12 and by minute 12 4.38 vs 3.12 a seat; minutes in enemy-held zones by minute 10 0.59 vs 0.29; own extractors lost uncovered by minute 12 0.75 vs 1.06. Buildings killed over the four games level (150,042 vs 151,823). Army level at minute 8 (2,930 vs 2,868 a side) and higher at 12 (6,699 vs 5,151); extractors held at 8 and 12: 61 vs 58 and 98 vs 90 a side. Contract FAILs: advanced lab earlier on non-economy seats (12.7 vs 15.0 min) and army share. Against BARb the raid seats killed 8.25 enemy extractors and builders a seat by minute 12 (installed 3.75).
- **Game build tested:** test-32189-2da8472 (5 games) | **his lobby's build:** test-32189-2da8472
- **Ours:** Apexraid-lane-raid
- **Opponents:** Apexbase-lane-base, BARb-stable-hard
- **Code:** Apexbase-lane-base = `ea68e61340+a478b89fdd21` (4 games); Apexraid-lane-raid = `ea68e61340+a478b89fdd21` (5 games); BARb-stable-hard = `?` (1 games)
- **Maps:** Flats and Forests v2.2
- **Sides:** Armada/Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexraid:lane-raid --ai-option armynet_scout_attr=1 --b Apexbase:lane-base --map Flats and Forests v2.2 --per-side 4 --minutes 25 --speed 4 --seed 1 --replay --out matches/raid-rb-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Flats and Forests v2.2 | Armada/Cortex | 1 | 0 | w | 25.0 | x1.26 | ea68e61340+a478b89fdd21 | `matches/raid-rb-s1` |
| 1 | Flats and Forests v2.2 | Armada/Cortex | 1 | 1 | w | 25.0 | x0.44 | ea68e61340+a478b89fdd21 | `matches/raid-br-s1` |
| 2 | Flats and Forests v2.2 | Armada/Cortex | 2 | 0 | w | 25.0 | x1.95 | ea68e61340+a478b89fdd21 | `matches/raid-rb-s2` |
| 3 | Flats and Forests v2.2 | Armada/Cortex | 2 | 1 | l | 25.0 | x0.48 | ea68e61340+a478b89fdd21 | `matches/raid-br-s2` |
| 4 | Flats and Forests v2.2 | Armada/Cortex | 1 | 0 | w | 25.0 | x2.12 | ?, ea68e61340+a478b89fdd21 | `matches/raid-barb-s1` |

## Behaviour contract

Ours against the release seats in these same games (`tools/contract.py`). FAIL = worse than the release past the noise margin.

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.33 | 8.72 | - | ok |
| t2->4th moho (min) | 5.04 | 8.72 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.26 | - | 0.00 | n/a |
| adv plant frame x | 1.41 | - | 1.50 | n/a |
| near-done /10k built | 0.51 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| t2 cons given early | 3.83 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| supers before 4 moho | 1.11 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| lone t2 con minutes | 0.97 | 0.00 | 0.00 | ok, short of aim |
| base lost /covered min | 4.17 | - | 0.00 | n/a |
| oldest plant order min | 2.80 | - | - | n/a |
| no t2 by minute 20 | 0.11 | 0.75 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 3.51 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| com lost on their half | 0.03 | 0.00 | 0.00 | ok, short of aim |
| mex lost to ticks by 10 min | 0.19 | 0.00 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 2.77 | 2.29 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -6.24 | -8.75 | - | worse, within noise (73% of resamples) |
| their army / ours, 8-12 min | 0.49 | - | - | n/a |
| lost per killed | 1.56 | 1.55 | - | ok |
| reclaimed / killed (neg) | -0.25 | -0.21 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -0.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.51 | 0.28 | - | FAIL (worse than release, 100% of resamples) |
| army joins fights late | 0.27 | 0.23 | - | ok |
| adv air plant wanted, unbuilt min | 0.00 | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | - | 0.00 | n/a |
| buildings killed with the commander away | 0.84 | - | - | n/a |
| buildings killed unanswered | 0.15 | 0.12 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.18 | 0.12 | 0.00 | ok, short of aim |
| army off the line | 0.17 | 0.13 | - | ok |
| minutes without a land lab | 0.02 | - | 0.00 | n/a |
| army when the advanced lab starts (neg) | -1830.00 | -4580.00 | - | FAIL (worse than release, 100% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -14.49 | -13.64 | - | ok |
| own extractors reclaimed | 0.00 | - | 0.00 | n/a |
| defence under half its target while buildings die | 0.08 | - | 0.00 | n/a |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | - | 0.00 | n/a |
| wiped bomber runs | 0.26 | - | 0.00 | n/a |
| runs turned back | 0.00 | - | 0.00 | n/a |
| gunships sent to lose | 0.00 | - | 0.00 | n/a |
| stacked radar/jammers | 0.00 | - | 0.00 | n/a |
| army stuck /10min/1k army | 6.45 | 0.00 | 0.00 | FAIL (worse than release, 100% of resamples) |
| waves collapsed on arrival | 0.02 | - | 0.00 | n/a |
| armed unit-s idle over 10 s | 0.11 | 0.07 | 0.00 | ok, short of aim |
| army metal-s idle, no enemy in reach | 0.08 | 0.06 | 0.00 | ok, short of aim |
| idle groups sent alone, metal lost in 120 s | 0.39 | - | 0.00 | n/a |
| enemy extractors+builders killed by min 8 (neg) | -1.69 | -1.25 | - | ok |
| enemy extractors+builders killed by min 12 (neg) | -4.25 | -2.75 | - | ok |
| unit-min in enemy-held zones by min 10 (neg) | -0.48 | -0.66 | - | ok |
| own extractors lost uncovered by min 12 | 0.97 | 3.75 | 0.00 | ok, short of aim |
| gun battery minutes on a target losing nothing | 0.25 | - | 0.00 | n/a |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| heavy bombers zeroed before a run | 0.00 | - | 0.00 | n/a |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| ground given up share | 0.18 | - | 0.00 | n/a |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.95 | -1.08 | - | worse, within noise (79% of resamples) |
| army share (neg) | 0.39 | 0.49 | - | FAIL (worse than release, 100% of resamples) |
| share of the game stalled on energy | 0.41 | 0.38 | - | ok |
| share of the game stalled on metal | 0.24 | 0.17 | - | worse, within noise (79% of resamples) |
| -log income at 20 | -4.50 | -3.90 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | 0.00 | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | 0.00 | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.25 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| air plant before min 8, no enemy air seen | 0.03 | 0.00 | 0.00 | ok, short of aim |
| factories ordered with no metal for them, per seat | 0.44 | - | 0.00 | n/a |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 41.77 | 0.00 | - | FAIL (worse than release, 100% of resamples) |
| same costly building started again unpaid /10min | 1.71 | - | 0.00 | n/a |
| extractor share, team game, min 8-20 (neg) | 0.50 | 0.44 | - | ok |
| their basic towers killed /10min (neg) | -2.89 | -2.50 | - | ok |
| largest unit type, share of army metal | 0.21 | 0.31 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1575.62 | 704.58 | 0.00 | FAIL (worse than release, 100% of resamples) |
| games won or ahead | 1.00 | 0.50 | - | ok |

Contract: **FAIL (11)** over 5 games (36 of our seats, 4 release seats); 17 check(s) short of his aim.

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## Raiders by stock task (raidercensus, minutes 0-12, per seat-minute)

| lane | raid | guard | scout | defend |
|---|---|---|---|---|
| raiders on stock tasks | 1.73 | 1.00 | 1.02 | 0.30 |
| installed v0.5.25 | 0 | 0.00 | 0.02 | 0 |
| his v0.5.24 online seats (39 seat-logs, for scale) | 1.50 | 1.03 | 0.89 | 0.80 |

## Per game (side A first; army and income by side)

| game | side A | army at 8 A/B | army at 12 A/B | income at 12 A/B | extractors at 8 A/B | at 12 A/B | buildings killed A/B by 25 |
|---|---|---|---|---|---|---|---|
| seed 1 | raid | 3,730 / 2,580 | 6,740 / 4,535 | 217 / 184 | 55 / 52 | 98 / 81 | 19,294 / 32,133 |
| seed 1 | installed | 3,770 / 2,995 | 5,620 / 6,345 | 211 / 244 | 60 / 62 | 89 / 100 | 52,258 / 34,897 |
| seed 2 | raid | 2,470 / 1,820 | 8,390 / 1,680 | 228 / 172 | 64 / 57 | 100 / 79 | 66,062 / 25,939 |
| seed 2 | installed | 3,300 / 2,525 | 8,770 / 5,320 | 236 / 190 | 64 / 64 | 111 / 92 | 41,493 / 29,789 |
| vs BARb | raid | 3,385 / 4,200 | 7,190 / 11,080 | 201 / 126 | 54 / 55 | 96 / 74 | 33,495 / 28,620 |
| vs BARb (`matches/raidctl-barb-s1`) | installed | 3,820 / 5,965 | 6,105 / 14,455 | 220 / 134 | 60 / 44 | 106 / 70 | 37,410 / 27,448 |

The raiders leave the main army: army metal counts them, and the side with raiders was not behind on army at 8 or 12 minutes, so what the main body loses is within these games' spread. Early-raid figures against BARb, our four seats: raid seats killed 20 / 33 enemy extractors and builders by minute 8 / 12 (installed 2 / 15); own extractors lost uncovered by minute 12, 6 vs 7.

## His online games, v0.5.24 against v0.5.25 (L110 (1), recorded on 32189)

Five games each (v0.5.24: 12-08 Altored Divide, Comet Catcher, The Cold Place, All That Simmers, Talus; v0.5.25: 12-09 Otago, Seven Rivers, Ascendancy, Cells, Rosetta), per seat:

| version | seats | killed by min 8 | by min 12 | min in enemy-held zones by 10 | own extractors lost by 12 | of them uncovered |
|---|---|---|---|---|---|---|
| v0.5.24 model seats | 36 | 0.78 | 1.47 | 1.00 | 2.36 | 1.06 |
| v0.5.25 model seats | 34 | 1.03 | 2.53 | 0.65 | 3.21 | 2.24 |
| v0.5.25 rules-army seat (Rosetta t17) | 1 | 3.00 | 7.00 | 1.68 | 9.00 | 6.00 |
| humans in the v0.5.24 games | 28 | 1.54 | 5.39 | 0.57 | 1.32 | 0.64 |
| humans in the v0.5.25 games | 29 | 2.17 | 6.79 | 0.48 | 1.76 | 1.03 |

Kills did not fall from v0.5.24 to v0.5.25 in his games; time on their ground fell by a third and our extractors lost with nobody near doubled (Rosetta alone is 6 a seat). Different maps and opponents each night.

## Behaviour contract, raid seats against the installed copy's seats

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.30 | 1.50 | - | ok |
| t2->4th moho (min) | 4.93 | 5.19 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.36 | 0.25 | 0.00 | worse, within noise (46% of resamples) |
| adv plant frame x | 1.38 | 1.36 | 1.50 | ok |
| near-done /10k built | 0.43 | 0.57 | 0.00 | ok, short of aim |
| t2 cons given early | 3.38 | 4.25 | 0.00 | ok, short of aim |
| supers before 4 moho | 1.33 | 0.94 | 0.00 | ok, short of aim |
| lone t2 con minutes | 1.07 | 1.12 | 0.00 | ok, short of aim |
| base lost /covered min | 0.00 | 15.56 | 0.00 | ok |
| oldest plant order min | 3.18 | 2.59 | - | ok |
| no t2 by minute 20 | 0.12 | 0.12 | - | ok |
| frozen minutes | 0.00 | 0.00 | 0.00 | ok |
| com minutes on their half | 3.31 | 3.84 | - | ok |
| com lost on their half | 0.00 | 0.06 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.12 | 0.19 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 2.40 | 3.23 | 0.00 | ok, short of aim |
| their mex killed /10min (neg) | -6.28 | -5.78 | - | ok |
| their army / ours, 8-12 min | 0.44 | 0.42 | - | ok |
| lost per killed | 1.38 | 1.48 | - | ok |
| reclaimed / killed (neg) | -0.28 | -0.24 | - | ok |
| bare-hands minutes | 0.00 | 0.00 | 0.00 | ok |
| mex done by 3 min (neg) | -5.00 | -4.00 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.04 | 0.04 | 0.00 | ok, short of aim |
| army lost outgunned | 0.45 | 0.53 | - | ok |
| army joins fights late | 0.25 | 0.31 | - | ok |
| adv air plant wanted, unbuilt min | - | 0.00 | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.87 | 0.80 | - | ok |
| buildings killed unanswered | 0.17 | 0.14 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.17 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.16 | 0.18 | - | ok |
| minutes without a land lab | 0.00 | 0.04 | 0.00 | ok |
| army when the advanced lab starts (neg) | -1140.00 | -2040.00 | - | worse, within noise (75% of resamples) |
| advanced lab start minute, non-economy seats (neg) | -12.70 | -14.99 | - | FAIL (worse than release, 99% of resamples) |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.07 | 0.08 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.00 | 0.00 | ok |
| minutes without a converter | 0.00 | 0.00 | 0.00 | ok |
| wiped bomber runs | 0.19 | 0.26 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 5.40 | 8.67 | 0.00 | ok, short of aim |
| waves collapsed on arrival | 0.03 | 0.02 | 0.00 | ok, short of aim |
| armed unit-s idle over 10 s | 0.09 | 0.15 | 0.00 | ok, short of aim |
| army metal-s idle, no enemy in reach | 0.08 | 0.09 | 0.00 | ok, short of aim |
| idle groups sent alone, metal lost in 120 s | 0.39 | 0.44 | 0.00 | ok, short of aim |
| enemy extractors+builders killed by min 8 (neg) | -1.44 | -1.12 | - | ok |
| enemy extractors+builders killed by min 12 (neg) | -4.38 | -3.12 | - | ok |
| unit-min in enemy-held zones by min 10 (neg) | -0.59 | -0.29 | - | ok |
| own extractors lost uncovered by min 12 | 0.75 | 1.06 | 0.00 | ok, short of aim |
| gun battery minutes on a target losing nothing | 0.50 | 0.00 | 0.00 | ok, short of aim |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.00 | 0.00 | 0.00 | ok |
| nuke volleys that killed nothing | - | - | - | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| ground given up share | 0.17 | 0.21 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.97 | -0.93 | - | ok |
| army share (neg) | 0.37 | 0.41 | - | FAIL (worse than release, 91% of resamples) |
| share of the game stalled on energy | 0.46 | 0.38 | - | worse, within noise (69% of resamples) |
| share of the game stalled on metal | 0.27 | 0.21 | - | worse, within noise (62% of resamples) |
| -log income at 20 | -4.52 | -4.50 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | 0.00 | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.25 | 0.25 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.50 | 0.31 | 0.00 | ok, short of aim |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 42.93 | 35.76 | - | ok |
| same costly building started again unpaid /10min | 1.80 | 1.64 | 0.00 | ok, short of aim |
| extractor share, team game, min 8-20 (neg) | 0.52 | 0.47 | - | ok |
| their basic towers killed /10min (neg) | -3.15 | -2.94 | - | ok |
| largest unit type, share of army metal | 0.21 | 0.20 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1558.75 | 1812.50 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (2)** over 4 games (16 of our seats, 16 release seats); 24 check(s) short of his aim.
