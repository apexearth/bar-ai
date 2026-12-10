# A hosted game's army model cannot be read without its replay

His 8v8 on 4M (12-03, Carrot Mountains, ended 23:33): a group of gantry units stood in one spot late in the game.
The bot logs could say only that the model held them (232 of 238 gantry-unit deaths in the bridge's player task;
superguard held nothing) and that one seat's group sat on a queued move it did not execute (unstick nudges). Why it
stood could not be told: the logs carry no positions of living units and no per-force decisions, and the helper's
serve.log holds per-minute counts only and is overwritten by the next game. The replay is being recorded on the Mac.

Wanted in the build after v0.5.24:

- bot log, per minute per seat: held count and metal by tier (tier from the build tree, once at init); not-held by
  reason (focus, air rules, released, unfinished); for the top tier, centroid, count, metal and distance moved since
  the last minute (one loop over held units, ~20 us a minute);
- helper serve.log, per minute, a line per force of 2,000+ metal or with a top-tier member: members, metal by tier,
  centroid, the head's draw (act/keep, the stand class), the forcing rule that overrode it if any (force-idle,
  rally-join, cluster-fight: server.cpp's why string), target cell and distance, in contact, minutes since it last
  moved 300 elmos (aggregated at decision time, a few us a decision; ~2-4 KB a minute a seat, 1-2 MB a game of 8);
- serve.log rotated to serve.prev.log at launch, as apex-tN.log is.

Also fixed in Unstable, not in the release: the act trace on deaths recorded the order's timeout, not its frame,
for move, fight and attack orders (every entry read 71582788), in CCircuitUnit::CmdMoveTo/CmdFightTo/attack.
