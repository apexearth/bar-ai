# Chat commands to the AI during a game

His 12-08 idea: commands typed in game chat that the AI answers mid-game, for example a help listing and a way to
switch which army model is in use (zone model, the 4M alone).

## What exists

- The AI already receives every chat line: `CCircuitAI::Message(playerId, message)` in `cpp/src/circuit/CircuitAI.cpp`.
  Today it handles only the two overlay toggles (`~widraw`, `~wtdraw`); the rest is inside `DEBUG_VIS`.
- Host-side only, so it works in multiplayer with no synced Lua.
- The army model's helper reads `armynet-launch.txt` at start; it has no channel for a change mid-game yet. The DLL
  writes the state file the helper reads, so a command line in that file is the cheap route.

## Open before building

- Who may give a command: the host only, any ally of the seat, or anyone. A command from an opponent must do nothing.
- Which seats obey: every Apex seat, or one named by team id.
- The first set: help (what commands exist), status (which model each seat runs, decision time), model switch
  (zone on or off per seat or for all), and perhaps the zone layer's order-rate dial.
- Each seat answers in chat once, not sixteen times for sixteen seats.
- A switch mid-game changes play, so games with a switch are marked in the log and kept out of version comparisons.
