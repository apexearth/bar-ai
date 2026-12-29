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

## Reading of the online game's logs (12-29, seats t8-t15)

Plants that ordered (`apex: prodrank fac=`): t9 air, advanced air, two shipyards, hover, one line from its bot lab;
t12 air, two shipyards, hover, two lines from a vehicle plant; t10 and t15 bot labs only; t8 seven plants (bot,
advanced bot, vehicle, advanced vehicle, hover, air, advanced shipyard). So the missing land army is first a plant
choice on four or five seats, and one seat spreads over seven plants.

Where a land lab stands it is often idle: t8's labs read `gap=0 ... aT=5317 aV=5317` with every army unit `:gap0`,
the basic lab's units `:losing` or `:outgrown`. The army target is one pool. Ships have their own share of it
(`NavyShare`); aircraft do not, so metal in bombers and gunships closes the gap a land lab reads. Mobile anti-air
stood at 8-12 times its role target on t9 (`r7=7500/596`), so something outside the role target buys it.

Open: what a seat's air plant is priced on against a land lab on this map, and what buys anti-air past its target.

## What buys the anti-air (Mac s1, seat t0, minutes 8-22)

t0 is the eco seat: its bot lab drops every army unit (`:ecoseat`, army target 198-405) and orders only armjeth
(`armjeth=128.40(... G20 ...)`), 12,750 metal by minute 20. Mobile anti-air is bought on its own gap, outside the
army target, and that gap is raised to what is held plus the ground shortfall where their air is hitting us
(`AASplit`, `AatGroundShortM`), limited by this seat's share of their remembered air (`AnswerShare`). The other
seats leave the eco seat's income out of the team sum, so their shares already add to one; the eco seat still
takes a share of its own on top, sized by the biggest income on the team. Side-wide the fighting seats hold 3-5
times their anti-air role target (`r7=3125/1022`, `7585/2004`) against 4,000-8,000 of their air.

Open policy: whether the eco seat answers their air with mobile anti-air at all, or only with static.

## e1fb694a on the Mac (Glacial Gap 8v8 x2 to m30, against the pair before it)

Clean. The economy seat's lab no longer makes only basic anti-air: its mobile anti-air by m20 fell (14.75k -> 2.6k,
10.5k -> 7.1k) and the lab built army and constructors instead (non-AA mobile at m30 17.6k -> 36.4k, 11.7k -> 51.5k).
By m30 its anti-air is back near the old level as advanced units, so the contract row barely moves (17.7k/10.2k ->
15.1k/15.3k against an aim of 1,000): the count by m30 is not what changed. Side land army standing at m30: 4.4k and
3.2k before, 21.0k and 52.4k after; mobile anti-air built about level. Economy seats' losses to aircraft not worse
(m30 all metal: 1.97/1.62/1.00/0.12k before, 0.51/0.45/1.00/0.28k after). Frame time 0.54 -> 0.57 ms. Kept.
Left: why the seat still fields 15-20k of mobile anti-air by m30.
