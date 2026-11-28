# Team games for the army model: what we have, what we can record, what it costs

Plan: the Fable session 11-27, roadmap 7 starting with team-game data (from [his hosted games](2026-11-27-his-hosted-g2.md):
allies are already in the input, the gap is how the model acts in team games). No games played. Instrument:
`tools/armynet/team_inventory.py` over the public replay manifest (`tools/public_replays.py`, games judged from BAR's
replay service: no AIs, ended normally, no unit tweaks, start metal 1000, 6-60 min, skill floor OS 30, or a median
player of OS 20 in a long team game).

## By size (players per side)

| size | judged | kept | recorded | median player OS of kept (lowest player) | one recording: wall, game length, disk (medians, n) |
|---|---|---|---|---|---|
| 1v1 | 6,564 | 1,813 | 1,308 | 38.2 | 67 s, 14 min, under 0.01 GB (1,308) |
| 2v2 | 292 | 27 | 4 | 18.1 | 481 s, 56 min, 0.11 GB (2) |
| 3v3 | 210 | 26 | 3 | 13.9 | 672 s, 54 min, 0.04 GB (1) |
| 4v4 | 185 | 22 | 0 | 13.6 | - |
| 5v5 | 52 | 10 | 1 | 12.0 | 919 s, 53 min, 0.18 GB (1) |
| 6v6 / 7v7 | 32 | 3 | 0 | 11-16 | - |
| 8v8 | 1,975 | 377 | 44 | 12.0 | 1,861 s, 55 min, 0.41 GB (25) |
| uneven (1v2, 2v3, ...) | 54 | 7 | 2 | | |

- **Team games kept: 472, all demos already on disk, 51 recorded.** Most are 8v8 (377); most rejections are the skill
  floor.
- **By skill** (each game's median player): quartiles OS 22.8 / 25.3 / 30.3. **The top quartile (OS 30.3 and up)
  is 118 games:** 99 8v8, 7 2v2, 7 4v4, 3 3v3, 2 5v5. 10 of them are recorded already.
- **Cost:** a recording is one headless playback engine, about 31 min wall for an 8v8 and 8-15 min for 2v2-5v5. The
  top quartile is about 54 engine-hours: ~27 h wall at 2 workers beside the U1 lanes (the 4-engine limit), and ~45
  GB on G: (3.8 TB free). Building the datasets afterwards is CPU only (`tools/replay_dataset.py`).
- **More can be judged:** only 2,803 team games have been paged so far (`public_replays.py pick --preset team --pages
  N` adds the newer ones). Smaller team games are scarce at the skill floor: 27 2v2, 26 3v3 and 22 4v4 kept.

## Started

- On the PC: `public_replays.py record --preset team --by-skill --limit 120`. The new `--preset` and `--by-skill`
  options take team games only, strongest median player first. 2 workers, behind a fetch of the maps and game
  versions the kept team games need (only 1 was recordable without them; downloads go to the archive's own data
  folder, never his install). The datasets are built when it ends.
- The Mac: not yet (contact4m is training). Recording there needs the demos and the archive's maps and versions copied
  over, or fetched there by the same tool.
- Next: the step-2 tables for players alone on the first ~100 team games (first contact in place, outgunned in
  contact counting allies, their half), beside the duel numbers, before any training.

## What good looks like in team games: players alone (first look, the 51 team games already built)

`objectives_army.py --who players` over the strongest recorded team games (`tools/armynet/team_list.py`: median
player first; 51 of them have datasets so far, 44 8v8) and, beside them, the 60 strongest recorded duels. A team
game is read by side, so allied army counts as ours throughout. The model rows are from
[his hosted games](2026-11-27-his-hosted-g2.md): the seat with allies counted in the odds, seat-only elsewhere.

| | team players (51 games) | duel players (60 games) | model seat, his team games (5) | its rules allies (5 games) |
|---|---|---|---|---|
| in contact (an armed enemy within reach), of metal-time | .331 | .227 | | |
| **outgunned in contact** (ours / theirs within 1,000, allies counted) | **.049** | .104 | .348 | .195 |
| **there at first contact** (of the metal at the fight within 70 s) | **.513** | .595 | .532 | .674 |
| **their half** (metal) | **.254** | .259 | .064 | .123 |
| lost per building metal killed at a live cluster | .64 | .87 | | |
| out-ranged deaths, share of army metal lost | .175 | .094 | .213 | .134 |
| lost fights (ours lost over theirs) | .518 | .498 | | |

1. **Team players are rarely outgunned in contact** (.05 of contact time, half the duel rate). The model seat is
   outgunned seven times as often (.35), counting the same allies.
2. **They arrive in pieces as much as in duels or more** (.51 there at first contact vs .60). The model seat's .53 is
   at the players' level; its rules allies' .67 is above both. In team games, being there at contact is not
   where the model falls short. The odds when it gets there are.
3. **They stand in the enemy half as much as duel players** (.25 vs .26). The model seat stood there at .06.
4. Caveats: 51 games, 44 of them 8v8, read by whole side (8 players' armies as one); the model rows are one seat,
   5 games. The table is redone at ~100 team games as they are built.

<!-- meta {"topic": "armynet", "date": "2026-11-27", "title": "Team games for the army model: what we have, what we can record, what it costs", "games": 0, "W": 0, "L": 0, "w": 0, "l": 0, "verdict": "No games. 472 public team games kept (377 8v8), all demos on disk, 51 recorded; the top skill quartile (median player OS >= 30.3) is 118 games, 99 of them 8v8. A recording costs ~31 min wall for an 8v8 (8-15 min for 2v2-5v5) and 0.41 GB; the top quartile is ~27 h at 2 workers. Recording started on the PC, strongest first."} -->
