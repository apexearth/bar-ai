# First games with the network giving every order (12-20)

The AI (`native/`, BARLearned 0.1) with the opening model t3h (3 hours of training; held-out results in
`results/opening/2026-12-20-t30.md`), exported to ONNX and checked: C++ and Python decide the same in all 60
held-out cases. The network gives each order; our code only sends it.

Setup: `tools/native_smoke.py --duel --minutes 10 --speed 3 --map "Supreme Isthmus v2.1"`. BARLearned against
BARLearned, both Armada, skill 55, a fresh seed per seat, one decision every 10 frames when the last one is done.
The machine ran 4 other engines at the same time (the recorder).

## Game 1: `G:/bar-ai-archive/native-smoke/20261220-221912`
- Ran clean to 10:00. 352 orders from the network, all taken by the game, none refused or dropped.
- Decision time on the worker averaged 80 ms in minute 1 and 180 ms over the game; it grows with the unit count.
  On the game's thread: 1.3-2.4 ms per step, plus 0.8-1.3 ms per frame for the reader.
- Live view against the recording of its own demo: equal, as in the shell check. The known gap: the recording
  has enemy orders (command and target); the live AI cannot see them. Training should drop them.
- What each side did (`tools/game_read.py`):
  - Side 0: extractors and winds first, then a vehicle plant and a bot lab ordered at 1:09-1:10 (only the lab
    was finished). Light laser towers, solars, radar. Bots: 16 Peewees, 11 Fleas, 6 constructors.
  - Side 1: about 25 winds ordered by 1:45 (11 finished), a lab at 2:11, then rezzers, a few Peewees, towers
    and radar.
  - Each queued far more than it finished. Some fighting happened: each side lost 5-9 units.

## Game 2: `G:/bar-ai-archive/native-smoke/20261220-223552` (game viewer logging on)
- Ran clean to 10:00. 500 orders, all taken. 75-88 ms per decision on average.
- At 10:00: army 3,660 against 4,909 metal; 4 extractors each.

## What it shows
- The whole path works: game, reader, network, orders, game. The orders look like an opening, not noise.
- To look at next: the queue overload, the decision time as the unit count grows, and what the viewer shows.
