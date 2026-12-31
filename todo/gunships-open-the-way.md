# Gunships open the way for the bombers

Heavy gunships fly ahead of the bomber fleet and kill the anti-air on the way in. The bombers follow through the hole,
drop on what they can reach, and what survives flies further in and drops again.

Built: bombers fly on to the next cell (`WaveNext`, `air/update.as`; `strike_nx`, `BombTask.cpp`). Not built: gunships
leave with the bombers for the same cell (`NaJoinStrike`), not ahead of them at the guns on the route, and a seat's
gunships do not join another seat's bombers (12-30: 114 gunships in one seat, 258 bombers in another).
