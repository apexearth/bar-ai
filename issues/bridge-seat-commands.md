# Only the first model seat on an ally team sees its units' orders (12-04)

The bridge writes each of the seat's own mobile units into `armynet_state.txt` with its current engine command and
target (U line: `cmd tx tz`). The army model reads these as token columns 15-23: the command slot, whether the unit has
a target, and the offset to it. The trunk, force-idle's "idle" test and the stand head's S all use them.

The units come from `allyTeam->GetFriendlyUnits()`. That ally team, and the engine wrappers of its units, are shared
by every one of our seats on the team, and the wrappers belong to whichever seat made them. Asked through another
seat's wrapper, the engine returns an empty command queue. So every seat but the first wrote `-1 -1 -1` for every unit
it holds: no command and no target, all game.

Measured (Carrot 4v4, rc8 4M with the stand head, lane armynet):
- state snapshots: seat 0's own units, 53% with a command and 38% with a target; seats 1-3, 0.0% in every snapshot.
- helper reasons, full 55-min game: S existed for 59% of seat 0's acts and for none of the 15,585 acts of seats 1-3.
  Their stand head therefore never adjusts; every act is a draw over the whole map, and players at under 1 s with
  no standing order click a new place 26% of steps, which is the rate the head gave (0.21). This is the two-cell
  flip of [model-order-churn](model-order-churn.md) on seats 1-3.
- force-idle counts a unit with no target as idle, so under the release flags seats 1-3 were forced to act on
  parked units that were in fact moving.

Not affected: 1v1, and any seat alone on its ally team. Affected: every team game with two or more model seats on one
side, the hosted games included. Builds: every bridge build since the first (ee12b223, 11-27), the rc5 library, the
hosted alpha, the G2 serve and rc8. The wrappers belong to the seat that set up the ally team first
(`CAllyTeam::Init`); after that seat dies, only wrappers made later carry the next seat's callback. In the hosted 8-bot
Carrot game seven of the eight seats on our side saw no standing orders. The training data (replays) is not affected.

Fix (armynet lane build, md5 5a837972; not yet in the v0.5.24 library): read the queue through this seat's own unit
(`GetTeamUnit(id)->GetUnit()`). The other U-line reads (position, velocity, health, build progress) read the same on
every seat in the state snapshots. A `seat_check` line every 60 s gives each seat's share of own mobile units with a
command, FAIL when 3+ held units move and none has one.

Measured with the fix (results/armynet/2026-12-04-t3-bed-again-with-the-bridge-fix-...): seat_check ok on every seat
of 8 games (0.67-0.88 with a command). Stand head arm: flips 7.8 -> 1.1 per unit-hour, every seat at the blind bed's
seeing seat (0.6-1.2 against 0.9); lost per killed 6.00 -> 1.78. Release flags (force-idle) still flip 6-14 per
unit-hour on every seat, the seeing seat included.
