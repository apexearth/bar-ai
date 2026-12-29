# Seats push at different times, and a winning team does not finish

Reported 12-29 (8v8, lanes on): one side of the front attacks while the other stands; a team that is winning should
go together for the finishing blow. A lone push is sometimes fine.

## Reading (code + the live 8v8 + three PC 4v4s)

Each seat decides alone (`UpdateLanePush`, SquadNet.inc:834-964): push when its own lane-bound army is 1.5x the
enemy in sight in its lane (off under 0.9x), vetoed when a neighbour lane is short. Nothing about a seat's push is
published; seats go together only when their comparisons cross at once. The script team push was removed 09-27 (it
armed eight seats at minute 4 on enemy in sight). With lanes off nothing coordinates at all.

Live 8v8, minutes by seats pushing (of 7): 0: 7.3, 1: 7.7, 2: 9.3, 3: 7.0, 4: 3.0, 5: 0.3, 6: 4.3, 7: 9.0. Before
minute 33 never more than four, usually one or two; 19 of 27 push starts had fewer than half the others pushing;
14 of 20 early pushes lasted under 2.5 minutes and went under 0.3 of the way. Lone pushers did not lose their army
(median +12% over the next 3 minutes): the lone pushes achieve nothing rather than throw armies away. 4v4s: 36-51%
of push time is one seat alone.

The second problem is larger. From minute 34.6 six or seven seats were pushing with 260k-690k of army against
82k-144k (believed ratio 2.2-3.4), and for 14 minutes no seat's attack metal passed 0.47 of the way to their start
line; retreat tasks sit at 0.3-0.5. Why is not logged: each squad still tests its own power against each enemy
group (`StockFindTarget`, StockFight.inl:388; `StockPressPos` :642) and falls back to our own front when every group
fails it; lane binding drops targets outside the lane; hurt units go home.

Missing cost: their army can cross lanes and ours cannot, so the fight a push starts is the team's free army against
all of theirs; a seat weighing its lane alone goes in against more than it counted, and a team that outweighs them
is held lane by lane.

## Order of work

1. Instrument (log only): `apex: atk-pick` from the attack squad's target choice: groups refused for power, enemies
   refused for lane, the largest refused, whether the team is pushing. Nothing else can say why 600k stopped.
2. The push comparison on team totals (published per seat: push army, against, go; team sum against the larger of
   the seats' sum and the believed enemy army `FoeArmyM`), one go for the team. Replay on logged values: one team
   push from minute 37 in the 8v8; in the 4v4s the team almost never reaches 1.5x the believed enemy, so it would
   stop pushing: the 1.5/0.9 margins need a derivation or a ruling before this ships.
3. If the instrument shows the squad's own power test turning squads back, the same missing value applies there: the
   power side is the pushing team's, not one squad's.
Contract check drafted: share of a seat's push time with under half the team pushing (0.21 live, 0.21-0.29 4v4).

## The stall, read from the code (12-29, second report: the army goes up to a point and rarely further)

An attack squad with no target in sight asks `StockPressPos` (StockFight.inl:636) for a remembered enemy group; it
drops groups outside its lane and every group whose influence is at or above this one squad's power, and with none
left the squad walks to our own front (`StockFallbackFrontPos`). `apex: atk-press` fired 12 times in the whole 8v8.
So a squad advances only while it sees something in its lane it outweighs alone; their base, which outweighs any one
squad, sends it back to the front however large the team's army is. The `atk-pick` instrument (written, not built)
counts this; the change it points to is the power side of that test being the army pushing with the squad.

`atk-pick` on its first 8v8 (vs BARb hard, 40 min): 174 samples, every one with a target; groups refused for power
6 in total; enemies outside the lane refused in 173 of 174 samples (39k refusals summed); `atk-press` never ran. So
in this game squads were not sent back for lack of a target they outweigh; the reading of the stall above is not
confirmed here. This game is not the reported case (a side at 3x their army): the log needs a game we are winning,
and the sample is taken only when the target search runs, so a squad standing at the front between searches is not
seen. Next: log the squad's state and depth with the push state every 20 s whether or not a search ran.

## Where the attack metal stood (the watched 8v8, `army-jobs` and `lane-push` of all eight seats, 12-29)

Team metal by job, 5-minute means: minutes 35-40 attack 246k, heavy-unit guard at home 72k, artillery 73k, on retreat
47k; 45-50 attack 571k / guard 132k / retreat 86k; 55-60 attack 709k / guard 188k / artillery 132k / retreat 240k.
The guard held 11-16% of the army at home from minute 30 to 60 with every seat's push on.

Per seat from minute 35 (push on in every sample of seven seats): the attack squads' centre stood at or behind the
lane post (x 4,720) in most 5-minute means (3,200-5,400; past 6,000 in three of forty), with 10-88% of their metal
standing at the post itself. So the squads with the push on walk to the post and wait there.

`apex: atk-state` (every 20 s per attack squad: units, metal, power, position, state, target, where it is sent)
is in to read why. First 4v4 (PC, 26 min): 63 samples, 33 roaming with no target, 14 roaming with one, 6 engaged,
10 regrouping. Needs a long 8v8 in which we lead.

Limit, not being worked: lanes, push state and every team value live in one host's process; AIs of another host and
human teammates are not counted, so each host's AIs divide the whole front among themselves.

`atk-state` on a 60-minute 8v8 (PC, lost, share 0.44): 582 samples; in the 201 with no target the press search
(`StockPressPos`) had never run for that squad (`groups=-1`), and `atk-press` logged nothing all game. So a squad with
no target leaves the update before the press search. `exit=` on `atk-state` now names where (leash, regroup, engage,
query, notarget, path). One 4v4 since (lost early, 9 samples) says nothing; needs a game with standing attack squads.
