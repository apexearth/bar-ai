<!-- meta {"date": "2026-12-09", "topic": "armynet", "title": "Ground zone hold released when the queue empties (no re-send), 192 model, head-to-head against the installed hold, seed and swap", "games": 2, "W": 0, "L": 0, "w": 2, "l": 0, "inc20": 1.25, "verdict": "The reading is near zero on ground already: ground group-decisions read commanded while every member stood at its point out of contact, 1.8% installed and 2.2% fixed (13,571 and 15,090 decisions). The fix made idle groups 20.9% of decisions (installed 17.3%), orders per group-minute 3.29 (3.02), re-sends 3,719 (4,476). Idle groups sent alone: 606 against 593, metal lost within 120 s 31,566 against 29,265. Buildings killed lower on the fixed side in both games (24,133 vs 29,259; 18,974 vs 34,299); army at the end similar. Not kept for ground; the aircraft version stays."} -->
# Ground zone hold released when the queue empties (no re-send), 192 model, head-to-head against the installed hold, seed and swap

- **Date:** 2026-12-09
- **Topic:** armynet
- **Purpose:** L105: does the installed helper tell the zone model that standing ground armies were just ordered to stand, and does releasing a unit once the engine finished its order (no re-send; sent back once after contact) change play? Same binary both sides; Apexgold adds --zone-resend (the installed hold). Flats and Forests 4v4, the z84v4-a seed, both zone, 25 min, speed 4.
- **Result:** 2 games: won 0, lost 0, timeouts ahead 2, behind 0; income at 20 min x1.25 ours/theirs
- **Verdict:** The reading is near zero on ground already: ground group-decisions read commanded while every member stood at its point out of contact, 1.8% installed and 2.2% fixed (13,571 and 15,090 decisions). The fix made idle groups 20.9% of decisions (installed 17.3%), orders per group-minute 3.29 (3.02), re-sends 3,719 (4,476). Idle groups sent alone: 606 against 593, metal lost within 120 s 31,566 against 29,265. Buildings killed lower on the fixed side in both games (24,133 vs 29,259; 18,974 vs 34,299); army at the end similar. Not kept for ground; the aircraft version stays.
- **Game build tested:** not recorded (2 games) | **his lobby's build:** not recorded
- **Ours:** Apexgfix-lane-gfix
- **Opponents:** Apexgold-lane-gold
- **Code:** Apexgfix-lane-gfix = `ea68e61340+a478b89fdd21` (2 games); Apexgold-lane-gold = `ea68e61340+a478b89fdd21` (2 games)
- **Maps:** Flats and Forests v2.2
- **Sides:** Armada/Cortex; **bonus:** 0; **time cap:** 25 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexgfix:lane-gfix --b Apexgold:lane-gold --map Flats and Forests v2.2 --per-side 4 --minutes 25 --speed 4 --seed 1 --replay --out matches/gh-fixold-s1`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Flats and Forests v2.2 | Armada/Cortex | 1 | 0 | w | 25.0 | x2.00 | ea68e61340+a478b89fdd21 | `matches/gh-fixold-s1` |
| 1 | Flats and Forests v2.2 | Armada/Cortex | 1 | 1 | w | 25.0 | x0.78 | ea68e61340+a478b89fdd21 | `matches/gh-oldfix-s1` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## Loss rate by order kind (L107)

Units in each zone order, the share that died within 120 s and metal lost within 120 s per unit sent. A unit is re-ordered every 10 s, so one death counts against every order it had in its last 120 s: compare kinds, not the absolute rates. Survivors' costs are not in the logs, so the rate is per unit, not per metal sent.

```
Apexgfix
   idle alone        units sent    821  died within 120 s  42.0%  metal lost per unit sent   38.4  (lost 31566)
   idle joined       units sent   3150  died within 120 s  62.0%  metal lost per unit sent   63.6  (lost 200277)
   commanded alone   units sent    273  died within 120 s  60.4%  metal lost per unit sent   82.2  (lost 22454)
   commanded joined  units sent   6796  died within 120 s  73.5%  metal lost per unit sent   96.7  (lost 656984)
Apexgold
   idle alone        units sent    720  died within 120 s  36.8%  metal lost per unit sent   40.6  (lost 29265)
   idle joined       units sent   2619  died within 120 s  54.9%  metal lost per unit sent   69.5  (lost 182129)
   commanded alone   units sent    221  died within 120 s  57.9%  metal lost per unit sent  140.9  (lost 31128)
   commanded joined  units sent   6583  died within 120 s  70.1%  metal lost per unit sent   99.2  (lost 652705)
```
