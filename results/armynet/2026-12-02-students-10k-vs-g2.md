<!-- meta {"date": "2026-12-02", "topic": "armynet", "title": "Students at 10k (S2 1.6M, S1 4M) vs G2, Battle Blitz, real time", "games": 20, "W": 6, "L": 12, "w": 0, "l": 0, "verdict": "Neither 10k student beats G2: S2 4-8-0 over 12, S1 2-4-2 over 8. The 30k pair decides which sizes ship."} -->
# Students at 10k (S2 1.6M, S1 4M) vs G2, Battle Blitz, real time

- **Date:** 2026-12-02
- **Purpose:** first game read of the distilled students (Workhorse's KD runs) against G2, the model he hosts, before the
  30k checkpoints. Decides nothing alone; the 30k games do (and with them whether the 4M size ships).
- **Reader memory setting:** fix ON, `BARAI_ABSENT=1`, both seats.
- **Candidates:** S2 10k (`runtime/armynet/kd/s2-10k-onnx`, main.onnx.data 5a412d5c, 1.58M weights) and S1 10k
  (`kd/s1-10k-onnx`, 56eb6a7c, 3.96M weights). **Opponent:** G2 (`runtime/armynet/g2-onnx`, 8.02M weights).
- **Serve:** both seats the frozen `online/aeaf5801b4/tools/armynet/serve_guards.py` (33e1755a) through
  `serve_rate.py --every 1`, CPU ONNX, 2 threads each, G2's flags (`--forces --learned --rally --arc --fbias -0.19
  --cluster-fight --force-idle --absent`), no history inputs. Unit stats from the old defs file (these games predate
  live E lines).
- **Games:** Battle Blitz (the lobby's tweaks), Comet Catcher Remake 1.8, 1v1, both +50, Armada, real time (speed 1,
  no wait mode: a late answer is late in the game), 40-min cap. Seeds 1-4 from both seatings. Runner
  `runtime/armynet/kd_games.sh`, lanes armynet and gym3.
- **Code:** both lanes `ea68e61340+a2a689e4ffab`; the DLL on both lanes was hand-copied, md5 a12d92e86e1 (11-30
  18:26, before the E-line build).
- **Seat reads:** `python tools/armynet/h2h_seats.py h2h-kds2 h2h-kds2swap` and `h2h-kds1 h2h-kds1swap`;
  loss turns `tools/armynet/loss_turn.py runtime/armynet/mvr-h2h-<set>.log --md`.

## Result

| candidate | W-L-D | games | seating 1 | seating 2 |
|---|---|---|---|---|
| S2 10k | 4-8-0 | 12 (seeds 1 and 2 of seating 1 and 2 ran twice after a resume; all counted) | 4-2 | 0-6 |
| S1 10k | 2-4-2 | 8 | 2-1-1 | 0-3-1 |

Both lose to G2. Seating weighs heavily in sets this small: S2 won 4 of 6 in seating 1 (seeds 1 and 2, each
played twice) and lost all 6 of seating 2.

## Answer time per seat (ms a decision, mean of the game; worst minute in brackets)

| set | candidate | G2 |
|---|---|---|
| S2 10k | 36-131 ms (worst minute 306), 0% late | 92-185 ms (worst minute 376), up to 1.5% late steps |
| S1 10k | 66-121 ms (worst minute 229), 0% late | 120-171 ms (worst minute 286), 0% late |

These are serve (Python) plus ONNX on 2 threads with two games running. The native helper's own part, measured
separately on the 600-state fixture, is 5.2 ms median; the model graphs dominate.

## When each loss turned (the candidate's side; minute from which it stayed behind for good)

| set | seed | result | min | army | income | buildings killed |
|---|---|---|---|---|---|---|
| S2 seating 1 | 3 | L | 16 | 8 | 14 | 10 |
| S2 seating 1 | 4 | L | 23 | 2 (never ahead) | 2 (never ahead) | 4 |
| S2 seating 2 | 1 | L | 25 | 16 | 14 | 14 |
| S2 seating 2 | 2 | L | 11 | 4 | 2 (never ahead) | 6 |
| S2 seating 2 | 3 | L | 21 | 18 | 8 | 4 (never ahead) |
| S2 seating 2 | 4 | L | 15 | 4 | 8 | 12 |
| S1 seating 1 | 4 | L | 20 | 4 | 8 | 14 |
| S1 seating 2 | 1 | L | 14 | 4 | 4 | 4 |
| S1 seating 2 | 2 | L | 14 | 12 | 8 | 8 |
| S1 seating 2 | 3 | L | 19 | 12 | 2 (never ahead) | 14 |
| S1 seating 2 | 4 | cap | 39 | 18 | 6 | 8 |

Most losses turn on the army first (minute 4-12), then income. Both students give up the army trade early.

## Reading

At 10k steps both students play worse than G2. The 30k checkpoints (S2
691db0a8, S1 96604396) play G2 next, on live E lines; 4M ships only if S1 30k plays better than S2 30k against G2.
