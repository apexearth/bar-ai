# Battle Blitz: what is still wrong after v0.5.23

Reported 11-27 and 11-28 from watch games and hosted AI games on the Battle Blitz mod (no nano turret; the
commander makes the labs, the gantry and the first constructors; a mex gives energy; combat units cost upkeep).
v0.5.23 fixed constructors (0 -> 12-16 a seat), labs (2 -> 5-8), decoy fusions (14 -> 0) and builder repair
(31-67 jobs a game). The lobby's tweaks are in `runtime/battleblitz/live/`; the local cached copy differs.

## Open, in the order they cost games
1. **A seat that loses its base does not rebuild.** Poor seats price a new extractor near zero (site risk and
   displacement), and about 90% of their constructor jobs go to reclaim. Seen on two seats in one hosted game.
2. **The commander stays in retreat.** See `commander-stuck-in-retreat.md`. The script release in `comdecide.as`
   (flat health for 20 s, no threat) did not free a live seat at health 0.58; the C++ release is still to build.
3. **Unit upkeep is not counted.** Combat units there cost 1% of their metal a second. Army sizing ignores it and
   seats spend 2-6x their income.
4. **Spare metal does not become army.** In 1v1 tests banks stay full while lines are few. Discounting
   metal-producing wants by the spent share was tried and reverted (it missed its aim); needs a design.
5. **Fusions come late.** The extractor is the cheaper energy there, so the fusion-capable constructor has little
   to do early. Metal makers remain the most common constructor job.
6. **Converters without energy to run them.** `want_energy.as` now subtracts idle converter capacity; not yet
   seen to hold in an energy-starved team game.
7. **One lab reclaim unexplained; the gantry is missing in some runs.**
8. **Units that cannot be repaired.** 48 combat units there. The learned guard (`want_repair.as`, two strikes)
   ruled out no type in an 11-minute game; unconfirmed.

## Changes that reach normal games, unmeasured there
The catalog reach cut (192 defs cut in a stock game, all unbuildable extras), the first-constructor-that-opens-a-
building rule, builder repair, the sight-post range test and the idle-converter term. A normal-game batch is owed
before any of this is called safe outside Blitz.
