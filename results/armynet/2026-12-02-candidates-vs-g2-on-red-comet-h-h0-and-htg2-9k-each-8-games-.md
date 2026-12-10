<!-- meta {"date": "2026-12-02", "topic": "armynet", "title": "Candidates vs G2 on Red Comet: H, H0 and HTG2 (9k) each 8 games, three factions, four bonuses", "games": 24, "W": 12, "L": 12, "w": 0, "l": 0, "inc20": 1.68, "verdict": "Each candidate 4.0 of 8, pooled 12.0 of 24 vs G2's 12.0: nothing separates H, H0 or HTG2 from G2 here. 8 games per candidate ranks only by totals. Exchange after minute 5: H 0.94, H0 0.78, HTG2 1.18 (G2 0.91); negative-net attack share H 0.42, H0 0.42, HTG2 0.51 (G2 0.42)."} -->
# Candidates vs G2 on Red Comet: H, H0 and HTG2 (9k) each 8 games, three factions, four bonuses

- **Date:** 2026-12-02
- **Topic:** armynet
- **Purpose:** Fable's 12-01 order (his ask, replacing the rest of the judge queue): each history-arm candidate at 9k against plain G2 on a new map, all three factions and bonuses +0 to +200, both seats. Reader memory fix ON (BARAI_ABSENT=1) on both seats.
- **Result:** 24 games: won 12, lost 12, timeouts ahead 0, behind 0; income at 20 min x1.68 ours/theirs
- **Verdict:** Each candidate 4.0 of 8, pooled 12.0 of 24 vs G2's 12.0: nothing separates H, H0 or HTG2 from G2 here. 8 games per candidate ranks only by totals. Exchange after minute 5: H 0.94, H0 0.78, HTG2 1.18 (G2 0.91); negative-net attack share H 0.42, H0 0.42, HTG2 0.51 (G2 0.42).
- **Ours:** Apexblitz2-lane-blitz2, Apexgym3-lane-gym3, Apexhist-lane-hist
- **Opponents:** Apexblitz2-lane-blitz2, Apexgym3-lane-gym3, Apexhist-lane-hist
- **Code:** Apexblitz2-lane-blitz2 = `ea68e61340+02bf5eb85955` (11 games); Apexgym3-lane-gym3 = `ea68e61340+02bf5eb85955` (3 games); Apexhist-lane-hist = `ea68e61340+02bf5eb85955` (10 games)
- **Maps:** Red Comet Remake 1.8
- **Sides:** Armada, Cortex, Legion; **bonus:** [0, 0], [100, 100], [200, 200], [50, 50]; **time cap:** 40 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apexhist:lane-hist --map Red Comet Remake 1.8 --minutes 40 --seed 301 --speed 4 --handicap 0,0 --sides Armada,Armada --ai-option armynet=1 --ai-option-b armynet=1 --modoption experimentallegionfaction=1 --modoption multiplier_energyconversion=0.5 --modoption multiplier_energyproduction=0.8 --modoption tweakdefs=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakdefs.b64 --modoption tweakunits=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits.b64 --modoption tweakunits1=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits1.b64 --modoption tweakunits2=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits2.b64 --modoption tweakunits3=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits3.b64 --modoption tweakunits4=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits4.b64 --modoption tweakunits5=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits5.b64 --modoption tweakunits6=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits6.b64 --modoption tweakunits7=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits7.b64 --modoption tweakunits8=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits8.b64 --modoption tweakunits9=@C:/Users/apexe/WebstormProjects/bar-ai/runtime/battleblitz/live/tweakunits9.b64 --replay --out matches/mvr-rrg2-h-k0-s301`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Red Comet Remake 1.8 | Armada | 301 | 0 | W | 25.99 | x1.17 | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h-k0-s301` |
| 1 | Red Comet Remake 1.8 | Cortex | 302 | 0 | W | 25.36 | x58.86 | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h-k1-s302` |
| 2 | Red Comet Remake 1.8 | Legion | 303 | 0 | W | 24.54 | x1.56 | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h-k2-s303` |
| 3 | Red Comet Remake 1.8 | Armada | 304 | 0 | W | 12.37 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h-k3-s304` |
| 4 | Red Comet Remake 1.8 | Cortex | 305 | 0 | W | 16.1 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h-k4-s305` |
| 5 | Red Comet Remake 1.8 | Legion | 306 | 0 | W | 15.66 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h-k5-s306` |
| 6 | Red Comet Remake 1.8 | Armada | 307 | 0 | L | 32.63 | x1.00 | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h-k6-s307` |
| 7 | Red Comet Remake 1.8 | Cortex | 308 | 0 | L | 13.82 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h-k7-s308` |
| 8 | Red Comet Remake 1.8 | Cortex | 301 | 0 | L | 26.15 | x0.74 | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h0-k0-s301` |
| 9 | Red Comet Remake 1.8 | Legion | 302 | 0 | L | 8.9 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h0-k1-s302` |
| 10 | Red Comet Remake 1.8 | Armada | 303 | 0 | L | 11.98 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h0-k2-s303` |
| 11 | Red Comet Remake 1.8 | Cortex | 304 | 0 | L | 14.95 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h0-k3-s304` |
| 12 | Red Comet Remake 1.8 | Legion | 305 | 0 | W | 13.48 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h0-k4-s305` |
| 13 | Red Comet Remake 1.8 | Armada | 306 | 0 | W | 20.65 | x12.47 | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h0-k5-s306` |
| 14 | Red Comet Remake 1.8 | Cortex | 307 | 0 | W | 12.52 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h0-k6-s307` |
| 15 | Red Comet Remake 1.8 | Legion | 308 | 0 | W | 8.48 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-h0-k7-s308` |
| 16 | Red Comet Remake 1.8 | Legion | 301 | 0 | L | 16.7 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-htg2-k0-s301` |
| 17 | Red Comet Remake 1.8 | Armada | 302 | 0 | L | 18.15 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-htg2-k1-s302` |
| 18 | Red Comet Remake 1.8 | Cortex | 303 | 0 | L | 20.8 | x0.04 | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-htg2-k2-s303` |
| 19 | Red Comet Remake 1.8 | Legion | 304 | 0 | L | 11.54 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-htg2-k3-s304` |
| 20 | Red Comet Remake 1.8 | Armada | 305 | 0 | W | 16.7 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-htg2-k4-s305` |
| 21 | Red Comet Remake 1.8 | Cortex | 306 | 0 | W | 10.72 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-htg2-k5-s306` |
| 22 | Red Comet Remake 1.8 | Legion | 307 | 0 | L | 12.74 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-htg2-k6-s307` |
| 23 | Red Comet Remake 1.8 | Armada | 308 | 0 | L | 11.78 | - | ea68e61340+02bf5eb85955 | `matches/mvr-rrg2-htg2-k7-s308` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```

## Setup

- **The 'Result' line above counts seats, not models** (both seats are our AI on the same lane); the model scores are below.
- **Candidates:** H 9k `runtime/armynet/hist-h9k/model-009000.pt` (c8e7f1da, history inputs), H0 9k `hist-h0/model-009000.pt` (c1dd1b56, history off, same recipe), HTG2 9k `hist-htg2/model-009000.pt` (5a34089b, history as tokens), each served under `BARAI_HIST=1` (HTG2 also `BARAI_HIST_TOK=1`).
- **Opponent:** G2 `runtime/armynet/enemy1-absent/model-010000.pt` (2c0819b4) under `BARAI_HIST=1`. Before the set, G2's outputs on the 24 saved 11-30 outputs (Comet Catcher, out_old.npz) were byte-identical to the 11-30 record with history off, `BARAI_HIST=1` and `BARAI_HIST=1 BARAI_HIST_TOK=1` (24 of 24).
- **Serve:** a frozen copy, `runtime/armynet/online/aeaf5801b4/tools/armynet/serve_guards.py` (33e1755a), G2's flags on both seats (`--forces --learned --rally --arc --fbias -0.19 --cluster-fight --force-idle --absent`), wait mode; each seat's environment set only for its own serve.
- **Games:** Battle Blitz (the lobby's tweaks), Red Comet Remake 1.8, 1v1, the same faction on both seats, speed 4, 40-minute cap. Slot k = 0..7 per candidate: seed 301+k, bonus +0/+50/+100/+200 for k 0-1/2-3/4-5/6-7 (both seats), candidate on t(k mod 2), faction rotating Armada/Cortex/Legion shifted per candidate (each faction 8 of 24, each candidate 3/3/2). Runner `runtime/armynet/rr_g2.sh` (plan in `runtime/armynet/rrg2-plan.txt`), lanes hist, blitz2 and gym3 (the same AI); games 9-11 were cut by the guard when his game started on 12-01 and replayed whole on 12-02.
- **Legion:** KEEP extended with Legion's scout-role units; a 2-minute Legion smoke game per model gave orders from all four (G2 166, H 166, H0 205, HTG2 79). The Blitz unit table (`defs-blitz.json`) holds Legion's costs and was used for every read.

## Result by model (`tools/armynet/rr_read.py --dir runtime/armynet/rrg2`; win 1, cap 0.5)

| pair | first model's score from t0 | from t1 | first model's total | second model's total |
|---|---|---|---|---|
| H vs G2 | 3.0 of 4 | 1.0 of 4 | 4.0 of 8 | 4.0 of 8 |
| H0 vs G2 | 2.0 of 4 | 2.0 of 4 | 4.0 of 8 | 4.0 of 8 |
| HTG2 vs G2 | 1.0 of 4 | 3.0 of 4 | 4.0 of 8 | 4.0 of 8 |

| model | total | Armada | Cortex | Legion | +0 | +50 | +100 | +200 | mean minutes | exchange after min 5 | attacks (by weight) | negative net share |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| G2 | 12.0 of 24 | 4.0/8 | 4.0/8 | 4.0/8 | 3.0/6 | 3.0/6 | 3.0/6 | 3.0/6 | 16.8 | 0.91 (977k/1075k, 24 games) | 368.2 | 0.42 |
| H | 4.0 of 8 | 1.0/3 | 2.0/3 | 1.0/2 | 1.0/2 | 1.0/2 | 1.0/2 | 1.0/2 | 20.8 | 0.94 (488k/519k, 8 games) | 149.8 | 0.42 |
| H0 | 4.0 of 8 | 0.0/2 | 2.0/3 | 2.0/3 | 1.0/2 | 1.0/2 | 1.0/2 | 1.0/2 | 14.6 | 0.78 (212k/272k, 8 games) | 155.7 | 0.42 |
| HTG2 | 4.0 of 8 | 3.0/3 | 0.0/2 | 1.0/3 | 1.0/2 | 1.0/2 | 1.0/2 | 1.0/2 | 14.9 | 1.18 (294k/249k, 8 games) | 97.7 | 0.51 |
| candidates pooled | 12.0 of 24 | 4.0/8 | 4.0/8 | 4.0/8 | 3.0/6 | 3.0/6 | 3.0/6 | 3.0/6 | 16.8 | 0.96 (994k/1039k, 24 games) | 403.1 | 0.44 |

**8 games per candidate ranks only by totals**: a 4-of-8 split is what any two equal models give most often, and no faction or bonus cell has more than 3 games.

## Games

| pair | game | seed | faction | bonus | first model seat | result (first model) | minutes |
|---|---|---|---|---|---|---|---|
| H vs G2 | 0 | 301 | Armada | +0 | t0 | win | 26.0 |
| H0 vs G2 | 1 | 301 | Cortex | +0 | t0 | loss | 26.1 |
| HTG2 vs G2 | 2 | 301 | Legion | +0 | t0 | loss | 16.7 |
| H vs G2 | 3 | 302 | Cortex | +0 | t1 | loss | 25.4 |
| H0 vs G2 | 4 | 302 | Legion | +0 | t1 | win | 8.9 |
| HTG2 vs G2 | 5 | 302 | Armada | +0 | t1 | win | 18.1 |
| H vs G2 | 6 | 303 | Legion | +50 | t0 | win | 24.5 |
| H0 vs G2 | 7 | 303 | Armada | +50 | t0 | loss | 12.0 |
| HTG2 vs G2 | 8 | 303 | Cortex | +50 | t0 | loss | 20.8 |
| H vs G2 | 9 | 304 | Armada | +50 | t1 | loss | 12.4 |
| H0 vs G2 | 10 | 304 | Cortex | +50 | t1 | win | 14.9 |
| HTG2 vs G2 | 11 | 304 | Legion | +50 | t1 | win | 11.5 |
| H vs G2 | 12 | 305 | Cortex | +100 | t0 | win | 16.1 |
| H0 vs G2 | 13 | 305 | Legion | +100 | t0 | win | 13.5 |
| HTG2 vs G2 | 14 | 305 | Armada | +100 | t0 | win | 16.7 |
| H vs G2 | 15 | 306 | Legion | +100 | t1 | loss | 15.7 |
| H0 vs G2 | 16 | 306 | Armada | +100 | t1 | loss | 20.6 |
| HTG2 vs G2 | 17 | 306 | Cortex | +100 | t1 | loss | 10.7 |
| H vs G2 | 18 | 307 | Armada | +200 | t0 | loss | 32.6 |
| H0 vs G2 | 19 | 307 | Cortex | +200 | t0 | win | 12.5 |
| HTG2 vs G2 | 20 | 307 | Legion | +200 | t0 | loss | 12.7 |
| H vs G2 | 21 | 308 | Cortex | +200 | t1 | win | 13.8 |
| H0 vs G2 | 22 | 308 | Legion | +200 | t1 | loss | 8.5 |
| HTG2 vs G2 | 23 | 308 | Armada | +200 | t1 | win | 11.8 |

## When each loss turned, H's side (`loss_turn.py`)

| seed | result | min | army behind for good from min | income behind from | buildings killed behind from |
|---|---|---|---|---|---|
| 301 | W | 26 | - | - | - |
| 302 | L | 25 | 2 (never ahead) | 16 | 2 (never ahead) |
| 303 | W | 25 | - | - | - |
| 304 | L | 12 | 4 | 4 | 4 (never ahead) |
| 305 | W | 16 | - | - | - |
| 306 | L | 16 | 10 | 8 | 8 |
| 307 | L | 33 | 22 | 28 | 22 |
| 308 | W | 14 | - | - | - |

## When each loss turned, H0's side (`loss_turn.py`)

| seed | result | min | army behind for good from min | income behind from | buildings killed behind from |
|---|---|---|---|---|---|
| 301 | L | 26 | 24 | 16 | 4 (never ahead) |
| 302 | W | 9 | 8 | - | - |
| 303 | L | 12 | - | 10 | 8 |
| 304 | W | 15 | - | - | - |
| 305 | W | 13 | - | - | - |
| 306 | L | 21 | 8 | 14 | 6 |
| 307 | W | 13 | - | - | - |
| 308 | L | 8 | 6 | 6 | 8 |

## When each loss turned, HTG2's side (`loss_turn.py`)

| seed | result | min | army behind for good from min | income behind from | buildings killed behind from |
|---|---|---|---|---|---|
| 301 | L | 17 | 4 | 2 (never ahead) | 2 (never ahead) |
| 302 | W | 18 | - | - | - |
| 303 | L | 21 | 2 (never ahead) | 4 | 6 (never ahead) |
| 304 | W | 12 | - | - | - |
| 305 | W | 17 | - | - | - |
| 306 | L | 11 | 6 | 4 | 4 (never ahead) |
| 307 | L | 13 | 4 | 2 (never ahead) | 4 (never ahead) |
| 308 | W | 12 | - | - | - |

## Reading

On Red Comet across three factions and four bonuses, none of the three 9k arms is told apart from G2: 4-4 each. H scored 9.5 of 32 against G2 on Comet Catcher (12-01 page); here 4 of 8. HTG2 trades best after minute 5 (1.18) but loses more of its attacks than it wins (0.51), H0 trades worst (0.78). None of these differences is larger than 8 games can show.
