namespace Market {

// A BUILDER REPAIRS (11-28, Battle Blitz online: no nano turret there, Butlers by the dozen, and nothing damaged was
// ever mended; only the rez bots repaired). The metal a repair puts back is priced as the lab guard's stint is: a
// one-off over the payback horizon, against the walk there and the time the repair takes at this hand's build power.
// The target is the rez bot's pick (the most metal healed per second of getting there, nothing fleeing or outrunning
// us); asked at most once every 5 s a builder, and not at all by a commander.
// A game can make a unit unrepairable (Blitz: 48 combat units) and the engine does not tell an AI which. Learned:
// a builder still on its repair job, in reach of the target, whose health has not moved at all since the job began,
// is a strike against that unit type; two strikes and the type is left alone for the game.
array<int> gRepNext(32001, 0);
array<int> gRepTgtId(32001, -1);     // by builder id: the unit it was sent to repair
array<float> gRepTgtHp(32001, 0.f);  // ...its health then
array<int> gRepTgtAt(32001, 0);      // ...and when
array<int> gRepInAt(32001, -1);     // ...and when it was first seen in reach of it
array<int> gRepHands;               // builders holding a repair order, for the crowd on one target
array<int> gRepStrike;               // by def
int gRepBids = 0, gRepWins = 0, gRepLogAt = 0, gRepDead = 0;

bool RepairDead(int d)
{
	return (d >= 0) && (d < int(gRepStrike.length())) && (gRepStrike[d] >= 2);
}

void RepairNote(CCircuitUnit@ unit, CCircuitUnit@ target)
{
	const int id = int(unit.id);
	if ((id < 0) || (id >= int(gRepTgtId.length())) || (target is null))
		return;
	gRepTgtId[id] = int(target.id);
	gRepTgtHp[id] = target.GetHealthPercent();
	gRepTgtAt[id] = ai.frame;
	gRepInAt[id] = -1;
	if (gRepHands.find(id) < 0)
		gRepHands.insertLast(id);
}

Want@ ProposeRepair(CCircuitUnit@ unit)
{
	Want w;
	w.kind = WK_REPAIR;
	if ((unit is null) || (unit.circuitDef is null) || unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask))
		return w;
	const int id = int(unit.id);
	if ((id < 0) || (id >= int(gRepNext.length())) || (ai.frame < gRepNext[id]))
		return w;
	gRepNext[id] = ai.frame + 5 * SECOND;
	const int uid = int(unit.circuitDef.id);
	const float bp = Catalog::gBuildPower[uid];
	if (bp <= 0.f)
		return w;
	const AIFloat3 here = unit.GetPos(ai.frame);
	array<CCircuitUnit@>@ hurt = ai.GetOwnDamagedNear(here, Builder::WRECK_SEARCH);
	if ((hurt is null) || (hurt.length() == 0))
		return w;
	if (gRepStrike.length() == 0)
		gRepStrike.resize(uint(Catalog::gDefCount + 1));
	// the job this builder was given last: did it do anything?
	if ((gRepTgtId[id] >= 0) && (ai.frame - gRepTgtAt[id] >= 5 * SECOND)) {
		IUnitTask@ held = unit.task;
		bool keep = false;
		const bool onIt = (held !is null) && (held.GetType() == Task::Type::BUILDER)
				&& (held.GetBuildType() == Task::BuildType::REPAIR);
		for (uint i = 0; onIt && (i < hurt.length()); ++i) {
			CCircuitUnit@ h = hurt[i];
			if ((h is null) || (h.circuitDef is null) || (int(h.id) != gRepTgtId[id]))
				continue;
			if (here.distance2D(h.GetPos(ai.frame)) > Catalog::gBuildDist[uid] + 64.f) {
				keep = (ai.frame - gRepTgtAt[id] < 60 * SECOND);   // still walking to it
				break;
			}
			if (gRepInAt[id] < 0) {
				gRepInAt[id] = ai.frame;                 // in reach now: the watch starts from this health
				gRepTgtHp[id] = h.GetHealthPercent();
				keep = true;
				break;
			}
			if (ai.frame - gRepInAt[id] < 8 * SECOND) {
				keep = true;
				break;
			}
			const float dh = h.GetHealthPercent() - gRepTgtHp[id];
			const int hd = int(h.circuitDef.id);
			if ((dh > -0.0005f) && (dh < 0.0005f) && (hd < int(gRepStrike.length()))) {
				if (++gRepStrike[hd] == 2) {
					++gRepDead;
					AiLog("apex: repair-dead t=" + ai.teamId + " " + h.circuitDef.GetName()
						+ " cannot be repaired here; types left alone=" + gRepDead);
				}
			}
			break;
		}
		if (keep)
			return w;
		gRepTgtId[id] = -1;
	}
	array<CCircuitUnit@> can;
	for (uint i = 0; i < hurt.length(); ++i) {
		if ((hurt[i] !is null) && (hurt[i].circuitDef !is null) && !RepairDead(int(hurt[i].circuitDef.id)))
			can.insertLast(hurt[i]);
	}
	if (can.length() == 0)
		return w;
	float rate;
	bool moving;
	float dist;
	CCircuitUnit@ best = Builder::PickHeal(unit, can, false, Builder::WRECK_SEARCH, rate, moving, dist);
	if ((best is null) || (best.circuitDef is null))
		return w;
	const AIFloat3 at = best.GetPos(ai.frame);
	if (Builder::RezThreat(unit, at) > Builder::CON_THREAT_VETO)
		return w;
	const int td = int(best.circuitDef.id);
	const float healM = Builder::HealValueM(best);
	const float bt = Catalog::gBuildTime[td];
	if ((healM <= 0.f) || (bt <= 0.f))
		return w;
	float H = ai.GetTunable("apex_payback_h", TUNE_PAYBACK_H);
	if (H < 1.f)
		H = 900.f;
	const float speed = Catalog::gSpeed[uid];
	const float gap = dist - Catalog::gBuildDist[uid];
	const float walkSec = (gap > 0.f) ? ((speed > 1.f) ? (gap / speed) : 60.f) : 0.f;
	const float repairSec = (1.f - best.GetHealthPercent()) * bt / bp;
	// the hands already sent to it share what is left to mend
	int crowd = 0;
	for (uint i = 0; i < gRepHands.length(); ++i) {
		const int o = gRepHands[i];
		if ((o != id) && (gRepTgtId[o] == int(best.id)) && (ai.frame - gRepTgtAt[o] < 60 * SECOND))
			++crowd;
	}
	w.gain = healM / H / float(1 + crowd);
	w.mCost = 1.f;
	w.tCost = (walkSec + repairSec) * WageOf(unit);
	w.value = w.gain / (w.mCost + w.tCost);
	w.pos = at;
	@w.target = best;
	++gRepBids;
	if (ai.frame >= gRepLogAt) {
		gRepLogAt = ai.frame + 30 * SECOND;
		AiLog("apex: repair-want t=" + ai.teamId + " " + unit.circuitDef.GetName() + " -> " + best.circuitDef.GetName()
			+ " heal=" + int(healM) + " walk=" + int(walkSec) + "s work=" + int(repairSec) + "s v=" + NnF(w.value * 1000.f, 2)
			+ " bids=" + gRepBids + " wins=" + gRepWins + " dead=" + gRepDead);
	}
	return w;
}

}  // namespace Market
