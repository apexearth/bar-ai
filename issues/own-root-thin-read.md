# --own on a folder of sets reads only its loose games (2026-12-05)

`data.find_games` returns `<root>/*/*.npz`. Own games built since 11-25 sit at
`<root>/<set>/<game>/<game>.npz`, so `--own runtime/armynet/own-games` read the 18 loose armynet-watch games of
11-20 and none of the 476 in sets. Found while freezing the list for the two outcome arms; the arm command as first
written would have trained on those 18.

## Which runs used a bare own-games root (PC transcripts, every session)

| Run | Date | --own | Games it read | Games in sets then |
|---|---|---|---|---|
| notdo-ctrl / notdo-signed | 11-24 | runtime/armynet/own-games | 18 | 0 |
| contact3 | 11-24 | runtime/armynet/own-games | 18 | 0 |
| slim48 | 11-24 | runtime/armynet/own-games | 18 | 0 |
| judge-smoke, judge1 | 11-25 17:20 | runtime/armynet/own-games, G:/bar-ai-archive/own-games | 18 + 5 | 0 |
| notdo-own-ctrl / -signed | 11-24 | G:/bar-ai-archive/gate3-model/own-games | 60 | (its own layout, read whole) |

The first set (selfplay-r1) was written 11-25 23:34, after the last of these. So each run read every game its root
held; none missed a set, and the own-share and what-not-to-do findings of 11-24 rest on the games they name. No
later PC command passed the bare root. Since 11-25 PC runs named set folders (selfplay-r1, sp4x, mp-ditched).
Played models (lane hist, rc11: s1-30k, s2-30k, g2) were trained on the Mac. Whether any Mac run gave a folder of
sets is Workhorse's to check, and so are the E2 and own-fix findings, which ran there.

## Fix

`find_games` refuses a root that holds sets, a root that mixes loose and set games, and a root where most games
have no orders (neither decisions nor ai_decisions); games with none are left out and named. On the PC: the
own-games root is refused (18 loose + 493 in sets), blitz-g2 is refused (8 of 8 empty), the 4 hosted games that
ended at frame 0-188 are left out of replay-orders, and the public 1,598 pass. The arms read an explicit list of
77 sets (443 games).
