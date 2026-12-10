<!-- meta {"date": "2026-12-10", "topic": "counters", "title": "Dome priced against their seen cannons, protect streams on the payback horizon (0230a059) vs v0.5.26 (Mac, 32 games)", "games": 32, "W": 11, "L": 15, "w": 0, "l": 0, "inc20": null, "verdict": "Undecided, leaning worse. 11-15-6 against v0.5.26, where the same 32 games gave brain-f (ddeb0a1d, the parent) 12-9-11 and brain-e 13-12-7; game by game the batches swing as much between e and f, where nothing that plays changed, so 15 losses is a hint, not a finding. Fast losses: altored Cortex s2 A0 (11.5 min), comet Armada s1 B0 (16.8), isthmus Armada s1 A0 (12.8), our static AA 0, 2 and 3 in them. The pricing fires: shield-cannon in 18 games, our domes 28 builds against their 18 (most on Isthmus), DEF PANIC once. Builds over the 32 games, ours against theirs: static AA 492/523, radar 565/593, jammers 134/122. A paired rerun of the parent and this build is queued (brain-f2, brain-g2), with the parent's build counts to compare."} -->
# Dome priced against their seen cannons, protect streams on the payback horizon (0230a059) vs v0.5.26 (Mac, 32 games)

- **Date:** 2026-12-10
- **Topic:** counters
- **Purpose:** Counters in reverse, phase 7: our dome worth the metal per second it keeps their seen cannons from taking (ShieldStopsCannons), DEF PANIC may pick a dome, domes exempt from the exposure charge, and every protect or sense want that is a stream (dome, AA, radar, jammer) priced on the payback-horizon share rather than gain x build seconds.
- **Result:** 11 wins, 15 losses, 6 draws at the 45-minute limit, no crash or invalid game.
- **Verdict:** see the meta line. Loss turns not read yet (logs on the Mac).
- **Ours:** Apexbraing:lane-braing at `0230a059` (dylib 9397907e)
- **Opponents:** Apex:v0.5.26
- **Maps:** Altored Divide, Ancient Vault, Comet Catcher, Supreme Isthmus
- **Runs:** ChristosMBP2025 `vendor/workhorse-outbox/brain-g/`

| game | result (ours) | end | minutes |
|---|---|---|---|
| altored_divide_bar_remake_1.6.2-Armada-s1-A0 | draw | timelimit | 45.0 |
| altored_divide_bar_remake_1.6.2-Armada-s1-B0 | draw | timelimit | 45.0 |
| altored_divide_bar_remake_1.6.2-Armada-s2-A0 | W | gameover | 21.2 |
| altored_divide_bar_remake_1.6.2-Armada-s2-B0 | W | gameover | 31.41 |
| altored_divide_bar_remake_1.6.2-Cortex-s1-A0 | L | gameover | 31.2 |
| altored_divide_bar_remake_1.6.2-Cortex-s1-B0 | W | gameover | 42.54 |
| altored_divide_bar_remake_1.6.2-Cortex-s2-A0 | L | gameover | 11.5 |
| altored_divide_bar_remake_1.6.2-Cortex-s2-B0 | W | gameover | 16.64 |
| ancient_vault_v1.4-Armada-s1-A0 | W | gameover | 43.07 |
| ancient_vault_v1.4-Armada-s1-B0 | L | gameover | 28.67 |
| ancient_vault_v1.4-Armada-s2-A0 | L | gameover | 37.92 |
| ancient_vault_v1.4-Armada-s2-B0 | W | gameover | 37.59 |
| ancient_vault_v1.4-Cortex-s1-A0 | L | gameover | 30.25 |
| ancient_vault_v1.4-Cortex-s1-B0 | L | gameover | 35.97 |
| ancient_vault_v1.4-Cortex-s2-A0 | L | gameover | 40.19 |
| ancient_vault_v1.4-Cortex-s2-B0 | draw | timelimit | 45.0 |
| comet_catcher_remake_1.8-Armada-s1-A0 | W | gameover | 43.93 |
| comet_catcher_remake_1.8-Armada-s1-B0 | L | gameover | 16.77 |
| comet_catcher_remake_1.8-Armada-s2-A0 | draw | timelimit | 45.0 |
| comet_catcher_remake_1.8-Armada-s2-B0 | L | gameover | 25.51 |
| comet_catcher_remake_1.8-Cortex-s1-A0 | W | gameover | 25.06 |
| comet_catcher_remake_1.8-Cortex-s1-B0 | L | gameover | 39.55 |
| comet_catcher_remake_1.8-Cortex-s2-A0 | L | gameover | 36.45 |
| comet_catcher_remake_1.8-Cortex-s2-B0 | L | gameover | 33.73 |
| supreme_isthmus_v2.1-Armada-s1-A0 | L | gameover | 12.8 |
| supreme_isthmus_v2.1-Armada-s1-B0 | draw | timelimit | 45.0 |
| supreme_isthmus_v2.1-Armada-s2-A0 | L | gameover | 28.09 |
| supreme_isthmus_v2.1-Armada-s2-B0 | draw | timelimit | 45.0 |
| supreme_isthmus_v2.1-Cortex-s1-A0 | W | gameover | 32.42 |
| supreme_isthmus_v2.1-Cortex-s1-B0 | L | gameover | 39.86 |
| supreme_isthmus_v2.1-Cortex-s2-A0 | W | gameover | 31.0 |
| supreme_isthmus_v2.1-Cortex-s2-B0 | W | gameover | 37.77 |

## Against the parent's builds (brain-f, ddeb0a1d, same 32 games)

Ours per 100 game-minutes (1,108 min in brain-f, 1,081 in brain-g): static AA 53.9 -> 45.5 (-16%), radar 57.7 -> 52.3 (-9%), jammers 16.8 -> 12.4 (-26%), domes 1.4 -> 2.6. The horizon pricing of protect streams moved AA, radar and jammers down, which it was not aimed at; it is the first suspect if the paired rerun (brain-f2, brain-g2) confirms the losses. The three fast losses end before much AA either way (brain-f's same setups: 0, 30 and 3 AA over games of 8.9, 45 and 20.8 min).
