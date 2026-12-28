# Recording speed (2026-12-20)

**Ran:** `tools/replay_orders.py` (rewritten to stand alone) on 10 replays while no game of his was running.

| run | game | wall | engines at once |
|---|---|---|---|
| 1v1 Eternal Consequences, whole game | 19.3 min | 214 s | 2 |
| 8v8 Supreme Isthmus, whole game | 29.5 min | 338 s | 2 |
| 8 games (2 of them 1v1), first 10 min only | 80 min of play | 158 s for all 8 | 4 |

- A replay plays back about 5.3 times faster than real time. A 1v1 engine uses about 1 CPU core and 2 GB, an
  8v8 engine about 2.4 cores and 5.3 GB. Loading adds about 30 s per game.
- First 10 minutes only: 46-104 s each (1v1 under a minute), about 20 s per game with 4 at once.
- **Overnight (8 h, 4 engines):** about 600 whole 1v1 games or 250 whole 8v8s, or about 1,400 games
  cut at 10 minutes.
- **Staying out of the way:** before each launch the batch checks for his game, 19 GB of free memory and fewer
  than 4 engines on the machine. While it runs it checks for his game every 30 s and stops its own engines when
  one starts. Engines run at below-normal priority.

**Now running:** the 1,385 downloaded games not yet recorded (1,170 1v1s, 215 team games), whole games, since
stages 2 and 3 need them. Expect 18-20 hours of machine time, longer while he plays. Recordings cut at 10
minutes would take a third of that, but would have to be redone for the army stage.

## How many games the opening needs
- Choices are plentiful: 5,117 openings hold about 300,000 finished buildings and 130,000 lab orders.
- Maps and reactions are scarce. To show it opens differently by map, it has to be judged on maps it never
  saw, and only 23 maps have 10+ games. Reactions to scouting (for example anti-air after seeing air early)
  are rarer still.
- The real answer is measured in step 4: train on a quarter, half and all of the games and check whether
  accuracy on unseen games is still rising. If it is, more data pays.
- Before that measurement, my estimate is about 3,000 1v1 games over 100+ maps. The backlog brings the 1v1s
  from 642 to about 1,800. If the curve still rises, the next step is picking more 1v1s from BAR's replay
  service, favouring maps with few games.

## Two machines (12-20 afternoon)
- The desktop records the 443 team games left (`desktop-games.txt`), the Mac the 1,811 1v1s (`mac-duels.txt`).
  Both run the same recorder. The Mac gets demos, game versions and maps from the desktop over the home network,
  and `mac_pull.py` brings its recordings back.
- Rates: desktop about 23 team games an hour with 4 engines. Mac about 70 1v1s an hour with 4 engines (a
  3-minute test game took 18 s). Both lists should be done in about 20-26 hours, longer while he plays.
- Problems found and fixed:
  - The name list's Windows line endings matched nothing on the Mac.
  - 24 maps were missing on the Mac, so 20 games stopped at load. Those maps are now copied over.
  - An insert-at-front order kept only 4 of its 7 numbers, which lost where the inserted build goes. The
    recorder now keeps 8 numbers.
  - An engine that stopped on an error could still pass as a clean end. The recorder now also checks for the
    engine's own error exit. None of the ~950 kept recordings has one.
