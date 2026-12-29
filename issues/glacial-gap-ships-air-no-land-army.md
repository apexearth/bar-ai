# Glacial Gap 8v8: seats go ships and air, almost no land army (2026-12-29)

An online game on Glacial Gap v1.1, eight Apexbeta seats (teams 8-15, lane-beta at ef01fd43, +25) against eight
players. Read from the seats' live logs at minute 30. The side played the map wrong and did poorly on land and
at sea alike. To do: reproduce headless on Glacial Gap (8v8 and 4v4) and test before changing anything.

## What the logs show

- Five of eight seats own no ground lab: t9/t14 shipyard, advanced shipyard, air, advanced air; t11 the same
  plus hover; t12 shipyard, advanced shipyard, air, hover; t13 shipyard, advanced shipyard, air. Only t8, t10
  and t15 have bot labs. t13 holds 31.9k of ships against a 10.5k target and one land squad.
- Mobile anti-air is 4.5k-15.7k metal a seat (t8: 21 of 41 army units, 15,750 metal). `rolemix` on t8 reads
  `enemyAirFresh=36807 enemyAirRaw=4081`: the fresh-air figure the anti-air want uses is about nine times what
  is seen.
- A basic lab with an advanced lab beside it has nothing to order: `prodrank fac=corlab ... aT=41321 aV=4332
  corak:losing corcrash:aafull corstorm:outgrown corthud:outgrown` (t8), the same on t15's leglab. The seat is
  37k short of its army target and the lab idles.
- `army-stat` reads `squads=0` on seven seats at minute 30.

## Three separate questions

1. Plant choice: why sea and air plants win over a ground lab on this map, on five seats at once, and whether
   the ships can reach anything worth their metal here.
2. The enemy-air estimate (`enemyAirFresh` against `enemyAirRaw`) and the anti-air it buys.
3. A basic lab whose every unit is ruled out (`outgrown`, `losing`, `aafull`) while the army gap is open.

## Evidence kept

The seats' logs are in the AI data dir (`Apexbeta/lane-beta/apex-t8..15.log`) until two more games overwrite
them; copy them to `matches/online/<demo stem>/` and convert the replay with `tools/online_game.py` once the
game has ended.

## Reproduced (3b7595fe, Glacial Gap v1.1 8v8 vs BARb hard +50, 2 games to minute 30, Mac)

14 of 16 seats build a sea plant; 6 never build a bot lab or vehicle plant (a hover plant at the front, or none).
Side metal standing, land / ships / air / mobile anti-air, thousands: s1 m20 9.0/24.9/1.6/12.1, m30 4.4/2.2/0.6/11.2;
s2 m20 7.3/25.1/0.5/15.2, m30 3.2/17.8/1.3/16.6. Mobile anti-air outweighs the land army in both: one seat built
12,750 of armjeth by minute 20 against 1,200 of land units.
