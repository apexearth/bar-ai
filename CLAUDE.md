# bar-learned

A new AI for **Beyond All Reason** (Recoil engine), learned from player games and then from play.
The hand-written AI (branch `brain`, folder `../bar-ai`) keeps shipping; it is not built on here.
It is an opponent and a yardstick, read by explicit path (`git show brain:<path>`) only when needed.

**Shelved 12-28.** The next Apex version comes from the planner with the lane army (`docs/lanes-handover.md`). Where the learned AI stood and how to
go on: the end of `results/opening/2026-12-22-bug-hunt.md`.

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
- Units are known by their stats (cost, health, speed, range, damage, what they build or produce),
  never by name, so modded games and randomized unit stats still work. Names are for people reading.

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
- `tools/openings.py`: the first minutes of every recording, cut to one small file per game
  (`G:/bar-ai-archive/openings`); `stats` prints what is in them.
- `tools/game_view.py`: the first minutes of each V 4 recording as arrays (`G:/bar-ai-archive/views`).
- `tools/examples.py`: from those, what one player could see just before each order, and the order in parts.
- `tools/opening_net.py` (+ `opening_eval.py`): the opening model, its training (from the last model, a held-out
  check and snapshot every 30 minutes, a plain save every 10, stops when it levels off), and the check against always
  guessing the most common choice on held-out games or maps. `tools/train_watch.py` plays each snapshot in a 1v1 duel;
  `tools/snap_deploy.py` makes every snapshot and save a version (BARLearned <run>-<step>) for his games, newest 12 kept.
- `tools/train_site.py`: the live training page (port 8771); a run is named there by its `about.txt`.
- `tools/watch_game.py`: the newest version (lane latest) against itself on his screen, in its own folder; never his dashboard's slot.
- `tools/odd_play.py`: what is odd in a game (ours or a watch game) against players on Isidis; every snapshot's test games go through it.
- `tools/play_by_time.py` (our games) and `tools/error_by_time.py` (held-out choices): how near to players, five minutes at a time; run both on every new version.
- `tools/drill.py`: a commander drill, under two minutes: an enemy group comes at our commander; what each side lost.
- `tools/com_deaths.py`: how commanders die (stood still, no order given), per version; run on every set of test games.
- `tools/approach.py`: an army comes into sight near a commander: what he does in the seconds he has, ours against players.
- `tools/com_lean.py`: where the network sends the commander at players' own orders to him, and what it has him build.
- `tools/last_lab.py`: how soon a side that lost its last lab orders a new one.
- `tools/lab_stuck.py`: labs left on repeat, and anti-air made while the enemy has no aircraft, ours against players.
- `tools/push_out.py`: how much of the army goes past the middle by army size; `tools/push_back.py`: what becomes of a push that is losing.
- `tools/lab_near.py`, `tools/stay_check.py`: why labs go unhelped (builders away, or near and busy) and how soon the network calls a builder off; `tools/under_attack.py react`: are raiders met; `tools/raid_end.py`, `tools/raid_lean.py`: what the army sent does, and where the network sends it; `tools/pace.py`: does it order as often as players.
- `tools/ahead.py`, `tools/scouted.py`, `tools/scout_lean.py`: a side far ahead (standing army, labs known), how much of the enemy was ever seen, does the network send into unseen ground.
- `tools/mex_lost.py`, `tools/retake_end.py`, `tools/retake_lean.py`: extractors lost to the enemy, what becomes of orders to take them again, and does the network send builders back too soon.
- `tools/in_range.py`: do our units stand where they can shoot, or short of it under his guns; ours against players.
- `tools/com_feels.py`: a commander being shot: does what the network is told about his danger change its choice (order to him, move or build, which way), its inputs altered one at a time.
- `tools/com_hit_answer.py`, `tools/com_shelled.py`: is a commander under fire called off his build list, and does he get away from guns that outrange him; `tools/light_units.py`: do light units go in; ours against players.
- `tools/com_idle.py`: how long the commander stands with nothing to do; `tools/left_half.py`: buildings started and left for another, ours against players.
- `tools/mate_base.py`: team games: how much is built in a teammate's base, ours against players.
- `tools/turns.py`: a game mirrored or turned round (training; `tools/turns_check.py` after any change to it); `tools/comebacks.py`: the stretches where a losing player clawed back, shown more; `tools/leans.py`: what the network leans on, new games against trained; `tools/known_new.py`, `tools/rare_progress.py`: by heart or not, rare or common.
- `tools/clean_list.py`: a run's list of games without the metal-everywhere maps.
- `tools/data_audit.py`: is bad data getting into training (the future, hidden enemies, wrong "good" labels, the list of games); run it before every restart and on every new source of games.
- `tools/raids.py <views>`: early raids, how many, how big, what they destroy, ours against players.
- `tools/game_shots.py <game> <minutes...>`: pictures of the map from the replay site, one sheet; look at them with every game read.
- `tools/stretch_value.py`: how good a position is (chance to win, from players' 1v1s) and whether a stretch of play raised it; the score for practice in own games.
- `tools/stretch_score.py`: stretches of a game by how alone the commander was, and whether the side lost soon after.
- `tools/rich_choice.py`, `tools/rich_lean.py`: with a full metal bank, are labs ordered, and how likely the network finds one, at orders of players and ours.
- `tools/milestone.py <group>=<games>`: the numbers to read beside a set of test games (army, full bank, labs, builders, walls), against players; run it on the 16 games at the end of a run.
- `tools/spend.py`: where the metal goes by five minutes; `tools/eco_rank.py`: people ranked by economy; `tools/fight_lean.py`: chance of fight orders against players.
- `tools/bias_check.py`: at players' own moments, what they chose against the chances the network gives; run it on each new run.
- `tools/concepts.py`: the decisions cut into slices by kind, how rare each is (`--save` writes what training evens out by);
  `tools/aims.py`: the 64 courses a side takes in four minutes, the plan the network draws and sees.
- Where it leans from players at their own moments: `build_lean.py`, `tech_lean.py`; in our games: `own_choice.py`,
  `build_count.py`, `eco_curve.py`, `tech_path.py`, `lab_reclaim.py` (`--views <npz>:<seat>`).
- `tools/vs_barb.py`: games against BARb (`--each 2` for a 2v2, `--end killall`); `tools/drill_batch.py`: drills with a score.
- `tools/train_light.py`: training that steps aside while his game is on.
- `tools/mac_pull.py`: copies the Mac's finished recordings to G (LAN only).
- `tools/ground.py`: where each kind of unit can get to, from the map files (kept in `G:/bar-ai-archive/ground`).
- `tools/machine.py`: is his game running, free memory, engines running. Every launch goes through it.
- `tools/bar_env.py`: where BAR is installed; every path comes from here.

- `tools/long_run.py`: a long training run that gives the PC back when the user plays online and goes on from its last check; `tools/new_duels.py`: a run's list plus the new 1v1s.
- `tools/size_test.py`, `size_queue.py`, `size_resume.py`: a bigger network against today's on the same games (answer 12-28: stay at today's size).
- Lanes and squads: `tools/lanes_online.py` (deploy and check as a lobby starts it), `lane_drill.py`, `squad_match.py`; the small network that says where squads go: `pointer_data.py`, `pointer_net.py`.
- Lag: `tools/true_cost.py` (a game against its own replay without AIs), `lag_game.py`, `where_time.py`, `crowd.py`.

## The AI in a game
- `native/`: the lobby AI BARLearned (C++ DLL, ONNX Runtime on the CPU): reader, network, writer; how it works and
  costs in `docs/opening-in-game.md`. Build `native\build_ai.cmd`, ship `tools/native_deploy.py --model <onnx dir>`.
- `tools/opening_export.py`: a trained model to ONNX, plus the cases the C++ runner must match
  (`native/test/net_parity.cpp`); `tools/native_parity.py` does the same for the inputs.
- `tools/native_smoke.py --duel`: a headless game of it against itself, viewable on the replay site (main's `tools/gameview.py`, unpacked in `G:/bar-ai-archive/gameview-main`; after unpacking a newer one, apply `tools/gameview_mobile.patch`, `tools/gameview_gap.patch`, `tools/gameview_pointer.patch` (where the small pointer network wants squads) and then `tools/gameview_lanes.patch` (each bot's lane))
  (`--root G:/bar-ai-archive/native-smoke`); `tools/game_read.py` lists what each side built.

## Machine

- RTX 4060 Ti, 16 GB. While he plays online: no headless engines, no GPU training.
- Count every running engine before launching one; a game needs ~7 GB of free memory.
- Stop an engine by its command line or process id, never by name (that can end his game).
- The Mac (Henry session "Workhorse") can record, test or train when the desktop is busy: 6 headless engines,
  both engines installed. Files come back over HTTP on the LAN. No big transfers while it may be on his phone
  hotspot.
- C: runs near full. Data goes to G:/bar-ai-archive, never into this tree or the BAR install.

## Working

- Measure before believing; say so when a change moved nothing.
- Performance first: before any code that runs in the game or any new input, what it costs with a full team late in a big game. Judge by the worst frame, not the average;
  nothing goes to beta or online that lags the host.
- Every test gets a short written record: what ran, every game, what it showed.
- Ask him in plain game terms. Never quote his words in files.
- Write scripts to files (never Python in a heredoc); keep files small enough to read in parts.
