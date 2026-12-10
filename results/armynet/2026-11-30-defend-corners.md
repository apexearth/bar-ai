<!-- meta {"date": "2026-11-30", "topic": "armynet", "title": "Defend scenario, 4-corner cut: does sending the army to a building under attack pay?", "games": 18, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "Sending pays in 3 of 4 corners (+2,200 to +5,286 net metal per try, held loses the lab every time); only an army arriving 60 s late against an attacker 3x the lab's cost gains nothing. Sending all beats sending what matches the attacker in every cell. Feints cost only the walk back (13-49 s)."} -->
# Defend scenario, 4-corner cut

- **Date:** 2026-11-30
- **Why:** in players' replays, buildings that got 20%+ of the army under threat survived less often than those
  that got under 5%, at matched threat, in 15 of 15 bands (pooled -0.124; `runtime/armynet/at-risk-all.txt`,
  issues/army-ignores-buildings-at-risk.md). The replays cannot say whether answering pays, so this plays the
  same threat with the army sent and held (the Fable session's order: measurement first, then decide between
  training on the scenario and a guard rule).
- **No model:** the rules army is forced by script (dev_arena_control0), so the reader memory setting does not
  apply; no loss-turn table (no games won or lost, tries scored by metal).
- **Scenario:** `game-patches/arena_scenarios/s6_corners.lua` (defend mode in `game-patches/gadgets/dev_arena.lua`):
  an advanced bot lab (2,600 metal) at the home end; our Warriors posted on the flank away from the attack; their
  Warriors start 2,000 from the lab on a random bearing within 60 degrees and fight to it; 1 try in 4 a feint that
  turns back at 800. Corners: our arrival 30 s before vs 60 s after the attacker's, attacker 0.5x vs 3x the lab's
  cost; ours 2x the attacker (at 1x or less the matched arm sends everything).
- **Arms on the same seeds:** held (stands at its post), sent (all fight to the lab), matched (nearest units until
  their metal reaches the attacker's; the rest held).
- **Runs:** `tools/armynet/defend_run.py --scenario s6_corners --seeds 1-6 --lanes gym3,blitz2`, 18 runs of 20 tries,
  Red Comet, speed 20; table `tools/armynet/defend_table.py --scenario s6_corners`.
- **Net metal per try:** killed minus lost, minus the lab's cost if it died.

## Result (real attacks; 120 complete triples)

| our arrival | attacker / lab | n | survived held / sent / matched | sent - held [90%] | matched - held [90%] | walk back sent / matched |
|---|---|---|---|---|---|---|
| 30 s before | 0.5x | 22 | 0.00 / 0.86 / 0.50 | +2,785 [+2,394, +3,157] | +1,251 [+643, +1,847] | 13 / 6 s |
| 30 s before | 3x | 20 | 0.00 / 1.00 / 0.60 | +5,286 [+4,976, +5,598] | +2,302 [+1,236, +3,336] | 15 / 12 s |
| 60 s after | 0.5x | 20 | 0.00 / 0.55 / 0.25 | +2,200 [+1,580, +2,806] | +690 [+138, +1,310] | 43 / 27 s |
| 60 s after | 3x | 22 | 0.00 / 0.05 / 0.05 | +265 [-61, +784] | +229 [-123, +703] | 37 / 37 s |

Feints (18 per timing): no metal cost and no building lost in any arm; answering cost only the walk back (sent
17 s / 49 s, matched 13 s / 48 s). The scenario gives the army nothing else to do, so the task left behind is not
priced.

## Reading

Holding loses the lab in every real attack. Sending pays wherever the army can arrive, and sending all of it pays
more than sending what matches the attacker (an even fight against a 2:1 one). The players' negative link is
selection: they send help to the attacks that are already winning, and about half of their lost buildings were
out of reach on position alone. Next is Fable's call: the full 48-cell grid, training on the scenario, or the guard rule.
