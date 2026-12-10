<!-- meta {"date": "2026-12-10", "topic": "economy", "title": "Dome priced against cannons (0230a059) paired with its parent ddeb0a1d, both vs v0.5.26 (Mac, 2 x 32 games)", "games": 32, "W": 9, "L": 12, "w": 0, "l": 0, "inc20": null, "verdict": "Not kept as is, leaning worse. g2 9-12-11 against v0.5.26, f2 15-12-5. By identical setup f2 did better in 12, g2 in 10, 10 tied; over both pairs (brain-f/g and f2/g2) the parent did better in 24 setups, 0230a059 in 17, 23 tied, score 35 against 28.5 of 64 (a loss 0, a draw 0.5). Neither run alone is decisive; both lean the same way. The first pair's AA drop did not repeat: ours per 100 game-minutes f2 46.5, g2 51.8 (it was 53.9 and 45.5), so it was game noise. Domes doubled in both pairs (f2 14, g2 28; f 16, g 28). Counters, f2 against g2: battery focus 267/521, priced fight vs their anti 0/14, nuke volleys 53/101, shield-cannon 0/207, DEF PANIC 4/2. Next: split the commit; keep the dome's price and panic, drop the payback-horizon pricing for every other protect stream, and pair that against the parent."} -->
# Dome priced against cannons (0230a059) paired with its parent ddeb0a1d, both vs v0.5.26 (Mac, 2 x 32 games)

- **Date:** 2026-12-10
- **Topic:** counters
- **Purpose:** Settle brain-g's 11-15-6: the parent (brain-f2) and 0230a059 (brain-g2) run interleaved setup by setup, same dylib, with build counts on both.
- **Result:** 9 wins, 12 losses, 11 draws at the 45-minute limit, no crash or invalid game.
- **Verdict:** see the meta line. Loss turns not read yet (logs on the Mac).
- **Ours:** Apexbraing:lane-braing at `0230a059` (dylib 9397907e); parent Apexbrainf:lane-brainf at `ddeb0a1d`
- **Opponents:** Apex:v0.5.26
- **Maps:** Altored Divide, Ancient Vault, Comet Catcher, Supreme Isthmus
- **Runs:** ChristosMBP2025 `vendor/workhorse-outbox/brain-g2/` and `brain-f2/`

| game | result (ours) | end | minutes |
|---|---|---|---|
| altored_divide_bar_remake_1.6.2-Armada-s1-A0 | draw | timelimit | 45.0 |
| altored_divide_bar_remake_1.6.2-Armada-s1-B0 | draw | timelimit | 45.0 |
| altored_divide_bar_remake_1.6.2-Armada-s2-A0 | draw | timelimit | 45.0 |
| altored_divide_bar_remake_1.6.2-Armada-s2-B0 | L | gameover | 18.59 |
| altored_divide_bar_remake_1.6.2-Cortex-s1-A0 | draw | timelimit | 45.0 |
| altored_divide_bar_remake_1.6.2-Cortex-s1-B0 | W | gameover | 27.18 |
| altored_divide_bar_remake_1.6.2-Cortex-s2-A0 | W | gameover | 9.2 |
| altored_divide_bar_remake_1.6.2-Cortex-s2-B0 | L | gameover | 30.66 |
| ancient_vault_v1.4-Armada-s1-A0 | L | gameover | 24.5 |
| ancient_vault_v1.4-Armada-s1-B0 | W | gameover | 30.62 |
| ancient_vault_v1.4-Armada-s2-A0 | L | gameover | 43.65 |
| ancient_vault_v1.4-Armada-s2-B0 | L | gameover | 39.28 |
| ancient_vault_v1.4-Cortex-s1-A0 | draw | timelimit | 45.0 |
| ancient_vault_v1.4-Cortex-s1-B0 | draw | timelimit | 45.0 |
| ancient_vault_v1.4-Cortex-s2-A0 | L | gameover | 9.27 |
| ancient_vault_v1.4-Cortex-s2-B0 | L | gameover | 34.92 |
| comet_catcher_remake_1.8-Armada-s1-A0 | W | gameover | 40.97 |
| comet_catcher_remake_1.8-Armada-s1-B0 | L | gameover | 34.09 |
| comet_catcher_remake_1.8-Armada-s2-A0 | draw | timelimit | 45.0 |
| comet_catcher_remake_1.8-Armada-s2-B0 | W | gameover | 23.99 |
| comet_catcher_remake_1.8-Cortex-s1-A0 | L | gameover | 31.68 |
| comet_catcher_remake_1.8-Cortex-s1-B0 | L | gameover | 25.79 |
| comet_catcher_remake_1.8-Cortex-s2-A0 | L | gameover | 28.94 |
| comet_catcher_remake_1.8-Cortex-s2-B0 | L | gameover | 30.09 |
| supreme_isthmus_v2.1-Armada-s1-A0 | draw | timelimit | 45.0 |
| supreme_isthmus_v2.1-Armada-s1-B0 | W | gameover | 23.85 |
| supreme_isthmus_v2.1-Armada-s2-A0 | draw | timelimit | 45.0 |
| supreme_isthmus_v2.1-Armada-s2-B0 | draw | timelimit | 45.0 |
| supreme_isthmus_v2.1-Cortex-s1-A0 | draw | timelimit | 45.0 |
| supreme_isthmus_v2.1-Cortex-s1-B0 | W | gameover | 37.22 |
| supreme_isthmus_v2.1-Cortex-s2-A0 | W | gameover | 41.58 |
| supreme_isthmus_v2.1-Cortex-s2-B0 | W | gameover | 26.32 |
