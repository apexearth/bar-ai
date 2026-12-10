# Evasive sub-moves under the army's orders

His ask of 12-03. A unit carrying a larger order (from the army model or the rules) should make small
moves relative to where it stands or where it is going when it is being shot at or a dangerous enemy
arrives: a packed group spreads when a big splash weapon is about to hit it, a unit steps out of the
path of a slow heavy shot, units back out of a Janus-type burst. He sees it as a question asked at
the moment (a shot is inbound, or an enemy just appeared near this unit: is there a small evasive
move worth making), not necessarily something trained.

State on 12-03: a unit held by the army model has no such behaviour at all. The rules army's fight
control (rows at weapon range, siege ring, D-gun keep-out, pull back when hurt) is switched off for
held units by the one-owner gate. The model's in-contact trade against v0.5.23 was 0.40 vs 2.53 in
Battle Blitz while its target choice on player states matched players.

Design constraints:
- one owner per order: the sub-move is an offset on the standing order, issued by the same layer that
  applies the model's order, and the unit returns to the order when the danger passes; it never
  replaces the destination (the bombers-called-home fault must not come back);
- inputs a player could see: enemy units in sight and their weapons (splash radius, shell speed,
  reload, range) from the unit definitions at runtime, no unit names; whether the AI interface can
  see shots in flight is to be checked, and the design must work without it;
- worth it or not is priced: damage avoided against firing time and position lost; no fixed
  distances or timers;
- cost: asked only for units with a dangerous enemy in reach, spread across frames.

Checked 12-03 in the 2026.09.03 engine source: a skirmish AI cannot see projectiles in flight. It gets
enemy units in sight (position, velocity), their weapon definitions (range, splash radius, shell speed,
reload), and damage events after the hit (attacker, weapon, direction). So evasion is anticipation:
spacing against the splash radius of shooters in range, leaving a slow shooter's reach before it
reloads, and reacting to the first hit; not a last-moment dodge of a shell. Forwarding projectiles
from Lua would be synced-side work, which the multiplayer target rules out.

Measure first, on games already played: spacing of held units against the splash radius of enemies
in range, damage taken per splash shot, share of damaged units that leave a fight, D-gun deaths,
range kept against shorter-ranged enemies; the same for rules-army units and for players.
