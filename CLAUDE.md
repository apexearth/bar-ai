# bar-learned

A new AI for **Beyond All Reason** (Recoil engine), learned from player games and then from play.
The hand-written AI (branch `brain`, folder `../bar-ai`) keeps shipping; it is not built on here.
It is an opponent and a yardstick, read by explicit path (`git show brain:<path>`) only when needed.

## The idea

A hand-written AI plays every game the same, and each adaptation has to be coded. This one learns
what players do in the situation they saw, reactions included, and picks among their choices by
how often they made them, so games differ.

- The model's output is the player's own commands: build this here, move these there, attack that.
  The game carries them out as given. No code of ours turns its output into orders.
- Code we write may read the game and check whether the engine accepts an order. It may not decide
  what to do: no build orders, thresholds, priorities or tactics. If the model plays something
  wrong, the fix is in the data, the inputs or the training, never a rule on top.
- Inputs are only what a player could see or infer from what they saw.

## Stages

1. The opening: the first ~8 minutes of building, learned from replays. Judged by whether it opens
   differently by map and changes plan on what it scouts.
2. The army, in the same model.
3. The whole game, then games against itself.

## Data

- `tools/public_replays.py`: picks strong players' games from BAR's replay service and downloads
  them to `G:/bar-ai-archive/public-replays` (demos, plus maps and game versions his install lacks).
- `tools/replay_orders.py` + `replay_orders_widget.lua`: plays a replay headless and records every
  order (builds included), every unit each second, and what each side could see. The line format
  is in its docstring.
- `tools/bar_env.py`: where BAR is installed; every path comes from here.

## Machine

- RTX 4060 Ti, 16 GB. While he plays online: no headless engines, no GPU training.
- Count every running engine before launching one; a game needs ~7 GB of free memory.
- Stop an engine by its command line or process id, never by name (that can end his game).

## Working

- Measure before believing; say so when a change moved nothing.
- Every test gets a short written record: what ran, every game, what it showed.
- Ask him in plain game terms. Never quote his words in files.
- Write scripts to files (never Python in a heredoc); keep files small enough to read in parts.
