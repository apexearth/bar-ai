<!-- meta {"date": "2026-12-09", "topic": "armynet", "title": "Zone model cm5 (live2, link .5, f16-rounded helper) against the installed v0.5.25 (192), Flats 4v4, sides swapped", "games": 4, "W": 0, "L": 0, "w": 2, "l": 2, "inc20": 1.03, "verdict": "Side A won all four games on buildings killed and income, so the swap decides it. cm5 won by less as A (1.5x and 1.9x buildings killed) than the installed build did as A (3.4x and 3.2x). Buildings killed over the four games: cm5 139,847, installed 198,930. Army at the end level (121,190 vs 115,380). cm5 sent fewer groups out from home (.27 of home metal per decision vs .44) and lost less per unit sent in every order kind. But it stood longer in cleared empty zones (59,574 vs 46,708 metal-s a minute; first order out median 8 s vs 6 s) and stood idle more (25.8% vs 18.0% of group-decisions). Below level; cm5b not yet."} -->
# Zone model cm5 (live2, link .5, f16-rounded helper) against the installed v0.5.25 (192), Flats 4v4, sides swapped

- **Date:** 2026-12-09
- **Topic:** armynet
- **Purpose:** Fable L109: the ground trial. Apexcm5 = v0.5.25 byte for byte except the helper (current build, --zone-f16) and the zone model (cm5, --zone-joint 3, --zone-link .5). Apexbase = byte-identical to the installed v0.5.25. Seeds 1 and 2, each played with cm5 as side A and as side B, speed 4, game build 32189. Air on the rules for both.
- **Result:** 4 games: won 0, lost 0, timeouts ahead 2, behind 2; income at 20 min x1.03 ours/theirs
- **Verdict:** Side A won all four games on buildings killed and income, so the swap decides it. cm5 won by less as A (1.5x and 1.9x buildings killed) than the installed build did as A (3.4x and 3.2x). Buildings killed over the four games: cm5 139,847, installed 198,930. Army at the end level (121,190 vs 115,380). cm5 sent fewer groups out from home (.27 of home metal per decision vs .44) and lost less per unit sent in every order kind. But it stood longer in cleared empty zones (59,574 vs 46,708 metal-s a minute; first order out median 8 s vs 6 s) and stood idle more (25.8% vs 18.0% of group-decisions). Below level; cm5b not yet.
- **Game build tested:** test-32189-2da8472 (4 games) | **his lobby's build:** test-32189-2da8472
- **Ours:** Apexcm5-lane-cm5
- **Opponents:** Apexbase-lane-base
- **Code:** Apexbase-lane-base = `ea68e61340+a478b89fdd21` (4 games); Apexcm5-lane-cm5 = `ea68e61340+a478b89fdd21` (4 games)
- **Maps:** Flats and Forests v2.2
- **Sides:** Armada/Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexcm5:lane-cm5 --b Apexbase:lane-base --map Flats and Forests v2.2 --per-side 4 --minutes 25 --speed 4 --seed 1 --replay --out matches/cm5g-cb-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Flats and Forests v2.2 | Armada/Cortex | 1 | 0 | w | 25.0 | x1.09 | ea68e61340+a478b89fdd21 | `matches/cm5g-cb-s1` |
| 1 | Flats and Forests v2.2 | Armada/Cortex | 1 | 1 | l | 25.0 | x0.83 | ea68e61340+a478b89fdd21 | `matches/cm5g-bc-s1` |
| 2 | Flats and Forests v2.2 | Armada/Cortex | 2 | 0 | w | 25.0 | x1.27 | ea68e61340+a478b89fdd21 | `matches/cm5g-cb-s2` |
| 3 | Flats and Forests v2.2 | Armada/Cortex | 2 | 1 | l | 25.0 | x0.97 | ea68e61340+a478b89fdd21 | `matches/cm5g-bc-s2` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## Per game (side A listed first)

| game | side A | income at 20 A/B | army at 20 A/B | buildings killed by cm5 | by installed | army at end cm5 / installed |
|---|---|---|---|---|---|---|
| seed 1 | cm5 | 399 / 367 | 25,650 / 19,595 | 40,541 | 26,593 | 34,895 / 26,170 |
| seed 1 | installed | 405 / 337 | 26,110 / 12,505 | 18,481 | 62,089 | 25,865 / 36,955 |
| seed 2 | cm5 | 433 / 340 | 30,790 / 19,170 | 55,500 | 28,460 | 39,155 / 20,125 |
| seed 2 | installed | 358 / 348 | 31,865 / 20,845 | 25,325 | 81,788 | 21,275 / 32,130 |

## Leaving zones (`tools/armynet/zone_leave.py`, per unit, metal-weighted, from the recordings)

| | installed | cm5 |
|---|---|---|
| home (own building within one zone, no enemy seen in the unit's zone): metal ordered out per decision | .443 | .269 |
| enemy seen in the unit's zone: metal ordered out per decision | .354 | .280 |
| cleared zones: metal in episodes | 647,666 | 653,468 |
| ... closed by a zone order out | .32 | .25 |
| ... left on an earlier command | .31 | .36 |
| ... enemy seen there again first | .30 | .34 |
| ... died / stayed to the end | .06 / .01 | .05 / .01 |
| seconds from last enemy seen to the zone order out, median / p75 | 6 / 11 | 8 / 13 |
| metal-s standing in a cleared zone per game minute | 46,708 | 59,574 |

## Orders by kind (L107 table): units sent, died within 120 s, metal lost within 120 s per unit sent

| kind | installed sent | died | lost/unit | cm5 sent | died | lost/unit |
|---|---|---|---|---|---|---|
| idle alone | 1,597 | 41.9% | 42.2 | 5,570 | 28.6% | 28.9 |
| idle joined | 5,479 | 61.1% | 62.3 | 5,142 | 33.4% | 34.7 |
| commanded alone | 555 | 54.6% | 85.6 | 2,312 | 46.8% | 67.9 |
| commanded joined | 11,711 | 62.8% | 86.0 | 5,261 | 52.2% | 62.2 |

Zone lines: orders per group-minute 2.92 installed, 2.56 cm5; idle groups 18.0% vs 25.8% of group-decisions; mean p(keep) .573 vs .523.

## Behaviour contract, cm5 seats against the installed build's seats in these games

| check | ours | release | his aim | verdict |
|---|---|---|---|---|
| t2->1st moho (min) | 1.58 | 1.88 | - | ok |
| t2->4th moho (min) | 4.72 | 4.23 | 3.00 | ok, short of aim |
| lab-job leaves/job | 0.23 | 0.27 | 0.00 | ok, short of aim |
| adv plant frame x | 1.46 | 2.19 | 1.50 | ok |
| near-done /10k built | 0.33 | 0.43 | 0.00 | ok, short of aim |
| t2 cons given early | 3.12 | 4.19 | 0.00 | ok, short of aim |
| supers before 4 moho | 1.07 | 0.86 | 0.00 | ok, short of aim |
| lone t2 con minutes | 0.93 | 1.00 | 0.00 | ok, short of aim |
| base lost /covered min | 2.94 | 7.14 | 0.00 | ok, short of aim |
| oldest plant order min | 2.39 | 2.54 | - | ok |
| no t2 by minute 20 | 0.12 | 0.12 | - | ok |
| frozen minutes | 0.12 | 0.00 | 0.00 | ok, short of aim |
| com minutes on their half | 3.50 | 3.84 | - | ok |
| com lost on their half | 0.00 | 0.12 | 0.00 | ok |
| mex lost to ticks by 10 min | 0.50 | 0.38 | 0.00 | ok, short of aim |
| raider repeat kills /10min | 3.12 | 2.58 | 0.00 | worse, within noise (54% of resamples) |
| their mex killed /10min (neg) | -5.78 | -5.49 | - | ok |
| their army / ours, 8-12 min | 0.56 | 0.34 | - | ok |
| lost per killed | 1.48 | 1.48 | - | ok |
| reclaimed / killed (neg) | -0.20 | -0.23 | - | ok |
| bare-hands minutes | 0.38 | 0.00 | 0.00 | ok, short of aim |
| mex done by 3 min (neg) | -4.00 | -4.50 | - | ok |
| AA panics on unarmed air | 0.00 | 0.00 | 0.00 | ok |
| army idle on dead enemy ground | 0.02 | 0.03 | 0.00 | ok, short of aim |
| army lost outgunned | 0.53 | 0.41 | - | worse, within noise (74% of resamples) |
| army joins fights late | 0.25 | 0.30 | - | ok |
| adv air plant wanted, unbuilt min | - | - | 0.00 | n/a |
| one-way aircraft share of army metal | 0.00 | 0.00 | 0.00 | ok |
| armed units priced with no power | 0.00 | 0.00 | 0.00 | ok |
| buildings killed with the commander away | 0.80 | 0.77 | - | ok |
| buildings killed unanswered | 0.16 | 0.17 | 0.00 | ok, short of aim |
| costly building metal lost with the army away | 0.15 | 0.19 | 0.00 | ok, short of aim |
| army off the line | 0.13 | 0.22 | - | ok |
| minutes without a land lab | 0.57 | 0.00 | 0.00 | ok, short of aim |
| army when the advanced lab starts (neg) | -2090.00 | -1945.00 | - | ok |
| advanced lab start minute, non-economy seats (neg) | -13.61 | -12.38 | - | ok |
| own extractors reclaimed | 0.00 | 0.00 | 0.00 | ok |
| defence under half its target while buildings die | 0.14 | 0.06 | 0.00 | ok, short of aim |
| minutes 2-10 without a constructor | 0.00 | 0.12 | 0.00 | ok |
| minutes without a converter | 0.10 | 0.00 | 0.00 | ok, short of aim |
| wiped bomber runs | 0.31 | 0.29 | 0.00 | ok, short of aim |
| runs turned back | 0.00 | 0.00 | 0.00 | ok |
| gunships sent to lose | 0.00 | 0.00 | 0.00 | ok |
| stacked radar/jammers | 0.00 | 0.00 | 0.00 | ok |
| army stuck /10min/1k army | 9.06 | 6.30 | 0.00 | worse, within noise (88% of resamples) |
| waves collapsed on arrival | 0.03 | 0.02 | 0.00 | ok, short of aim |
| armed unit-s idle over 10 s | 0.21 | 0.11 | 0.00 | FAIL (worse than release, 96% of resamples) |
| army metal-s idle, no enemy in reach | 0.16 | 0.06 | 0.00 | FAIL (worse than release, 96% of resamples) |
| idle groups sent alone, metal lost in 120 s | 0.32 | 0.38 | 0.00 | ok, short of aim |
| gun battery minutes on a target losing nothing | 0.17 | 0.00 | 0.00 | ok, short of aim |
| aircraft handed to a ground attack | - | - | 0.00 | n/a |
| commander withdraws from 4,000+ away | 0.06 | 0.44 | 0.00 | ok, short of aim |
| nuke volleys that killed nothing | - | - | - | n/a |
| heavy bombers zeroed before a run | 0.00 | 0.00 | 0.00 | ok |
| bomber strikes at a mobile unit they cannot kill in a pass | - | - | 0.00 | n/a |
| ground given up share | 0.18 | 0.28 | 0.00 | ok, short of aim |
| anomalous seats | - | - | 0.00 | n/a |
| log peak cons per income | -0.94 | -0.98 | - | ok |
| army share (neg) | 0.36 | 0.40 | - | FAIL (worse than release, 96% of resamples) |
| share of the game stalled on energy | 0.48 | 0.41 | - | worse, within noise (62% of resamples) |
| share of the game stalled on metal | 0.32 | 0.24 | - | worse, within noise (60% of resamples) |
| -log income at 20 | -4.47 | -4.49 | - | ok |
| water-only weapons share against a fleet (neg) | - | - | - | n/a |
| aircraft stop late | - | - | 0.00 | n/a |
| air idle late, longest min | - | - | - | n/a |
| heaviest units standing idle, longest min | - | - | 0.00 | n/a |
| own advanced lab before min 8, team game | 0.25 | 0.25 | - | ok |
| air plant before min 8, no enemy air seen | 0.00 | 0.00 | 0.00 | ok |
| factories ordered with no metal for them, per seat | 0.88 | 0.38 | 0.00 | worse, within noise (84% of resamples) |
| long-range cannons after the first (neg) | - | - | - | n/a |
| large sites open, seconds of income | 38.80 | 32.29 | - | ok |
| same costly building started again unpaid /10min | 2.32 | 1.35 | 0.00 | FAIL (worse than release, 93% of resamples) |
| extractor share, team game, min 8-20 (neg) | 0.49 | 0.51 | - | ok |
| their basic towers killed /10min (neg) | -2.42 | -2.99 | - | worse, within noise (52% of resamples) |
| largest unit type, share of army metal | 0.21 | 0.22 | - | ok |
| standout share of army (neg) | - | - | - | n/a |
| metal lost to shorter-ranged killers /10min | 1531.25 | 1345.00 | 0.00 | ok, short of aim |
| games won or ahead | 0.50 | 0.50 | - | ok |

Contract: **FAIL (4)** over 4 games (16 of our seats, 16 release seats); 29 check(s) short of his aim.

## Early pressure and extractor cover (L110 checks, added after; `tools/armynet/early_raid.py`)

Per seat means, cm5 / installed: enemy extractors and constructors killed by minute 8: 1.06 / 0.81; by minute 12: 4.19 / 4.25; minutes of armed ground units inside enemy-held zones before minute 10: 0.40 / 0.80; own extractors an enemy killed before minute 12 with no own armed unit within one zone: 1.62 / 1.69. Both sides here are zone-model seats with raiders on the model; neither raids much.
