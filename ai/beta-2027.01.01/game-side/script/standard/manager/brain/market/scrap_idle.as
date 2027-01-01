// AN IDLE UNIT IS METAL BACK (scrap_idle.as), and every unit costs the game frame time: gUkPrice, the metal one more
// body costs while the host lags (upkeep.as). Gone, a unit gives its metal, less what a full bank spills, plus that
// price; kept, it is worth its metal at its own worth over our best unit's (whole for a flyer: its flight is not in
// that score), and as much again for work it may be on, less the longer it has stood. An idle turret is judged the same way. What is out of the turrets' reach and has nothing to do comes home to them.
namespace Market {

array<Id> gSiId;
array<AIFloat3> gSiPos;
array<int> gSiSince, gSiSeen;
int gSiBusy = 0, gSiCalled = 0, gSiNext = 0, gSiN = 0, gSiLogAt = 0, gSiFrom = 0;
float gSiM = 0.f;

int SiIdle(Id id, const AIFloat3& in p)
{
	const int k = gSiId.find(id);
	if (k < 0) {
		gSiId.insertLast(id); gSiPos.insertLast(p);
		gSiSince.insertLast(ai.frame); gSiSeen.insertLast(ai.frame);
		return 0;
	}
	gSiSeen[k] = ai.frame;
	if (gSiPos[k].distance2D(p) > 700.f) {
		gSiPos[k] = p;
		gSiSince[k] = ai.frame;
	}
	return ai.frame - gSiSince[k];
}

void ScrapIdleUnits()
{
	if ((ai.frame < gSiNext) || !Builder::gHomeSet)
		return;
	gSiNext = ai.frame + int(15.f * float(SECOND) / (1.f + Perf::gLagSev));
	const float best = OwnedBestUnitWorth();
	const float back = 1.f - MFullW();
	const bool danger = EcoDangerNear();
	const float hzR = ai.GetTunable("apex_reclaim_amort", TUNE_RECLAIM_AMORT);
	const float hz = (hzR > 1.f) ? hzR : 300.f;
	array<CCircuitUnit@> eat;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gMobile[d] || Catalog::gBuilder[d] || (Catalog::gPower[d] <= 1.f) || (Catalog::gCostM[d] <= 0.f)
			|| (Catalog::Def(d).count <= 0))
			continue;
		const float cost = Catalog::gCostM[d];
		const float own = LineUnitWorth(d);
		const float keep = cost * ((!Catalog::gFlyer[d] && (best > 0.f) && (own < best)) ? own / best : 1.f);
		const float gone = cost * back + gUkPrice;
		array<CCircuitUnit@>@ us = ai.GetOwnUnitsOfDef(Catalog::Def(d), Builder::gHomePos, 0.f);
		for (uint i = 0; (us !is null) && (i < us.length()); ++i) {
			if (us[i] is null)
				continue;
			// a unit on a job, holding a line included, is not idle however still it stands: its clock starts over
			if ((us[i].task !is null) && (us[i].task.GetType() != Task::Type::IDLE)) {
				++gSiBusy;
				continue;
			}
			const float idleS = float(SiIdle(us[i].id, us[i].GetPos(ai.frame))) / float(SECOND);
			if ((idleS > 0.f) && !danger && (gone * idleS > keep * (idleS + hz)))
				eat.insertLast(us[i]);
		}
	}
	for (uint i = 0; (i < gOwnNano.length()) && (i < gOwnNanoWorkAt.length()) && !danger; ++i) {
		CCircuitUnit@ nu = gOwnNano[i];
		if ((nu is null) || (nu.circuitDef is null) || InLiftJob(nu))
			continue;
		const float cost = Catalog::gCostM[int(nu.circuitDef.id)];
		// the clock is read once in ten passes (LiftSample), and an order still on its way to a lagging host reads as no
		// work: neither is idle time. At full lag a turret that never stopped working came up between two reads
		const float idleS = float(ai.frame - gOwnNanoWorkAt[i]) / float(SECOND) - 10.f * float(Perf::Stretch())
				- ai.GetOrderLagSec();
		if ((idleS <= 0.f) || ((cost * back + gUkPrice) * idleS <= cost * (idleS + hz)))
			continue;
		if (BuiltYoung(nu) || ReclaimClaimed(nu.id, nu.id) || (ai.GetResUse(nu, false) > 0.f) || (ai.LatheJobRate(nu) != 0.f))
			continue;
		eat.insertLast(nu);
	}
	for (uint k = 0; k < gSiId.length(); ) {
		if (gSiSeen[k] == ai.frame) {
			++k;
			continue;
		}
		gSiId.removeAt(k); gSiPos.removeAt(k); gSiSince.removeAt(k); gSiSeen.removeAt(k);
	}
	// each pass starts where the last stopped: the ones out of every turret's reach do not hold up the rest
	const uint n = eat.length();
	const int share = int((n < OBS_PASS_MAX) ? n : OBS_PASS_MAX);
	for (uint i = 0; (i < n) && (i < OBS_PASS_MAX); ++i) {
		CCircuitUnit@ u = eat[uint(gSiFrom++) % n];
		const int d = int(u.circuitDef.id);
		if (ai.TurretsReclaim(u, int((30.f + Catalog::gBuildTime[d] / 200.f) * float(SECOND)), share) == 0) {
			if (Catalog::gMobile[d] && ((u.task is null) || (u.task.GetType() == Task::Type::IDLE))
				&& (gOwnNano.length() > 0) && (gOwnNano[0] !is null)) {
				u.CmdMoveTo(gOwnNano[0].GetPos(ai.frame));
				++gSiCalled;
			}
			continue;
		}
		++gSiN;
		gSiM += Catalog::gCostM[d];
		AiLog("apex: scrap-idle t=" + ai.teamId + " " + u.circuitDef.GetName() + " #" + u.id
			+ " m=" + int(Catalog::gCostM[d]) + " body=" + int(gUkPrice));
	}
	if (ai.frame >= gSiLogAt) {
		gSiLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: scrap-idle-stat t=" + ai.teamId + " units=" + gSiId.length() + " busy=" + gSiBusy + " priced=" + n
			+ " ordered=" + gSiN + " called=" + gSiCalled + " m=" + int(gSiM) + " best=" + formatFloat(best, "", 0, 3)
			+ " sev=" + formatFloat(Perf::gLagSev, "", 0, 1) + " danger=" + (danger ? 1 : 0));
	}
	gSiBusy = 0;
}

}  // namespace Market
