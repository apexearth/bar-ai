<!-- meta {"date": "2026-12-10", "topic": "economy", "title": "Production brain without the hand-out (d3059287) vs v0.5.26, 4 maps x 2 factions x 2 starts x 2 seats (Mac, 32 games)", "games": 32, "W": 14, "L": 12, "w": 0, "l": 0, "inc20": null, "verdict": "Kept. With the hand-out hoist deleted the brain build went 14-12-6 against v0.5.26, where the same build with the hoist (brain-site) went 4-23-5. Within noise of even: the brain filter alone neither wins nor loses yet. By map A-B-draw: Altored 5-3-0, Ancient Vault 2-4-2, Comet Catcher 4-1-3, Supreme Isthmus 3-4-1. The hoist deletions (brain-e, ddaff562) are measured on top of this."} -->
# Production brain without the hand-out (d3059287) vs v0.5.26 (Mac, 32 games)

- **Date:** 2026-12-10
- **Topic:** economy
- **Purpose:** brain-site (59f27827) lost 4-23: the hand-out forced the base's plant pick onto a builder whatever its price. d3059287 deletes it; the pick competes in each election at its price.
- **Result:** 14 wins, 12 losses, 6 draws at the 45-minute limit, no crash or invalid game.
- **Verdict:** see the meta line. Loss turns not read yet (logs on the Mac).
- **Ours:** Apexbraind:lane-braind at `d3059287` (dylib 89229c45)
- **Opponents:** Apex:v0.5.26
- **Maps:** Altored Divide, Ancient Vault, Comet Catcher, Supreme Isthmus
- **Runs:** ChristosMBP2025 `vendor/workhorse-outbox/brain-d/`

| game | result (ours) | end | minutes |
|---|---|---|---|
| altored_divide_bar_remake_1.6.2-Armada-s1-A0 | W | gameover | 42.65 |
| altored_divide_bar_remake_1.6.2-Armada-s1-B0 | W | gameover | 23.56 |
| altored_divide_bar_remake_1.6.2-Armada-s2-A0 | L | gameover | 21.35 |
| altored_divide_bar_remake_1.6.2-Armada-s2-B0 | L | gameover | 8.69 |
| altored_divide_bar_remake_1.6.2-Cortex-s1-A0 | W | gameover | 28.82 |
| altored_divide_bar_remake_1.6.2-Cortex-s1-B0 | W | gameover | 10.0 |
| altored_divide_bar_remake_1.6.2-Cortex-s2-A0 | L | gameover | 28.76 |
| altored_divide_bar_remake_1.6.2-Cortex-s2-B0 | W | gameover | 30.45 |
| ancient_vault_v1.4-Armada-s1-A0 | draw | timelimit | 45.0 |
| ancient_vault_v1.4-Armada-s1-B0 | W | gameover | 31.31 |
| ancient_vault_v1.4-Armada-s2-A0 | draw | timelimit | 45.0 |
| ancient_vault_v1.4-Armada-s2-B0 | L | gameover | 33.01 |
| ancient_vault_v1.4-Cortex-s1-A0 | L | gameover | 44.2 |
| ancient_vault_v1.4-Cortex-s1-B0 | L | gameover | 37.0 |
| ancient_vault_v1.4-Cortex-s2-A0 | W | gameover | 13.47 |
| ancient_vault_v1.4-Cortex-s2-B0 | L | gameover | 29.64 |
| comet_catcher_remake_1.8-Armada-s1-A0 | W | gameover | 26.0 |
| comet_catcher_remake_1.8-Armada-s1-B0 | draw | timelimit | 45.0 |
| comet_catcher_remake_1.8-Armada-s2-A0 | L | gameover | 13.1 |
| comet_catcher_remake_1.8-Armada-s2-B0 | draw | timelimit | 45.0 |
| comet_catcher_remake_1.8-Cortex-s1-A0 | draw | timelimit | 45.0 |
| comet_catcher_remake_1.8-Cortex-s1-B0 | W | gameover | 44.91 |
| comet_catcher_remake_1.8-Cortex-s2-A0 | W | gameover | 27.67 |
| comet_catcher_remake_1.8-Cortex-s2-B0 | W | gameover | 38.59 |
| supreme_isthmus_v2.1-Armada-s1-A0 | L | gameover | 14.96 |
| supreme_isthmus_v2.1-Armada-s1-B0 | W | gameover | 30.92 |
| supreme_isthmus_v2.1-Armada-s2-A0 | L | gameover | 28.97 |
| supreme_isthmus_v2.1-Armada-s2-B0 | W | gameover | 28.11 |
| supreme_isthmus_v2.1-Cortex-s1-A0 | L | gameover | 22.43 |
| supreme_isthmus_v2.1-Cortex-s1-B0 | W | gameover | 29.32 |
| supreme_isthmus_v2.1-Cortex-s2-A0 | L | gameover | 43.53 |
| supreme_isthmus_v2.1-Cortex-s2-B0 | draw | timelimit | 45.0 |
