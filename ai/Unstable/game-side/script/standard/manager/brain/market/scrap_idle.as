// AN IDLE UNIT IS METAL BACK (scrap_idle.as): a unit standing in turret reach at home does nothing, and every unit
// costs the game frame time. Its metal in the best unit our plants make is worth (1 - full bank) x best; kept, it is
// worth its own, less the longer it has stood: own x horizon / idle. The turrets eat it once the first is more.
namespace Market {

array<Id> gSiId;
array<AIFloat3> gSiPos;
array<int> gSiSince, gSiSeen;
int gSiNext = 0, gSiN = 0, gSiLogAt = 0, gSiFrom = 0;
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
	gSiNext = ai.frame + 15 * SECOND;
	const float best = OwnedBestUnitWorth() * (1.f - MFullW());
	const bool danger = EcoDangerNear();
	const float hzR = ai.GetTunable("apex_reclaim_amort", TUNE_RECLAIM_AMORT);
	const float hz = ((hzR > 1.f) ? hzR : 300.f) / (1.f + Perf::gLagSev);
	array<CCircuitUnit@> eat;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gMobile[d] || Catalog::gBuilder[d] || (Catalog::gPower[d] <= 1.f) || (Catalog::gCostM[d] <= 0.f)
			|| (Catalog::Def(d).count <= 0))
			continue;
		const float own = LineUnitWorth(d);
		array<CCircuitUnit@>@ us = ai.GetOwnUnitsOfDef(Catalog::Def(d), Builder::gHomePos, 0.f);
		for (uint i = 0; (us !is null) && (i < us.length()); ++i) {
			if (us[i] is null)
				continue;
			const float idleS = float(SiIdle(us[i].id, us[i].GetPos(ai.frame))) / float(SECOND);
			if ((idleS > 0.f) && !danger && (best * idleS > own * hz))
				eat.insertLast(us[i]);
		}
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
		if (ai.TurretsReclaim(u, int((30.f + Catalog::gBuildTime[d] / 200.f) * float(SECOND)), share) == 0)
			continue;
		++gSiN;
		gSiM += Catalog::gCostM[d];
		AiLog("apex: scrap-idle t=" + ai.teamId + " " + u.circuitDef.GetName() + " #" + u.id
			+ " own=" + formatFloat(LineUnitWorth(d), "", 0, 3) + " best=" + formatFloat(best, "", 0, 3));
	}
	if (ai.frame >= gSiLogAt) {
		gSiLogAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: scrap-idle-stat t=" + ai.teamId + " units=" + gSiId.length() + " priced=" + n
			+ " ordered=" + gSiN + " m=" + int(gSiM) + " best=" + formatFloat(best, "", 0, 3)
			+ " sev=" + formatFloat(Perf::gLagSev, "", 0, 1) + " danger=" + (danger ? 1 : 0));
	}
}

}  // namespace Market
