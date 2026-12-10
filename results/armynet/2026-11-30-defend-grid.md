<!-- meta {"date": "2026-11-30", "topic": "armynet", "title": "Defend scenario: the 48-cell grid, and the defend rules judged on corners, task and engaged", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "Sending pays when what arrives is at least the attacker's size; at half it loses. The grid rule (expected net from the measured tables) is at or above sending everything on idle armies and costs like a matched answer on feints. With the army engaged, the contact rule gains +640 to +1,317 over held but regressed on feints with an outpost (-246 at 240 tries); the two-buildings weighing removes that so far (-20 [-215, 170] at 120). Blitz not run yet."} -->
# Defend scenario: the 48-cell grid and the defend rules

- **Date:** 2026-11-30 (overnight). Follows `2026-11-30-defend-corners.md`.
- **No games:** scenario tries scored by metal (killed minus lost, minus the lab's cost if it died, minus an outpost's
  loss where there is one), so no win/loss and no loss-turn table. Model arms are G2 served by `serve_guards.py` with
  G2's flags, reader memory fix on (`BARAI_ABSENT=1`).
- **Scenario:** dev_arena's defend mode (`game-patches/gadgets/dev_arena.lua`): an advanced bot lab (2,600) at home,
  our Warriors posted on the far flank, their Warriors fighting to the lab from a random bearing; feints turn back at
  800. Files `game-patches/arena_scenarios/s6_*.lua`; runner `tools/armynet/defend_run.py`; tables
  `tools/armynet/defend_table.py`, pairs `tools/armynet/defend_pair.py`; outputs `runtime/armynet/defend-table-*.txt`.

## The 48-cell grid (s6_defend; 960 held/sent/matched triples, 20 seeds)

Where sending pays (90% interval of sent/matched minus held above zero; S sent, M matched), by our arrival after
theirs:

| attacker / lab | ours / attacker | -30 s | 0 | +30 s | +60 s |
|---|---|---|---|---|---|
| 0.5 | 0.5 | - | - | - | M |
| 0.5 | 1 | SM | SM | SM | SM |
| 1 | 0.5 | - | - | - | - |
| 1 | 1 | SM | SM | SM | S |
| 2 | 0.5 | - | - | M | - |
| 2 | 1 | - | SM | SM | - |
| 3 | 1 | - | S | SM | S |
| any | 2 | SM | SM | SM | S or SM |

Ours at half the attacker loses -400 to -1,500 when it arrives first. At even size, arriving while the group is on the
lab pays more than meeting it first (1x/1x: -30 s +924, 0 s +1,512, +30 s +1,582); see
`2026-11-30-busy-exchange.md`.

## The rules (tools/armynet/defend.py, serve_guards flags)

- `--defend`: nearest-first to 1.2x the group, only units arriving first. Below G2 on the corners.
- `--defend-grid`: per threat, over prefixes of our free units, the largest P(real) x gain(ratio, delay, size) - (1 -
  P(real)) x task cost(ratio, size), from the measured tables (`tools/armynet/defend_grid.py`,
  `runtime/armynet/defend-grid.json`; P(real) from `2026-11-30-feint-rate.md`).
- `--defend-grid-contact`: also units in a fight, each paying the measured price of leaving it (the engaged grid,
  `2026-11-30-defend-engaged-grid.md`) at its own fight, outside the P term; ordered by own expected net per metal;
  a unit fighting the threat's own group pays nothing (bug fixed 11-30: it was charged for the attack it was sent to).
- `--defend-grid-weigh`: the contact rule plus the two-buildings weighing: a unit fighting a group that threatens
  another building of ours also pays that building's metal times its share of the fight (P 1), and threats are
  answered by their own best expected net.

## Judged (paired by seed and try; survival, net minus held)

Corners (idle army, ours 2x the attacker, seeds 1-6), real attacks:

| arm | -30 s 0.5x | -30 s 3x | +60 s 0.5x | +60 s 3x |
|---|---|---|---|---|
| sent (scripted) | 0.86, +2,785 | 1.00, +5,286 | 0.55, +2,200 | 0.05, +265 |
| G2 | 0.59, +2,076 | 0.85, +4,816 | 0.00, 0 | 0.05, +278 |
| rules army | 0.41, +1,358 | 0.45, +2,614 | 0.00, 0 | 0.00, 0 |
| grid rule | 0.91, +3,014 | 0.95, +5,480 | 0.45, +1,791 | 0.05, +216 |

Task (every try a feint, an outpost of 2,100 and a raid; net minus held): sent -1,885 / -3,350 / -140 / -1,189;
matched -404 / -194 / -281 / -288; G2 -270 / -59 / +25 / -776; grid rule -365 / -212 / +189 / -224. Contact rule
against the grid rule at 240 tries: -246 [-387, -103]. Weigh against the grid rule at 120 tries: -20 [-215, 170].

Engaged (our army in a fight at its post, 0.5x our metal), real attacks, -30 s 0.5x: held 0.05; sent 0.82, +1,408;
G2 0.09, +45; grid 0.18, +404; contact 0.27-0.50, +640 to +1,317 over held (two runs). The 3x cells gain nothing for
any model arm.

Corners and engaged for the weigh arm, and the Blitz reading (both seatings against the G2 mirror, with the contract
row "costly building metal lost with the army away" and the share of threats answered), are pending.

## Notes

- The engaged grid was measured with ours at 2x the attacker only; at 1x engaged the leaving price is extrapolated
  (clamped at the ratio-2 price).
- The outpost as a second threatened building: in the scenario each outpost solar (350) clears the costly bar (60 s
  of income and 300, no income there), so it is its own threat. The contact rule answers threats by group size and
  only prices leaving the raid fight; the weigh rule weighs the two threats by expected net and charges leaving the
  raid with the outpost's metal. In a real game a 350-metal solar falls under the bar once income passes about
  6 metal/s, so there the outpost would not count as threatened.
- `army_place` output: not applicable (scenario tries, no games); it goes on the Blitz page.
