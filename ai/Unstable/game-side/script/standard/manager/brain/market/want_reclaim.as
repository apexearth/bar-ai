namespace Market {

// How far from a blocked lattice slot one of our own structures counts as the
// thing standing in it. A footprint's reach, not a search radius: further away
// and it is not what refused the slot.
const float BLOCKER_REACH = 160.f;

// Obsolete generators price their own metal back into the market: when the
// E economy is structurally in surplus (removing the candidate keeps it so)
// and the bank has room for the burst, a weak generator's banked metal
// beats its trickle. Weakest first (lowest makeE per metal).
// WHAT RETIRING ONE OF OUR OWN STRUCTURES IS WORTH -- one price, so a solar,
// a dominated turret and a superseded lab compare on the same scale. The metal
// back plus the defended ground it stops renting, minus the output it still
// makes. Ground is SpaceRentM, the same rent every eco placement already pays,
// so a building inside our own cover has to earn its cells.
// Do we own a dedicated reclaimer at all? Cached per frame -- the hand
// multiplier below is asked once per reclaim proposer per election.
bool gOwnRez = false;
int gOwnRezAt = -1;

bool OwnAnyRezzer()
{
	if (gOwnRezAt == ai.frame)
		return gOwnRez;
	gOwnRezAt = ai.frame;
	gOwnRez = false;
	for (uint d = 1; d < gOwnCount.length(); ++d) {
		if ((gOwnCount[d] > 0) && Catalog::gRezzer[int(d)]
			&& Catalog::gMobile[int(d)])
		{
			gOwnRez = true;
			break;
		}
	}
	return gOwnRez;
}

// IN-FLIGHT RETIREMENTS, so reclaim runs in PARALLEL (apexearth: "We can do
// more than 1 at a time"). Without this every electing hand converged on the
// one argmax victim while its neighbours stood. A victim another worker has
// claimed is skipped, so the second con takes the next-best; a worker's own
// claim is not a skip, which keeps its re-elections stable. Claims expire on
// a walk-plus-eat clock so a dead worker frees its victim.
array<Id> gReclaimTgt;
array<Id> gReclaimBy;
array<int> gReclaimUntil;
// The victim's handle and its ground, for the nano pile-on below. The pos is
// stored at claim time so nothing ever calls GetPos on a stored handle:
// reading a deferred-dead unit is an access violation.
array<CCircuitUnit@> gReclaimHand;
array<AIFloat3> gReclaimPos;

bool ReclaimClaimed(Id tgt, Id worker)
{
	for (uint i = 0; i < gReclaimTgt.length(); ) {
		if (ai.frame >= gReclaimUntil[i]) {
			gReclaimTgt.removeAt(i);
			gReclaimBy.removeAt(i);
			gReclaimUntil.removeAt(i);
			gReclaimHand.removeAt(i);
			gReclaimPos.removeAt(i);
			continue;
		}
		if ((gReclaimTgt[i] == tgt) && (gReclaimBy[i] != worker))
			return true;
		++i;
	}
	return false;
}

void NoteReclaimClaim(Id tgt, Id worker, int untilFrame,
		CCircuitUnit@ hand = null, const AIFloat3& in at = AIFloat3(-1.f, 0.f, -1.f))
{
	for (uint i = 0; i < gReclaimTgt.length(); ++i) {
		if (gReclaimTgt[i] == tgt) {
			gReclaimBy[i] = worker;
			gReclaimUntil[i] = untilFrame;
			@gReclaimHand[i] = hand;
			gReclaimPos[i] = at;
			return;
		}
	}
	gReclaimTgt.insertLast(tgt);
	gReclaimBy.insertLast(worker);
	gReclaimUntil.insertLast(untilFrame);
	gReclaimHand.insertLast(hand);
	gReclaimPos.insertLast(at);
}

// Converter capacity already condemned: claimed and not yet eaten.
float gClaimedConvE = 0.f;
int gClaimedConvAt = -1;
float ClaimedConvE()
{
	if (gClaimedConvAt == ai.frame)
		return gClaimedConvE;
	gClaimedConvAt = ai.frame;
	gClaimedConvE = 0.f;
	for (uint i = 0; i < gReclaimTgt.length(); ++i) {
		if (ai.frame >= gReclaimUntil[i])
			continue;
		CCircuitUnit@ v = ai.GetTeamUnit(gReclaimTgt[i]);
		if ((v is null) || (v.circuitDef is null))
			continue;
		gClaimedConvE += Catalog::gConvCapacity[int(v.circuitDef.id)];
	}
	return gClaimedConvE;
}

// THE REST OF AN APPROVED RECLAIM PASS. The pass prices every old generator and converter and kept only the best; the
// hand then came back for a full election per building (Baryon 8v8 12-29: 49 runs of 2-20 same-kind reclaims by one
// hand, a median 28 priced victims waiting each time). The others that beat the election's runner-up wait here and
// are re-priced one at a time when the hand returns.
array<Id> gRqcId; array<int> gRqcDef; array<float> gRqcV; array<float> gRqcLost; array<AIFloat3> gRqcPos;
int gRqcAt = -999999, gRqcAsk = -1;
void RqCandBegin(CCircuitUnit@ unit)
{
	gRqcId.resize(0); gRqcDef.resize(0); gRqcV.resize(0); gRqcLost.resize(0); gRqcPos.resize(0);
	gRqcAt = ai.frame;
	gRqcAsk = int(unit.circuitDef.id);
}
void RqCand(Id id, int d, const AIFloat3& in p, float v, float lostM)
{
	gRqcId.insertLast(id); gRqcDef.insertLast(d); gRqcPos.insertLast(p); gRqcV.insertLast(v); gRqcLost.insertLast(lostM);
}
final class RqBatch {
	Id worker; int until; float floorV; int took = 0; int stale = 0;
	array<Id> id; array<int> def; array<float> lost; array<AIFloat3> pos;
}
array<RqBatch@> gRq;
int gReclaimExecN = 0, gRqChained = 0, gRqStale = 0;
void RqDrop(Id worker)
{
	for (uint i = 0; i < gRq.length(); ++i)
		if (gRq[i].worker == worker) { gRq.removeAt(i); return; }
}
void RqForm(CCircuitUnit@ unit, Want@ w, float altShare)
{
	if ((unit is null) || (w is null) || (w.kind != WK_RECLAIM) || !w.retire || (w.target is null))
		return;
	RqDrop(unit.id);
	if ((gRqcAsk != int(unit.circuitDef.id)) || (ai.frame - gRqcAt >= MemoTtl()))
		return;
	float v0 = 0.f;
	for (uint i = 0; i < gRqcId.length(); ++i)
		if (gRqcId[i] == w.target.id) { v0 = gRqcV[i]; break; }
	if (v0 <= 0.f)
		return;
	RqBatch b;
	b.worker = unit.id;
	b.floorV = v0 * altShare;
	b.until = ai.frame + int((60.f + Catalog::gCostM[int(w.target.circuitDef.id)] / 90.f) * SECOND);
	for (uint i = 0; i < gRqcId.length(); ++i) {
		if ((gRqcId[i] == w.target.id) || (gRqcV[i] < b.floorV) || ReclaimClaimed(gRqcId[i], unit.id))
			continue;
		b.id.insertLast(gRqcId[i]); b.def.insertLast(gRqcDef[i]); b.lost.insertLast(gRqcLost[i]); b.pos.insertLast(gRqcPos[i]);
	}
	if (b.id.length() == 0)
		return;
	gRq.insertLast(b);
	AiLog(Factory::T() + "apex: reclaim-batch t=" + ai.teamId + " " + unit.circuitDef.GetName() + " #" + unit.id
		+ " first=" + w.def.GetName() + " queued=" + b.id.length() + " of=" + gRqcId.length()
		+ " floor=" + formatFloat(b.floorV * 1000.f, "", 0, 2) + " alt=" + formatFloat(altShare, "", 0, 2)
		+ " clockS=" + ((b.until - ai.frame) / SECOND));
}
IUnitTask@ RqNext(CCircuitUnit@ unit)
{
	RqBatch@ b = null;
	for (uint i = 0; i < gRq.length(); ++i)
		if (gRq[i].worker == unit.id) { @b = gRq[i]; break; }
	if (b is null)
		return null;
	IUnitTask@ t = null;
	if (ai.frame < b.until) {
		const AIFloat3 at = unit.GetPos(ai.frame);
		const float ePM = EPrice();
		const float wage = WageOf(unit);
		const float hzR = ai.GetTunable("apex_reclaim_amort", TUNE_RECLAIM_AMORT);
		const float hz = (hzR > 1.f) ? hzR : 300.f;
		while ((t is null) && (b.id.length() > 0)) {
			uint k = 0;
			float kd = at.distance2D(b.pos[0]);
			for (uint i = 1; i < b.id.length(); ++i) {
				const float dd = at.distance2D(b.pos[i]);
				if (dd < kd) { kd = dd; k = i; }
			}
			const Id vid = b.id[k];
			const int d = b.def[k];
			const float lostM = b.lost[k];
			const AIFloat3 vp = b.pos[k];
			b.id.removeAt(k); b.def.removeAt(k); b.lost.removeAt(k); b.pos.removeAt(k);
			CCircuitUnit@ v = ai.GetTeamUnit(vid);
			if ((v is null) || (v.circuitDef is null) || (int(v.circuitDef.id) != d) || ReclaimClaimed(vid, unit.id))
				continue;
			const bool still = !PnBuysDef(d) && ((Catalog::gMakeE[d] > 0.f) ? GenDwarfedByStanding(d) : ConvObsoleteOnArrival(d));
			const float reach = still ? ReachVictimMul(unit, vp, d) : 0.f;
			const float val = (reach > 0.f) ? RetireValue(unit, v, d, ePM, wage, hz, lostM) * reach : 0.f;
			// the price moved since the pass (the first victim is gone): the rest are a fresh election's to judge
			if (val < b.floorV) { ++b.stale; ++gRqStale; b.id.resize(0); b.def.resize(0); b.lost.resize(0); b.pos.resize(0); break; }
			Want w;
			w.kind = WK_RECLAIM;
			@w.def = Catalog::Def(d);
			w.pos = vp;
			w.spotId = int(vid);
			w.gain = RetireGain(v, d, ePM, hz, lostM) * ReclaimHandMul(unit);
			w.mCost = 1.f;
			w.tCost = (WalkSecTo(unit, vp) + Catalog::gCostM[d] / 90.f) * wage;
			w.value = val * ReclaimHandMul(unit);
			@w.target = v;
			w.retire = true;
			@t = ExecuteWant(unit, w);
			if (t is null)
				continue;
			++b.took; ++gRqChained;
			MemoEvictKind(WK_RECLAIM);
			NoteJob(t, w);
			if (DecideLogOn())
				AiLog("apex: exec t=" + ai.teamId + " " + unit.circuitDef.GetName() + " #" + unit.id
					+ " reclaim:" + w.def.GetName() + " pick=0 at=" + int(vp.x) + "," + int(vp.z)
					+ " chain=1 left=" + b.id.length() + " v=" + formatFloat(val * 1000.f, "", 0, 2));
		}
	}
	if (t is null) {
		AiLog(Factory::T() + "apex: reclaim-batch-end t=" + ai.teamId + " #" + unit.id + " took=" + b.took
			+ " stale=" + b.stale + " left=" + b.id.length() + " why=" + ((ai.frame >= b.until) ? "clock" : ((b.stale > 0) ? "moved" : "empty")));
		RqDrop(unit.id);
	}
	return t;
}

bool BuiltYoung(CCircuitUnit@ tgt)
{
	const int born = BuiltFrameOf(tgt);
	const float win = ai.GetTunable("apex_replant_window_s", TUNE_REPLANT_WINDOW_S);
	return (born > 0) && (float(ai.frame - born) < win * float(SECOND));
}

// TURRETS PILE ONTO THE RECLAIM (apexearth: "We have a lot of constructor
// units & turrets which could be doing this"; 2026-08-28 night: "those guys
// are great for reclaiming old buildings"). An idle nano in range of a
// claimed victim is handed the same target with CmdReclaimUnit -- raw on
// purpose: nanos are factory-manager units and cannot take builder tasks.
// The victim already sits in the reclaim registry through the constructor's
// own task, so nothing repairs it back; queue==0 keeps working assisters on
// their build.
array<int> gNanoDefs;
bool gNanoDefsSet = false;
int gNanoAssistNext = 0;
// A turret handed a reclaim stands IDLE when it is done: its patrol was the
// one command in its queue and the reclaim replaced it. Every turret sent is
// remembered and put back on patrol once its queue is empty.
array<CCircuitUnit@> gNanoSent;
const int NANO_SEND_MAX = 64;   // one pass's orders; the rest go next pass
const uint OBS_PASS_MAX = 16;   // dwarfed converters one 15 s pass hands to the turrets
// The census drops a dead turret here before its handle is read again.
void NanoSentDrop(CCircuitUnit@ u)
{
	for (uint i = 0; i < gNanoUpUnit.length(); ++i) {
		if (gNanoUpUnit[i] is u) {
			gNanoUpUnit.removeAt(i);
			gNanoUpFrame.removeAt(i);
			break;
		}
	}
	for (uint i = 0; i < gNanoSent.length(); ++i) {
		if (gNanoSent[i] is u) {
			gNanoSent.removeAt(i);
			return;
		}
	}
}

// A patrolling turret (one command) is fair game -- the patrol is what every
// turret carries; a longer queue is real work.
int NanoSendReclaim(CCircuitUnit@ v, const AIFloat3& in vp, float reach, int room)
{
	int sent = 0;
	for (uint n = 0; (n < gNanoDefs.length()) && (sent < room); ++n) {
		array<CCircuitUnit@>@ ns = ai.GetOwnUnitsOfDef(Catalog::Def(gNanoDefs[n]), vp, reach);
		if (ns is null)
			continue;
		for (uint k = 0; (k < ns.length()) && (sent < room); ++k) {
			if ((ns[k] is null) || (ns[k] is v) || (ns[k].CmdQueueSize() > 1))
				continue;
			bool tracked = false;
			for (uint t = 0; (t < gNanoSent.length()) && !tracked; ++t)
				tracked = (gNanoSent[t] is ns[k]);
			if (tracked)
				continue;
			ns[k].CmdReclaimUnit(v);
			gNanoSent.insertLast(ns[k]);
			++sent;
		}
	}
	return sent;
}

void NanoReclaimAssist()
{
	if (ai.frame < gNanoAssistNext)
		return;
	gNanoAssistNext = ai.frame + 15 * SECOND;
	for (uint i = 0; i < gNanoSent.length(); ) {
		CCircuitUnit@ nu = gNanoSent[i];
		if ((nu !is null) && (nu.CmdQueueSize() > 0)) {
			++i;
			continue;
		}
		if (nu !is null) {
			AIFloat3 pp = nu.GetPos(ai.frame);
			pp.x += 48.f;
			pp.z += 48.f;
			nu.CmdPatrolTo(pp);
		}
		gNanoSent.removeAt(i);
	}
	if (!gNanoDefsSet) {
		gNanoDefsSet = true;
		for (int d = 1; d <= Catalog::gDefCount; ++d) {
			if (Catalog::gMobile[d] || (Catalog::gBuildPower[d] <= 0.f)
				|| (Catalog::gCostM[d] <= 1.f)
				|| (Catalog::gBuildsList[d].length() > 0))
				continue;
			gNanoDefs.insertLast(d);
		}
	}
	if (gNanoDefs.length() == 0)
		return;
	const float reach = NanoRange();
	// EVERY turret in reach, not six: the others are on patrol, and patrol
	// REPAIRS a damaged own unit -- so a plant eaten by six turrets and
	// healed by forty stood through five minutes of reclaim orders.
	int sent = 0;
	for (uint i = 0; (i < gReclaimTgt.length()) && (sent < NANO_SEND_MAX); ++i) {
		if (ai.frame >= gReclaimUntil[i])
			continue;
		CCircuitUnit@ v = gReclaimHand[i];
		if ((v is null) || GantryKept(v))
			continue;
		const AIFloat3 vp = gReclaimPos[i];
		if (!OnMap(vp))
			continue;
		ai.MarkReclaim(v, gReclaimUntil[i] - ai.frame);
		sent += NanoSendReclaim(v, vp, reach, NANO_SEND_MAX - sent);
	}
	// A WALL PENNING A UNIT needs no mobile builder to elect it first: the
	// turrets around it ARE usually the pen. One reclaimer against patrolling
	// turrets healing it took 2.6 min to eat a nano off a Juggernaut (his 10-10).
	int penSent = 0;
	for (uint i = 0; (i < Military::gPenVictim.length()) && (sent < NANO_SEND_MAX); ++i) {
		if (Military::gPenWall[i] == 0)
			continue;
		CCircuitUnit@ v = ai.GetTeamUnit(Military::gPenWall[i]);
		if ((v is null) || (v.circuitDef is null) || GantryKept(v))
			continue;
		const AIFloat3 vp = v.GetPos(ai.frame);
		if (!OnMap(vp))
			continue;
		ai.MarkReclaim(v, 30 * SECOND);
		const int k = NanoSendReclaim(v, vp, reach, NANO_SEND_MAX - sent);
		sent += k;
		penSent += k;
	}
	// OBSOLETE CONVERTERS NEED NO MOBILE BUILDER EITHER (his 10-29: "500 metal per second, yet we still had a lot of
	// basic converters ... we probably only dedicate like one guy to do it"): idle turrets in reach eat every dwarfed
	// converter whose load idle converter capacity carries, wherever freeing its ground is priced above nothing. In
	// his rich games 52 of 54 such converters were out of a walker's reach inside the nano block, with ~100 turrets
	// around them.
	// A PLOT IS CLEARED BY EVERY TURRET IN REACH AT ONCE (his 10-29: "mass reclaim so it can get space"): an important
	// building with no room waits on this ground, so the turrets leave their assists for it (TurretsReclaim takes the
	// working ones too, split over what still stands), and the constructors take PlotVictim on top.
	int plotSent = 0;
	{
		array<CCircuitUnit@> po;
		PlotOccupants(po);
		for (uint i = 0; i < po.length(); ++i)
			plotSent += ai.TurretsReclaim(po[i], int((30.f + Catalog::gBuildTime[int(po[i].circuitDef.id)] / 200.f)
					* float(SECOND)), int(po.length()));
	}
	int obsSent = 0, obsTgt = 0, obsNano = 0;
	if (sent < NANO_SEND_MAX) {
		float idle = ConvCapE() - ConvUseE() - ClaimedConvE();
		const float ePM = EPrice();
		const float hzR = ai.GetTunable("apex_reclaim_amort", TUNE_RECLAIM_AMORT);
		const float hz = (hzR > 1.f) ? hzR : 300.f;
		// EVERY TURRET IN REACH, NOT ONLY THE IDLE ONES (rich13: "priced and still standing" on nearly every seat -- a rich
		// base's turrets are all on an assist): the dwarfed converters this pass may take, then TurretsReclaim splits the
		// turrets around each over all of them, working ones included.
		array<CCircuitUnit@> obs;
		for (uint i = 0; (i < gOwnConv.length()) && (obs.length() < OBS_PASS_MAX); ++i) {
			CCircuitUnit@ cv = gOwnConv[i];
			if ((cv is null) || (cv.circuitDef is null) || ReclaimClaimed(cv.id, cv.id))
				continue;
			const int d = int(cv.circuitDef.id);
			const float capD = Catalog::gConvCapacity[d];
			if ((capD <= 0.f) || !ConvObsoleteOnArrival(d))
				continue;
			// still converting (rich14: every converter busy on a huge surplus, so 20-40 dwarfed basics waited on idle
			// capacity until minute 25): its output is lost until a denser one stands, priced as the market prices it
			float lostM = 0.f;
			if (capD > idle) {
				float swapS = DenserHandsSecs(d, ClaimedConvE() + capD);
				if (swapS < 0.f)
					continue;
				// ...and with no denser converter standing or ordered to take the load, nothing follows the swap: the
				// output is lost over the whole horizon (12-16 BARb watch: four basics eaten by our turrets at minutes
				// 20-25 with energy full and no advanced converter ever ordered)
				if (DenserConvCapE(d) < ConvUseE() + capD)
					swapS = hz;
				lostM = (capD - ((idle > 0.f) ? idle : 0.f)) * Catalog::gConvRatio[d] * swapS;
			}
			if (RetireGain(cv, d, ePM, hz, lostM) <= 0.f)
				continue;
			idle -= capD;
			obs.insertLast(cv);
		}
		// ...AND OBSOLETE GENERATORS: one walking hand at a time left 45 of 105 winds standing at minute 19 inside the
		// turret block, every one priced to go, with the turrets beside them idle (Isthmus 12-27)
		for (uint i = 0; (i < gOwnGen.length()) && (obs.length() < OBS_PASS_MAX); ++i) {
			CCircuitUnit@ g = gOwnGen[i];
			if ((g is null) || (g.circuitDef is null) || ReclaimClaimed(g.id, g.id))
				continue;
			const int d = int(g.circuitDef.id);
			if (PnBuysDef(d) || BuiltYoung(g) || !GenDwarfedByStanding(d) || (RetireGain(g, d, ePM, hz) <= 0.f))
				continue;
			obs.insertLast(g);
		}
		// ...AND BASIC TURRETS PAST WHAT THE INCOME CAN FEED. Asked instead whether the denser ones carry every turret with
		// a job in reach, it never fired: in a packed base that is all of them, 250 basic and 115 advanced on one seat
		LatheFedFill();
		const float standBP = gLfStand, fedBP = gLfFed;
		float goneBP = 0.f;   // this pass's own victims carry nothing
		for (uint i = 0; (gUkPrice > 0.f) && (i < gOwnNano.length()) && (obs.length() < OBS_PASS_MAX); ++i) {
			CCircuitUnit@ nt = gOwnNano[i];
			if ((nt is null) || (nt.circuitDef is null) || ReclaimClaimed(nt.id, nt.id) || InLiftJob(nt))
				continue;
			const int d = int(nt.circuitDef.id);
			// (not PnBuysDef: the plan starts one more somewhere every few minutes, and none was ever retired)
			if (BuiltYoung(nt) || !LatheObsoleteOnArrival(d)
				|| (standBP - goneBP - Catalog::gBuildPower[d] < fedBP) || (RetireGain(nt, d, ePM, hz) <= 0.f))
				continue;
			obs.insertLast(nt);
			goneBP += Catalog::gBuildPower[d];
			++obsNano;
		}
		for (uint i = 0; i < obs.length(); ++i) {
			const int d = int(obs[i].circuitDef.id);
			const int k = ai.TurretsReclaim(obs[i], int((30.f + Catalog::gBuildTime[d] / 200.f) * float(SECOND)),
					int(obs.length()));
			if (k == 0)
				continue;
			obsSent += k;
			++obsTgt;
		}
	}
	if ((sent > 0) || (plotSent > 0) || (obsNano > 0))
		AiLog("apex: nano-assist reclaim x" + sent + " pen=" + penSent + " obsolete=" + obsTgt + "/" + obsSent + " nanos=" + obsNano + " t=" + ai.teamId + " plot=" + plotSent);
}

// TURRETS HELP THE MEX UPGRADE (his 10-19: "nano turrets still prefer helping make another T2 con or army unit
// than assisting a mex upgrade. the mex upgrade is the right choice"). A turret on patrol takes whatever the
// engine's patrol reaches first; a patrolling turret in reach of a rising upgrade frame is told to guard it, and
// goes back to patrol when the frame is finished or gone. TUNE_NANO_UPGRADE.
array<CCircuitUnit@> gNanoUpUnit;
array<Id> gNanoUpFrame;
int gNanoUpNext = 0;
int gNanoUpSentN = 0;
int gNanoUpLogAt = 0;
void NanoUpgradeAssist()
{
	if ((ai.frame < gNanoUpNext) || (ai.GetTunable("apex_nano_upgrade", TUNE_NANO_UPGRADE) <= 0.f))
		return;
	gNanoUpNext = ai.frame + 3 * SECOND;
	for (uint i = 0; i < gNanoUpUnit.length(); ) {
		CCircuitUnit@ nu = gNanoUpUnit[i];
		CCircuitUnit@ fr = ai.GetTeamUnit(gNanoUpFrame[i]);
		if ((fr !is null) && (fr.GetHealthPercent() < 1.f) && (nu !is null) && (nu.CmdQueueSize() > 0)) {
			++i;
			continue;
		}
		if (nu !is null) {
			AIFloat3 pp = nu.GetPos(ai.frame);
			pp.x += 48.f;
			pp.z += 48.f;
			nu.CmdPatrolTo(pp);
		}
		gNanoUpUnit.removeAt(i);
		gNanoUpFrame.removeAt(i);
	}
	if (gNanoDefs.length() == 0)
		return;
	const float reach = NanoRange();
	int sent = 0;
	for (uint j = 0; (j < gJobTask.length()) && (sent < NANO_SEND_MAX); ++j) {
		if ((j >= gJobKind.length()) || (gJobKind[j] != WK_MEXUP))
			continue;
		IUnitTask@ t = gJobTask[j];
		if ((t is null) || t.IsDead())
			continue;
		CCircuitUnit@ fr = t.target;
		if ((fr is null) || (fr.GetHealthPercent() >= 1.f))
			continue;
		const AIFloat3 fp = fr.GetPos(ai.frame);
		for (uint n = 0; (n < gNanoDefs.length()) && (sent < NANO_SEND_MAX); ++n) {
			array<CCircuitUnit@>@ ns = ai.GetOwnUnitsOfDef(Catalog::Def(gNanoDefs[n]), fp, reach);
			if (ns is null)
				continue;
			for (uint k = 0; (k < ns.length()) && (sent < NANO_SEND_MAX); ++k) {
				if ((ns[k] is null) || (ns[k].CmdQueueSize() > 1) || (gNanoUpUnit.findByRef(ns[k]) >= 0))
					continue;
				bool reclaiming = false;
				for (uint s = 0; (s < gNanoSent.length()) && !reclaiming; ++s)
					reclaiming = (gNanoSent[s] is ns[k]);
				if (reclaiming)
					continue;
				ns[k].CmdGuard(fr);
				gNanoUpUnit.insertLast(ns[k]);
				gNanoUpFrame.insertLast(fr.id);
				++sent;
			}
		}
	}
	gNanoUpSentN += sent;
	if ((sent > 0) && (ai.frame >= gNanoUpLogAt)) {
		gNanoUpLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: nano-upgrade t=" + ai.teamId + " sent=" + sent + " guarding="
			+ gNanoUpUnit.length() + " total=" + gNanoUpSentN);
	}
}

// WHOSE HANDS THESE ARE. apexearth 2026-08-27: "we aren't expanding enough...
// can we prefer reclaims through rezbots instead of our cons which should be
// expanding?" A PREFERENCE, not a rule about who is allowed to reclaim -- a
// constructor still takes the job when nothing better is on its list, which is
// the only reason tidying ever happens on a map with no rezbot on it.
//
// A dedicated reclaimer is one that builds NOTHING: cornecro and armrectr have
// empty build lists, so they have no expansion to be pulled off. The penalty
// side applies only while there is ground left to claim -- once gMexOpen is
// false the con is not being distracted from anything.
float ReclaimHandMul(CCircuitUnit@ unit)
{
	const float bias = ai.GetTunable("apex_reclaim_rez_bias", TUNE_RECLAIM_REZ_BIAS);
	if (bias <= 1.f)
		return 1.f;
	const int uid = int(unit.circuitDef.id);
	if (Catalog::gRezzer[uid] || (Catalog::gBuildsList[uid].length() == 0))
		return bias;
	if (!gMexOpen)
		return 1.f;
	// NOBODY IS DISPLACED BEFORE THEIR REPLACEMENT EXISTS -- the same law the
	// generator, lab and con retirements here already follow. Penalising the
	// constructor while we own no rezbot hands the work to nothing, and
	// obsolete solars and duplicate plants then stand untouched.
	if (!OwnAnyRezzer())
		return 1.f;
	// Only a hand that could be claiming ground instead pays the penalty.
	const array<int>@ mine = Catalog::BuildsOf(uid);
	for (uint i = 0; i < mine.length(); ++i) {
		if (Catalog::gExtractsM[mine[i]] > 0.f)
			return 1.f / bias;
	}
	return 1.f;
}

// lostM: metal the victim's output would have made before its replacement
// stands -- a one-shot, amortized like the refund.
// THE BUILD POWER THE INCOME CAN SPEND, against what stands: metal per build power is that of the thinnest line we run
// (a gantry's units take twice the lathe per metal a lab's do). A turret past it lathes nothing.
int gLfAt = -1;
float gLfStand = 0.f, gLfFed = 0.f;
void LatheFedFill()
{
	if (gLfAt == ai.frame)
		return;
	gLfAt = ai.frame;
	gLfStand = 0.f;
	for (uint i = 0; i < gOwnNanoBP.length(); ++i)
		gLfStand += gOwnNanoBP[i];
	float dens = 7.f / 80.f;
	for (uint i = 0; i < Factory::gFacUnits.length(); ++i) {
		CCircuitUnit@ f = Factory::gFacUnits[i];
		if ((f is null) || (f.circuitDef is null))
			continue;
		const float q = LineDensityOf(int(f.circuitDef.id));
		if ((q > 0.f) && (q < dens))
			dens = q;
	}
	gLfFed = Eco::MInc() / dens;
}

bool LatheUnfed(int d)
{
	LatheFedFill();
	return (LatheCellBP(d) > 0.f) && (gLfStand - Catalog::gBuildPower[d] >= gLfFed);
}

// The part of one more turret's build power the income can feed.
float LatheFedShare()
{
	LatheFedFill();
	return (gLfStand > gLfFed) ? gLfFed / gLfStand : 1.f;
}

float RetireGain(CCircuitUnit@ tgt, int d, float ePM, float hz, float lostM = 0.f)
{
	const int cells = (Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1;
	// ROOM IS WORTH SOMETHING ONLY WHEN IT IS SCARCE. SpaceRentM prices ground
	// by the turret cover standing over it, which is ~0 in a base with few
	// turrets -- so an obsolete wind farm paid nothing for the ground it was
	// squatting on and its trickle of energy always outweighed its refund.
	// PfCrowd is the measured fill of the base's own rim, and PfMetalPerCell
	// what a cell of it carries, so the freed ground is priced at what the base
	// actually puts on a cell, and the whole term vanishes on an empty map.
	// ROOM IS LOCAL (see PfCrowdAt): the base-wide fill falls toward zero as
	// the rim grows, in the very games he could see had no room.
	const AIFloat3 at = tgt.GetPos(ai.frame);
	// ...and the safest ground is scarce whatever the fill: the T1 eco that
	// went up first sits at the base centre, exactly where the advanced
	// fusion and converter are asked for (apexearth 2026-09-12: "all that T1
	// eco ends up sitting in the safest spot of our base -- the center --
	// which is where we'd much rather put AFUS and advanced converters").
	float crowd = PfCrowdAt(at, 400.f);
	const float core = BigEcoGroundAt(at, 700.f);
	if (core > crowd)
		crowd = core;
	const float room = crowd * PfMetalPerCell() * float(cells)
			* ai.GetTunable("apex_room_worth", TUNE_ROOM_WORTH);
	// THE GROUND YIELDS MORE UNDER ITS SUCCESSOR: what our best generator (or
	// converter) makes on these cells beyond what this one makes, realizable
	// to the extent the ground around it is already full -- on open ground
	// the successor simply goes next door and the upside is nothing.
	RefreshBestCells();
	float mine = 0.f, best = 0.f;
	float perUnit = ePM;
	if (Catalog::gMakeE[d] > 0.f) {
		mine = Catalog::gMakeE[d] / float(cells);
		best = gBestEcell;
	} else if (Catalog::gConvCapacity[d] > 0.f) {
		mine = Catalog::gConvCapacity[d] / float(cells);
		best = gBestMcell;
	} else if (LatheCellBP(d) > 0.f) {
		// A turret's output is build power, so the ground's yield is priced in
		// the metal-per-buildtime density every nano want already uses.
		RefreshBestLathe();
		mine = LatheCellBP(d);
		best = gBestLcell;
		perUnit = 7.f / 80.f;
	}
	const float upside = ((best > mine) ? (best - mine) : 0.f) * float(cells) * perUnit * crowd;
	// A DEF WE WOULD REFUSE TO BUILD KEEPS NO CREDIT FOR ITS TRICKLE
	// (apexearth 2026-09-13: "Our base ends up cluttered with buildings which
	// aren't worth the space they take up. Old energy, old converters, old
	// defenses. We need to clean up a lot faster"). Its output netted against
	// its refund held a solar at zero for the whole game once an advanced
	// fusion stood; the same per-cell dwarf test that refuses to build it
	// says its output is had cheaper on the same ground.
	// ...but not while the plan is buying the same def: its output is then bought again at the build's own time (12-16
	// 20-minute batch: 2.9 solars a game eaten beside a first advanced solar, 2.6 of them bought again within 5 minutes)
	const bool dwarfed = !PnBuysDef(d) && ((Catalog::gMakeE[d] > 0.f) ? GenDwarfedByStanding(d)
			: ((Catalog::gConvCapacity[d] > 0.f) ? ConvObsoleteOnArrival(d)
				: LatheObsoleteOnArrival(d)));
	// ...AND A GENERATOR'S ENERGY IS ENERGY WHATEVER DWARFS IT, at the spot price: what dwarfing changes is what the
	// ground could make instead, and that is the upside above. Credited only for the share we were short of, with the
	// refusal gone, the first solars were reclaimed at minute 4.7-8.4, 2-17 stood at minute 14 and minute 20 fell
	// from 567 to 480 metal a second (plansync26, 8 games)
	const float trickle = Catalog::gMakeE[d] * ePM
			+ (dwarfed ? 0.f : (Catalog::gConvCapacity[d] * Catalog::gConvRatio[d]   // the metal it converts
				+ ((gUkPrice > 0.f) && LatheUnfed(d) ? 0.f : LatheCellBP(d) * float(cells) * (7.f / 80.f))));
	// The build side charges a converter its BlastCollateralM; standing, it
	// still carries that expected loss, and retiring it stops the bill.
	// METAL HANDED BACK TO A BANK THAT SPILLS BUYS NOTHING, and all of it counts where metal is what we are short of
	// ...but a body gone gives the lagging host its frame time back whatever the bank (gUkPrice, 0 while it keeps up): on
	// full banks 274 basic turrets the advanced ones already covered were worth 0 each to retire, and stood to the end
	return (Catalog::gCostM[d] * (1.f - MFullW()) + SpaceRentM(at, cells) + room + gUkPrice
				+ RetireBlastM(tgt, d, at) - lostM) / hz
			+ upside
			- trickle;
}

// BlastCollateralM per victim, refreshed a few per frame: the victim walks
// run over every converter we own, and each refresh is a structure query.
array<int> gRetBlastAt(32001, -1);
array<float> gRetBlastM(32001, 0.f);
int gRetBlastFrame = -1;
int gRetBlastDone = 0;
float RetireBlastM(CCircuitUnit@ tgt, int d, const AIFloat3& in at)
{
	const int id = int(tgt.id);
	if ((id < 0) || (id >= int(gRetBlastAt.length())))
		return 0.f;
	if ((gRetBlastAt[id] >= 0) && (ai.frame - gRetBlastAt[id] < 30 * SECOND))
		return gRetBlastM[id];
	if (gRetBlastFrame != ai.frame) {
		gRetBlastFrame = ai.frame;
		gRetBlastDone = 0;
	}
	if (gRetBlastDone >= 4)
		return (gRetBlastAt[id] >= 0) ? gRetBlastM[id] : 0.f;
	++gRetBlastDone;
	gRetBlastAt[id] = ai.frame;
	gRetBlastM[id] = BlastCollateralM(at, d);
	return gRetBlastM[id];
}

bool EconReplaced(int d)
{
	const float mult = IncomeMult();
	if (Catalog::gConvCapacity[d] > 0.f) {
		const float idle = ConvCapE() - ConvUseE() - ClaimedConvE();
		return idle >= Catalog::gConvCapacity[d];
	}
	// A GENERATOR'S OUTPUT WHILE WE ARE SHORT IS ALREADY ITS PRICE (RetireGain's trickle, at the spot price for the
	// short share). Refused as well whenever the pull reached the income, which a growing economy's always does, no
	// generator was priced before minute 15-18: 20 dwarfed of 40 standing at minute 11.8 and none priced, 32-42 basic
	// solars still standing at minute 20 (plansync23 s3)
	return true;
}

float RetireValue(CCircuitUnit@ unit, CCircuitUnit@ tgt, int d, float ePM,
		float wage, float hz, float lostM = 0.f)
{
	// An extractor is not a generator to retire, whatever energy a game gives it (Battle Blitz: a mex makes energy
	// and levels up by itself; 58 levelled extractors were reclaimed in one game as weak generators once a fusion
	// stood). Its metal is not in this value; replacing an extractor is the upgrade want's business.
	if (Catalog::gExtractsM[d] > 0.f)
		return 0.f;
	// OUR ECONOMY STANDS UNTIL ITS REPLACEMENT DOES (apexearth 2026-10-03: never
	// reclaim our own economy before the replacement is finished -- "they
	// really genuinely waste our constructors' time"). A converter goes only
	// when the others' idle capacity takes its energy; a generator only when the
	// spare energy covers its output.
	if (!EconReplaced(d))
		return 0.f;
	const float gain = RetireGain(tgt, d, ePM, hz, lostM);
	if (gain <= 0.f)
		return 0.f;
	const float speed = Catalog::gSpeed[int(unit.circuitDef.id)];
	const float walkSec = (speed > 1.f)
			? (unit.GetPos(ai.frame).distance2D(tgt.GetPos(ai.frame)) / speed) : 60.f;
	return gain / (1.f + (walkSec + Catalog::gCostM[d] / 90.f) * wage);
}

// ONE LAW, BOTH SIDES (apexearth 2026-08-28: "When we reclaim obsolete
// buildings - we often recreate them in the exact same spot. We should never
// want to create obsolete buildings."): the per-cell dwarf test the victim
// election applies below is exactly the test a NEW build must pass first --
// a def our own best already dwarfs is obsolete ON ARRIVAL, and the energy
// and converter ladders refuse to propose it. Derived, no memory of what was
// eaten; the moment an AFUS stands, wind is unproposable by the same number
// that makes wind edible.
float gBestEcell = 0.f;
float gBuildEcell = 0.f;
array<float> gBuildGenEc;   // every generator a hand we own can raise: E per cell, metal
array<int> gBuildGenD;
float gBestMcell = 0.f;
int gBestCellAt = -999999;

void RefreshBestCells()
{
	if (ai.frame < gBestCellAt + 5 * SECOND)
		return;
	gBestCellAt = ai.frame;
	gBestEcell = 0.f;
	gBestMcell = 0.f;
	for (uint i = 0; i < gOwnGen.length(); ++i) {
		if (gOwnGen[i] is null)
			continue;
		const int d = int(gOwnGen[i].circuitDef.id);
		const float ec = Catalog::gMakeE[d]
				/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
		if (ec > gBestEcell)
			gBestEcell = ec;
	}
	// ...and, for NEW builds only, every generator a constructor we own can
	// raise: owning no fusion kept the advanced solar current, so 66 were built
	// beside eleven T2 hands and no fusion (apexearth 2026-09-26). Reclaim keeps
	// the standing figure, or it would eat the solars before a fusion stood.
	gBuildEcell = gBestEcell;
	gBuildGenEc.resize(0);
	gBuildGenD.resize(0);
	const array<int>@ _own41 = OwnedDefs();
	for (uint _oi41 = 0; _oi41 < _own41.length(); ++_oi41) {
		const uint b = uint(_own41[_oi41]);
		if ((gOwnCount[b] <= 0) || !Catalog::gMobile[int(b)] || !Catalog::gBuilder[int(b)])
			continue;
		const array<int>@ bo = Catalog::BuildsOf(int(b));
		for (uint k = 0; k < bo.length(); ++k) {
			const int gd = bo[k];
			if (!Catalog::gAvailable[gd] || Catalog::gMobile[gd] || Catalog::gFloater[gd]
					|| Catalog::gSub[gd] || Catalog::gNeedGeo[gd] || (Catalog::gMakeE[gd] <= 1.f))
				continue;
			const float ec = Catalog::gMakeE[gd]
					/ float((Catalog::gAreaCells[gd] > 0) ? Catalog::gAreaCells[gd] : 1);
			if (ec > gBuildEcell)
				gBuildEcell = ec;
			gBuildGenEc.insertLast(ec);
			gBuildGenD.insertLast(gd);
		}
	}
	// WHAT WE COULD BUILD, not only what we happen to own.
	//
	// This scanned STANDING converters, so the basic one could never be
	// obsolete until an advanced one already stood -- and the basic one costs
	// ONE METAL, so it won every value election and we kept building it.
	// Measured (watch-ecorole, Comet Catcher 8v8 +100%, 30 min): 512 basic
	// converters standing against 52 advanced ones. apexearth, watching: "I
	// still see a lot of basic energy converters taking up space... they
	// really do take up a lot of room", and the reclaim "feels a bit too
	// late" at 26 minutes.
	//
	// The per-space arithmetic he is asking for is already the metric here and
	// it is decisive: armmakr is 3x3 = 9 cells for 70 e/s (7.8 per cell),
	// armmmkr 4x4 = 16 cells for 600 (37.5 per cell) -- 4.8x the throughput on
	// the same ground. Reading availability instead of ownership is what lets
	// that arithmetic fire the moment the better one unlocks, rather than one
	// build too late.
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d]
			|| (Catalog::gConvCapacity[d] <= 0.f))
			continue;
		const float mc = Catalog::gConvCapacity[d]
				/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
		if (mc > gBestMcell)
			gBestMcell = mc;
	}
	// The owned fleet is still a floor: if the availability flag ever reads
	// wrong, what is standing is ground truth and the old behaviour returns.
	for (uint i = 0; i < gOwnConv.length(); ++i) {
		if (gOwnConv[i] is null)
			continue;
		const int d = int(gOwnConv[i].circuitDef.id);
		const float mc = Catalog::gConvCapacity[d]
				/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
		if (mc > gBestMcell)
			gBestMcell = mc;
	}
}

bool GenDwarfedByStanding(int d)
{
	RefreshBestCells();
	const float ec = Catalog::gMakeE[d]
			/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
	return (ec > 0.f) && (gBestEcell
			>= ai.GetTunable("apex_obsolete_ratio", TUNE_OBSOLETE_RATIO) * ec);
}

// one generator's seconds to the plan's target, built as the ladder would batch it; cached 5 s per def
array<int> gGenEtaAt;
array<float> gGenEtaS;
float GenEtaS(int d)
{
	if (int(gGenEtaAt.length()) <= d) {
		gGenEtaAt.resize(d + 1);
		gGenEtaS.resize(d + 1);
		for (int i = 0; i <= d; ++i)
			if (gGenEtaAt[i] == 0)
				gGenEtaAt[i] = -999999;
	}
	if (ai.frame - gGenEtaAt[d] < 5 * SECOND)
		return gGenEtaS[d];
	const float gM = Catalog::gMakeE[d] * ConvRate();
	const float s = EtaWithN(d, gM, 0.f, false, EtaBatchN(gM, EcoPowerM()), 0.f);
	gGenEtaAt[d] = ai.frame;
	gGenEtaS[d] = s;
	return s;
}
bool GenObsoleteOnArrival(int d)
{
	RefreshBestCells();
	const float ec = Catalog::gMakeE[d]
			/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
	const float ratio = ai.GetTunable("apex_obsolete_ratio", TUNE_OBSOLETE_RATIO);
	if (ec <= 0.f)
		return false;
	// A STANDING denser generator is the replacement already. A buildable one obsoletes this rung only WITHIN
	// REACH: it gets us to the plan's target no later than this one would (his 10-25: "an afus is NOT OBSOLETE if
	// the thing you'd rather have is eta out of reach"). His scavenger pack's epic fusion (90,000 metal) is denser
	// than four fusions per cell, and the old test dropped every fusion for it: eco test with the pack 388 -> 503
	// m/s at minute 20 with this, 709 with the ETA also seeing obsolete rungs (want_energy.as); the base game
	// unchanged (504-566 controls vs 524).
	if (gBestEcell >= ratio * ec)
		return true;
	float sd = -1.f;
	for (uint i = 0; i < gBuildGenD.length(); ++i) {
		if ((gBuildGenEc[i] < ratio * ec) || (gBuildGenD[i] == d))
			continue;
		if (sd < 0.f)
			sd = GenEtaS(d);
		if (GenEtaS(gBuildGenD[i]) <= sd)
			return true;
	}
	return false;
}

// EDIBLE ONLY IF THIS PAIR OF HANDS COULD HAVE BUILT THE BETTER ONE.
//
// The global test below asks whether a better converter exists anywhere. That
// is the right question for RECLAIM -- a standing basic is worth eating once
// an advanced one is possible -- and the WRONG question for a builder choosing
// what to make, because most of our constructors can only build the basic one.
// Blocking the basic globally does clear the ground it wastes, and costs most
// of our conversion throughput doing it, because nothing replaces what those
// hands can no longer make. The ground was cheaper than the energy then thrown
// away, so a builder is refused the basic only when it could have made the
// better one itself. Team-wide refusal: docs/tunables.md, TUNE_OBSOLETE_RATIO.
// THE TRANSITION OFF THE BASIC CONVERTER (apexearth 2026-09-08: "we stop
// wanting to build and then ... we start wanting to reclaim... you remove
// them once you have more than enough advanced converters"). Denser
// conversion we own or have ordered, against everything there is to convert:
// no hand builds the basic once the denser capacity covers it all, and a
// standing basic is eaten once that capacity covers it all AND the basic's
// own share -- so the metal it was making is never lost to the transition.
array<int> gDenserAt;
array<float> gDenserE;
float DenserConvCapE(int d)
{
	if (int(gDenserAt.length()) <= d) {
		const uint n0 = gDenserAt.length();
		gDenserAt.resize(d + 1);
		gDenserE.resize(d + 1);
		for (uint k = n0; k <= uint(d); ++k) {
			gDenserAt[k] = -999999;
			gDenserE[k] = 0.f;
		}
	}
	if (ai.frame < gDenserAt[d] + 5 * SECOND)
		return gDenserE[d];
	gDenserAt[d] = ai.frame;
	const float mine = Catalog::gConvCapacity[d]
			/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
	float e = 0.f;
	const array<int>@ _own42 = OwnedDefs();
	for (uint _oi42 = 0; _oi42 < _own42.length(); ++_oi42) {
		const uint cd = uint(_own42[_oi42]);
		if ((gOwnCount[cd] <= 0) || (Catalog::gConvCapacity[int(cd)] <= 0.f))
			continue;
		const float mc = Catalog::gConvCapacity[int(cd)]
				/ float((Catalog::gAreaCells[int(cd)] > 0) ? Catalog::gAreaCells[int(cd)] : 1);
		if (mc > mine)
			e += float(gOwnCount[cd]) * Catalog::gConvCapacity[int(cd)];
	}
	for (uint i = 0; i < Requests::gLive.length(); ++i) {
		IUnitTask@ t = Requests::gLive[i];
		if ((t is null) || (t.buildDef is null))
			continue;
		const int od = int(t.buildDef.id);
		if (Catalog::gConvCapacity[od] <= 0.f)
			continue;
		const float mc = Catalog::gConvCapacity[od]
				/ float((Catalog::gAreaCells[od] > 0) ? Catalog::gAreaCells[od] : 1);
		if (mc > mine)
			e += Catalog::gConvCapacity[od];
	}
	gDenserE[d] = e;
	return e;
}

// The same, standing units only.
array<int> gDenserStAt;
array<float> gDenserStE;
float DenserConvStandingE(int d)
{
	if (int(gDenserStAt.length()) <= d) {
		const uint n0 = gDenserStAt.length();
		gDenserStAt.resize(d + 1);
		gDenserStE.resize(d + 1);
		for (uint k = n0; k <= uint(d); ++k)
			gDenserStAt[k] = -1;
	}
	if (gDenserStAt[d] == gOwnStamp)
		return gDenserStE[d];
	gDenserStAt[d] = gOwnStamp;
	gDenserStE[d] = DenserConvStandingCount(d);
	return gDenserStE[d];
}

float DenserConvStandingCount(int d)
{
	const float mine = Catalog::gConvCapacity[d]
			/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
	float e = 0.f;
	const array<int>@ _own43 = OwnedDefs();
	for (uint _oi43 = 0; _oi43 < _own43.length(); ++_oi43) {
		const uint cd = uint(_own43[_oi43]);
		if ((gOwnCount[cd] <= 0) || (Catalog::gConvCapacity[int(cd)] <= 0.f))
			continue;
		const float mc = Catalog::gConvCapacity[int(cd)]
				/ float((Catalog::gAreaCells[int(cd)] > 0) ? Catalog::gAreaCells[int(cd)] : 1);
		if (mc > mine)
			e += float(gOwnCount[cd]) * Catalog::gConvCapacity[int(cd)];
	}
	return e;
}

// Everything there is to convert: the surplus nothing converts plus what the
// standing fleet already chews.
float ConvTotalE()
{
	return ConvertibleE() + ConvUseE();
}

// THE HANDS THAT CAN MAKE THE DENSER ONE COULD CONVERT IT ALL THEMSELVES
// (apexearth 2026-09-12: "even at 1000 metal per second we're still making
// basic converters... too fragile and take up far too much space" -- 163
// basics in four minutes beside eleven fusions). Not a count of T2
// constructors: the seconds those hands need to build the whole convertible
// surplus's worth of their best converter, against the fill window the rest
// of the economy plans in. One T2 con beside three fusions cannot, so the
// basics that carried the 2026-09-08 arm (docs/tunables.md, TUNE_OBSOLETE_RATIO) are
// still made; ten of them at 1,000 m/s can, and no hand makes a basic.
bool DenserHandsCover(int d)
{
	const float s = DenserHandsSecs(d, 0.f);
	return (s >= 0.f) && (s <= DenserHandsWindow());
}

float DenserHandsWindow()
{
	const float horizon = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
	return (horizon > 1.f) ? horizon : 180.f;
}

// Seconds our free denser-capable hands need to put up the unconverted surplus
// plus `extraE` in their best converter; -1 when no such hand exists.
int gDhBest = -1;
float gDhBp = 0.f;
int gDhDef = -1;
int gDhAt = -1;
float DenserHandsSecs(int d, float extraE)
{
	if ((gDhAt == ai.frame) && (gDhDef == d))
		return DenserHandsSecsFrom(extraE);
	gDhAt = ai.frame;
	gDhDef = d;
	const float mine = Catalog::gConvCapacity[d] * Catalog::gConvRatio[d]
			/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
	float bp = 0.f;
	int best = -1;
	float bestPc = 0.f;
	array<int> denserDef;
	const array<int>@ _own44 = OwnedDefs();
	for (uint _oi44 = 0; _oi44 < _own44.length(); ++_oi44) {
		const uint cd = uint(_own44[_oi44]);
		const int di = int(cd);
		if ((gOwnCount[cd] <= 0) || !Catalog::gMobile[di] || !Catalog::gBuilder[di])
			continue;
		const array<int>@ b = Catalog::gBuildsList[di];
		if (b is null)
			continue;
		bool denser = false;
		for (uint i = 0; i < b.length(); ++i) {
			const int o = b[i];
			if (!Catalog::gAvailable[o] || Catalog::gMobile[o]
				|| (Catalog::gConvCapacity[o] <= 0.f))
				continue;
			const float pc = Catalog::gConvCapacity[o] * Catalog::gConvRatio[o]
					/ float((Catalog::gAreaCells[o] > 0) ? Catalog::gAreaCells[o] : 1);
			if (pc <= mine)
				continue;
			denser = true;
			if (pc > bestPc) {
				bestPc = pc;
				best = o;
			}
		}
		if (denser)
			denserDef.insertLast(di);
	}
	gDhBest = best;
	gDhBp = 0.f;
	if (best < 0)
		return -1.f;
	const float h = DenserHandsWindow();
	// ...AND THOSE HANDS MUST BE FREE TO. Nominal build power read one T2
	// con raising a fusion as able to convert the whole surplus, so every T1
	// hand refused the basic and nobody converted (apexearth 2026-09-14:
	// "all our T2 was too busy to make any T1 converters so we still should
	// have made T1 converters"). A hand counts when its current job is done
	// within half the window.
	for (uint i = 0; i < gWorkers.length(); ++i) {
		CCircuitUnit@ u = gWorkers[i];
		if (u is null)
			continue;
		const int ud = int(u.circuitDef.id);
		if (denserDef.find(ud) < 0)
			continue;
		if (HandFreeWithin(u, 0.5f * h))
			bp += Catalog::gBuildPower[ud];
	}
	gDhBp = bp;
	if (bp <= 0.f)
		return -1.f;
	return DenserHandsSecsFrom(extraE);
}

float DenserHandsSecsFrom(float extraE)
{
	if ((gDhBest < 0) || (gDhBp <= 0.f))
		return -1.f;
	const float n = (SpareConvE() + extraE) / Catalog::gConvCapacity[gDhBest];
	return n * Catalog::gBuildTime[gDhBest] / gDhBp;
}

// What a converter would actually get: the energy spilling, less converters
// ordered -- ProposeConvert's surplus. ConvertibleE counts energy the builds
// are spending and read thousands of E/s over the real spill.
float SpareConvE()
{
	const float spill = (gEExcessEma > gESurplusEma) ? gEExcessEma : gESurplusEma;
	const float s = spill - ConvCapInFlight();
	return (s > 0.f) ? s : 0.f;
}

// Is this hand's current job over within `secs`? Idle is free; a guard or a
// patrol is not (it is someone else's job); a build is judged by what is
// left of it at the lathe on it.
bool HandFreeWithin(CCircuitUnit@ u, float secs)
{
	if (u.task is null)
		return true;
	if (u.task.GetType() != Task::Type::BUILDER)
		return false;
	const int bt = int(u.task.GetBuildType());
	if ((bt == int(Task::BuildType::GUARD)) || (bt == int(Task::BuildType::PATROL)))
		return false;
	if (u.task.buildDef is null)
		return false;
	const int bd = int(u.task.buildDef.id);
	float lathe = Catalog::gBuildPower[int(u.circuitDef.id)];
	if (u.task.target !is null) {
		uint arrived = 0;
		const float on = Requests::ArrivedLathe(u.task, arrived);
		if (on > lathe)
			lathe = on;
	}
	if (lathe <= 0.f)
		return false;
	const float left = Catalog::gBuildTime[bd] * (1.f - Requests::Progress(u.task));
	return left / lathe <= secs;
}

bool ConvObsoleteFor(CCircuitUnit@ unit, int d)
{
	if (!ConvObsoleteOnArrival(d))
		return false;
	if (unit is null)
		return true;
	// Both sides are zero before there is any spare energy OR any denser
	// converter, and "0 covers 0" refused the basic for the whole opening:
	// 700 basic converters became 379 and metal produced halved.
	const float denser = DenserConvCapE(d);
	if ((denser > 0.f) && (denser >= ConvTotalE()))
		return true;   // the denser fleet covers it all: no hand builds the basic
	if (DenserHandsCover(d))
		return true;
	const float mine = Catalog::gConvCapacity[d]
			/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
	const array<int>@ b = Catalog::BuildsOf(int(unit.circuitDef.id));
	for (uint i = 0; i < b.length(); ++i) {
		const int o = b[i];
		if ((o == d) || !Catalog::gAvailable[o] || Catalog::gMobile[o]
			|| (Catalog::gConvCapacity[o] <= 0.f))
			continue;
		const float oc = Catalog::gConvCapacity[o]
				/ float((Catalog::gAreaCells[o] > 0) ? Catalog::gAreaCells[o] : 1);
		if (oc > mine)
			return true;   // this hand can make a denser one: take that instead
	}
	return false;
}

bool ConvObsoleteOnArrival(int d)
{
	RefreshBestCells();
	const float mc = Catalog::gConvCapacity[d]
			/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
	return (mc > 0.f) && (gBestMcell
			>= ai.GetTunable("apex_obsolete_ratio", TUNE_OBSOLETE_RATIO) * mc);
}

// LATHE, ON THE SAME LAW AS THE CONVERTER: build power per CELL of ground.
// apex_obsolete_ratio is NOT applied -- it is 4x, calibrated on the energy
// ladder, and the lathe rung is 1.69x, so the whole law would be a silent
// no-op. The successor does the same job on the same ground, so strictly
// denser is the test and RetireGain's room term decides the swap. docs/tunables.md.
float LatheCellBP(int d)
{
	if (!IsLatheDef(d))
		return 0.f;
	return Catalog::gBuildPower[d]
			/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
}

float gBestLcell = 0.f;
int gBestLcellAt = -999999;
void RefreshBestLathe()
{
	if (ai.frame < gBestLcellAt + 5 * SECOND)
		return;
	gBestLcellAt = ai.frame;
	gBestLcell = 0.f;
	// WHAT WE COULD BUILD, not what we own -- the same correction the converter
	// scan needed, or the basic turret can never be obsolete until an advanced
	// one already stands and the ladder has one build too few. Our own tree
	// only, so another faction's turret cannot condemn ours; and no water defs,
	// since a floating turret does not dwarf ground the land one holds.
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || Catalog::gFloater[d] || Catalog::gSub[d]
			|| !Producible(d))
			continue;
		const float bc = LatheCellBP(d);
		if (bc > gBestLcell)
			gBestLcell = bc;
	}
}

bool LatheObsoleteOnArrival(int d)
{
	const float bc = LatheCellBP(d);
	// A turret nothing of ours can build is never obsolete: once eaten it is
	// gone for good (Legion's free Base Builder, whose worth is its radius).
	if ((bc <= 0.f) || !Producible(d))
		return false;
	RefreshBestLathe();
	return gBestLcell > bc;
}

// EDIBLE ONLY IF THIS PAIR OF HANDS COULD HAVE BUILT THE DENSER ONE -- the
// converter's per-hand law, for the same reason: only our T2 constructors list
// the advanced turret, so refusing the basic to a T1 hand costs us every
// turret that hand would have stood and replaces it with nothing.
bool LatheObsoleteFor(CCircuitUnit@ unit, int d)
{
	if (!LatheObsoleteOnArrival(d))
		return false;
	if (unit is null)
		return true;
	const float mine = LatheCellBP(d);
	const array<int>@ b = Catalog::BuildsOf(int(unit.circuitDef.id));
	for (uint i = 0; i < b.length(); ++i) {
		const int o = b[i];
		if ((o == d) || !Catalog::gAvailable[o] || Catalog::gFloater[o]
			|| Catalog::gSub[o])
			continue;
		if (LatheCellBP(o) > mine)
			return true;
	}
	return false;
}

// THE TURRET ALREADY STANDING IS NOT EATEN UNTIL ITS WORK IS COVERED -- the
// converter retirement's DenserConvStandingE guard, in build power. Denser
// turrets we own must already carry what the fleet is actually lathing plus
// this one's share, so the reclaim-rebuild loop the energy ladder ran into
// cannot recur: nothing is eaten before its replacement is doing the work.
// Answered PER DEF and cached: asked inside the victim walk it is a second
// walk per candidate, and one seat has stood 217 turrets.
array<int> gDenserLatheAt;
array<float> gDenserLatheBP;
float DenserLatheStandingBP(int d)
{
	if (int(gDenserLatheAt.length()) <= d) {
		const uint n0 = gDenserLatheAt.length();
		gDenserLatheAt.resize(d + 1);
		gDenserLatheBP.resize(d + 1);
		for (uint k = n0; k <= uint(d); ++k) {
			gDenserLatheAt[k] = -999999;
			gDenserLatheBP[k] = 0.f;
		}
	}
	if (ai.frame < gDenserLatheAt[d] + 5 * SECOND)
		return gDenserLatheBP[d];
	gDenserLatheAt[d] = ai.frame;
	const float mine = LatheCellBP(d);
	float bp = 0.f;
	for (uint i = 0; i < gOwnNano.length(); ++i) {
		if (gOwnNano[i] is null)
			continue;
		const int od = int(gOwnNano[i].circuitDef.id);
		if (LatheCellBP(od) > mine)
			bp += Catalog::gBuildPower[od];
	}
	gDenserLatheBP[d] = bp;
	return bp;
}

// GROUND HANDS EAT WHAT THEY CAN REACH (apexearth 2026-08-28: "we build so
// tightly packed that oftentimes the buildings we want to reclaim aren't
// accessible by ground units so we need to get the ones which are closer"):
// a victim a ground con's movetype cannot stand at quarter-prices, so the
// accessible ring wins the election; flyers see no walls.
//
// Only a def-less mark on the victim's own footprint counts: a reclaim walk
// marks its victim's centre when it dies on nopath (a hot road no longer marks). A mark with a
// def is mostly "no free slot here" -- a full block -- and a rez bot's failed
// wreck walk 250 elmos off says nothing about this building; both vetoed the
// reclaims that make room.
bool WalkRefusedAt(const AIFloat3& in p, int d)
{
	if (!OnMap(p))
		return false;
	const int fp = (Catalog::gFootX[d] > Catalog::gFootZ[d]) ? Catalog::gFootX[d] : Catalog::gFootZ[d];
	const float r = float(fp) * 8.f + SQUARE_SIZE * 2.f;
	BlockPoll();
	for (uint i = 0; i < gBlockPos.length(); ++i) {
		if ((gBlockDef[i] < 0) && (ai.frame - gBlockAt[i] <= BLOCK_TTL)
			&& (gBlockPos[i].distance2D(p) < r))
			return true;
	}
	return false;
}

int gRgReach0 = 0, gRgYoung = 0, gRgBuys = 0, gRgGain0 = 0;
float ReachVictimMul(CCircuitUnit@ unit, const AIFloat3& in at, int d)
{
	const int uid = int(unit.circuitDef.id);
	if (Catalog::gFlyer[uid])
		return 1.f;
	// The path query refused this ground already: CanDefReach is the sector
	// read that said yes while 2,212 walks to one LLT row died on nopath.
	if (WalkRefusedAt(at, d))
		return 0.f;
	// From where the hand stands: on a world map the victim is often across the sea.
	const int fp = (Catalog::gFootX[d] > Catalog::gFootZ[d]) ? Catalog::gFootX[d] : Catalog::gFootZ[d];
	if (!ai.CanDefReachAt(Catalog::Def(uid), unit.GetPos(ai.frame), at,
			Catalog::gBuildDist[uid] + float(fp) * 8.f))
		return 0.f;
	return ai.CanDefReach(Catalog::Def(uid), at, at) ? 1.f : 0.25f;
}

Grid::Cells gDefGrid;
int  gDefGridStamp = -1;
uint gDefGridN = 0;
float gDefGridMaxR = 400.f;
void DefGridBuild()
{
	if ((gDefGridStamp == gOwnStamp) && (gDefGridN == gProtPos[PROT_DEF].length()))
		return;
	gDefGridStamp = gOwnStamp;
	gDefGridN = gProtPos[PROT_DEF].length();
	gDefGrid.Begin(256.f, 0.f, 0.f, float(AiTerrainWidth()), float(AiTerrainHeight()));
	gDefGridMaxR = 400.f;
	for (uint i = 0; i < gDefGridN; ++i) {
		gDefGrid.Add(gProtPos[PROT_DEF][i].x, gProtPos[PROT_DEF][i].z);
		const int d2 = gProtDefId[PROT_DEF][i];
		if (Catalog::ValidId(d2) && (Catalog::gMaxRange[d2] > gDefGridMaxR))
			gDefGridMaxR = Catalog::gMaxRange[d2];
	}
}

// Cover the spot keeps once this gun is gone, on the ring the defence price reads.
float DefCoverWithout(int d, const AIFloat3& in p)
{
	const float c = CoverAt(p) - CoverAddsAt(p, Catalog::gMaxRange[d], PfTowerKill(d));
	return (c > 0.f) ? c : 0.f;
}

// A GUN IS NOT OBSOLETE WHILE WE ARE SHORT OF GUNS, nor while its spot needs it
// (apexearth 2026-10-08: a beamer eaten as dominated, by a Gauntlet 700 elmos
// off, at 825 of 5,355 defence held). 0 may go, 1 holdings short, 2 exposed.
array<int> gDefKeptAt(32001, -999999);
int gDefKeptShort = 0;
int gDefKeptExposed = 0;
int DefRetireRefused(CCircuitUnit@ g, int d, const AIFloat3& in p, float dkHave, float dkTgt)
{
	int why = 0;
	float left = -1.f, threat = -1.f;
	if (dkHave < dkTgt) {
		why = 1;
	} else {
		left = DefCoverWithout(d, p);
		threat = ThreatAt(p);
		if (left < threat)
			why = 2;
	}
	if (why == 0)
		return 0;
	const int id = int(g.id);
	if ((id >= 0) && (id < int(gDefKeptAt.length()))
		&& (ai.frame - gDefKeptAt[id] >= 60 * SECOND))
	{
		gDefKeptAt[id] = ai.frame;
		if (why == 1) {
			++gDefKeptShort;
			left = DefCoverWithout(d, p);
			threat = ThreatAt(p);
		} else {
			++gDefKeptExposed;
		}
		AiLog(Factory::T() + "apex: reclaim-def-kept t=" + ai.teamId
			+ " def=" + Catalog::Def(d).GetName() + " #" + id
			+ " at=" + int(p.x) + "," + int(p.z)
			+ " why=" + ((why == 1) ? "short" : "exposed")
			+ " have=" + int(dkHave) + " target=" + int(dkTgt)
			+ " coverLeft=" + int(left) + " threat=" + int(threat)
			+ " kept=" + gDefKeptShort + "/" + gDefKeptExposed);
	}
	return why;
}

int gNextReclObsLog = 0;

// A PLANT IS REPLACED BEFORE IT GOES (his 11-04: "make sure we sufficiently replace the original lab before
// removing it ... make sure there's enough build power there and make sure it's already built"): a finished
// plant of the same def whose own lathe plus its nano ring is at least this one's. Every rule that removes a
// plant asks this: the move law, the jammed yard, the retire law.
float PlantLathe(CCircuitUnit@ f)
{
	return Catalog::gBuildPower[int(f.circuitDef.id)] + RingBPAt(f.GetPos(ai.frame));
}

bool PlantReplaces(CCircuitUnit@ g, CCircuitUnit@ f, float latheF)
{
	return (g !is null) && (g !is f) && (g.circuitDef !is null) && (f.circuitDef !is null)
		&& (g.circuitDef.id == f.circuitDef.id) && (BuiltFrameOf(g) > 0) && (PlantLathe(g) >= latheF);
}

bool PlantReplaced(CCircuitUnit@ f)
{
	if ((f is null) || (f.circuitDef is null))
		return false;
	const float latheF = PlantLathe(f);
	for (uint gi = 0; gi < Factory::gFacUnits.length(); ++gi) {
		if (PlantReplaces(Factory::gFacUnits[gi], f, latheF))
			return true;
	}
	return false;
}

// How walled in a ground plant stands: the least-filled of the ground beyond
// its doorway and off its two flanks, 0..1. Held ten seconds per plant.
array<Id> gEncId;
array<float> gEncV;
array<int> gEncAt;
float PlantEnclosure(CCircuitUnit@ f)
{
	for (uint i = 0; i < gEncId.length(); ++i) {
		if ((gEncId[i] == f.id) && (ai.frame - gEncAt[i] < 10 * SECOND))
			return gEncV[i];
	}
	float enc = 0.f;
	if (Base::Ready()) {
		const int fd = int(f.circuitDef.id);
		AIFloat3 fwd = Base::gFwd;
		if (Base::AxisIsRearward()) {
			fwd.x = -fwd.x;
			fwd.z = -fwd.z;
		}
		const AIFloat3 across(fwd.z, 0.f, -fwd.x);
		const float pitch = Lattice::FootPitch(fd);
		const float ah = float((Catalog::gFootX[fd] > Catalog::gFootZ[fd])
				? Catalog::gFootX[fd] : Catalog::gFootZ[fd]) * 8.f;
		const float r = pitch * 3.f;
		const AIFloat3 fp = f.GetPos(ai.frame);
		const AIFloat3 beyond = fp + fwd * (NanoRange() + r);
		const AIFloat3 left = fp + across * (ah + r);
		const AIFloat3 right = fp - across * (ah + r);
		enc = 1.f;
		const float a = OnMap(beyond) ? PfCrowdAt(beyond, r) : 0.f;
		const float b = OnMap(left) ? PfCrowdAt(left, r) : 0.f;
		const float c = OnMap(right) ? PfCrowdAt(right, r) : 0.f;
		if (a < enc) enc = a;
		if (b < enc) enc = b;
		if (c < enc) enc = c;
	}
	for (uint i = 0; i < gEncId.length(); ++i) {
		if (gEncId[i] == f.id) {
			gEncV[i] = enc;
			gEncAt[i] = ai.frame;
			return enc;
		}
	}
	gEncId.insertLast(f.id);
	gEncV.insertLast(enc);
	gEncAt.insertLast(ai.frame);
	while (gEncId.length() > 32) {
		gEncId.removeAt(0);
		gEncV.removeAt(0);
		gEncAt.removeAt(0);
	}
	return enc;
}

int gNextIdlePlantLog = 0;
array<int> gOnlyWayAt(32001, -1);
array<bool> gOnlyWay(32001, false);
// A plant not standing yet that only f's constructors could start: f is certain to be needed again.
bool OnlyWayToPlant(CCircuitUnit@ f)
{
	array<bool> ours(uint(Catalog::gDefCount + 1), false);
	array<int> hands;
	for (uint i = 0; i < gWorkers.length(); ++i) {
		if ((gWorkers[i] is null) || (gWorkers[i].circuitDef is null))
			continue;
		const int wd = int(gWorkers[i].circuitDef.id);
		if ((wd > 0) && (wd <= Catalog::gDefCount) && !ours[wd]) {
			ours[wd] = true;
			hands.insertLast(wd);
		}
	}
	for (uint i = 0; i < Factory::gFacUnits.length(); ++i) {
		CCircuitUnit@ g = Factory::gFacUnits[i];
		if ((g is null) || (g is f) || (g.circuitDef is null))
			continue;
		const array<int>@ gb = Catalog::BuildsOf(int(g.circuitDef.id));
		for (uint q = 0; q < gb.length(); ++q) {
			const int wd = gb[q];
			if ((wd > 0) && (wd <= Catalog::gDefCount) && Catalog::gBuilder[wd] && !ours[wd]) {
				ours[wd] = true;
				hands.insertLast(wd);
			}
		}
	}
	array<bool> reach(uint(Catalog::gDefCount + 1), false);
	for (uint i = 0; i < hands.length(); ++i) {
		const array<int>@ hb = Catalog::BuildsOf(hands[i]);
		for (uint q = 0; q < hb.length(); ++q) {
			if ((hb[q] > 0) && (hb[q] <= Catalog::gDefCount))
				reach[hb[q]] = true;
		}
	}
	const int fd = int(f.circuitDef.id);
	const array<int>@ fb = Catalog::BuildsOf(fd);
	for (uint i = 0; i < fb.length(); ++i) {
		const int wd = fb[i];
		if ((wd <= 0) || (wd > Catalog::gDefCount) || !Catalog::gBuilder[wd] || ours[wd])
			continue;
		const array<int>@ wb = Catalog::BuildsOf(wd);
		for (uint q = 0; q < wb.length(); ++q) {
			const int p = wb[q];
			if ((p > 0) && (p <= Catalog::gDefCount) && (p != fd) && Catalog::gAvailable[p] && !Catalog::gMobile[p]
				&& (Catalog::gBuildsList[p].length() > 0) && !reach[p] && (gOwnCount[p] == 0) && LineReaches(p))
				return true;
		}
	}
	return false;
}

// A PLANT WITH NOTHING TO BUILD IS METAL STANDING STILL. Selling it brings its metal; needed again, it costs the energy
// and the build work to raise it once more. The chance it is needed within the horizon falls as its idle time grows.
float IdlePlantGain(CCircuitUnit@ f, float ePM, float hz)
{
	const float idleS = float(Brain::PlantIdleS(f.id));
	if (idleS <= 0.f)
		return 0.f;
	const int d = int(f.circuitDef.id);
	const float again = Catalog::gCostE[d] * ePM + Catalog::gBuildTime[d] * (7.f / 80.f);
	const float stays = EcoSeatPlantDone(d) ? 1.f : (idleS / (idleS + hz));
	const float net = Catalog::gCostM[d] * stays - again * (1.f - stays);
	const int id = int(f.id);
	if ((net <= 0.f) || (id < 0) || (id >= int(gOnlyWayAt.length())))
		return 0.f;
	if ((gOnlyWayAt[id] < 0) || (ai.frame - gOnlyWayAt[id] > 10 * SECOND)) {
		gOnlyWayAt[id] = ai.frame;
		gOnlyWay[id] = OnlyWayToPlant(f);
	}
	return gOnlyWay[id] ? 0.f : (net / hz);
}

Want@ ProposeReclaimObsolete(CCircuitUnit@ unit)
{
	Want w;
	RefreshPlot();
	RqCandBegin(unit);
	{
		float pv = 0.f, pg = 0.f;
		CCircuitUnit@ pt = PlotVictim(unit, pv, pg);
		if ((pt !is null) && (pv > 0.f)) {
			const int pd = int(pt.circuitDef.id);
			const AIFloat3 pp = pt.GetPos(ai.frame);
			w.kind = WK_RECLAIM;
			@w.def = Catalog::Def(pd);
			w.pos = pp;
			w.spotId = int(pt.id);
			w.gain = pg;
			w.mCost = 1.f;
			w.tCost = 0.f;
			w.value = pv * ReclaimHandMul(unit);
			@w.target = pt;
			w.retire = true;
			return w;
		}
	}
	// SURPLUS CONS (apexearth: "made too many t1 cons... we should reclaim
	// them"): the quiet rear with no claimable safe ground and no BP deficit
	// turns constructor metal back into ladder money. Only a con a standing
	// factory could re-make (never the commander), cheapest first; BPGap
	// turning positive stops the next one -- self-balancing....and only once
	// the SUCCESSOR fleet exists: reclaiming the claim fleet before any
	// ceiling con stands starved the ladder that was supposed to replace it.
	// Same law as generator reclaim -- obsolescence is RELATIVE efficiency,
	// and nothing is obsolete before its better.
	if (EcoQuiet() && !gMexOpen && (BPGap() <= 0.f) && (ServingCons() > 0)) {
		// Only a LESSER con spends its time on this: a ceiling con
		// reclaiming T1s traded scaling time for tidying (watched --
		// "T2 cons immediately try reclaiming T1 cons").
		bool lesser = true;
		{
			const array<int>@ mine0 = Catalog::BuildsOf(int(unit.circuitDef.id));
			for (uint mi = 0; mi < mine0.length(); ++mi) {
				if (Catalog::gExtractsM[mine0[mi]] >= BestExtract()) {
					lesser = false;
					break;
				}
			}
		}
		CCircuitUnit@ rc = null;
		int rcDef = -1;
		int landCons = 0;
		// WHAT OUR LINES CAN RE-MAKE, ASKED ONCE. The test below is a property
		// of the con's DEF, not of the con, and it was re-derived per worker:
		// workers x factories x buildoptions of string-free but real array work
		// every election. One pass over the lines answers it for all of them.
		array<bool> remakeable(uint(Catalog::gDefCount + 1), false);
		for (uint fi0 = 0; lesser && (fi0 < Factory::gFacUnits.length()); ++fi0) {
			if (Factory::gFacUnits[fi0] is null)
				continue;
			const array<int>@ fb0 = Catalog::BuildsOf(
					int(Factory::gFacUnits[fi0].circuitDef.id));
			for (uint q0 = 0; q0 < fb0.length(); ++q0) {
				const int fd0 = fb0[q0];
				if ((fd0 >= 0) && (fd0 <= Catalog::gDefCount))
					remakeable[uint(fd0)] = true;
			}
		}
		const int reclaimAgeF = int(ai.GetTunable("apex_reclaim_age_s",
				TUNE_RECLAIM_AGE_S)) * SECOND;
		for (uint wi = 0; lesser && (wi < gWorkers.length()); ++wi) {
			CCircuitUnit@ wu = gWorkers[wi];
			if ((wu is null) || (wu is unit))
				continue;
			const int wd = int(wu.circuitDef.id);
			// Air cons are exempt: no pathing cost, no placement blocking
			// (apexearth) -- and land cons below the keep-floor stay for
			// nano work. A JUST-BUILT con is never eaten: reclaiming what
			// we paid buildtime for minutes ago is churn, not tidying.
			if (Catalog::gFlyer[wd])
				continue;
			if (ReclaimClaimed(wu.id, unit.id))
				continue;
			if ((wi < gWorkerBorn.length())
				&& (ai.frame - gWorkerBorn[wi] < reclaimAgeF))
				continue;
			if ((wd < 0) || (wd > Catalog::gDefCount) || !remakeable[uint(wd)])
				continue;
			++landCons;
			if ((rcDef < 0) || (Catalog::gCostM[wd] < Catalog::gCostM[rcDef])) {
				@rc = wu;
				rcDef = wd;
			}
		}
		if ((rc !is null)
			&& (float(landCons) > ai.GetTunable("apex_eco_con_keep", TUNE_ECO_CON_KEEP))) {
			const float hz0 = ai.GetTunable("apex_reclaim_amort", TUNE_RECLAIM_AMORT);
			w.kind = WK_RECLAIM;
			@w.def = Catalog::Def(rcDef);
			w.pos = rc.GetPos(ai.frame);
			w.spotId = int(rc.id);
			w.gain = Catalog::gCostM[rcDef] / ((hz0 > 1.f) ? hz0 : 300.f);
			w.mCost = 1.f;
			w.tCost = (Catalog::gCostM[rcDef] / 90.f) * WageOf(unit);
			w.value = w.gain / (w.mCost + w.tCost);
			{
				const float hm = ReclaimHandMul(unit);
				w.gain *= hm;
				w.value *= hm;
			}
			@w.target = rc;
			w.retire = true;
			return w;
		}
	}
	// Obsolescence is RELATIVE efficiency: for generators the metric is E per
	// CELL of ground (measured from the defs -- solar 0.80, advsol 4.69,
	// fusion 33.3, AFUS 83.3, so the rungs are 5.9x, 7.1x and 2.5x;
	// apexearth: "eventually we need physical space"). For defences it is the
	// def's power under a far stronger neighbor's umbrella.
	//
	// The bank band that used to stand here (0.3-0.85 of storage, for "room
	// for the refund burst") gated on a FRACTION, and storage differs per
	// player -- measured 1300 against 4425 between two teams of one game, so
	// the same absolute headroom read "full" for one and "broke" for the
	// other. Both sat outside the band permanently, at 0.15 and 0.98, so this
	// want never evaluated once and mReclaim was 0. The refund's own worth is
	// already priced below (gain minus the generation given up), and the
	// energy-surplus test guards the stall the floor was reaching for.
	const float ratio = ai.GetTunable("apex_obsolete_ratio", TUNE_OBSOLETE_RATIO);
	const float hzR = ai.GetTunable("apex_reclaim_amort", TUNE_RECLAIM_AMORT);
	const float hz = (hzR > 1.f) ? hzR : 300.f;
	// The generation given up is priced as the buy side prices it -- at the
	// spot price, not the converter floor -- and NOTHING that makes energy is
	// eaten while what we PULL exceeds what we make (a team once ate five of
	// its own solars for room at 700 e/s flat and stalled for ten minutes).
	// The pull as it stands, not the fleet's potential ask: the buy side's
	// deficit carries that ask so a generator ladder never rests, which read
	// "short" in every healthy economy and retired nothing, ever.
	const float ePM = EPrice();
	// Converters are the elastic sink (see eFree below): they pull whatever
	// is spare, so pull with them in reads ~income by construction.
	const bool eShort = (Eco::EPull() - ConvUseE())
			* ai.GetTunable("apex_e_headroom", TUNE_E_HEADROOM)
			> Eco::EInc();
	const float wageR = WageOf(unit);
	// Converters are an elastic sink, not demand -- they are sized against
	// income by construction, so counting their chew as pull makes a
	// structural surplus read as fully spent while excess energy piles up.
	const float eFree = Eco::EInc()
			- (Eco::EPull() - ConvUseE());
	CCircuitUnit@ best = null;
	int bestDef = -1;
	float bestValue = 0.f;
	// Generators, best-priced retirement first, only when dwarfed by the best.
	float ownBestEcell = 0.f;
	for (uint i = 0; i < gOwnGen.length(); ++i) {
		if (gOwnGen[i] is null)
			continue;
		const int d = int(gOwnGen[i].circuitDef.id);
		const float ec = Catalog::gMakeE[d]
				/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
		if (ec > ownBestEcell)
			ownBestEcell = ec;
	}
	int nGen = 0, nGenDwarf = 0, nGenFree = 0, nGenPriced = 0;
	gRgReach0 = 0; gRgYoung = 0; gRgBuys = 0; gRgGain0 = 0;
	int nConv = 0, nConvDwarf = 0, nConvDenser = 0, nConvPriced = 0;
	int nConvSwap = 0, nConvYoung = 0, nConvUnreach = 0;
	float bestLostM = 0.f;
	CCircuitUnit@ bestLostFor = null;
	float logSwapS = -2.f;
	float bestGenV = 0.f, bestConvV = 0.f;
	int bestGenDef = -1, bestConvDef = -1;
	for (uint i = 0; i < gOwnGen.length(); ++i) {
		CCircuitUnit@ g = gOwnGen[i];
		if (g is null)
			continue;
		if (ReclaimClaimed(g.id, unit.id))
			continue;
		const int d = int(g.circuitDef.id);
		++nGen;
		const float ec = Catalog::gMakeE[d]
				/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
		if (ownBestEcell < ratio * ec)
			continue;   // not dwarfed: still pulling its weight per cell
		++nGenDwarf;
		++nGenFree;
		// PRICED, not ranked by E-per-cell. An argmin on that metric puts the
		// worst generator we own permanently in front: a solar reads 0.80 and
		// an advanced solar 4.69, so while one T1 panel stands the advanced
		// solar can never even be the candidate.
		const float rchG = ReachVictimMul(unit, g.GetPos(ai.frame), d);
		const float v = (rchG > 0.f) ? RetireValue(unit, g, d, ePM, wageR, hz) * rchG : 0.f;
		if (rchG <= 0.f)
			++gRgReach0;
		else if (v <= 0.f) {
			if (BuiltYoung(g))
				++gRgYoung;
			else if (PnBuysDef(d))
				++gRgBuys;
			else
				++gRgGain0;
		}
		if (v > 0.f) {
			++nGenPriced;
			RqCand(g.id, d, g.GetPos(ai.frame), v, 0.f);
		}
		if (v > bestGenV) {
			bestGenV = v;
			bestGenDef = d;
		}
		if (v > bestValue) {
			bestValue = v;
			@best = g;
			bestDef = d;
		}
	}
	// Converters, on the SAME LAW as generators: output per cell of ground,
	// against the best converter we own. A T1 converter beside a T2 one is
	// paying rent on ground its successor uses far better -- and the ground is
	// the point (apexearth 2026-08-27: "we have wind, advanced solar, and T1
	// converters all over the place not being reclaimed. That's a huge issue,
	// we have no space"). Removing one must leave the metal it was making
	// affordable to lose, which is what its own gain term already prices.
	float ownBestMcell = 0.f;
	for (uint i = 0; i < gOwnConv.length(); ++i) {
		if (gOwnConv[i] is null)
			continue;
		const int d = int(gOwnConv[i].circuitDef.id);
		const float mc = Catalog::gConvCapacity[d]
				/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
		if (mc > ownBestMcell)
			ownBestMcell = mc;
	}
	for (uint i = 0; i < gOwnConv.length(); ++i) {
		CCircuitUnit@ cv = gOwnConv[i];
		if (cv is null)
			continue;
		if (ReclaimClaimed(cv.id, unit.id))
			continue;
		const int d = int(cv.circuitDef.id);
		const float mc = Catalog::gConvCapacity[d]
				/ float((Catalog::gAreaCells[d] > 0) ? Catalog::gAreaCells[d] : 1);
		if (mc <= 0.f)
			continue;
		++nConv;
		// Against what our hands can build, as the build side reads it: owned
		// only, the first advanced waited on surplus the basics were chewing.
		if (!ConvObsoleteOnArrival(d))
			continue;   // not dwarfed: still earning its cells
		++nConvDwarf;
		// Either the denser fleet standing carries the load plus this one's, or
		// our free denser hands can put up its replacement (surplus and every
		// claimed basic ahead of it) inside the fill window. Standing-only
		// never came: the basics chew the surplus that buys the advanced ones.
		// The build side refuses the basic on the same number (DenserHandsCover).
		float lostM = 0.f;
		const float capD = Catalog::gConvCapacity[d];
		// Idle converter capacity picks its load up: nothing waits on a replacement (his 10-29 rich games: 3,500 E/s
		// of idle capacity and the 60 obsolete basics all waited on a 287 s swap).
		float idle = ConvCapE() - ConvUseE();
		if (idle < 0.f)
			idle = 0.f;
		if ((idle < capD) && (DenserConvStandingE(d) < ConvUseE() + capD)) {
			float swapS = DenserHandsSecs(d, ClaimedConvE() + capD);
			if ((swapS >= 0.f) && (DenserConvCapE(d) < ConvUseE() + capD))
				swapS = hz;   // nothing ordered takes its load: lost for the horizon, as the turret path
			logSwapS = swapS;
			if ((swapS < 0.f) || (swapS > DenserHandsWindow()))
				continue;
			// Its output is gone until the replacement stands, except what idle
			// converter capacity already picks up.
			const float uncovered = (capD > idle) ? (capD - idle) : 0.f;
			lostM = uncovered * Catalog::gConvRatio[d] * swapS;
			++nConvSwap;
		}
		++nConvDenser;
		if (BuiltYoung(cv))
			++nConvYoung;
		const float reach = ReachVictimMul(unit, cv.GetPos(ai.frame), d);
		if (reach <= 0.f)
			++nConvUnreach;
		const float v = (reach > 0.f) ? RetireValue(unit, cv, d, ePM, wageR, hz, lostM) * reach : 0.f;
		if (v > 0.f) {
			++nConvPriced;
			RqCand(cv.id, d, cv.GetPos(ai.frame), v, lostM);
		}
		if (v > bestConvV) {
			bestConvV = v;
			bestConvDef = d;
		}
		if (v > bestValue) {
			bestValue = v;
			@best = cv;
			bestDef = d;
			bestLostM = lostM;
			@bestLostFor = cv;
		}
	}
	// Construction turrets, on the same law again: build power per cell of
	// ground, against the densest turret we could build. The load test is what
	// keeps this off the reclaim-rebuild loop -- denser turrets we already own
	// must be carrying what the fleet is actually lathing plus this one's
	// share before the basic one is scrap.
	int nLathe = 0, nLatheDwarf = 0, nLatheCovered = 0;
	float bestLatheV = 0.f;
	int bestLatheDef = -1;
	for (uint i = 0; i < gOwnNano.length(); ++i) {
		CCircuitUnit@ nt = gOwnNano[i];
		if (nt is null)
			continue;
		if (ReclaimClaimed(nt.id, unit.id))
			continue;
		const int d = int(nt.circuitDef.id);
		const float mine = LatheCellBP(d);
		if (mine <= 0.f)
			continue;
		++nLathe;
		if (!LatheObsoleteOnArrival(d))
			continue;
		++nLatheDwarf;
		if (DenserLatheStandingBP(d)
				< BusyNanoBP() + Catalog::gBuildPower[d])
			continue;
		++nLatheCovered;
		const float rchN = ReachVictimMul(unit, nt.GetPos(ai.frame), d);
		const float v = (rchN > 0.f) ? RetireValue(unit, nt, d, ePM, wageR, hz) * rchN : 0.f;
		if (v > bestLatheV) {
			bestLatheV = v;
			bestLatheDef = d;
		}
		if (v > bestValue) {
			bestValue = v;
			@best = nt;
			bestDef = d;
		}
	}
	// Where the obsolete-eco retirement dies, once a minute (apexearth
	// 2026-09-12: "we aren't reclaiming obsolete eco so we pretty easily run
	// out of room").
	if (ai.frame >= gNextReclObsLog) {
		gNextReclObsLog = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: reclobs t=" + ai.teamId
			+ " gen=" + nGen + "/" + nGenDwarf + "/" + nGenFree + "/" + nGenPriced + " zero(reach,young,buys,gain)=" + gRgReach0 + "," + gRgYoung + "," + gRgBuys + "," + gRgGain0
			+ " best=" + ((bestGenDef >= 0) ? Catalog::Def(bestGenDef).GetName() : "-")
			+ ":" + formatFloat(bestGenV * 1000.f, "", 0, 2)
			+ " conv=" + nConv + "/" + nConvDwarf + "/" + nConvDenser + "/" + nConvPriced
			+ " swap=" + nConvSwap + " young=" + nConvYoung + " unreach=" + nConvUnreach
			+ " claimedE=" + int(ClaimedConvE())
			+ " swapS=" + int(logSwapS) + " handBP=" + int(gDhBp)
			+ " spareE=" + int(SpareConvE())
			+ " best=" + ((bestConvDef >= 0) ? Catalog::Def(bestConvDef).GetName() : "-")
			+ ":" + formatFloat(bestConvV * 1000.f, "", 0, 2)
			+ " eFree=" + int(eFree) + " eShort=" + (eShort ? 1 : 0)
			+ " ePM=" + formatFloat(ePM, "", 0, 4)
			+ " crowd=" + formatFloat(PfCrowd(), "", 0, 2)
			+ " mpc=" + formatFloat(PfMetalPerCell(), "", 0, 2)
			+ " hz=" + int(hz) + " ratio=" + formatFloat(ratio, "", 0, 1)
			+ " bestEcell=" + formatFloat(ownBestEcell, "", 0, 2)
			+ " bestMcell=" + formatFloat(ownBestMcell, "", 0, 2)
			+ " lathe=" + nLathe + "/" + nLatheDwarf + "/" + nLatheCovered
			+ " best=" + ((bestLatheDef >= 0) ? Catalog::Def(bestLatheDef).GetName() : "-")
			+ ":" + formatFloat(bestLatheV * 1000.f, "", 0, 2)
			+ " bestLcell=" + formatFloat(gBestLcell, "", 0, 2)
			+ " busyBP=" + int(BusyNanoBP())
			+ " exec=" + gReclaimExecN + " chain=" + gRqChained + " chainStale=" + gRqStale);
	}
	// Defences: dominated by a much stronger one covering the same ground.
	// Neighbours from a grid, not every tower against every other: the
	// pairwise walk was turrets^2 distance tests per election.
	DefGridBuild();
	const float dkHave = DefenceValue();
	const float dkTgt = DefenceTarget();
	for (uint i = 0; i < gProtUnit[PROT_DEF].length(); ++i) {
		CCircuitUnit@ g = gProtUnit[PROT_DEF][i];
		if (g is null)
			continue;
		if (ReclaimClaimed(g.id, unit.id))
			continue;
		const int d = gProtDefId[PROT_DEF][i];
		bool dominated = false;
		gDefGrid.Query(gProtPos[PROT_DEF][i].x, gProtPos[PROT_DEF][i].z, gDefGridMaxR);
		for (uint q = 0; q < gDefGrid.hit.length(); ++q) {
			const uint j = uint(gDefGrid.hit[q]);
			if ((i == j) || (j >= gProtDefId[PROT_DEF].length()))
				continue;
			const int d2 = gProtDefId[PROT_DEF][j];
			// COVERS THE SAME GROUND, in the BETTER tower's own reach rather
			// than a flat 400 elmos. apexearth 2026-08-27: reclaim the lesser
			// defence "only where a better one already stands". A T2 gun
			// out-ranges a T1 tower by more than 400, so the successor was
			// standing over ground the flat radius said it did not cover and
			// the T1 underneath it never retired.
			if (Catalog::Def(d2) is null)
				continue;
			const float reach2 = (Catalog::gMaxRange[d2] > 400.f)
					? Catalog::gMaxRange[d2] : 400.f;
			if ((Catalog::Def(d2).power >= ratio * Catalog::Def(d).power)
				&& (gProtPos[PROT_DEF][i].distance2D(gProtPos[PROT_DEF][j]) < reach2))
			{
				dominated = true;
				break;
			}
		}
		// ...or the PERIMETER HAS GROWN PAST IT. apexearth: "as our base grows,
		// reclaim old defenses as needed and extend defense outwards." The
		// defence sites are already chosen on the rim of what we own -- the
		// measured problem is that the base then grows around them, so a tower
		// sited on the edge ends up 150-300 elmos inside it and is guarding
		// ground that is now interior. Retiring it is what funds the post at
		// the new edge; the auction picks that site on its own.
		//
		// "Whenever the rim has moved past it" is his ruling (2026-08-27), so
		// there is no still-covers-something clause. Depth is measured in the
		// tower's OWN reach, so a long gun has to be far deeper in than a
		// light one before it counts as stranded, and it is a share of the
		// rim as well so it means the same thing on a small base and a large.
		bool stranded = false;
		// WALL MODE: the tower retires when its fire can no longer even REACH
		// the wall on its own bearing -- it contributes nothing to the
		// perimeter fight, which is the whole of a wall tower's job
		// (apexearth 2026-08-30: "older towers in the back can eventually be
		// reclaimed as we push outwards"). No stake gate: the replacement is
		// a wall slot by construction, so the reclaim-then-resite-DEEPER loop
		// that gate was built against cannot recur here.
		if (!dominated && (ai.GetTunable("apex_wall", TUNE_WALL) > 0.f)) {
			if (WallStands()) {
				const float rrW = (Catalog::gMaxRange[d] > 1.f)
						? Catalog::gMaxRange[d] : 500.f;
				// A quantum of margin: the wall steps outward in WALL_QUANT
				// increments, and one ordinary step must not retire a tower
				// finished on the previous line. And the new line must be
				// STANDING first (WallAheadHeld) -- without that the wall's
				// own growth put the guns on a build-reclaim treadmill.
				stranded = (WallRimDist(gProtPos[PROT_DEF][i])
						< -(rrW + WALL_QUANT))
					&& WallAheadHeld(gProtPos[PROT_DEF][i]);
			}
		} else if (!dominated && gPfRimOk) {
			const AIFloat3 tp = gProtPos[PROT_DEF][i];
			const float rimHere = PfRimAt(tp);
			const float deep = -PfRimDist(tp);
			const float rr = (Catalog::gMaxRange[d] > 1.f)
					? Catalog::gMaxRange[d] : 500.f;
			// ...AND IT MUST BE GUARDING NOTHING. A heavy gun is the most
			// attractive candidate here by construction -- the refund rises
			// with cost -- so an interior test on its own retires the base's
			// main weapon and the auction re-sites it wherever it next scores,
			// which can be deeper in than it started (apexearth: "just saw us
			// reclaim a doomsday gun and then make one further behind in our
			// base"). Measured over two 60-minute games: 1,694 and 1,645
			// decisions to reclaim a cordoom.
			//
			// A cover-versus-threat test does NOT catch this: threat in a quiet
			// interior reads ~0, so removing the gun trivially "leaves the
			// ground covered". The honest question is whether the turret is
			// doing work, and the measure of that is the metal standing inside
			// its reach. Compared against its own price, so nothing is chosen:
			// a turret guarding less than it is worth is not paying for
			// itself; one standing over the base is, wherever the rim has got
			// to.
			stranded = (rimHere > rr) && (deep > rr)
					&& (PfStakeAt(tp, rr) <= Catalog::gCostM[d]);
		}
		if (!dominated && !stranded)
			continue;
		const float rchD = ReachVictimMul(unit, gProtPos[PROT_DEF][i], d);
		const float v = (rchD > 0.f) ? RetireValue(unit, g, d, ePM, wageR, hz) * rchD : 0.f;
		if ((v > bestValue)
			&& (DefRetireRefused(g, d, gProtPos[PROT_DEF][i], dkHave, dkTgt) == 0)) {
			bestValue = v;
			@best = g;
			bestDef = d;
		}
	}
	// AN IDLE NANO TURRET IS METAL BACK (his 10-19: "reclaiming or moving nano turrets to more useful places is
	// great"; ~50 a team stood late in his Odderon game, each a unit the engine runs all game). Idle past the
	// horizon a reclaim pays back on, it is priced like an idle plant; one the lift is moving is not.
	if (!EcoDangerNear() && (ai.GetTunable("apex_reclaim_idle_nano", TUNE_RECLAIM_IDLE_NANO) > 0.f)) {
		// ...SOONER WHILE THE HOST LAGS (apex_lag_reclaim; his 10-22: "when the host is lagging, reclaim nano turrets
		// which are idle"). Every unit the engine runs is a share of the lag; on the lag ladder (0-3) an idle turret's
		// keep is worth that much less, so the idle time a reclaim waits for falls with it: hz at no lag, a quarter
		// at the worst.
		float idleS = hz;
		if (ai.GetTunable("apex_lag_reclaim", TUNE_LAG_RECLAIM) > 0.f)
			idleS = hz / (1.f + Perf::gLagSev);
		for (uint ni = 0; (ni < gOwnNano.length()) && (ni < gOwnNanoWorkAt.length()); ++ni) {
			CCircuitUnit@ nu = gOwnNano[ni];
			if ((nu is null) || (nu.circuitDef is null))
				continue;
			if (float(ai.frame - gOwnNanoWorkAt[ni]) < idleS * float(SECOND))
				continue;
			if (InLiftJob(nu) || ReclaimClaimed(nu.id, unit.id))
				continue;
			const int nd = int(nu.circuitDef.id);
			const float rchI = ReachVictimMul(unit, nu.GetPos(ai.frame), nd);
			const float v = (rchI > 0.f) ? RetireValue(unit, nu, nd, ePM, wageR, hz) * rchI : 0.f;
			if (v > bestValue) {
				bestValue = v;
				@best = nu;
				bestDef = nd;
			}
		}
	}
	// A PLANT THE CORE HAS SWALLOWED MOVES TO THE RIM, new one first
	// (apexearth 2026-09-17). Its footprint and the doorway held open
	// through the block are turret ground, worth what the base puts on a
	// cell, realized to the extent the ground beyond its doorway and off
	// both flanks is full -- nothing at the rim, so a moved plant stays put
	// until the block grows past it. With no twin standing this is a PLANT
	// want at the rim priced by that room; once a freer twin stands, the
	// walled one is the reclaim. Neither retires the def.
	bool moving = false;
	CCircuitUnit@ idlePlant = null;
	float idleGain = 0.f;
	if (!EcoDangerNear()) {
		for (uint fi = 0; fi < Factory::gFacUnits.length(); ++fi) {
			CCircuitUnit@ f = Factory::gFacUnits[fi];
			if ((f is null) || (f.circuitDef is null))
				continue;
			const int fd = int(f.circuitDef.id);
			// A PLANT IN SOMEBODY'S WAY (his 10-22 hosted game: an unused T1 lab in an ally's open lane). An idle plant,
			// air plants included, standing on a street -- ours or an in-process ally's (ai.InAnyBaseLane) -- or in an
			// ally factory's door (AllyLaneHit) is worth the ground it frees, priced as a plant walled in whole, and
			// loses nothing by going: no twin is asked for. apex_lane_reclaim 0 is the old market.
			if ((ai.GetTunable("apex_lane_reclaim", TUNE_LANE_RECLAIM) > 0.f) && (Catalog::gBuildsList[fd].length() > 0)
				&& !LineWorking(f) && !ReclaimClaimed(f.id, unit.id))
			{
				const int born0 = BuiltFrameOf(f);
				const float win0 = ai.GetTunable("apex_replant_window_s", TUNE_REPLANT_WINDOW_S);
				const AIFloat3 lp = f.GetPos(ai.frame);
				const float lh = float((Catalog::gFootX[fd] > Catalog::gFootZ[fd])
						? Catalog::gFootX[fd] : Catalog::gFootZ[fd]) * 8.f;
				bool inWay = false;
				if (!((born0 > 0) && (float(ai.frame - born0) < win0 * float(SECOND)))) {
					const array<AIFloat3> pts = {lp, lp + AIFloat3(-lh, 0.f, -lh), lp + AIFloat3(lh, 0.f, -lh),
							lp + AIFloat3(-lh, 0.f, lh), lp + AIFloat3(lh, 0.f, lh)};
					for (uint q = 0; (q < pts.length()) && !inWay; ++q)
						inWay = ai.InAnyBaseLane(pts[q]) || AllyLaneHit(pts[q], AIFloat3(0.f, 0.f, 0.f), true);
				}
				if (inWay) {
					// ONLY ITS OWN GROUND IS FREED: its doorway in a street is street, open whether it stands or not (read with
					// the doorway, our own T1 lab's 36 cells read 6,900 metal of room, 14 times the lab)
					const float lcells = float((Catalog::gAreaCells[fd] > 0) ? Catalog::gAreaCells[fd] : 1);
					const float lroom = PfMetalPerCell() * lcells * ai.GetTunable("apex_room_worth", TUNE_ROOM_WORTH);
					// ...AND ITS LINE GOES WITH IT: the army it would make over the horizon, as the planner prices a plant it
					// adds (the streets widened past our only T1 lab when T2 vehicles came, it read idle for a moment and
					// was reclaimed, and no T1 army was made again; his 12-14 watch)
					const float lline = PnArmyGain(fd) * hz;
					const float lspeed = Catalog::gSpeed[int(unit.circuitDef.id)];
					const float lwalk = (lspeed > 1.f) ? (unit.GetPos(ai.frame).distance2D(lp) / lspeed) : 60.f;
					const float lv = ((lroom - lline) / hz) / (1.f + (lwalk + Catalog::gCostM[fd] / 90.f) * wageR);
					AiLog("apex: plant-in-lane t=" + ai.teamId + " " + f.circuitDef.GetName()
						+ " at=" + int(lp.x) + "," + int(lp.z) + " room=" + int(lroom) + " line=" + int(lline)
						+ " reclaim v=" + formatFloat(lv, "", 0, 3) + " best=" + formatFloat(bestValue, "", 0, 3));
					if (lv > bestValue) {
						bestValue = lv;
						@best = f;
						bestDef = fd;
						moving = false;
					}
					continue;
				}
			}
			if (!LineWorking(f) && !ReclaimClaimed(f.id, unit.id)) {
				const AIFloat3 ip = f.GetPos(ai.frame);
				const float ig = IdlePlantGain(f, ePM, hz) * ReachVictimMul(unit, ip, fd);
				if (ig > 0.f) {
					const float ispeed = Catalog::gSpeed[int(unit.circuitDef.id)];
					const float iwalk = (ispeed > 1.f) ? (unit.GetPos(ai.frame).distance2D(ip) / ispeed) : 60.f;
					const float iv = ig / (1.f + (iwalk + Catalog::gCostM[fd] / 90.f) * wageR);
					if (ai.frame >= gNextIdlePlantLog) {
						gNextIdlePlantLog = ai.frame + 30 * SECOND;
						AiLog(Factory::T() + "apex: plant-idle-sale t=" + ai.teamId + " " + f.circuitDef.GetName()
							+ " #" + f.id + " idle=" + Brain::PlantIdleS(f.id) + " gain=" + formatFloat(ig, "", 0, 2)
							+ " v=" + formatFloat(iv, "", 0, 3) + " best=" + formatFloat(bestValue, "", 0, 3));
					}
					if (iv > bestValue) {
						bestValue = iv;
						@best = f;
						bestDef = fd;
						moving = false;
						@idlePlant = f;
						idleGain = ig;
						continue;
					}
				}
			}
			if (AirPlant(fd) || (Catalog::gBuildsList[fd].length() == 0))
				continue;
			if (ReclaimClaimed(f.id, unit.id))
				continue;
			{
				const int born = BuiltFrameOf(f);
				const float win = ai.GetTunable("apex_replant_window_s",
						TUNE_REPLANT_WINDOW_S);
				if ((born > 0) && (float(ai.frame - born) < win * float(SECOND)))
					continue;
			}
			const float enc = PlantEnclosure(f);
			if (enc <= 0.f)
				continue;
			const float pitch = Lattice::FootPitch(fd);
			const float ah = float((Catalog::gFootX[fd] > Catalog::gFootZ[fd])
					? Catalog::gFootX[fd] : Catalog::gFootZ[fd]) * 8.f;
			const float doorCells = NanoRange() * 2.f * (ah + pitch) / 256.f;
			const float cells = float((Catalog::gAreaCells[fd] > 0) ? Catalog::gAreaCells[fd] : 1);
			const float room = enc * PfMetalPerCell() * (cells + doorCells)
					* ai.GetTunable("apex_room_worth", TUNE_ROOM_WORTH);
			const AIFloat3 fp = f.GetPos(ai.frame);
			const float speed = Catalog::gSpeed[int(unit.circuitDef.id)];
			// The twin: a finished plant of the same def that stands freer
			// than this one, or one still coming (then nothing to do yet).
			// A freer twin replaces it only as PlantReplaces says; until then it is still coming.
			const float latheHere = PlantLathe(f);
			CCircuitUnit@ twin = null;
			bool coming = false;
			for (uint gi = 0; gi < Factory::gFacUnits.length(); ++gi) {
				CCircuitUnit@ g = Factory::gFacUnits[gi];
				if ((g is null) || (g is f) || (g.circuitDef is null)
					|| (int(g.circuitDef.id) != fd))
					continue;
				if (PlantEnclosure(g) >= enc)
					continue;
				if (PlantReplaces(g, f, latheHere))
					@twin = g;
				else
					coming = true;
			}
			for (uint ci = 0; (twin is null) && (ci < ComLen()); ++ci)
				coming = coming || ((gComDef[ci] == fd) && (gComState[ci] != CS_FINISHED));
			if (twin !is null) {
				const float walkSec = (speed > 1.f)
						? (unit.GetPos(ai.frame).distance2D(fp) / speed) : 60.f;
				// The plant's own metal is a transfer, not a gain: the twin it
				// pays for already stands (his watched seat gantry, 11%
				// enclosed, reclaimed at v=0.038 with cost as the gain).
				const float gain = room / hz;
				const float v = gain / (1.f + (walkSec + Catalog::gCostM[fd] / 90.f) * wageR);
				AiLog("apex: plant-walled t=" + ai.teamId + " " + f.circuitDef.GetName()
					+ " at=" + int(fp.x) + "," + int(fp.z)
					+ " enc=" + formatFloat(enc, "", 0, 2)
					+ " room=" + int(room) + " twin=#" + twin.id
					+ " lathe=" + int(PlantLathe(twin)) + "/" + int(latheHere)
					+ " reclaim v=" + formatFloat(v, "", 0, 3)
					+ " best=" + formatFloat(bestValue, "", 0, 3));
				if (v > bestValue) {
					bestValue = v;
					@best = f;
					bestDef = fd;
					moving = true;
				}
				continue;
			}
			if (coming || !unit.circuitDef.CanBuild(Catalog::Def(fd)))
				continue;
			// A move that does not buy back its own bill is not a move: a
			// near-worthless copy still goes up as the last want left after
			// refusals (his "second T2 bot lab and no gantry").
			if (gDupNanoBp < 0.f)
				gDupNanoBp = DupNanoBp();
			const float ringM = (gDupNanoBp > 0.f) ? (RingBPAt(fp) / gDupNanoBp) : 0.f;
			if (room <= Catalog::gCostM[fd] + ringM)
				continue;
			CCircuitDef@ mover = Catalog::Def(int(unit.circuitDef.id));
			const AIFloat3 rim = LatheSite(Catalog::Def(fd), mover, InteriorSite(fp, mover));
			if (!OnMap(rim) || (rim.distance2D(fp) < NanoRange()))
				continue;   // no rim to move to
			Want c;
			ValueOf(fd, room / hz, WalkSecTo(unit, rim),
					Catalog::gBuildPower[int(unit.circuitDef.id)], c);
			AiLog("apex: plant-walled t=" + ai.teamId + " " + f.circuitDef.GetName()
				+ " at=" + int(fp.x) + "," + int(fp.z)
				+ " enc=" + formatFloat(enc, "", 0, 2)
				+ " room=" + int(room)
				+ " copy at=" + int(rim.x) + "," + int(rim.z)
				+ " v=" + formatFloat(c.value, "", 0, 3)
				+ " best=" + formatFloat(w.value, "", 0, 3));
			if (c.value > w.value) {
				w = c;
				w.kind = WK_PLANT;
				@w.def = Catalog::Def(fd);
				w.pos = rim;
				NoteMoveWaived(fd);
			}
		}
	}
	if (w.kind == WK_PLANT)
		return w;
	if (best is null)
		return w;
	// One-shot metal amortized at the market's payback scale -- 60s priced a
	// single refund like a perpetual stream and it outbid every mex.
	const AIFloat3 gp = best.GetPos(ai.frame);
	const float speed = Catalog::gSpeed[int(unit.circuitDef.id)];
	const float walkSec = (speed > 1.f)
			? (unit.GetPos(ai.frame).distance2D(gp) / speed) : 60.f;
	w.kind = WK_RECLAIM;
	@w.def = Catalog::Def(bestDef);
	w.pos = gp;
	w.spotId = int(best.id);
	w.gain = (best is idlePlant) ? idleGain
			: RetireGain(best, bestDef, ePM, hz, (best is bestLostFor) ? bestLostM : 0.f);
	w.mCost = 1.f;
	w.tCost = (walkSec + Catalog::gCostM[bestDef] / 90.f) * wageR;
	w.value = bestValue;
	{
		const float hm = ReclaimHandMul(unit);
		w.gain *= hm;
		w.value *= hm;
	}
	@w.target = best;
	w.retire = !moving;
	return w;
}

// FREE A UNIT OUR OWN BASE HAS SEALED IN. Military::UpdateMoveTests proves the
// pen (motionless, then ordered to walk, then still motionless) and publishes
// the verdict; this prices it. apexearth 2026-08-27: "prevention is good, and
// then reclaim whichever is worth less" -- so the CHOICE between eating the
// wall and eating the trapped unit is made on cost, and only the gain differs:
// eating the wall puts the unit back in service, eating the unit does not.
//
// Terrain-penned units have no wall to blame (gPenWall 0) and are the unit case
// by construction -- a builder's lathe reaches over the lip the unit cannot
// walk over, so the metal comes home either way.
Want@ ProposeReclaimPenned(CCircuitUnit@ unit)
{
	Want w;
	if (ai.GetTunable("apex_unblock", TUNE_UNBLOCK) <= 0.f)
		return w;
	const float hzP = ai.GetTunable("apex_reclaim_amort", TUNE_RECLAIM_AMORT);
	const float hz = (hzP > 1.f) ? hzP : 300.f;
	const float wageP = WageOf(unit);
	const float speed = Catalog::gSpeed[int(unit.circuitDef.id)];
	const AIFloat3 here = unit.GetPos(ai.frame);
	float bestValue = 0.f;
	CCircuitUnit@ best = null;
	int bestDef = -1;
	float bestFree = 0.f;
	float bestFlow = 0.f;
	for (uint i = 0; i < Military::gPenVictim.length(); ++i) {
		CCircuitUnit@ victim = ai.GetTeamUnit(Military::gPenVictim[i]);
		if ((victim is null) || (victim.circuitDef is null))
			continue;
		// The commander may be the PENNED side of the trade -- the wall that
		// is eaten is a structure, never him (WallToEat).
		const int vd = int(victim.circuitDef.id);
		CCircuitUnit@ wall = null;
		int wd = -1;
		if (Military::gPenWall[i] != 0) {
			@wall = ai.GetTeamUnit(Military::gPenWall[i]);
			if ((wall !is null) && (wall.circuitDef !is null))
				wd = int(wall.circuitDef.id);
			else
				continue;   // the wall is already gone: the hole is walked, not the victim eaten
		}
		// WHICHEVER IS WORTH LESS. The unit is the only candidate when nothing
		// of ours is to blame, and the wall is never chosen when it costs more
		// than the unit it is trapping.
		CCircuitUnit@ eat = victim;
		int eatDef = vd;
		float freed = 0.f;   // metal put back in service by clearing the wall
		const bool comm = victim.circuitDef.IsRoleAny(Unit::Role::COMM.mask);
		if ((wall !is null) && (comm || (Catalog::gCostM[wd] < Catalog::gCostM[vd]))) {
			@eat = wall;
			eatDef = wd;
			freed = Catalog::gCostM[vd];
		} else if (comm) {
			continue;
		}
		if (ReclaimClaimed(eat.id, unit.id))
			continue;
		const AIFloat3 ep = eat.GetPos(ai.frame);
		if (!OnMap(ep))
			continue;
		// Metal back plus, when the wall goes, the unit that starts working
		// again -- both one-shot, so both amortized the same way every other
		// reclaim here is.
		// A jammed plant's output is a stream, not a refund: it is back the
		// moment either side of the trade is gone.
		const float gain = (Catalog::gCostM[eatDef] + freed) / hz + Military::gPenFlow[i];
		if (gain <= 0.f)
			continue;
		const float walkSec = (speed > 1.f) ? (here.distance2D(ep) / speed) : 60.f;
		const float v = gain
				/ (1.f + (walkSec + Catalog::gCostM[eatDef] / 90.f) * wageP);
		if (v > bestValue) {
			bestValue = v;
			@best = eat;
			bestDef = eatDef;
			bestFree = freed;
			bestFlow = Military::gPenFlow[i];
		}
	}
	if (best is null)
		return w;
	const AIFloat3 bp = best.GetPos(ai.frame);
	const float walkSec = (speed > 1.f) ? (here.distance2D(bp) / speed) : 60.f;
	w.kind = WK_RECLAIM;
	@w.def = Catalog::Def(bestDef);
	w.pos = bp;
	w.spotId = int(best.id);
	w.gain = (Catalog::gCostM[bestDef] + bestFree) / hz + bestFlow;
	w.mCost = 1.f;
	w.tCost = (walkSec + Catalog::gCostM[bestDef] / 90.f) * wageP;
	w.value = bestValue;
	{
		const float hm = ReclaimHandMul(unit);
		w.gain *= hm;
		w.value *= hm;
	}
	@w.target = best;
	return w;
}


// RECLAIM WHAT STANDS ON A METAL SPOT. apexearth 2026-09-20: a tower on a mex
// spot is reclaimed, whatever put it there. Spotted once, when the structure
// finishes, so the proposer walks a list that is nearly always empty.
array<Id> gSquatter;

void NoteSquatter(CCircuitUnit@ unit)
{
	const int d = int(unit.circuitDef.id);
	if (Catalog::gMobile[d] || (Catalog::gExtractsM[d] > 0.f) || Catalog::gNeedGeo[d])
		return;
	int mexD = -1;
	for (int i = 1; i <= Catalog::gDefCount; ++i) {
		if (Catalog::gAvailable[i] && (Catalog::gExtractsM[i] > 0.f)
			&& ((mexD < 0) || (Catalog::gCostM[i] < Catalog::gCostM[mexD])))
			mexD = i;
	}
	if (mexD < 0)
		return;
	const AIFloat3 p = unit.GetPos(ai.frame);
	// Footprints overlap when the centres are closer than the half-sum on
	// both axes; a square of slack so a flush neighbour is not a squatter.
	const float hx = 8.f * float(Catalog::gFootX[d] + Catalog::gFootX[mexD]) - SQUARE_SIZE;
	const float hz = 8.f * float(Catalog::gFootZ[d] + Catalog::gFootZ[mexD]) - SQUARE_SIZE;
	CacheSpots();
	gSpotGrid.Query(p.x, p.z, (hx > hz) ? hx : hz);
	for (uint q = 0; q < gSpotGrid.hit.length(); ++q) {
		const AIFloat3 sp = gAllSpots[uint(gSpotGrid.hit[q])];
		if ((abs(p.x - sp.x) >= hx) || (abs(p.z - sp.z) >= hz))
			continue;
		gSquatter.insertLast(unit.id);
		AiLog("apex: spot-squatter t=" + ai.teamId + " " + unit.circuitDef.GetName()
				+ " at=" + int(p.x) + "," + int(p.z) + " spot=" + int(sp.x) + "," + int(sp.z)
				+ " income=" + formatFloat(gAllSpotInc[uint(gSpotGrid.hit[q])] * LeastExtract() * IncomeMult(), "", 0, 2));
		return;
	}
}

Want@ ProposeReclaimSquatter(CCircuitUnit@ unit)
{
	Want w;
	if (gSquatter.length() == 0)
		return w;
	const float hzP = ai.GetTunable("apex_reclaim_amort", TUNE_RECLAIM_AMORT);
	const float horizon = (hzP > 1.f) ? hzP : 300.f;
	const float speed = Catalog::gSpeed[int(unit.circuitDef.id)];
	const AIFloat3 here = unit.GetPos(ai.frame);
	// The map's raw spot value times what a mex takes from it -- the same
	// metal/s the mex want prices (want_mex.as).
	const float incMul = LeastExtract() * IncomeMult();
	float bestValue = 0.f;
	CCircuitUnit@ best = null;
	for (uint i = 0; i < gSquatter.length(); ) {
		CCircuitUnit@ s = ai.GetTeamUnit(gSquatter[i]);
		if ((s is null) || (s.circuitDef is null)) {
			gSquatter[i] = gSquatter[gSquatter.length() - 1];
			gSquatter.removeLast();
			continue;
		}
		++i;
		if (ReclaimClaimed(s.id, unit.id))
			continue;
		const int d = int(s.circuitDef.id);
		const AIFloat3 gp = s.GetPos(ai.frame);
		float inc = 0.f;
		gSpotGrid.Query(gp.x, gp.z, BLOCKER_REACH);
		for (uint q = 0; q < gSpotGrid.hit.length(); ++q)
			if (gAllSpotInc[uint(gSpotGrid.hit[q])] > inc)
				inc = gAllSpotInc[uint(gSpotGrid.hit[q])];
		const float walkSec = (speed > 1.f) ? (here.distance2D(gp) / speed) : 60.f;
		Want c;
		c.kind = WK_RECLAIM;
		@c.def = Catalog::Def(d);
		c.pos = gp;
		c.spotId = int(s.id);
		// The spot's stream, freed, plus the metal back over the horizon.
		c.gain = inc * incMul + Catalog::gCostM[d] / horizon;
		c.mCost = 1.f;
		c.tCost = (walkSec + Catalog::gCostM[d] / 90.f) * WageOf(unit);
		c.value = c.gain / (c.mCost + c.tCost);
		if (c.value > bestValue) {
			bestValue = c.value;
			@best = s;
			w = c;
		}
	}
	if (best is null)
		return w;
	const float hm = ReclaimHandMul(unit);
	w.gain *= hm;
	w.value *= hm;
	@w.target = best;
	return w;
}

// METAL ON THE GROUND (his 2026-10-05: "add reclaim"): the richest wreck or
// metal feature near this hand, or a remembered wreck field, priced as the
// obsolete reclaim is -- its metal over the reclaim horizon against the walk and
// the eat time at the wage -- with the road's danger priced as a claim's. Ground
// a rez bot or another hand is already eating is left to it.
const int RCM_SPOT = -7;   // spotId of a ground-metal reclaim: no target unit
array<int> gRcmAskAt(32001, -999999);
array<AIFloat3> gRcmPos(32001, AIFloat3(-1.f, 0.f, -1.f));
array<float> gRcmM(32001, 0.f);
array<float> gRcmFieldM;
int gRcmFieldAt = -999999;
array<AIFloat3> gRcmBusy;
int gRcmBusyAt = -1;
array<int> gRcmRezId;
array<AIFloat3> gRcmRezPos;
array<int> gRcmRezAt;

void RcmNoteRez(CCircuitUnit@ u, IUnitTask@ t)
{
	if ((u is null) || (t is null) || (t.GetType() != Task::Type::BUILDER))
		return;
	const AIFloat3 p = t.GetBuildPos();
	if (!OnMap(p))
		return;
	const int id = int(u.id);
	for (uint i = 0; i < gRcmRezId.length(); ++i) {
		if (gRcmRezId[i] == id) {
			gRcmRezPos[i] = p;
			gRcmRezAt[i] = ai.frame;
			return;
		}
	}
	gRcmRezId.insertLast(id);
	gRcmRezPos.insertLast(p);
	gRcmRezAt.insertLast(ai.frame);
}

bool RcmBusy(const AIFloat3& in p, Id self)
{
	if (gRcmBusyAt != ai.frame) {
		gRcmBusyAt = ai.frame;
		gRcmBusy.resize(0);
		for (uint i = 0; i < gWorkers.length(); ++i) {
			CCircuitUnit@ u = gWorkers[i];
			if ((u is null) || (u.task is null) || (u.task.GetType() != Task::Type::BUILDER))
				continue;
			const int bt = int(u.task.GetBuildType());
			if ((bt == int(Task::BuildType::RECLAIM)) || (bt == int(Task::BuildType::RESURRECT)))
				gRcmBusy.insertLast(u.task.GetBuildPos());
		}
		// Rez bots never reach Decide, so their jobs are noted as handed out.
		for (uint i = 0; i < gRcmRezId.length(); ) {
			if (ai.frame - gRcmRezAt[i] > Builder::WRECK_TIMEOUT) {
				gRcmRezId.removeAt(i);
				gRcmRezPos.removeAt(i);
				gRcmRezAt.removeAt(i);
				continue;
			}
			gRcmBusy.insertLast(gRcmRezPos[i]);
			++i;
		}
	}
	const float r = 2.f * Builder::WRECK_RADIUS;
	for (uint i = 0; i < gRcmBusy.length(); ++i) {
		if (OnMap(gRcmBusy[i]) && (gRcmBusy[i].distance2D(p) < r))
			return true;
	}
	return false;
}

Want@ ProposeReclaimMetal(CCircuitUnit@ unit)
{
	Want w;
	if (Builder::IsRezzer(unit))
		return w;
	// A wreck keeps; its metal reclaimed into a spilling bank is thrown away.
	if (MetalWasting()) {
		++gRcmFullSkip;
		return w;
	}
	const int ud = int(unit.circuitDef.id);
	const float rate = Catalog::gBuildPower[ud] * (7.f / 80.f);
	const float speed = Catalog::gSpeed[ud];
	const int id = int(unit.id);
	if ((rate <= 0.f) || (speed <= 1.f) || (id < 0) || (id >= int(gRcmAskAt.length())))
		return w;
	const AIFloat3 here = unit.GetPos(ai.frame);
	// One feature sweep per hand per ten seconds: the sweep walks every feature
	// in the radius, trees included.
	if (ai.frame - gRcmAskAt[id] >= 10 * SECOND) {
		gRcmAskAt[id] = ai.frame;
		gRcmPos[id] = Builder::BestWreckAt(here, Builder::WRECK_RICH_R, 1.f);
		gRcmM[id] = (gRcmPos[id].x >= 0.f)
				? ai.GetWreckValueAt(gRcmPos[id], Builder::WRECK_RADIUS) : 0.f;
	}
	if (ai.frame - gRcmFieldAt >= 10 * SECOND) {
		gRcmFieldAt = ai.frame;
		gRcmFieldM.resize(Builder::gFieldPos.length());
		for (uint i = 0; i < Builder::gFieldPos.length(); ++i)
			gRcmFieldM[i] = ai.GetWreckValueAt(Builder::gFieldPos[i], Builder::WRECK_RADIUS);
	}
	const bool comm = unit.circuitDef.IsRoleAny(Unit::Role::COMM.mask);
	const float hz = ai.GetTunable("apex_reclaim_amort", TUNE_RECLAIM_AMORT);
	const float horizon = (hz > 1.f) ? hz : 300.f;
	const float wage = WageOf(unit);
	const uint nF = (gRcmFieldM.length() < Builder::gFieldPos.length())
			? gRcmFieldM.length() : Builder::gFieldPos.length();
	AIFloat3 bestP;
	float bestV = 0.f;
	for (uint c = 0; c <= nF; ++c) {
		const AIFloat3 p = (c == 0) ? gRcmPos[id] : Builder::gFieldPos[c - 1];
		const float m = (c == 0) ? gRcmM[id] : gRcmFieldM[c - 1];
		if ((m <= 0.f) || !OnMap(p))
			continue;
		const float f = comm ? ComRaidF(unit, p) : 1.f;
		const float walk = here.distance2D(p) / speed;
		const float eat = m / rate;
		float gain = m / horizon;
		gain *= MRealizeShare(m / (walk + eat), walk + eat);
		gain *= 1.f - TripRiskFrom(here, p) * f;
		const float v = gain / (1.f + (walk + eat) * wage);
		if (v <= bestV)
			continue;
		// The engine-backed refusals only for a would-be winner. Hot ground the
		// executor refuses a constructor; the commander goes where nothing
		// there can kill him.
		if (NearBlocked(p) || NearConDeath(p) || RcmBusy(p, unit.id)
			|| (SpotHot(p) && !(comm && (f < 1.f))))
			continue;
		bestV = v;
		bestP = p;
		w.gain = gain;
		w.mCost = 1.f;
		w.tCost = (walk + eat) * wage;
		w.walkSec = walk;
	}
	if ((bestV <= 0.f) || !Builder::RezReaches(unit, bestP)) {
		w.value = 0.f;
		return w;
	}
	w.kind = WK_RECLAIM;
	w.pos = bestP;
	w.spotId = RCM_SPOT;
	w.value = bestV * ReclaimHandMul(unit);
	++gRcmProposed;
	return w;
}

}  // namespace Market
