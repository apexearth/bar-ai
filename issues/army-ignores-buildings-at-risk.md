# The army does not react while important buildings come under growing threat

Reported 11-29, watching our AI play. The moments that are hardest to watch are those where our important
buildings are more and more at risk and the army carries on as if nothing were happening. It is the growing
risk that should move the army, before the building dies, and the building's importance that should set how
much.

## Measure

`tools/contract.py`, row "costly building metal lost with the army away": share of the building metal an
enemy killed on our half, from minute 3, with no army unit of ours within 1,000 elmos of the killer at any time
in the 30 s before the kill. Metal-weighted, so a lab or a fusion counts for its cost. Its sibling "buildings
killed unanswered" counts buildings, not metal, and looks at the 30 s after the kill.

First reading, two 8v8 games with his lobby settings (lab32, 11-29): the test build 0.26, v0.5.23 0.44. The
aim is 0.

## Related

- The army model's lab reading (11-29): our first advanced lab is attacked 42-62% of the time while it builds
  and killed 4-13%; killed 22% of the time with the army away against 6% with it near. Players lose theirs 2%.
- Players do not show the wanted behaviour in a way copying can learn: the economy and what is being built
  explain nothing of where their armies go (E0, `runtime/armynet/e0-ceiling.txt`). Learning from outcomes is the
  route (E5 in `todo/armynet-objectives.md`).
- The rules army has a break-in response (`breach`, home fight); it answers a break-in that has happened, not a
  threat that is growing.

- Players' response, 11-30 (`tools/armynet/at_risk.py --all`, all 1,652 recorded games, players only): with enemy
  army closing on a costly building, players send 9.3% of army metal toward it when it lives and 17.5% when it
  dies (1.4% with no enemy near); G2 sends about as much as players when it orders. At matched threat (enemy over
  our metal near, enemy over the building's cost), buildings that got 20%+ of the army survived LESS often than
  those that got under 5% in 14 of 15 bands, pooled -0.136. The replays cannot show that responding saves the
  building, so copying and outcome weighting cannot teach it; a scenario that plays the same threat with the army
  sent and held is the measurement that can.

- Staged test, 11-30 (`results/armynet/2026-11-30-defend-corners.md`): an advanced lab, our army at twice the
  attacker. Held loses the lab every time; sending everything saves it 86-100% when the army arrives 30 s ahead
  and 55% / 5% when 60 s late (small / big attack). Lab survival by who controls the army, arriving ahead: sent
  0.86-1.00, G2 0.59-0.85, the rules army 0.41-0.45. Answering a feint costs when the army leaves a task:
  everything sent -1,900 to -3,350, a matching force -200 to -400.
- Where armies stand (`runtime/armynet/army-reach.txt`): G2 and the rules army keep as much army within 30 s of
  their three costliest buildings as players do at every stage. Position is not the difference; the answer is.
- The rules army in the 8v8 logs of 11-29 (lab32) logged no ground response to buildings under attack, only air
  intercepts. What he hosts is mostly the rules army, so this is the larger part of what he sees.

## Not yet done

- The rules army: log each threat to a costly building with the army that could arrive first and what it was
  doing, then the answer itself.

- A measure of the threat growing before any kill: enemy army metal closing on a costly building against our
  army's distance from it, per minute.
- Any change of behaviour.
