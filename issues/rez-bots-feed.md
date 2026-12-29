# Resurrection bots walk into the enemy and die

Reported 12-29 from a multiplayer game on the beta lane (tip 0c5bb744): resurrection bots feed, dying for nothing;
they run in and die constantly, one after another. To prevent.

To check first, from that game's logs: how many were built and lost, where they died (depth, `scr=` share of our army
level or ahead), on which task, and what sent them there (wreck trips, resurrect targets, the lane post). The
hand-risk change of 12-29 covers planner building jobs only, not reclaim or resurrect trips.

## Reading, the live 8v8 at minute 31 (seven seats, beta lane)

- 374 lost, 9 to 130 a seat (16.9k metal on the worst); fleets of 18-39 standing against the cap of 40.
- Every one died on the retreat order, last action a move. `retreat-death` on one seat: 244 of 289 joined and died
  in the same second (`onS=0`), so the retreat is the last tag, not the cause: they are caught where guns reach.
- Where: forward fraction median 0.36-0.76 by seat; share of our army level or ahead (`scr`) under a quarter for
  258 of 374. Deaths come in bursts (57 in one five-minute bucket on one seat): the army falls back or dies and the
  bots are left standing.
- Late, a basic lab's only candidate is the resurrection bot (everything else reads outgrown or losing, the
  constructor is cut as idle), which is what fills the fleet to the cap.
- An older 8v8 (p64): metal reclaimed per bot made was 80-640 against a cost of 130, so on most seats they pay
  1-3x; the fix is where they stand, not how many.

Instrument added (not yet run): `apex: rez-death` with the job the bot held (medic 1, front salvage 2, eat 3,
resurrect-or-eat 4, repair 5, idle stand 6, handed a neighbour's job 9), its age, where the job was, the army share
level with the job when it was given, and the distance from the job to where it died. Contract row: resurrection
bots lost over the whole game, share of those made (0.88 and 0.57 on two older games).
