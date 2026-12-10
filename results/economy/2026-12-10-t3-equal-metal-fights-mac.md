<!-- meta {"date": "2026-12-10", "topic": "economy", "title": "T3 units in equal-metal fights against T2 armies and turret lines (7 scenarios x 3, Mac)", "games": 21, "W": 12, "L": 9, "w": 0, "l": 0, "inc20": null, "verdict": "Measurement, no code change. The gantry is not one number: the Juggernaut beat every equal-metal T2 army and turret line it met without dying (killed 8,400-19,900 for 0), the Korgoth traded even with 30 Marauders (29,000 for 29,100), and the Titan lost to equal metal of Cans (13,500 for 5,600-6,720) and Goliaths (13,500 for 6,600) while it broke a turret line untouched. The price's single lift of about 2.0 is too low for the Juggernaut, too high for the Titan against tanks. Runs from the T3 side: W = scenario pass."} -->
# T3 units in equal-metal fights against T2 armies and turret lines (7 scenarios x 3, Mac)

- **Date:** 2026-12-10
- **Topic:** economy
- **Purpose:** Central build brain step 5 (todo/central-build-brain.md): replace the gantry's power-per-metal guess (a lift of about 2.0 over a T2 lab, since d0c6217e) with measured exchange rates. Scenarios `tools/scenarios/t3_*.json` (59f27827): one T3 unit against the same metal of one T2 answer, Geyser Plains, the T3 side run by the AI, the other side by NullAI 0.1 (its units fire on their own).
- **Result:** 12 of 21 passes, by matchup below. Every matchup gave the same verdict in all three runs, and an earlier pass without NullAI installed gave the same.
- **Verdict:** See the meta line. What it changes is in the plan: the lift becomes per unit and per answer the enemy fields, not one number per plant.
- **Ours:** Apexunlock lane, 59f27827 scenarios
- **Opponents:** NullAI 0.1 holder
- **Maps:** Geyser Plains v1.2.1
- **Runs:** ChristosMBP2025 `vendor/workhorse-outbox/t3-fights/`

| matchup | pass | T3 metal lost | their metal lost | their dead | their left | first kill s |
|---|---|---|---|---|---|---|
| armbanth vs 24 corcan | 0/3 | 13,500 (dead) | 5,600 / 6,720 / 5,600 | 10 / 12 / 10 | 0.58 / 0.50 / 0.58 | 19.6-19.9 |
| armbanth vs 7 corgol | 0/3 | 13,500 (dead) | 6,600 | 4 | 0.43 | 21.0-21.5 |
| armbanth vs turret line (cortoast, 10 corvipe, 8 corhlt) | 3/3 | 0 | 5,070 | 6 corhlt, 3 corvipe | 0.53 | 26.7 |
| corjugg vs 14 armfboy | 3/3 | 0 | 9,800 / 8,400 / 8,400 | 7 / 6 / 6 | 0.50 / 0.57 / 0.57 | 38.9-42.7 |
| corjugg vs turret line (3 armanni, 8 armpb, 9 armhlt) | 3/3 | 0 | 19,900 | all 20 | 0 | 21.1 |
| corjugg vs 20 armmar | 3/3 | 0 | 19,400 | all 20 | 0 | 10.9-11.0 |
| corkorg vs 30 armmar | 0/3 | 29,000 (dead) | 29,100 | all 30 | 0 | 10.0-11.0 |
