<!-- meta {"date": "2026-12-04", "topic": "armynet", "title": "Red Comet 2v2 with the stand head: model pair flying its own air against the rules flying it, each against a rules pair of the same build", "games": 16, "W": 2, "L": 9, "w": 4, "l": 1, "inc20": 0.95, "verdict": "With the stand head the model pair still loses to the rules pair more than it wins, but by less than with the release flags: mair 1 won, 5 lost, 1 timeout ahead, 1 behind, lost per killed 2.27 (release flags 3.44); rair 1 won, 4 lost, 3 ahead, 0 behind, 1.63 (2.38). Model air keeps one owner (rules to model handover at the plane's first order in 84 and 44 planes, never back) and now holds its targets: 2.2-2.4 flips per plane-hour against 26-35 with the release flags; the rules air on the model seats 22-24, the rules pair's 14-17. Between the arms rair reads better on results, inside 8-game noise"} -->
# Red Comet 2v2 with the stand head: model pair flying its own air against the rules flying it, each against a rules pair of the same build

- **Date:** 2026-12-04
- **Topic:** armynet
- **Purpose:** Fable 12-04: the same 16 games as the release-flags Red Comet air batch, with the stand head (rc9 package: release-pkg-rc8-standB launch, fixed library cb4ffed2, 4M s1-30k with its own s1 head on every model seat); arm mair = the model also commands aircraft (armynet_air_rules=0), rair = aircraft stay with the rules. Results here are counted by hand from the model pair's side (both sides run one spec, so the generated table counts seat 0 in every game)
- **Result:** 16 games, from the model pair's side: won 2, lost 9, timeouts ahead 4, behind 1 (mair 1-5, 1 ahead 1 behind; rair 1-4, 3 ahead 0 behind). Every model seat loaded 4M s1-30k with the stand head (stand counts in all 32 serve logs, force-idle 0) and the seat check passed every minute. The generated table and contract below count seat 0 in every game (side a), so in swap games they count the rules pair; use the hand table at the end
- **Verdict:** With the stand head the model pair still loses to the rules pair more than it wins, but by less than with the release flags: mair 1 won, 5 lost, 1 timeout ahead, 1 behind, lost per killed 2.27 (release flags 3.44); rair 1 won, 4 lost, 3 ahead, 0 behind, 1.63 (2.38). Model air keeps one owner (rules to model handover at the plane's first order in 84 and 44 planes, never back) and now holds its targets: 2.2-2.4 flips per plane-hour against 26-35 with the release flags; the rules air on the model seats 22-24, the rules pair's 14-17. Between the arms rair reads better on results, inside 8-game noise
- **Ours:** Apexhist-lane-hist
- **Opponents:** Apexhist-lane-hist
- **Code:** Apexhist-lane-hist = `ea68e61340+31b6b3804dd9` (16 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apexhist:lane-hist --per-side 2 --map Red Comet Remake 1.8 --minutes 40 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --modoption apex_order_trace=1 --ai-option armynet=4M --ai-option armynet_air_rules=0 --ai-option-b armynet=barb --write-dir matches/_engine-redairB-mair --out matches/redairB-mair-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | 1 | 0 | W | 38.52 | x2.49 | ea68e61340+31b6b3804dd9 | `matches/redairB-mair-s1` |
| 1 | Red Comet Remake 1.8 | Armada | 2 | 0 | l | 40.0 | x1.48 | ea68e61340+31b6b3804dd9 | `matches/redairB-mair-s2` |
| 2 | Red Comet Remake 1.8 | Armada | 3 | 0 | L | 23.38 | x0.18 | ea68e61340+31b6b3804dd9 | `matches/redairB-mair-s3` |
| 3 | Red Comet Remake 1.8 | Armada | 4 | 0 | L | 24.38 | x0.46 | ea68e61340+31b6b3804dd9 | `matches/redairB-mair-s4` |
| 4 | Red Comet Remake 1.8 | Armada | 1 | 0 | W | 39.88 | x1.00 | ea68e61340+31b6b3804dd9 | `matches/redairB-mair-s1swap` |
| 5 | Red Comet Remake 1.8 | Armada | 2 | 0 | W | 38.36 | x0.85 | ea68e61340+31b6b3804dd9 | `matches/redairB-mair-s2swap` |
| 6 | Red Comet Remake 1.8 | Armada | 3 | 0 | w | 40.0 | x0.58 | ea68e61340+31b6b3804dd9 | `matches/redairB-mair-s3swap` |
| 7 | Red Comet Remake 1.8 | Armada | 4 | 0 | W | 32.34 | x1.77 | ea68e61340+31b6b3804dd9 | `matches/redairB-mair-s4swap` |
| 8 | Red Comet Remake 1.8 | Armada | 1 | 0 | L | 38.28 | x1.42 | ea68e61340+31b6b3804dd9 | `matches/redairB-rair-s1` |
| 9 | Red Comet Remake 1.8 | Armada | 2 | 0 | w | 40.0 | x1.76 | ea68e61340+31b6b3804dd9 | `matches/redairB-rair-s2` |
| 10 | Red Comet Remake 1.8 | Armada | 3 | 0 | w | 40.0 | x1.64 | ea68e61340+31b6b3804dd9 | `matches/redairB-rair-s3` |
| 11 | Red Comet Remake 1.8 | Armada | 4 | 0 | L | 25.29 | x0.42 | ea68e61340+31b6b3804dd9 | `matches/redairB-rair-s4` |
| 12 | Red Comet Remake 1.8 | Armada | 1 | 0 | W | 33.15 | x1.11 | ea68e61340+31b6b3804dd9 | `matches/redairB-rair-s1swap` |
| 13 | Red Comet Remake 1.8 | Armada | 2 | 0 | l | 40.0 | x1.04 | ea68e61340+31b6b3804dd9 | `matches/redairB-rair-s2swap` |
| 14 | Red Comet Remake 1.8 | Armada | 3 | 0 | L | 37.04 | x0.50 | ea68e61340+31b6b3804dd9 | `matches/redairB-rair-s3swap` |
| 15 | Red Comet Remake 1.8 | Armada | 4 | 0 | W | 26.45 | x1.75 | ea68e61340+31b6b3804dd9 | `matches/redairB-rair-s4swap` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## Hand table, from the model pair's side

Model seats 0,1 in side-a games, 2,3 in swap games. Metal from each team's last stats row, summed per side.

| game | result | minutes | killed | lost | built (ours vs theirs) |
|---|---|---|---|---|---|
| mair-s1 | W | 38.5 | 275,670 | 216,475 | 608,715 vs 287,200 |
| mair-s2 | behind | 40.0 | 187,375 | 319,030 | 350,430 vs 469,175 |
| mair-s3 | L | 23.4 | 19,730 | 92,635 | 70,600 vs 189,280 |
| mair-s4 | L | 24.4 | 21,895 | 110,195 | 80,070 vs 206,085 |
| mair-s1swap | L | 39.9 | 109,035 | 404,110 | 316,245 vs 509,075 |
| mair-s2swap | L | 38.4 | 88,000 | 386,445 | 280,900 vs 443,100 |
| mair-s3swap | ahead | 40.0 | 175,850 | 312,875 | 448,655 vs 417,305 |
| mair-s4swap | L | 32.3 | 67,690 | 304,785 | 195,820 vs 320,310 |
| rair-s1 | L | 38.3 | 97,185 | 309,395 | 232,155 vs 407,000 |
| rair-s2 | ahead | 40.0 | 205,925 | 302,105 | 601,250 vs 336,175 |
| rair-s3 | ahead | 40.0 | 208,810 | 219,960 | 472,595 vs 291,100 |
| rair-s4 | L | 25.3 | 32,430 | 150,300 | 98,410 vs 231,185 |
| rair-s1swap | L | 33.1 | 65,105 | 227,200 | 170,855 vs 300,940 |
| rair-s2swap | ahead | 40.0 | 208,055 | 242,565 | 377,280 vs 366,610 |
| rair-s3swap | W | 37.0 | 262,215 | 221,805 | 559,560 vs 235,405 |
| rair-s4swap | L | 26.4 | 27,020 | 129,455 | 80,745 vs 172,050 |

| arm | W | L | ahead | behind | lost per killed | same arm, release flags |
|---|---|---|---|---|---|---|
| mair | 1 | 5 | 1 | 1 | 2.27 | 1-6, 0 ahead 1 behind, 3.44 |
| rair | 1 | 4 | 3 | 0 | 1.63 | 0-5, 1 ahead 2 behind, 2.38 |

## Who flies the aircraft

From the order trace (apex_order_trace=1); a flip is an order that moves the target more than 800 and the next one
puts it back within 300 inside 6 s.

| seats | armed planes | plane-hours | flips per plane-hour | release flags |
|---|---|---|---|---|
| mair, model seats, side a | 800 (769 by the model, 84 handed over from the rules) | 5.0 | 2.40 | 26-35 |
| mair, model seats, swap | 759 (720, 44 handed over) | 4.1 | 2.20 | |
| rair, model seats (rules air) | 1,157 (0 by the model) | 10.2 | 23.6 / 21.7 | 22-30 |
| rules pair | | | 14.4-17.1 / 15.6 | 12-15 |

Handovers go one way (fighter or idle task to the model, 7->1 and 2->1); no plane goes back to the rules.
