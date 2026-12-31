# A test start traps one seat a side

`run_match.py --per-side 4 --box-size 0.2` on Comet Catcher places commanders at (1574, 4489) and (6617, 1638)
(`spread_starts`). There the commander stands still all game with 1,000 metal and builds nothing, whichever AI plays the
seat (teams 2 and 5 of `matches/gate060` and `matches/conhold`: metal income 3.0 throughout). Those games are 3v3. The
sides are hit alike, so a win still counts, but the setup is not a 4v4.

Seats without an extractor or a plant at minute 8 also appear in a few older Glacial Gap, Isthmus and Charlie games;
those were not looked into and some may be deliberate.

Until fixed: set `BARAI_OWN_START=1`, so each AI chooses its own start as in a hosted game. The fix belongs in
`spread_starts`: it knows no terrain, so it cannot tell that the commander cannot walk off the point it picks.

Open: whether a hosted game can hand a seat such a start, and what the AI does then. The commander elects an extractor
and never moves (`stuck-com`), and orders no lab where it stands.
