# The army model sees at most 160 of a seat's own units (12-04)

The helper tokenises a seat's own army, air, radar and jammer units, the most expensive first, and stops at 160
(`cpp/armynet/armynet.h` MAX_TOKENS, mirroring data.py). A unit past that has no token and so no order. The bridge held
every focus unit with no cap, so in a long game the cheapest held units stood idle.

How often (bridge status lines, held + focus not held, a lower bound): his 12-03 v0.5.24 online game passed 160 on 4
seats from minute 9 (70 of 188 seat-statuses, max 1,443); his 12-04 game on 1 seat from minute 36 (max 276); 9 of 10
of the 12-04 4v4 Carrot Mountains T3 beds on at least one seat (max 514).

rc12: the helper names the units past the cap on a `C <id> ...` line of each orders file; the bridge hands a held unit
that stays on that list for 5 s to the rules army, fighting where it stands, and holds it again after 30 s off the
list. Status line: `capOver` (held units past the cap), `capOverKept` (past the cap, not held), `capOut`,
`capReleased`. Not yet measured in a game.

Left as is (a training change, not now): kept types (scouts, transports) and the rules-air layer's aircraft take token
slots too, because the training examples rank every own unit of those classes. An air-heavy seat or one with many
scouts leaves the model fewer than 160 of its own army. Changing that changes the model's inputs, so it waits for
retraining.

**His point, 12-04:** a player in this game can field 2,000 or more units, so a model that reads 160 of them is far too small for the games it is meant for. Requirement for the next model: it commands an army of any size the game allows. Reading groups of units as single entries (forces, not units) is the route that scales; raising the count alone does not, since cost grows with its square. Until then the overflow goes to the rules army (rc12).
