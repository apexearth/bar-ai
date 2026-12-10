<!-- meta {"date": "2026-12-10", "topic": "economy", "title": "Production brain with the hand-out hoist (59f27827) vs v0.5.26, 1v1, 4 maps, Mac", "games": 32, "W": 4, "L": 23, "w": 0, "l": 0, "inc20": null, "verdict": "Measured loser; the hoist is deleted in d3059287. The hoist handed the base's production pick to a builder ahead of every other want, whatever its price. Altored Cortex s2 (lost at 13.3 min): an advanced lab at 1.7 min (v=0.001), T1 lab copies at 3 and 6.2, an air plant at 11.6. Ancient Vault Armada s2 (lost at 19): an advanced lab at 1.6 min, three T1 copies by 6.7, four air plants 8.9-9.7, and 17 more plant hand-outs from 16 min, all at v=0.000-0.024. 5 games hit the 45-minute cap (draws, income not read)."} -->
# Production brain with the hand-out hoist (59f27827) vs v0.5.26, 1v1, 4 maps, Mac

- **Date:** 2026-12-10
- **Topic:** economy
- **Purpose:** Phase 2 of todo/central-build-brain.md (prodbrain.as: one base-wide production pick, other production wants dropped, the pick handed to a builder ahead of its election), with the plot-frames and gantry-site C++ fixes (0f75855e, 373767da). Run on the Mac (Workhorse), 45-minute cap.
- **Result:** 32 games: won 4, lost 23, 5 timelimits (drawn, income not read)
- **Verdict:** Measured loser; the hoist is deleted in d3059287. Two losses read: every plant hand-out was priced at v=0.000-0.024, yet it jumped extractors and energy. Altored Cortex s2 (lost at 13.3 min): an advanced lab at 1.7 min, T1 copies at 3 and 6.2, an air plant at 11.6. Ancient Vault Armada s2 (lost at 19): an advanced lab at 1.6 min, three T1 copies by 6.7, four air plants 8.9-9.7, then 17 more from 16 min. The filter (production wants of other defs leave the list) is kept and goes to brain-d.
- **Ours:** Apexbrain:lane-brain at `59f27827` (dylib 89229c45)
- **Opponents:** Apex:v0.5.26
- **Maps:** Altored Divide Remake 1.6.2, Ancient Vault 1.4, Comet Catcher Remake 1.8, Supreme Isthmus 2.1
- **Sides:** mirror, Armada or Cortex; seeds 1-2; each pairing played from both seats
- **Runs:** ChristosMBP2025 `vendor/workhorse-outbox/brain-site/`; read locally: `matches/mac/brain-site/`

| game | winner | end | minutes |
|---|---|---|---|
| altored Armada s1, ours team 0 | v0.5.26 | gameover | 20.31 |
| altored Armada s1, ours team 1 | v0.5.26 | gameover | 26.94 |
| altored Armada s2, ours team 0 | v0.5.26 | gameover | 23.68 |
| altored Armada s2, ours team 1 | v0.5.26 | gameover | 28.98 |
| altored Cortex s1, ours team 0 | v0.5.26 | gameover | 19.37 |
| altored Cortex s1, ours team 1 | v0.5.26 | gameover | 26.24 |
| altored Cortex s2, ours team 0 | ours | gameover | 32.99 |
| altored Cortex s2, ours team 1 | v0.5.26 | gameover | 13.3 |
| vault Armada s1, ours team 0 | v0.5.26 | gameover | 25.11 |
| vault Armada s1, ours team 1 | v0.5.26 | gameover | 43.32 |
| vault Armada s2, ours team 0 | v0.5.26 | gameover | 18.97 |
| vault Armada s2, ours team 1 | v0.5.26 | gameover | 21.74 |
| vault Cortex s1, ours team 0 | v0.5.26 | gameover | 34.79 |
| vault Cortex s1, ours team 1 | draw | timelimit | 45.0 |
| vault Cortex s2, ours team 0 | v0.5.26 | gameover | 34.39 |
| vault Cortex s2, ours team 1 | draw | timelimit | 45.0 |
| comet Armada s1, ours team 0 | v0.5.26 | gameover | 31.86 |
| comet Armada s1, ours team 1 | v0.5.26 | gameover | 37.91 |
| comet Armada s2, ours team 0 | ours | gameover | 29.88 |
| comet Armada s2, ours team 1 | v0.5.26 | gameover | 21.66 |
| comet Cortex s1, ours team 0 | v0.5.26 | gameover | 25.68 |
| comet Cortex s1, ours team 1 | ours | gameover | 35.87 |
| comet Cortex s2, ours team 0 | ours | gameover | 38.38 |
| comet Cortex s2, ours team 1 | draw | timelimit | 45.0 |
| isthmus Armada s1, ours team 0 | draw | timelimit | 45.0 |
| isthmus Armada s1, ours team 1 | v0.5.26 | gameover | 31.58 |
| isthmus Armada s2, ours team 0 | draw | timelimit | 45.0 |
| isthmus Armada s2, ours team 1 | v0.5.26 | gameover | 31.11 |
| isthmus Cortex s1, ours team 0 | v0.5.26 | gameover | 23.61 |
| isthmus Cortex s1, ours team 1 | v0.5.26 | gameover | 16.13 |
| isthmus Cortex s2, ours team 0 | v0.5.26 | gameover | 43.64 |
| isthmus Cortex s2, ours team 1 | v0.5.26 | gameover | 27.28 |
