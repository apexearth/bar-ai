<!-- meta {"date": "2026-12-10", "topic": "economy", "title": "Counters (anti-nuke both ways, shields for the battery) and the roles deleted (ddeb0a1d) vs v0.5.26 (Mac, 32 games)", "games": 32, "W": 12, "L": 9, "w": 0, "l": 0, "inc20": null, "verdict": "Kept. 12-9-11 against v0.5.26, against brain-e's 13-12-7 on the same 32 games: no regression. Game by game 9 of the 17 games decided in both batches flipped winner (5 to a loss, 4 to a win), so this set reads only a gross change. The counters fire in real games: over 32 games, 402 battery focus changes (12 games), 232 anti-nuke prices (28 games), 102 nuke volleys (19 games); the priced fight against a stronger group carrying their anti logged once."} -->
# Counters (anti-nuke both ways, shields for the battery) and the roles deleted (ddeb0a1d) vs v0.5.26 (Mac, 32 games)

- **Date:** 2026-12-10
- **Topic:** economy
- **Purpose:** Regression check of 12-10's work since brain-e: the offered anti-nuke in the stock attack's target pick, our anti priced on the loss it prevents, the battery's shield arithmetic, and the dead constructor-role code removed.
- **Result:** 12 wins, 9 losses, 11 draws at the 45-minute limit, no crash or invalid game.
- **Verdict:** see the meta line. Loss turns not read yet (logs on the Mac).
- **Ours:** Apexbrainf:lane-brainf at `ddeb0a1d` (dylib 9397907e)
- **Opponents:** Apex:v0.5.26
- **Maps:** Altored Divide, Ancient Vault, Comet Catcher, Supreme Isthmus
- **Runs:** ChristosMBP2025 `vendor/workhorse-outbox/brain-f/`

| game | result (ours) | end | minutes |
|---|---|---|---|
| altored_divide_bar_remake_1.6.2-Armada-s1-A0 | draw | timelimit | 45.0 |
| altored_divide_bar_remake_1.6.2-Armada-s1-B0 | W | gameover | 40.29 |
| altored_divide_bar_remake_1.6.2-Armada-s2-A0 | W | gameover | 9.43 |
| altored_divide_bar_remake_1.6.2-Armada-s2-B0 | L | gameover | 29.15 |
| altored_divide_bar_remake_1.6.2-Cortex-s1-A0 | L | gameover | 26.06 |
| altored_divide_bar_remake_1.6.2-Cortex-s1-B0 | W | gameover | 9.04 |
| altored_divide_bar_remake_1.6.2-Cortex-s2-A0 | W | gameover | 8.93 |
| altored_divide_bar_remake_1.6.2-Cortex-s2-B0 | W | gameover | 11.34 |
| ancient_vault_v1.4-Armada-s1-A0 | L | gameover | 43.81 |
| ancient_vault_v1.4-Armada-s1-B0 | L | gameover | 26.11 |
| ancient_vault_v1.4-Armada-s2-A0 | W | gameover | 28.34 |
| ancient_vault_v1.4-Armada-s2-B0 | draw | timelimit | 45.0 |
| ancient_vault_v1.4-Cortex-s1-A0 | L | gameover | 36.91 |
| ancient_vault_v1.4-Cortex-s1-B0 | draw | timelimit | 45.0 |
| ancient_vault_v1.4-Cortex-s2-A0 | L | gameover | 42.94 |
| ancient_vault_v1.4-Cortex-s2-B0 | W | gameover | 41.49 |
| comet_catcher_remake_1.8-Armada-s1-A0 | draw | timelimit | 45.0 |
| comet_catcher_remake_1.8-Armada-s1-B0 | draw | timelimit | 45.0 |
| comet_catcher_remake_1.8-Armada-s2-A0 | draw | timelimit | 45.0 |
| comet_catcher_remake_1.8-Armada-s2-B0 | W | gameover | 44.41 |
| comet_catcher_remake_1.8-Cortex-s1-A0 | L | gameover | 38.71 |
| comet_catcher_remake_1.8-Cortex-s1-B0 | L | gameover | 33.11 |
| comet_catcher_remake_1.8-Cortex-s2-A0 | W | gameover | 40.38 |
| comet_catcher_remake_1.8-Cortex-s2-B0 | draw | timelimit | 45.0 |
| supreme_isthmus_v2.1-Armada-s1-A0 | W | gameover | 20.76 |
| supreme_isthmus_v2.1-Armada-s1-B0 | W | gameover | 26.99 |
| supreme_isthmus_v2.1-Armada-s2-A0 | L | gameover | 28.03 |
| supreme_isthmus_v2.1-Armada-s2-B0 | draw | timelimit | 45.0 |
| supreme_isthmus_v2.1-Cortex-s1-A0 | W | gameover | 26.39 |
| supreme_isthmus_v2.1-Cortex-s1-B0 | draw | timelimit | 45.0 |
| supreme_isthmus_v2.1-Cortex-s2-A0 | draw | timelimit | 45.0 |
| supreme_isthmus_v2.1-Cortex-s2-B0 | draw | timelimit | 45.0 |
