# v0.5.24 review notes, fixed in Unstable after the release

Found by the fresh review of v0.5.23 to v0.5.24 on 12-03. rc7 ships without these fixes: no lobby choice reaches
them, the head-to-head and the release record are keyed on rc7's tree, and the worst case of each is small. The first
commit to Unstable after the release fixes 1, 3, 5 and 6. Items 4 and 7 stay open here, 2 is his, 8 is being raised
with him.

1. The `armynet` option parse (CircuitAI.cpp, InitOptions) turns the model on for any string it does not know.
   - Examples: "yes", " barb", a typo, or v0.5.23's old value "true".
   - The helper gets a bad `--size` and exits, the bridge stays on and writes state every 10 s, and the units go back
     to the rules army after 20 s.
   - Fix: accept only the known keys (barb, 1.6M, 4M, 8M, external, and the old on/off values). Anything else is off,
     with a log line.
2. The attack threat setting is wider than the ground attack task.
   - `thr_mod.attack` sets the threat margin of the SCOUT, RAID, ATTACK, BOMB (2.0/mod), AA and anti-heavy tasks
     (MilitaryManager.cpp, fighter task creation).
   - At 0.25 that is about 8x for bombers and 3x for raiders and scouts.
   - The record batch read reports aircraft and raider metal lost per killed against v0.5.23's.
3. The attack setting is a range in behaviour.json, but only its minimum plays.
   - `AttackModTick` sets `GetAttackModMin()` for the whole game, so 0.3 is never used. Either use the range or
     state one value.
   - stockarmy.as (the HOW HARD THE ARMY PICKS ITS FIGHTS comment) still says behaviour.json is 1.0 and that stock
     BARb ships 0.25-0.3. The installed BARb stable has 1.0.
   - behaviour.json's first line says the fight values are stock BARb's.
4. `Commanded()` (air/state.as) caches the whole-map list by frame and own-unit stamp. A unit given away or captured
   moves neither, so it stays listed until the next Update. Worst case: one order to a unit no longer ours.
5. `CmdClearMoveTo` (InitScript.cpp) gives no move to a live unit with no manager; the old `CmdMoveTo` moved it.
   Fix: move it as before.
6. The damage total and the unit and enemy destroyed bookkeeping (CircuitAI.cpp HandleGameEvent, ArmyNetUnitDestroyed,
   ArmyNetEnemyDestroyed) run with the model off.
   - The work is cheap, but the lobby text says BARb costs no extra CPU.
   - Fix: gate it on the model being on.
7. Script `AssignTask` is not held-gated (comdecide.as and others). The script can still give a new task to a unit the
   model holds. This matters only with the model on.
8. The Army choice sits in the lobby's play section, which his 11-18 rule keeps to Personalities and Economy player.
   Its "Own server" item is a developer path shown to players.
