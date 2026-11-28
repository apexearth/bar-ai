# The commander stands in retreat for the rest of the game

Reported 11-27 from a Battle Blitz watch game (`matches/watch-blitz-hands`, first run): after the main base was
lost the commander stood still and did nothing more.

## What the log shows
- The commander's last builder decision is at frame 22,165 (12.3 min); the game ran to frame 50,386 (28 min).
- `apex: com-retreat-hold` every 30 s from frame 22,367 to the end: `hp=0.36 infl=21-145 pw=29.9 thr=0.0`.
  No threat reaches him (thr=0), so he is not held by danger.
- The release in `cpp/src/circuit/task/RetreatTask.cpp` (Update, the builder branch) needs
  `healthPerc >= cdef->GetRetreat()` for a commander. At 0.36 with no constructor, no nano and no repairer left,
  his health never rises, so the retreat never ends.
- That game had no constructors at all (see the Blitz constructor fix in `want_unit.as`), which is why nothing
  repaired him. With constructors it is rarer, not gone: any seat that loses its hands and nanos can reach it.

## Fix to build (C++, needs a DLL build, not while he plays)
A commander in retreat whom no threat reaches and whose health is not rising has nothing to wait for: release
him to work. Health rising (a repairer, a nano, his own regeneration) keeps the wait. Check: `frozen minutes`
and `bare-hands minutes` in the contract; `apex: com-retreat-hold` lines must stop within a minute of thr=0
with flat health.
