# Team games on the planner branch, 12-28

Branch `brain-exp-plansync`. What the team games show, with the evidence, and what was changed.

## Standing

- Mac, 4v4 Comet +0, d70fd36f (learned army off): 0 wins of 8 against BARb hard, 0 of 8 against v0.5.29 (7 lost, 1 at
  the cap behind). Team income ours/theirs against BARb: m10 556/717, m20 597/1476, m30 505/2019; metal lost
  1.21M/0.34M. Report: Mac `matches/brain-real/report-plansync32.txt` (copy in `matches/eco/`).
- Mac, 8v8 Supreme Isthmus +0 against BARb hard, d78fdad4, one game each: lanes off, behind at the cap (income m10
  110/137, m20 230/304, m30 350/712); lanes on, behind at the cap but income ahead (192/142, 282/219, 539/517).

## What is wrong

1. **Plants of many kinds.** 8v8 watch (b469aa20, ours +50): plants took 19-37% of our seats' metal by minute 10,
   BARb's 4-10%; 3.25 kinds a seat against 1.25. After a389c498, same seed: 17% and 2.88 kinds. Still open: every
   seat starts an air plant between minutes 2 and 6. The plan's row is valued on the air constructors (`con=0.61`)
   and on a metal bank standing near full at minute 4 while energy is owed (`bank=999/1350`, `owedE=6155`).
2. **Rez bots walk to the enemy.** 4v4 Comet against BARb (plansync32 s1): 11 rez bots lost by minute 10, at
   forward fraction 0.47-0.78, 29% of the mobile metal lost. Their price counts repair of the army at the army gap
   (`rezlife-stat medic=18912` for a 130-metal bot at minute 6) and a life of 900 s until the first one dies; the
   medic rule stations them at the army's front (`ffFront=0.8`). Not changed.
3. **A seat overrun never grows again.** Mac plansync24 against BARb s7, seat 1: held spots 26 -> 0 from minute 6;
   army's share of spending rose 0.28 -> 0.70 and economy's fell to 0.12-0.16 on 5-13 metal/s. Lanes lending is the
   candidate answer; not measured in 4v4.
4. **Eco seat.** 8v8 watch: the eco seat had 51% of its metal in build power by minute 20 (93 constructors and 47
   turrets built, 120 metal/s at +50), 173 scout bots from its old lab's spam line. After a389c498: 34%, 168
   metal/s. The spam line on an eco seat is not changed.
5. **No anti-nuke.** 8v8 watch at minute 26: 2 of our 8 seats had one, 6 of BARb's 8. After a389c498: 5 of 8 by
   minute 25.
6. **Unfinished frames removed.** 41 frames across four seats by minute 10 in the 4v4 (`frame-orphan ... done=0.00`).
   Most hold no metal; the stats line counts them at full cost. Not looked into.

## Instruments

`tools/seatcounts.py`, `tools/spendsplit.py` (both sides, per seat); contract checks: share of metal in plants by
minute 10, kinds of plant by minute 10, share of metal in build power by minute 20, no anti-nuke by minute 25.
