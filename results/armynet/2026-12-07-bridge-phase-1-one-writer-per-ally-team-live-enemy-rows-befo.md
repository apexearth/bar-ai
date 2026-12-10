<!-- meta {"date": "2026-12-07", "topic": "armynet", "title": "Bridge phase 1: one writer per ally team, live enemy rows (before/after, Comet 4v4)", "games": 2, "W": 0, "L": 0, "w": 0, "l": 2, "inc20": 0.7, "verdict": "Phase 1 reads what training read: in-sight enemy rows vs the recorder median 4 / max 694 elmos before, 0 / 10 after; radar rows stay a player's error position (median 50); teammates' one-sided rows 6/29 -> 0/0; anet.write over 8 seats 1.44 -> 0.86 ms a call (parity files included). The recorder's extra 2% are units in their death animation, not a bridge gap. The parity read (online serve, argmax places, A/A 451/451 identical) moves 13.6% of sent orders over 64 elmos, mostly through the whole view and memory rather than the row beside the unit: a model-sized change, not a no-op. Reviewer pending; phase 2 held."} -->
# Bridge phase 1: one writer per ally team, live enemy rows (before/after, Comet 4v4)

- **Date:** 2026-12-07
- **Topic:** armynet
- **Purpose:** Measure the one-writer bridge change (Fable L14/L23) against today's bridge: enemy rows against the training recorder on each game's replay, teammates' rows, the sim-thread write cost, and the model's orders on live vs cached rows. All 8 seats stub-served, so the win/loss is not a result.
- **Result:** 2 games: won 0, lost 0, timeouts ahead 0, behind 2; income at 20 min x0.70 ours/theirs
- **Verdict:** Phase 1 reads what training read: in-sight enemy rows vs the recorder median 4 / max 694 elmos before, 0 / 10 after; radar rows stay a player's error position (median 50); teammates' one-sided rows 6/29 -> 0/0; anet.write over 8 seats 1.44 -> 0.86 ms a call (parity files included). The recorder's extra 2% are units in their death animation, not a bridge gap. The parity read (online serve, argmax places, A/A 451/451 identical) moves 13.6% of sent orders over 64 elmos, mostly through the whole view and memory rather than the row beside the unit: a model-sized change, not a no-op. Reviewer pending; phase 2 held.
- **Ours:** Apexhist-lane-hist, Apexrsoff-lane-rsoff
- **Opponents:** Apexhist-lane-hist, Apexrsoff-lane-rsoff
- **Code:** Apexhist-lane-hist = `ea68e61340+705381a32f28` (1 games); Apexrsoff-lane-rsoff = `ea68e61340+31b6b3804dd9` (1 games)
- **Maps:** Comet Catcher Remake 1.8
- **Sides:** Armada; **bonus:** [50, 50]; **time cap:** 15 min
- **Runs:** .
- **Command (first game):** `run_match.py --a Apexrsoff:lane-rsoff --b Apexrsoff:lane-rsoff --per-side 4 --map Comet Catcher Remake 1.8 --minutes 15 --seed 1 --speed 2 --handicap 50,50 --sides Armada,Armada --ai-option armynet=external --ai-option-b armynet=external --replay --mem-game-gb 9 --write-dir C:\Users\apexe\WebstormProjects\bar-ai\matches\_engine-bridge-before-cc4 --out C:\Users\apexe\WebstormProjects\bar-ai\matches\bridge-before-cc4`

Results are ours, counted by seat. W/L decided; w/l a time-capped game ahead/behind on income at the end.

| # | map | sides | seed | our seat | result | minutes | income at 20 | code | game |
|---|---|---|---|---|---|---|---|---|---|
| 0 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 15.0 | x0.52 | ea68e61340+31b6b3804dd9 | `matches/bridge-before-cc4` |
| 1 | Comet Catcher Remake 1.8 | Armada | 1 | 0 | l | 15.0 | x0.95 | ea68e61340+705381a32f28 | `matches/bridge-after-cc4` |

## Anomalies

Seats far outside the release's normal play in the same regime (`tools/anomaly.py`, robust z >= 5 against every finished release seat).

```
anomaly: no baseline for v0.5.23 (run `python tools/anomaly.py build`)
```
