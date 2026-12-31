# A squad freed from its lane leaves the lane's count

Found by review of 4e1cecdf, read in the code, not yet seen in a game.

- `UpdateLanePush` (SquadNet.inc) counts only lane-bound squads. When the lane's main squad is freed for standing idle,
  `have` can fall under 0.9 of `against`: the push is called off and new pools wait while the freed squad is alone.
- An idle-freed squad is bound again only after it has been 300 outside its lane (StockFight.inl `LaneLeash`). One that
  finds work inside the lane stays free for the rest of its life. `lnhave` still counts it, so neighbours read the lane as held.
- During `!apex attack` seats may still lend units to each other.

Check: `lane-idle-freed` lines against the seat's next `lane-push` line (`have` before and after). Seen rate so far:
2 in 8 Comet 4v4 games, 7 in one 40-minute Isthmus 8v8.
