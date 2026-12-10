<!-- meta {"date": "2026-12-10", "topic": "air", "title": "Tyrannus read as gunships, not bombers: fortress_wing scenario on Legion, 2675d127 vs v0.5.26 (Mac)", "games": 6, "W": 3, "L": 0, "w": 0, "l": 0, "inc20": null, "verdict": "Kept. v0.5.26 held all 18 Tyrannus at home in all 3 runs (nnair-stat held=224, no contact, no kill), its bomber demand reading need legfort:32. 2675d127 sent them in all 3 (the army's attack took them: 12 atktgt lines with lead=legfort per run). It killed the whole base every time: 6 light AA, 4 flak, 4 SAM, 2 fusions, 6 mohos and the lab, 16,790 metal, by 59-60 s, for one Tyrannus (5,600). Runs against the v0.5.26 control are counted as ours W when the scenario passed and the control's failed."} -->
# Tyrannus read as gunships, not bombers: fortress_wing scenario on Legion, 2675d127 vs v0.5.26 (Mac)

- **Date:** 2026-12-10
- **Topic:** air
- **Purpose:** His 12-10 8v8: 18 Tyrannus sat at home all game. Cause: `election.as` filled a heavy-bomber slot by name with each faction's heavy gunship, so the bomber hold kept them. 2675d127 deletes the slot; the units are read as gunships from stats (they carry no AircraftBomb weapon). Scenario `tools/scenarios/fortress_wing.json`: 18 Tyrannus at home against a Cortex base under 4 flak and 4 SAM with 6 light AA on the way, Legion vs Cortex (the scenario's new `sides` key), 300 s.
- **Result:** 2675d127 passed 3 of 3; v0.5.26 failed 3 of 3.
- **Verdict:** Kept. See the meta line. Earlier runs the same night (12-10 00:08-00:10) played both sides as Armada and could not test this: the Tyrannus were not that seat's bomber.
- **Ours:** Apexunlock:lane-unlock at `2675d127` (dylib c2023051)
- **Opponents:** none (NullAI holder); control Apex:v0.5.26 on the same scenario
- **Maps:** Geyser Plains
- **Runs:** ChristosMBP2025 `vendor/workhorse-outbox/fortress-wing-2/`

| run | build | pass | first kill s | all killed s | atktgt lead=legfort | last nnair-stat |
|---|---|---|---|---|---|---|
| 20261210-003844 | 2675d127 | yes | 19.8 | 59.1 | 12 | gun=16 out=16 home=0 held=0 |
| 20261210-003913 | 2675d127 | yes | 20.3 | 59.8 | 12 | gun=16 out=15 home=1 held=0 |
| 20261210-004203 | 2675d127 | yes | 20.7 | 59.1 | 12 | gun=16 out=11 home=5 held=0 |
| 20261210-004244 | v0.5.26 | no | - | - | 0 | dec=38 held=224 need legfort:32/10 |
| 20261210-004322 | v0.5.26 | no | - | - | 0 | same |
| 20261210-004353 | v0.5.26 | no | - | - | 0 | same |
