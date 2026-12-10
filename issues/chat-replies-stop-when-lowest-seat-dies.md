# Chat replies stop once the lowest Apex seat dies (12-08)

In v0.5.25 the `!apex` chat commands are answered by the lowest-numbered Apex seat in the host's engine. The table of
seats (`gArmyNetZone` in `ArmyNetBridge.inc`) is only ever added to. When that seat's team dies, the engine destroys
its AI, but its entry stays. No live seat is then lowest, so commands still take effect but nothing replies, and
`!apex status` goes silent for the rest of the game. A dead seat also stays listed in status and in every seat's
state lines (harmless to the model). In an 8-seat game the lowest seat dying is ordinary.

Found by the code review of the air switch (Fable L98), read from the code, not seen in a game.

Fix written for the next build: a seat leaves the table when its helper stops (`ArmyNetStopHelper`, run from
`Release` and the destructor). The installed v0.5.25 keeps the bug until an update is installed.
