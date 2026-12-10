# Starts more than the economy carries, then stalls

Reported 2026-11-29 by a player (version unknown, possibly v0.5.18) and confirmed by him as a long-standing fault
that is sometimes minor and sometimes severe.

## The report, restated

- At minute 7 with +15 metal income and 70 of pull, the AI starts an expensive unit.
- It does not check what it can afford and starts too many things at once.
- It builds no storage, so a deficit empties the bank within seconds.
- In an energy shortage it starts several generators at once, each built slowly, and production stops for minutes,
  where a player would queue them and put several constructors on one.
- Suggested by the player: spend should not exceed about 1.5x income, and only briefly. (A cap is not our way of
  fixing it; the pricing should make the overrun unattractive.)
- BARb's metal income grows through the game where ours stays flat; a +50 bonus hides the gap.

## Measured (release test, v0.5.23 vs v0.5.18, 12 games, +50, tools/contract.py)

Share of sampled time in which builders asked for more than they got:

| | minutes 4-7 | 7-10 | 10-15 | 15-20 |
|---|---|---|---|---|
| v0.5.23 energy | 0.12 | 0.13 | 0.33 | 0.49 |
| v0.5.18 energy | 0.08 | 0.21 | 0.53 | 0.56 |
| v0.5.23 metal | 0.11 | 0.06 | 0.18 | 0.15 |
| v0.5.18 metal | 0.06 | 0.05 | 0.24 | 0.32 |

From minute 5 on: energy 0.37 (v0.5.18 0.50), metal 0.11 (0.20). So the energy stall is real and large in both,
smaller in v0.5.23. Metal pull over income sits near 1.0-1.1, not the 4-5x of the report, in these +50 games.

## Not yet measured

- The same at +0 against BARb, with both income curves to minute 25 (no recent full-length games exist).
- What is being started when the energy stall begins, how many generators are in flight at once and how many
  constructors each has, and how long production stays stopped.
- Whether storage would change the length of a stall.

## Scope

Work on this is judged at +50, the setting he plays. Play at no bonus is not optimised for now; his 11-29 view is
that it should matter eventually, so the no-bonus measurements above stay listed as later work, not dropped.

## Checks

`tools/contract.py`: share of the game stalled on energy; share of the game stalled on metal.
