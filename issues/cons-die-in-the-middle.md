# Constructors die in the middle when their army crosses it

Reported 12-18 (his watch): constructors walk toward enemy ground for extractors and many are lost
before one gets through; his suggestions were a full army escort, or waiting until the army has
cleared the way.

## What is measured

- Contract `constructor metal the enemy killed on their half by minute 20`: 661 and 280 metal
  before b97dc574 (BARb 0-72); 110 after, over 8 games on four maps.
- Comet Catcher did not move. Constructors killed from minute 8 to 20 per game: 13-20 before,
  6-26 after. In one Armada game (12-18, cc-2) 26 died; 3 were on their half. The rest died
  around the middle between minutes 14 and 21, to the army BARb walks across it at that time
  (Bulldogs, Flashes, Janus, then Marauders, Thors). They were working the middle extractors
  when it arrived.
- Comet income at minute 20 fell from 184-229 to 109-139 over the same change, with extractor
  starts and extractor losses unchanged; cause not found.

- 4v4 vs BARb hard, Supreme Isthmus v2.1 (12-19, 7 games, beta build and later): 5-26
  constructors lost per seat by minute 20, 7-9k metal a game against BARb's 0.3k; 50-63 of our
  extractors killed against their 8-11. `apex: con-dead` (one 20-minute game, 24 deaths): every
  one was retreating, none still on a planner job; 20 had last been sent to an extractor; most
  died on our own half (forward fraction 0.0-0.36), many within 500 elmos of the site 1-2 minutes
  after arriving. Their raiders (Grunts, Rascals, Garpikes, Levelers) roam our half; ours sit in
  RAID pools that run into their walled ground (13k of their static guns by minute 20 against
  our 5.4k), losing 6-11k of cheap units against their 2.5-6k.
- The learned job risk predicts ~3% of jobs losing their builder; 4-12% did. Scaling it by
  this game's deaths on its own jobs counted 0-1 deaths: the losses are not on the jobs it prices.

## What is not built

- Nothing tells our army about ground our constructors want but cannot safely reach, so no
  squad goes to clear it (army control is stock BARb; `apex_squads` is off).
- A constructor already working in the middle is not priced against an army walking toward it;
  the road price is read when the job is chosen.

## Next

- Price the job's stay, not only the walk: the chance their army reaches the site before the
  build finishes, from what is seen moving and its speed.
- Ask the army for the ground: the extractor worth our constructors cannot claim, offered to the
  army as a target worth that income.
