<!-- meta {"date": "2026-12-04", "topic": "armynet", "title": "Red Comet 2v2: model pair flying its own air against the rules flying it, each against a rules pair of the same build", "games": 16, "W": 1, "L": 11, "w": 1, "l": 3, "inc20": null, "verdict": "The model pair loses to the rules pair under either air owner: mair 1 won, 6 lost, 1 timeout behind, lost per killed 3.44; rair 0 won, 5 lost, 1 ahead, 2 behind, 2.38. Air under the model has one owner (rules to model handover at the plane's first order in 89 and 92 planes, never back); its planes flip 26-35 per plane-hour, the rules air on the same seats 22-30, the rules pair's 12-15. Model air is not shown better; the army model with the release flags is weaker than the rules army here"} -->
# Red Comet 2v2: model pair flying its own air against the rules flying it, each against a rules pair of the same build

- **Date:** 2026-12-04
- **Topic:** armynet
- **Purpose:** His 12-04, after a watch game: more games of a 4M model pair (fixed library 5a837972, rc8 release flags) against a rules pair of the same build (armynet=barb), now that every model seat sees its units' orders; arm mair = the model also commands aircraft (armynet_air_rules=0), arm rair = aircraft stay with the rules (the v0.5.24 default, decided on blind seats). Results here are counted by hand from the model pair's side (both sides run one spec, so the generated table below counts seat 0 in every game)
- **Result:** 16 games, from the model pair's side: won 1, lost 11, timeouts ahead 1, behind 3 (mair 1-6, 0 ahead 1 behind; rair 0-5, 1 ahead 2 behind). The generated table and contract below count seat 0 in every game (side a), so in swap games they count the rules pair; use the hand table at the end
- **Verdict:** The model pair loses to the rules pair under either air owner: mair 1 won, 6 lost, 1 timeout behind, lost per killed 3.44; rair 0 won, 5 lost, 1 ahead, 2 behind, 2.38. Air under the model has one owner (rules to model handover at the plane's first order in 89 and 92 planes, never back); its planes flip 26-35 per plane-hour, the rules air on the same seats 22-30, the rules pair's 12-15. Model air is not shown better; the army model with the release flags is weaker than the rules army here
- **Ours:** Apexhist-lane-hist
- **Opponents:** Apexhist-lane-hist
- **Code:** Apexhist-lane-hist = `ea68e61340+f03731d9429f` (16 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apexhist:lane-hist --per-side 2 --map Red Comet Remake 1.8 --minutes 40 --seed 1 --speed 4 --handicap 50,50 --sides Armada,Armada --modoption apex_order_trace=1 --ai-option armynet=4M --ai-option armynet_air_rules=0 --ai-option-b armynet=barb --write-dir matches/_engine-redair-mair --out matches/redair-mair-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | 1 | 0 | L | 20.48 | x0.13 | ea68e61340+f03731d9429f | `matches/redair-mair-s1` |
| 1 | Red Comet Remake 1.8 | Armada | 1 | 0 | L | 20.31 | x0.14 | ea68e61340+f03731d9429f | `matches/redair-mair-s1swap` |
| 2 | Red Comet Remake 1.8 | Armada | 2 | 0 | L | 11.07 | - | ea68e61340+f03731d9429f | `matches/redair-mair-s2` |
| 3 | Red Comet Remake 1.8 | Armada | 2 | 0 | w | 40.0 | x1.00 | ea68e61340+f03731d9429f | `matches/redair-mair-s2swap` |
| 4 | Red Comet Remake 1.8 | Armada | 3 | 0 | L | 23.27 | x0.30 | ea68e61340+f03731d9429f | `matches/redair-mair-s3` |
| 5 | Red Comet Remake 1.8 | Armada | 3 | 0 | W | 39.3 | x1.12 | ea68e61340+f03731d9429f | `matches/redair-mair-s3swap` |
| 6 | Red Comet Remake 1.8 | Armada | 4 | 0 | L | 35.58 | x0.91 | ea68e61340+f03731d9429f | `matches/redair-mair-s4` |
| 7 | Red Comet Remake 1.8 | Armada | 4 | 0 | W | 18.91 | - | ea68e61340+f03731d9429f | `matches/redair-mair-s4swap` |
| 8 | Red Comet Remake 1.8 | Armada | 1 | 0 | L | 17.98 | - | ea68e61340+f03731d9429f | `matches/redair-rair-s1` |
| 9 | Red Comet Remake 1.8 | Armada | 1 | 0 | w | 40.0 | x0.87 | ea68e61340+f03731d9429f | `matches/redair-rair-s1swap` |
| 10 | Red Comet Remake 1.8 | Armada | 2 | 0 | L | 22.59 | x0.38 | ea68e61340+f03731d9429f | `matches/redair-rair-s2` |
| 11 | Red Comet Remake 1.8 | Armada | 2 | 0 | W | 24.63 | x4.07 | ea68e61340+f03731d9429f | `matches/redair-rair-s2swap` |
| 12 | Red Comet Remake 1.8 | Armada | 3 | 0 | w | 40.0 | x0.97 | ea68e61340+f03731d9429f | `matches/redair-rair-s3` |
| 13 | Red Comet Remake 1.8 | Armada | 3 | 0 | w | 40.0 | x1.36 | ea68e61340+f03731d9429f | `matches/redair-rair-s3swap` |
| 14 | Red Comet Remake 1.8 | Armada | 4 | 0 | L | 26.96 | x0.59 | ea68e61340+f03731d9429f | `matches/redair-rair-s4` |
| 15 | Red Comet Remake 1.8 | Armada | 4 | 0 | W | 20.01 | - | ea68e61340+f03731d9429f | `matches/redair-rair-s4swap` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## Results from the model pair's side

Counted by `result.json` winners against the model pair's ally (0, or 1 in swap games); a timeout is ahead or behind on
metal built. Metal killed and lost summed over the model pair's two seats.

| game | result | min | killed | lost | built ours / theirs |
|---|---|---|---|---|---|
| mair-s1 | L | 20.5 | 14,050 | 78,290 | 56,415 / 119,600 |
| mair-s1swap | W | 20.3 | 44,740 | 27,505 | 126,995 / 38,090 |
| mair-s2 | L | 11.1 | 3,440 | 36,085 | 25,775 / 25,470 |
| mair-s2swap | behind | 40.0 | 121,000 | 421,360 | 336,890 / 532,430 |
| mair-s3 | L | 23.3 | 15,465 | 94,600 | 59,880 / 153,330 |
| mair-s3swap | L | 39.3 | 119,735 | 373,205 | 292,240 / 465,170 |
| mair-s4 | L | 35.6 | 92,165 | 359,850 | 276,890 / 412,510 |
| mair-s4swap | L | 18.9 | 13,640 | 66,775 | 44,670 / 109,500 |
| rair-s1 | L | 18.0 | 17,095 | 67,315 | 47,570 / 83,540 |
| rair-s1swap | behind | 40.0 | 234,825 | 277,370 | 353,635 / 496,940 |
| rair-s2 | L | 22.6 | 19,075 | 88,920 | 62,875 / 140,635 |
| rair-s2swap | L | 24.6 | 22,250 | 104,860 | 77,485 / 181,285 |
| rair-s3 | ahead | 40.0 | 175,560 | 503,200 | 510,575 / 428,930 |
| rair-s3swap | behind | 40.0 | 152,885 | 345,590 | 365,680 / 497,690 |
| rair-s4 | L | 27.0 | 39,140 | 154,735 | 102,335 / 214,880 |
| rair-s4swap | L | 20.0 | 17,765 | 73,440 | 49,790 / 105,975 |

Lost per killed: mair 3.44, rair 2.38.

## Aircraft owners and flips

Order trace, armed aircraft (air builders left out). A flip: order i > 800 from i-1 and i+1 within 300 of i-1 within
6 s. Side a games and swap games given separately.

| arm | seats | planes ordered | by the model | rules then model | flips per plane-hour |
|---|---|---|---|---|---|
| mair | model pair | 593 / 487 | 572 / 464 | 89 / 92 (never model then rules) | 26.3 / 35.1 |
| mair | rules pair | 558 / 803 | 0 | 0 | 12.4 / 11.8 |
| rair | model pair | 564 / 599 | 0 | 0 | 22.2 / 30.4 |
| rair | rules pair | 507 / 926 | 0 | 0 | 13.0 / 14.9 |

Under the model, Banshees flip most (82-89 per plane-hour) and Thunderbirds 19-22; rules air on the model pair's seats
flips more than on the rules pair's, mostly fighter-task travel orders and retreat hand-offs.
