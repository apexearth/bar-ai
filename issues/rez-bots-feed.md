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

## First read with the death log (8v8 Isthmus, 32 minutes, Cortex both sides)

87 deaths. Job held at death: idle stand 29, front salvage 24, shared hand-off 23, other 11. The army's screen where
the bot died was under 0.25 for 82% of deaths (median 0.04), and under 0.25 at the job's own target for 57%. The
job is young at death (median 5 s), so for the idle-stand deaths the log shows the walk home, not the trip that took
the bot out; the job before it is what the log needs next. Front salvage and hand-off targets with no army level
with them are 47 of the 87.

## Two trip prices tried and reverted, 12-30 (4v4 Comet, 24 minutes, BARb hard, +50)

- Trip risk scaled by the hand-loss field at the job: 46-48 killed a game against 44 and 77 without (2 v 2 games).
  Ground nobody had looked at read as safe.
- Trip risk by the fleet's own deaths per second at that army screen: 82 killed a game (4 games) against 73 over
  17 games without; metal reclaimed 15.7k against 15.9k. No effect.
- The measure behind the second is sound: a bot dies several times as often per second where under a quarter of our
  army is level with it. Deaths are spread over every job (idle stand 30%, front salvage 27%, hand-off 26%), and no
  single trip is long enough for its risk to outweigh its wreck.
- Buying: about 127 a game, 16.5k metal, for 15.9k reclaimed by the whole team. A bot is priced to bring about
  0.85 metal/s; the seats' whole reclaim over bot-seconds is 0.4-0.7. The next attempt prices a bot on the metal
  its fleet has brought, which needs a per-bot reclaim count from the DLL. Worth 2-3% of our metal at most.
