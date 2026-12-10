<!-- meta {"date": "2026-12-07", "topic": "armynet", "title": "Bridge phase 1 after the review fixes (Comet 4v4 rerun, parity off)", "games": 1, "W": 0, "L": 0, "w": 1, "l": 0, "inc20": 1.0, "verdict": "seat_check 0 FAIL of 128 (held-moving test now in per-frame units); anet.write 1.44 -> 0.76 ms a call over 8 seats, minutes 10-15 (-47%); in-sight rows vs the recorder median 0 / max 11 elmos; teammates 0 one-sided rows; zeroPos 0."} -->
# Bridge phase 1 after the review fixes (Comet 4v4 rerun, parity off)

- **Date:** 2026-12-07
- **Topic:** armynet
- **Purpose:** Rerun the after game on the reviewer-fixed phase 1 DLL (Fable L29) with parity files off, so seat_check and anet.write compare like for like with bridge-before-cc4. All 8 seats stub-served; win/loss is not a result.
- **Result:** 1 games: won 0, lost 0, timeouts ahead 1, behind 0; income at 20 min x1.00 ours/theirs
- **Verdict:** seat_check 0 FAIL of 128 (held-moving test now in per-frame units); anet.write 1.44 -> 0.76 ms a call over 8 seats, minutes 10-15 (-47%); in-sight rows vs the recorder median 0 / max 11 elmos; teammates 0 one-sided rows; zeroPos 0.
- **Ours:** Apexhist-lane-hist
- **Opponents:** Apexhist-lane-hist
- **Code:** Apexhist-lane-hist = `ea68e61340+532fbdec57c7` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 15 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexhist:lane-hist --b Apexhist:lane-hist --per-side 4 --map Comet Catcher Remake 1.8 --minutes 15 --seed 1 --speed 2 --handicap 50,50 --sides Armada,Armada --ai-option armynet=external --ai-option-b armynet=external --replay --mem-game-gb 9 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\matches\_engine-bridge-after2-cc4 --out C:\Users\apexe\WebstormProjects\bar-ai\matches\bridge-after2-cc4`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | w | 15.0 | x1.00 | ea68e61340+532fbdec57c7 | `matches/bridge-after2-cc4` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
