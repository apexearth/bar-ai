<!-- meta {"date": "2026-12-10", "topic": "economy", "title": "Build election without the firstT2, t2fusion, role, metal-first and upfirst hoists (ddaff562) vs v0.5.26 (Mac, 32 games)", "games": 32, "W": 13, "L": 12, "w": 0, "l": 0, "inc20": null, "verdict": "Kept. 13-12-7 against v0.5.26, against brain-d's 14-12-6 on the same 32 games: the five hoists bought nothing measurable, and the election now runs on the price and the draw. Their leftover code (the role module, UpgradesFirst's and MetalPathStarved's other callers, TUNE_ROLE_SHARE, TUNE_UPFIRST) goes next."} -->
# Build election without the firstT2, t2fusion, role, metal-first and upfirst hoists (ddaff562) vs v0.5.26 (Mac, 32 games)

- **Date:** 2026-12-10
- **Topic:** economy
- **Purpose:** Central build brain phase 3: each of the five hoists lifted one want over the price on a rule. ddaff562 is brain-d's d3059287 plus only their deletion (c23d6a6d on branch brain).
- **Result:** 13 wins, 12 losses, 7 draws at the 45-minute limit, no crash or invalid game.
- **Verdict:** see the meta line. Loss turns not read yet (logs on the Mac).
- **Ours:** Apexbraine:lane-braine at `ddaff562` (dylib 89229c45)
- **Opponents:** Apex:v0.5.26
- **Maps:** Altored Divide, Ancient Vault, Comet Catcher, Supreme Isthmus
- **Runs:** ChristosMBP2025 `vendor/workhorse-outbox/brain-e/`

| game | result (ours) | end | minutes |
|---|---|---|---|
| altored_divide_bar_remake_1.6.2-Armada-s1-A0 | draw | timelimit | 45.0 |
| altored_divide_bar_remake_1.6.2-Armada-s1-B0 | W | gameover | 18.48 |
| altored_divide_bar_remake_1.6.2-Armada-s2-A0 | draw | timelimit | 45.0 |
| altored_divide_bar_remake_1.6.2-Armada-s2-B0 | W | gameover | 26.85 |
| altored_divide_bar_remake_1.6.2-Cortex-s1-A0 | W | gameover | 34.13 |
| altored_divide_bar_remake_1.6.2-Cortex-s1-B0 | L | gameover | 33.6 |
| altored_divide_bar_remake_1.6.2-Cortex-s2-A0 | L | gameover | 39.69 |
| altored_divide_bar_remake_1.6.2-Cortex-s2-B0 | W | gameover | 41.55 |
| ancient_vault_v1.4-Armada-s1-A0 | draw | timelimit | 45.0 |
| ancient_vault_v1.4-Armada-s1-B0 | W | gameover | 13.09 |
| ancient_vault_v1.4-Armada-s2-A0 | W | gameover | 44.88 |
| ancient_vault_v1.4-Armada-s2-B0 | L | gameover | 30.06 |
| ancient_vault_v1.4-Cortex-s1-A0 | W | gameover | 38.3 |
| ancient_vault_v1.4-Cortex-s1-B0 | W | gameover | 27.25 |
| ancient_vault_v1.4-Cortex-s2-A0 | L | gameover | 30.43 |
| ancient_vault_v1.4-Cortex-s2-B0 | L | gameover | 42.08 |
| comet_catcher_remake_1.8-Armada-s1-A0 | W | gameover | 30.0 |
| comet_catcher_remake_1.8-Armada-s1-B0 | L | gameover | 33.17 |
| comet_catcher_remake_1.8-Armada-s2-A0 | L | gameover | 30.46 |
| comet_catcher_remake_1.8-Armada-s2-B0 | W | gameover | 34.01 |
| comet_catcher_remake_1.8-Cortex-s1-A0 | W | gameover | 29.71 |
| comet_catcher_remake_1.8-Cortex-s1-B0 | L | gameover | 11.94 |
| comet_catcher_remake_1.8-Cortex-s2-A0 | draw | timelimit | 45.0 |
| comet_catcher_remake_1.8-Cortex-s2-B0 | draw | timelimit | 45.0 |
| supreme_isthmus_v2.1-Armada-s1-A0 | W | gameover | 38.93 |
| supreme_isthmus_v2.1-Armada-s1-B0 | draw | timelimit | 45.0 |
| supreme_isthmus_v2.1-Armada-s2-A0 | L | gameover | 22.26 |
| supreme_isthmus_v2.1-Armada-s2-B0 | W | gameover | 23.57 |
| supreme_isthmus_v2.1-Cortex-s1-A0 | L | gameover | 29.43 |
| supreme_isthmus_v2.1-Cortex-s1-B0 | L | gameover | 30.44 |
| supreme_isthmus_v2.1-Cortex-s2-A0 | L | gameover | 13.17 |
| supreme_isthmus_v2.1-Cortex-s2-B0 | draw | timelimit | 45.0 |
