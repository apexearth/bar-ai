# Local DLL patches on v0.5.28

Source for `ai/Unstable/engine-side/SkirmishAI.dll` on this branch. Three patches against
[apexearth/CircuitAI](https://github.com/apexearth/CircuitAI) `e8c2d1569ae2bd89118ffb984bd53966a9d5f793`
(the v0.5.28 pin in `.github/release.env`), RecoilEngine `2026.09.03`. Apply them in number order
inside `AI/Skirmish/BARb`. Each applies cleanly on that commit, and together they change 4 files
(+63 / -9). `build.sh` clones the pins, builds a control DLL and the patched one.

| Patch | File | What it changes |
|---|---|---|
| `1-sendresources.patch` | `CircuitAI.cpp` | `SendResources` checked `CCircuitAI::metalRes` / `energyRes`, which only `NotifyResign()` sets, so every metal or energy gift of a living bot was dropped. It now takes the handles from the economy manager. Six replays before the fix held 252 unit gifts and no metal or energy gift. |
| `2-aimorder.patch` | `InitScript.cpp`, `ScriptManager.cpp` | Adds `bool CCircuitUnit::CmdAimAt(int)` to the script API: the set-target order (`CmdSetTarget`), which holds a unit's guns on an enemy while it keeps walking. A negative id cancels it. It returns false for a dead unit, a unit under stock control, an unknown enemy or an enemy past the unit's longest range. Also defines the script word `APEX_AIM_ORDER`, so scripts can test whether the call exists. Used by script patch 202 (heavies walking); 202 works without it, just without aiming. |
| `3-dgunff.patch` | `DGunAction.cpp` | The D-gun was held whenever any friendly unit stood in the beam's corridor. Now only a mobile friendly costing at least `apex_dgun_ff_cost` metal (default 13000; a Titan is 13500) holds the shot. Cheaper units and all of our buildings in the beam are shot through. Seen 2026-12-21: a commander ringed by its own gunships and scout cars held the D-gun on a Titan until 12 frames before it died. |

SHA-256 of the DLLs from the original builds (stripped). A rebuild differs only in its link dates, so compare a control build with the release first:

| DLL | SHA-256 |
|---|---|
| released v0.5.28 | `84895524f81bcde733890df643a113293bb1243cf53b73cd8f7613c5856c64c6` |
| patch 1 | `aa11dcbd8e481e72da23f02abfd1a8052398235bc1aecd27d18aee155735db3a` |
| patches 1-3 (on this branch) | `22a95c51ee510e6d8aab3e80efa1369ad1a4a2e2420439a152cf3d575a11d8e7` |

