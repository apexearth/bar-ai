namespace Market {

// The share of a deferred return we expect to actually collect.
//
// HazardAt x ShortfallAt is already the per-second rate at which value here is
// destroyed net of what our turrets stop (coverage.as); over a horizon T that
// is the loss borne while waiting. T is the pipeline's own latency plus the
// time income needs to PAY for the thing -- so all three of his conditions
// price themselves without a threshold anywhere: battles lost feed the loss
// field, thin base defence raises the shortfall, and a lab we cannot afford
// waits longer and is discounted harder.
// The home risk is the same for every candidate in a frame; it is three
// cover queries, so it is not re-asked per rung.
int   gTsRiskFrame = -1;
float gTsRisk = 0.f;
float TechHomeRisk()
{
	if (gTsRiskFrame == ai.frame)
		return gTsRisk;
	gTsRiskFrame = ai.frame;
	gTsRisk = 0.f;
	if (ai.GetTunable("apex_tech_survival", TUNE_TECH_SURVIVAL) <= 0.f)
		return 0.f;
	// No army in the eco test (ArmyTarget is 0 there), so no siege: the discount taxed every long build -- the advanced
	// fusion most, ~0.78 to the fusion's 0.86 -- against a threat the test never sends.
	if (EcoOnly())
		return 0.f;
	if (!Builder::gHomeSet)
		return 0.f;
	const AIFloat3 home = Builder::gHomePos;
	if (!OnMap(home))
		return 0.f;
	// UNSCOUTED IS NOT SAFE. ShortfallAt says what share of the wave our guns
	// fail to stop, but it is computed against the enemy we can SEE -- with no
	// fix on them it reads 0 and a long-payback lab prices as risk-free
	// exactly when we know least (apexearth: "theres lots of unknowns, if we
	// don't know the enemy strength then we shouldn't be making a T2 lab...
	// we need scouts"). Blind, our cover proves nothing, so it counts for
	// nothing. This deliberately touches ONLY the tech price -- the same prior
	// applied inside HazardAt repriced every want in the game and cost 87% of
	// our standing army (measured, 6 games).
	const float shortH = Front::FoeKnown() ? ShortfallAt(home) : 1.f;
	float risk = HazardAt(home) * shortH;
	// The siege prior stands whether or not anything has been seen; it is the
	// term that says a big economy with no army is a target.
	// TUNE_CALIB_RISK: our own structures' measured death rate at home stands in for the prior (calib.as)
	const float siege = CalibRiskOn() ? CalibRateAt(1, home) : (SiegeRisk(home) * shortH);
	if (siege > risk)
		risk = siege;
	gTsRisk = risk;
	return risk;
}

float TechSurvival(int defId, float askerBP)
{
	const float risk = TechHomeRisk();
	if (risk <= 0.f)
		return 1.f;
	float T = PipeLatencySec(defId, askerBP);
	// Same affordability the lathe actually sees (see ValueOf's feedSec):
	// half the bank is spendable now, the rest waits on income.
	const float inc = Eco::MInc();
	if (inc > 0.1f) {
		const float payS = (Catalog::gCostM[defId]
				- Eco::MCur() * 0.5f) / inc;
		if (payS > 0.f)
			T += payS;
	}
	return 1.f / (1.f + risk * T);
}

// Upgrade a spot we hold: gain is the extraction delta on the spot's real
// income. Pure arithmetic; capability comes free from BuildsOf.
// WHICH OF OUR CONSTRUCTORS CAN UPGRADE AN EXTRACTOR AT ALL, named once so a
// tool never has to guess it from a def name. apexearth wants the audit to
// fail when the cons that COULD be upgrading mexes are doing something else,
// and "which cons are those" is a build-graph question, not a naming one.
bool gUpConsLogged = false;
void LogUpgradeCons()
{
	if (gUpConsLogged || (Catalog::gDefCount <= 0))
		return;
	// The BASIC extractor's yield, read off the defs -- an "upgrade" is any
	// extractor that beats it. gExtractsM is the engine's extractsMetal, a
	// small float (a T1 mex is thousandths), not a multiplier, so a hardcoded
	// bar of 1.0 matched nothing and this line never printed once.
	float baseYield = -1.f;
	for (int e = 1; e <= Catalog::gDefCount; ++e) {
		if (!Catalog::gAvailable[e] || (Catalog::gExtractsM[e] <= 0.f))
			continue;
		if ((baseYield < 0.f) || (Catalog::gExtractsM[e] < baseYield))
			baseYield = Catalog::gExtractsM[e];
	}
	if (baseYield < 0.f)
		return;
	string names = "";
	int n = 0;
	for (int b = 1; b <= Catalog::gDefCount; ++b) {
		if (!Catalog::gMobile[b] || !Catalog::gBuilder[b])
			continue;
		const array<int>@ bl = Catalog::gBuildsList[b];
		bool canUp = false;
		for (uint q = 0; q < bl.length(); ++q) {
			// An extractor that outyields the basic one is an UPGRADE.
			if (Catalog::gExtractsM[bl[q]] > baseYield) {
				canUp = true;
				break;
			}
		}
		if (!canUp)
			continue;
		if (n > 0)
			names += ",";
		names += Catalog::Def(b).GetName();
		++n;
	}
	if (n <= 0)
		return;
	gUpConsLogged = true;
	AiLog(Factory::T() + "apex: upcons " + names);
}

// ONE HAND PER EXTRACTOR (apexearth 2026-09-30: the upgrade crew all walked to
// the same one -- "they'll just walk themselves into dangerous situations").
// A spot whose upgrade already has a hand is not offered again; each hand is
// priced onto its own, with its own walk and its own danger.
int gUpBusySkips = 0;
array<AIFloat3> gUpBusyPos;
int gUpBusyAt = -1;
bool UpgradeUnderway(const AIFloat3& in spot)
{
	if (gUpBusyAt != ai.frame) {
		gUpBusyAt = ai.frame;
		gUpBusyPos.resize(0);
		for (uint i = 0; i < Requests::gLive.length(); ++i) {
			IUnitTask@ t = Requests::gLive[i];
			if ((t is null) || t.IsDead() || (t.buildDef is null)
					|| (Catalog::gExtractsM[int(t.buildDef.id)] <= 0.f))
				continue;
			if (Requests::Workers(t) > 0)
				gUpBusyPos.insertLast(t.GetBuildPos());
		}
	}
	for (uint i = 0; i < gUpBusyPos.length(); ++i) {
		if (gUpBusyPos[i].distance2D(spot) <= Requests::SAME_SITE) {
			++gUpBusySkips;
			return true;
		}
	}
	return false;
}

// AN UPGRADE THAT DIES BEFORE ITS FRAME STANDS is refused at that spot for a
// while, doubling each time: the owner upgrading its own extractor there, or a
// spot our hands cannot reach, took one T2 hand 39 elections in a row.
// Under apex_live_not_ban: no doubling, and a drop under threat lifts the moment the threat
// there is gone.
array<AIFloat3> gUpDropPos;
array<int> gUpDropN;
array<int> gUpDropUntil;
array<bool> gUpDropHot;
bool UpSiteHot(const AIFloat3& in at)
{
	return Builder::SiteHot(at) || SpotHot(at);
}
void NoteUpDropped(const AIFloat3& in at)
{
	const bool lnb = LiveNotBan();
	const bool hot = lnb && UpSiteHot(at);
	if (hot)
		++gLnbUpHot;
	for (uint i = 0; i < gUpDropPos.length(); ++i) {
		if (gUpDropPos[i].distance2D(at) <= Requests::SAME_SITE) {
			gUpDropN[i] = gUpDropN[i] + 1;
			int n = lnb ? 0 : gUpDropN[i];
			if (n > 5)
				n = 5;
			gUpDropUntil[i] = ai.frame + (10 << n) * SECOND;
			gUpDropHot[i] = hot;
			return;
		}
	}
	gUpDropPos.insertLast(at);
	gUpDropN.insertLast(0);
	gUpDropUntil.insertLast(ai.frame + 10 * SECOND);
	gUpDropHot.insertLast(hot);
}

void NoteUpStarted(const AIFloat3& in at)
{
	for (uint i = 0; i < gUpDropPos.length(); ++i) {
		if (gUpDropPos[i].distance2D(at) <= Requests::SAME_SITE) {
			gUpDropPos.removeAt(i);
			gUpDropN.removeAt(i);
			gUpDropUntil.removeAt(i);
			gUpDropHot.removeAt(i);
			return;
		}
	}
}

bool UpRefused(const AIFloat3& in spot)
{
	const bool lnb = LiveNotBan();
	for (uint i = 0; i < gUpDropPos.length(); ) {
		if (lnb && (ai.frame >= gUpDropUntil[i])) {
			gUpDropPos.removeAt(i);
			gUpDropN.removeAt(i);
			gUpDropUntil.removeAt(i);
			gUpDropHot.removeAt(i);
			continue;
		}
		if ((ai.frame < gUpDropUntil[i]) && (gUpDropPos[i].distance2D(spot) <= Requests::SAME_SITE)) {
			if (lnb && gUpDropHot[i] && !UpSiteHot(gUpDropPos[i])) {
				++gLnbUpCleared;
				gUpDropPos.removeAt(i);
				gUpDropN.removeAt(i);
				gUpDropUntil.removeAt(i);
				gUpDropHot.removeAt(i);
				continue;
			}
			if (lnb)
				++gLnbUpRefused;
			return true;
		}
		++i;
	}
	return false;
}

// Allied extractors below the best (apexearth 2026-09-30: "be willing to
// upgrade our allies' mexes"). BAR hands the new extractor to the owner of the
// one beneath it (unit_mex_upgrade_reclaimer), and CBMexUpTask's reclaim path
// only ever touches our own units.
array<AIFloat3> gAuPos;
array<int> gAuSpot;
array<float> gAuExt;
int gAuSynced = -1;
dictionary gAuSpotOf;
void AllyUpgradeSpots(array<AIFloat3>@ pos, array<int>@ spot, array<float>@ inc, array<float>@ ext)
{
	AllyStaticsSync();
	if (gAuSynced != gAllyStAt) {
		gAuSynced = gAllyStAt;
		gAuPos.resize(0);
		gAuSpot.resize(0);
		gAuExt.resize(0);
		CacheSpots();
		const float ceil = BestExtract();
		for (uint i = 0; i < gAllyStPos.length(); ++i) {
			const int d = gAllyStDef[i];
			if ((Catalog::gExtractsM[d] <= 0.f) || (Catalog::gExtractsM[d] >= ceil))
				continue;
			const string key = formatInt(int(gAllyStPos[i].x) * 65536 + int(gAllyStPos[i].z));
			int best = -1;
			int64 got;
			if (gAuSpotOf.get(key, got))
				best = int(got);
			else {
				float bestD = 64.f;
				for (uint s = 0; s < gAllSpots.length(); ++s) {
					const float dd = gAllSpots[s].distance2D(gAllyStPos[i]);
					if (dd < bestD) {
						bestD = dd;
						best = int(s);
					}
				}
				gAuSpotOf.set(key, int64(best));
			}
			if (best < 0)
				continue;
			gAuPos.insertLast(gAllyStPos[i]);
			gAuSpot.insertLast(best);
			gAuExt.insertLast(Catalog::gExtractsM[d]);
		}
	}
	for (uint i = 0; i < gAuPos.length(); ++i) {
		pos.insertLast(gAuPos[i]);
		spot.insertLast(gAuSpot[i]);
		inc.insertLast(gAllSpotInc[gAuSpot[i]]);
		ext.insertLast(gAuExt[i]);
	}
}

// WHAT THE LAB UNLOCKS, AT WHAT THE UPGRADES ARE PRICED (his 10-19: "the value of a T2 lab can be perceived as
// the same value as having all your existing metal extractors upgraded... the amount of time it takes to get
// there is a limiter"). Each held extractor's upgrade to the best extraction in the game, with the terms the
// upgrade itself is priced on -- growth, survival, the upgrade preference, the spendable share, the income
// acceleration -- so the lab inherits their value instead of a raw metal/s sum. The tech seat adds the allies'
// spots it will serve. The time to get there is ValueOf's horizon share (TUNE_LAB_INHERIT). Cached 5 s.
int gUdpAt = -1000000;
float gUdpM = 0.f;
float UpDemandPriced()
{
	if (ai.frame - gUdpAt < 5 * SECOND)
		return gUdpM;
	gUdpAt = ai.frame;
	array<AIFloat3> uPos;
	array<int> uSpot;
	array<float> uInc;
	array<float> uExt;
	for (uint li = 0; li < gLSpot.length(); ++li) {
		if (gLExtract[li] <= 0.f)
			continue;
		uPos.insertLast(gLPos[li]);
		uSpot.insertLast(gLSpot[li]);
		uInc.insertLast(gLIncome[li]);
		uExt.insertLast(gLExtract[li]);
	}
	if (TeamTechIsSeat())
		AllyUpgradeSpots(uPos, uSpot, uInc, uExt);
	const float ceilX = BestExtract();
	const float growK = ai.GetTunable("apex_mex_growth", TUNE_MEX_GROWTH);
	const float upBoost = ai.GetTunable("apex_mexup_boost", TUNE_MEXUP_BOOST);
	const float incMul = IncomeMult();
	const float power = EcoPowerM();
	float sum = 0.f;
	for (uint i = 0; i < uPos.length(); ++i) {
		if (uExt[i] >= ceilX)
			continue;
		const float raw = uInc[i] * incMul * (ceilX - uExt[i]);
		if (raw <= 0.f)
			continue;
		float d = raw * (1.f + growK * raw / ((power > raw) ? power : raw));
		d *= StreamSurvival(uPos[i]) * upBoost;
		const float realF = MRealizeShare(raw, 0.f);
		sum += d * realF + IncomeAccelM(raw) * realF;
	}
	gUdpM = sum;
	return sum;
}

bool LabInheritOn()
{
	return ai.GetTunable("apex_lab_inherit", TUNE_LAB_INHERIT) > 0.f;
}

int gMuDiagAt = 0;
float gMuSurv = -1.f;
bool gMuAlly = false;
float gMuRaw = 0.f;
float gMuGrow = 1.f, gMuReal = 1.f, gMuWalkS = 0.f, gMuWalkC = 0.f, gMuBuildC = 0.f;
float gMuLateC = 0.f, gMuLockC = 0.f, gMuFlowC = 0.f, gMuHz = 1.f;
Want@ ProposeMexUp(CCircuitUnit@ unit)
{
	Want w;
	LogUpgradeCons();
	const bool hzOn = ai.GetTunable("apex_mexup_horizon", TUNE_MEXUP_HORIZON) > 0.f;
	const int uid = int(unit.circuitDef.id);
	const array<int>@ builds = Catalog::BuildsOf(uid);
	const AIFloat3 here = unit.GetPos(ai.frame);
	const float speed = Catalog::gSpeed[uid];
	// Neither the economy nor a spot's survival odds depend on WHICH extractor
	// is being priced, and the survival read is three risk sweeps. Each is taken
	// at most once, on first use, so the call order is unchanged.
	float inc1 = 0.f;
	bool  incOk = false;
	const float growK = ai.GetTunable("apex_mex_growth", TUNE_MEX_GROWTH);
	// The handicap and the preference multiplier are the same for every spot
	// and every extractor; both sat in the inner loop.
	const float incMulU = IncomeMult();
	const float upBoost = ai.GetTunable("apex_mexup_boost", TUNE_MEXUP_BOOST);
	// Hoisted for the same reason as everything else here: it does not vary
	// with the spot or the extractor being priced.
	const float upBP = EffBP(Catalog::gBuildPower[uid]);
	array<AIFloat3> uPos;
	array<int> uSpot;
	array<float> uInc;
	array<float> uExt;
	for (uint li = 0; li < gLSpot.length(); ++li) {
		if (gLExtract[li] <= 0.f)
			continue;   // not finished (or already being replaced)
		uPos.insertLast(gLPos[li]);
		uSpot.insertLast(gLSpot[li]);
		uInc.insertLast(gLIncome[li]);
		uExt.insertLast(gLExtract[li]);
	}
	const uint nOwn = uPos.length();
	AllyUpgradeSpots(uPos, uSpot, uInc, uExt);
	float topExt = 0.f;
	int topDef = -1;
	for (uint i = 0; i < builds.length(); ++i) {
		if (Catalog::gAvailable[builds[i]] && (Catalog::gExtractsM[builds[i]] > topExt)) {
			topExt = Catalog::gExtractsM[builds[i]];
			topDef = builds[i];
		}
	}
	for (uint li = 0; li < uPos.length(); ++li) {
		if (uExt[li] >= topExt)
			continue;
		if (UpgradeUnderway(uPos[li]) || UpRefused(uPos[li]))
			continue;
		// GROUND THE ENGINE HAS ALREADY REFUSED. An upgrade's position IS the
		// spot -- unlike a plant or a generator it cannot be moved -- so a spot
		// the reach-safe veto refuses can never be upgraded, and re-proposing
		// it is a pure loop -- thousands of moho task-deaths at one position,
		// and the churn behind want.mexup's frame cost.
		//
		// The mark expires, so a spot that becomes reachable -- the front
		// moves, a wreck clears -- returns to the ladder on its own.
		if (NearBlockedDef(uPos[li], topDef))
			continue;
		float surv = -1.f;
		// A forward mex we hold can still be a lethal walk. Asked only of a
		// would-be winner: four threat reads, and most spots never lead.
		int deathWalk = -1;
		const float walkSecU = (speed > 1.f)
				? (here.distance2D(uPos[li]) / speed) : 60.f;
		for (uint i = 0; i < builds.length(); ++i) {
			const int d = builds[i];
			if (!Catalog::gAvailable[d] || (Catalog::gExtractsM[d] <= uExt[li]))
				continue;
			if (!Catalog::StandsAt(d, uPos[li]))
				continue;
			float delta = uInc[li] * incMulU
					* (Catalog::gExtractsM[d] - uExt[li]);
			// See want_mex.as: the raw metal/s, before any premium.
			const float rawUpM = delta;
			float growF = 1.f;
			{
				// Share of TOTAL economic power, the same denominator the
				// energy premium uses -- see want_energy.as.
				if (!incOk) {
					inc1 = EcoPowerM();
					incOk = true;
				}
				growF = 1.f + growK * delta / ((inc1 > delta) ? inc1 : delta);
				delta *= growF;
			}
			// Quadrupling the yield of a spot we cannot hold quadruples
			// nothing -- the same discount the claim itself takes.
			if (surv < 0.f)
				surv = StreamSurvival(uPos[li]);
			delta *= surv;
			// HIS STATED PREFERENCE, PRICED TO THE MEASURED GAP. apexearth:
			// "We need to boost the priority on building upgraded metal
			// extractors. we go for doomsday and afus first... and that's not
			// good. Mex upgrade is the right choice."
			//
			// The audit says how far off it was: over one 60-minute game, of
			// 10,139 decisions by cons that COULD upgrade a mex, 505 (5%) were
			// upgrades, and 785 times an upgrade ranked second and lost --
			// 394 of those to energy, at a median winning/losing value ratio
			// of 2.79. So this is the size of the gap, not a number anybody
			// liked. It is a PREFERENCE expressed as a multiplier, not a
			// derived law: the honest alternative is that energy is overpriced
			// against extraction, which nobody has established.
			delta *= upBoost;
			// An upgrade is extraction too: same share, or the discount on
			// plain mexes would simply be arbitraged into mohos.
			const float realF = MRealizeShare(rawUpM, walkSecU + Catalog::BuildSecondsAt(d, upBP));
			delta *= realF;
			const float accelU = IncomeAccelM(rawUpM) * realF;
			delta += accelU;
			Want c;
			ValueOf(d, delta, walkSecU, Catalog::gBuildPower[uid], c, true, 0.f, hzOn);
			c.accelM = accelU;
			if (hzOn)
				++gMuHzPriced;
			if (c.value > w.value) {
				if (deathWalk < 0)
					deathWalk = DeathWalk(unit, uPos[li]) ? 1 : 0;
				if (deathWalk > 0)
					break;
				w = c;
				w.kind = WK_MEXUP;
				@w.def = Catalog::Def(d);
				w.pos = uPos[li];
				w.spotId = uSpot[li];
				gMuAlly = (li >= nOwn);
				gMuSurv = surv;
				gMuRaw = rawUpM;
				gMuGrow = growF;
				gMuReal = realF;
				gMuWalkS = walkSecU;
				gMuWalkC = gPrLastWalkC;
				gMuBuildC = gPrLastBuildC;
				gMuLateC = gPrLastLateC;
				gMuLockC = gPrLastLockC;
				gMuFlowC = gPrLastFlow;
				gMuHz = gPrLastHzShare;
			}
		}
	}
	// WHICH SPOT THE UPGRADE PICKED, AND WHETHER DANGER MOVED THE CHOICE.
	// apexearth 2026-09-08: "the dumbass AI has upgraded our most dangerous
	// mexes - the first ones that would die... We have logic where building
	// stuff is perceived as less valuable when it is in a dangerous place. So
	// what the heck is going on?"
	//
	// The discount is real and IS applied (delta *= surv above). The suspect is
	// its input: StreamRisk reads HazardWith, and docs/doctrine.md already records that
	// reporting the FLOOR on our own ground while that ground was being taken
	// apart. If surv is the same at every spot, the discount cannot distinguish
	// a forward mex from a rear one and the pick is income-only. Nothing in the
	// risk model is logged anywhere, so this is the first reading of it.
	if ((w.kind == WK_MEXUP) && (ai.frame >= gMuDiagAt)) {
		gMuDiagAt = ai.frame + 15 * SECOND;
		AiLog("apex: mexup t=" + ai.teamId
			+ " at=" + int(w.pos.x) + "," + int(w.pos.z)
			+ " surv=" + formatFloat(gMuSurv, "", 0, 3)
			+ " raw=" + formatFloat(gMuRaw, "", 0, 2)
			+ " v=" + formatFloat(w.value, "", 0, 3)
			+ " homeD=" + int(w.pos.distance2D(Builder::gHomePos))
			+ " fwd=" + formatFloat(Military::ForwardFraction(w.pos), "", 0, 2)
			// The two halves of HazardWith, so the collapsing one is named:
			// grad scales the PREDICTIVE term and is ~0 on our own ground by
			// design; loss is RETROSPECTIVE and needs a death here first.
			+ " grad=" + formatFloat(GradAt(w.pos), "", 0, 3)
			+ " loss=" + formatFloat(LossRateAt(w.pos), "", 0, 4)
			+ " haz=" + formatFloat(HazardWith(w.pos, CoverAt(w.pos)), "", 0, 4)
			+ " ally=" + (gMuAlly ? 1 : 0) + " busySkips=" + gUpBusySkips
			// gain = raw x grow x surv x boost x real (x hz); t = walk + build + late + lock + flow (+ disp, risk)
			+ " | gain=" + formatFloat(w.gain, "", 0, 2) + " grow=" + formatFloat(gMuGrow, "", 0, 2)
			+ " real=" + formatFloat(gMuReal, "", 0, 2) + " hz=" + formatFloat(gMuHz, "", 0, 2)
			+ " m=" + int(w.mCost) + " t=" + int(w.tCost) + " walkS=" + int(gMuWalkS)
			+ " buildS=" + int(w.buildSec) + " walkC=" + int(gMuWalkC) + " buildC=" + int(gMuBuildC)
			+ " lateC=" + int(gMuLateC) + " lockC=" + int(gMuLockC) + " flowC=" + int(gMuFlowC));
	}
	return w;
}

// A plant priced by what it UNLOCKS: the upgrade demand its constructor
// products could serve that no builder we own can reach. Deliberately not
// gated by the lines-per-income rule (its return is better economics, not
// more parallel production). MODEL: the pipeline discount.
int gTechDiagAt = 0;

// The cheapest plant this builder can make whose products reach a better
// extractor or a better converter than anything we own -- the first move the
// tech ladder is measured with. 0 when there is none.
// THE CEILING A TECH LAB MUST BEAT IS WHAT THE ASKER ALREADY BUILDS, not only what our plants' constructors do: with
// no plant standing that read 0, every basic lab's constructors beat it, the cheapest (the floating hover platform)
// was offered as the tech step and the ladder credited it with the whole advanced pool (lab@78 s then an advanced
// extractor at 91 s on 21 metal/s). The commander walked into the water for it in every Isthmus economy game, and a
// vehicle plant 10% built was left for it (12-28).
float AskerCeil(CCircuitUnit@ unit)
{
	float c = PlantCeil();
	const array<int>@ b = (unit !is null) ? Catalog::BuildsOf(int(unit.circuitDef.id)) : null;
	for (uint i = 0; (b !is null) && (i < b.length()); ++i) {
		if (Catalog::gAvailable[b[i]] && (Catalog::gExtractsM[b[i]] > c))
			c = Catalog::gExtractsM[b[i]];
	}
	return c;
}

int CheapestAdvancedPlant(CCircuitUnit@ unit)
{
	const array<int>@ builds = Catalog::BuildsOf(int(unit.circuitDef.id));
	if (builds is null)
		return 0;
	const float ownCeil = AskerCeil(unit);
	const float ownConv = OwnConvCeil();
	int best = 0;
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d]
			|| (Catalog::gBuildsList[d].length() == 0))
			continue;
		float reach = 0.f;
		float conv = 0.f;
		const array<int>@ prod = Catalog::gBuildsList[d];
		for (uint q = 0; q < prod.length(); ++q) {
			const int pd = prod[q];
			if (!Catalog::gMobile[pd] || !Catalog::gBuilder[pd])
				continue;
			const array<int>@ pb = Catalog::gBuildsList[pd];
			for (uint r = 0; r < pb.length(); ++r) {
				if (Catalog::gExtractsM[pb[r]] > reach)
					reach = Catalog::gExtractsM[pb[r]];
			}
			const float cr = ConvRatioReach(pb);
			if (cr > conv)
				conv = cr;
		}
		if ((reach <= ownCeil) && (conv <= ownConv))
			continue;
		if ((best == 0) || (Catalog::gCostM[d] < Catalog::gCostM[best]))
			best = d;
	}
	return best;
}

// Does a plant we own or have in flight turn out a builder that lists x?
bool PlantDeliversBuild(int x)
{
	const array<int>@ _own46 = OwnedDefs();
	for (uint _oi46 = 0; _oi46 < _own46.length(); ++_oi46) {
		const uint sk = uint(_own46[_oi46]);
		const int sd = int(sk);
		if ((gOwnCount[sk] <= 0) || Catalog::gMobile[sd])
			continue;
		const array<int>@ sb = Catalog::gBuildsList[sd];
		for (uint q = 0; q < sb.length(); ++q) {
			if (Catalog::gMobile[sb[q]] && Catalog::gBuilder[sb[q]]
				&& (Catalog::gBuildsList[sb[q]].find(x) >= 0))
				return true;
		}
	}
	for (uint kl = 0; kl < Requests::gLive.length(); ++kl) {
		IUnitTask@ kt = Requests::gLive[kl];
		if ((kt is null) || (kt.buildDef is null) || Catalog::gMobile[int(kt.buildDef.id)])
			continue;
		const array<int>@ kb = Catalog::gBuildsList[int(kt.buildDef.id)];
		for (uint q = 0; q < kb.length(); ++q) {
			if (Catalog::gMobile[kb[q]] && Catalog::gBuilder[kb[q]]
				&& (Catalog::gBuildsList[kb[q]].find(x) >= 0))
				return true;
		}
	}
	return false;
}

bool OwnedBuilderLists(int x)
{
	for (uint dd = 1; dd < gOwnCount.length(); ++dd) {
		if ((gOwnCount[dd] > 0) && Catalog::gMobile[int(dd)] && Catalog::gBuilder[int(dd)]
			&& (Catalog::gBuildsList[int(dd)].find(x) >= 0))
			return true;
	}
	return false;
}

// THE WATER IS ITS OWN LADDER (apexearth 2026-09-28: a player in the water must
// always be able to reach the T2 yard). The naval moho extracts what the land
// moho does, so the value test read "nothing new" once T2 stood on land; a water
// plant unlocks when its builders reach an extractor nothing of ours can build
// and nothing we own or have ordered will deliver.
bool WaterPlantUnlocks(int d)
{
	if (PlantClass(d) != PC_WATER)
		return false;
	const array<int>@ prods = Catalog::gBuildsList[d];
	for (uint p = 0; p < prods.length(); ++p) {
		const int pd = prods[p];
		if (!Catalog::gMobile[pd] || !Catalog::gBuilder[pd])
			continue;
		const array<int>@ pb = Catalog::gBuildsList[pd];
		for (uint q = 0; q < pb.length(); ++q) {
			const int x = pb[q];
			if ((Catalog::gExtractsM[x] > 0.f) && Catalog::gAvailable[x]
				&& !OwnedBuilderLists(x) && !PlantDeliversBuild(x))
				return true;
		}
	}
	return false;
}

Want@ ProposeTech(CCircuitUnit@ unit)
{
	Want w;
	// Extraction upgrades AND conversion upgrades: both are "the same economy,
	// better", and on a map with no spots only the second one exists.
	//
	// ...AND BEING OUTCLASSED, which is demand for tech that has nothing to do
	// with the economy. Priced on economy alone this want returned at the gate
	// below with upD 0.02-0.11 against a bar of 0.5, while the enemy fielded
	// 14,070 metal of T2 and our best buildable unit was a 270-metal T1
	// (apexearth: "if we see the enemy has T2 then we should boost building our
	// own T2. We will 100% lose if we don't up to T2 to match them").
	//
	// How far ahead they are, as a ratio, so it is the same shape as the
	// extraction demand beside it: their best mobile over ours, less one. Dead
	// level contributes nothing and it fades as we catch up. Both readings
	// exclude builders -- a commander is mobile and costs 2700, and counting it
	// made this read "outclassed" from frame one.
	//
	// Only while we can still build something: with no factory at all the
	// answer is a plant, which is ProposePlant's business, not a tech upgrade.
	float outclass = 0.f;
	{
		const float theirs = ai.GetEnemyMaxMobileCostM();
		const float ours = OwnedBestMobileCostM();
		if ((ours > 0.f) && (theirs > ours))
			outclass = (theirs / ours) - 1.f;
	}
	float demand = (LabInheritOn() ? UpDemandPriced() : UpDemand()) + ConvUpDemand() + outclass;
	// THE CLIMB IS WORTH WHAT THE SIMULATOR SAYS IT SAVES. The demand terms
	// are proxies for one question -- does the world after an advanced plant
	// reach the target sooner -- and on a map with no spots the only proxy
	// left, conversion demand, reads zero once the basic converters cover our
	// income: 97 of them, no advanced lab in 33 minutes (apexearth: "the more
	// efficient energy is an obvious want"). The tech pool IS the world after
	// the plant; the seconds it saves, as a share of the journey, are the
	// power the climb brings forward, in the same metal/s the proxies speak.
	float etaSave = 0.f;
	if (EtaOn()) {
		const int lab = CheapestAdvancedPlant(unit);
		if (lab > 0) {
			const float base = EtaWith(0, 0.f, 0.f, false);
			const float tech = EtaWith(lab, 0.f, 0.f, true);
			if ((base < ETA_BIG) && (tech < base))
				etaSave = EcoPowerM() * (base - tech) / base;
		}
	}
	if (etaSave > demand)
		demand = etaSave;
	demand *= StrikeTechMul();   // the RUSH build-up waits on T2 until the strike is out (strike.as)
	if (ai.frame >= gTechDiagAt) {
		gTechDiagAt = ai.frame + 120 * SECOND;
		AiLog("apex: tech-diag team=" + ai.teamId + " upD=" + demand
				+ " etaSave=" + formatFloat(etaSave, "", 0, 2)
				+ " outclass=" + formatFloat(outclass, "", 0, 2)
				+ " ceil=" + BestExtract() + " ownCeil=" + OwnedCeil()
				+ " spots=" + gLSpot.length() + " funded="
				+ (ArmyValue() / ((ArmyTarget() > 1.f) ? ArmyTarget() : 1.f)));
	}
	// No demand still OFFERS the lab, at a value the market never draws: the
	// next-tier decision (nntech.as) needs it on the table every window to be
	// recorded and, when it says NOW, to have something to build. On Comet
	// Catcher it was offered in 1-4 windows a game, so the T2 net saw nothing.
	if (demand <= 0.f)
		demand = 1e-4f;
	// Dedup is PER DEF: a T1 rebuild in flight must not zero the T2 lab's
	// price.
	const int uid = int(unit.circuitDef.id);
	const float ownCeil = AskerCeil(unit);   // our own production and the asker's own list, not a gifted hand
	// Best mobility among owned ceiling-reaching cons: a plant whose con
	// flies (T2 air) is an upgrade even when extraction reach ties.
	float ownMob = 0.f;
	{
		const float ceilX = BestExtract();
		const array<int>@ _own47 = OwnedDefs();
		for (uint _oi47 = 0; _oi47 < _own47.length(); ++_oi47) {
			const uint dd = uint(_own47[_oi47]);
			if ((gOwnCount[dd] <= 0) || !Catalog::gMobile[int(dd)] || !Catalog::gBuilder[int(dd)])
				continue;
			const array<int>@ bb = Catalog::gBuildsList[int(dd)];
			for (uint q = 0; q < bb.length(); ++q) {
				if (Catalog::gExtractsM[bb[q]] >= ceilX) {
					const float m0 = MobilityMult(int(dd));
					if (m0 > ownMob)
						ownMob = m0;
					break;
				}
			}
		}
	}
	const AIFloat3 here = unit.GetPos(ai.frame);
	const float pipe = ai.GetTunable("apex_tech_pipe", TUNE_TECH_PIPE);
	const array<int>@ builds = Catalog::BuildsOf(uid);
	for (uint i = 0; i < builds.length(); ++i) {
		const int d = builds[i];
		// A SUBMERGED plant has no placement model and is skipped. A FLOATING
		// one is not: this is the only lane that buys an advanced plant, and
		// excluding floaters is what made the T2 shipyard unreachable
		// altogether -- the plant lane picks the CHEAPEST shipyard by
		// construction (NavShipyardDef), so it only ever buys T1, and this
		// lane refused to look at corasy at all. That blocked the whole chain
		// apexearth asked for: advanced shipyard -> advanced construction sub
		// -> naval advanced mex (armuwmme/coruwmme, 620m, the same price as a
		// land moho). A floater still has to find water to stand in, which
		// WetPlantSite already answers, and it still has to win on price.
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || Catalog::gSub[d])
			continue;
		if (Catalog::gFloater[d] && !MapHasWater())
			continue;
		if (Catalog::gBuildsList[d].length() == 0)
			continue;
		if (Requests::LiveOfDef(Catalog::Def(d)))
			continue;   // this def is already requested: help it, not double it
		if (DuelAirTechHeld(d) || TtBarred(d))
			continue;
		// HIS RULING, same law as ProposePlant's copy-zero: a tech plant we
		// already run unlocks nothing, and its throughput is the nano's job.
		// The door guard caught exactly this (a second armavp with one
		// finished) coming through the tech lane the plant lane had closed.
		if (!UnlocksProduct(d)
			&& ((ComCountOf(d, CS_FINISHED)
				+ ComCountManned(d, CS_FRAMED | CS_ORDERED)) >= 1)
			&& (DupBpSubstMul(d) < 1.f))
			continue;
		// The plant's best feasible mobile builder, and the extraction IT
		// reaches; the plant unlocks only what exceeds our own ceiling.
		float prodCeil = 0.f;
		const array<int>@ prods = Catalog::gBuildsList[d];
		for (uint p = 0; p < prods.length(); ++p) {
			const int pd = prods[p];
			if (!Catalog::gMobile[pd] || !Catalog::gBuilder[pd])
				continue;
			if (!ai.CanDefReach(Catalog::Def(pd), here, here))
				continue;
			const array<int>@ pb = Catalog::gBuildsList[pd];
			for (uint q = 0; q < pb.length(); ++q) {
				if (Catalog::gExtractsM[pb[q]] > prodCeil)
					prodCeil = Catalog::gExtractsM[pb[q]];
			}
		}
		// Two ways a plant unlocks: reach beyond what we own, or the same
		// reach carried by a decisively more MOBILE con (the T2 air lab).
		float prodMob = 0.f;
		for (uint p2 = 0; p2 < prods.length(); ++p2) {
			const int pd2 = prods[p2];
			if (!Catalog::gMobile[pd2] || !Catalog::gBuilder[pd2])
				continue;
			const array<int>@ pb2 = Catalog::gBuildsList[pd2];
			for (uint q2 = 0; q2 < pb2.length(); ++q2) {
				if (Catalog::gExtractsM[pb2[q2]] >= BestExtract()) {
					const float m2 = MobilityMult(pd2);
					if (m2 > prodMob)
						prodMob = m2;
					break;
				}
			}
		}
		// KIN PIPES IN FLIGHT: no veto -- the MATH says it (apexearth:
		// "the math should be correct... we shouldn't need vetos"). A live
		// plant whose products reach this far is already delivering this
		// unlock, so the demand stream DIVIDES among the pipes being built
		// to serve it -- the unserved-demand law, applied to tech. A rich
		// economy can still buy parallel tier capacity when the divided
		// gain wins; a poor one finds the second pipe worth half at twice
		// the real duration (the affordability term in ValueOf).
		// Does this plant reach a better CONVERTER than anything we own?
		float prodConv = 0.f;
		for (uint pc = 0; pc < prods.length(); ++pc) {
			const int pd3 = prods[pc];
			if (!Catalog::gMobile[pd3] || !Catalog::gBuilder[pd3])
				continue;
			const float r3 = ConvRatioReach(Catalog::gBuildsList[pd3]);
			if (r3 > prodConv)
				prodConv = r3;
		}
		const float ownConv = OwnConvCeil();
		// KIN INCLUDES WHAT ALREADY STANDS, not only what is in flight. This
		// divisor counted live REQUESTS only, so the moment the first plant
		// FINISHED it stopped counting and the next one priced at full demand
		// again -- which is how a second lab kept arriving (apexearth: "why do
		// we make 2 T1 labs often and the second one is usually a hover?").
		// A standing plant whose constructors already reach this far is serving
		// the demand just as much as one being built.
		int liveKin = 0;
		const array<int>@ _own48 = OwnedDefs();
		for (uint _oi48 = 0; _oi48 < _own48.length(); ++_oi48) {
			const uint sk = uint(_own48[_oi48]);
			const int sd = int(sk);
			if ((gOwnCount[sk] <= 0) || Catalog::gMobile[sd]
				|| (Catalog::gBuildsList[sd].length() == 0))
				continue;
			const array<int>@ sb = Catalog::gBuildsList[sd];
			bool skin = false;
			for (uint sq = 0; sq < sb.length() && !skin; ++sq) {
				const int spd = sb[sq];
				if (!Catalog::gMobile[spd] || !Catalog::gBuilder[spd])
					continue;
				const array<int>@ spb = Catalog::gBuildsList[spd];
				for (uint sz = 0; sz < spb.length(); ++sz) {
					if (Catalog::gExtractsM[spb[sz]] >= prodCeil) {
						skin = true;
						break;
					}
				}
				if (!skin && (prodConv > 0.f)
					&& (ConvRatioReach(Catalog::gBuildsList[spd]) >= prodConv))
					skin = true;
			}
			if (skin)
				liveKin += gOwnCount[sk];
		}
		for (uint kl = 0; kl < Requests::gLive.length(); ++kl) {
			IUnitTask@ kt = Requests::gLive[kl];
			if ((kt is null) || (kt.buildDef is null))
				continue;
			const int kd = int(kt.buildDef.id);
			if (Catalog::gMobile[kd] || (Catalog::gBuildsList[kd].length() == 0))
				continue;
			bool kin = false;
			const array<int>@ kb = Catalog::gBuildsList[kd];
			for (uint kq = 0; kq < kb.length() && !kin; ++kq) {
				const int kpd = kb[kq];
				if (!Catalog::gMobile[kpd] || !Catalog::gBuilder[kpd])
					continue;
				const array<int>@ kpb = Catalog::gBuildsList[kpd];
				for (uint kz = 0; kz < kpb.length(); ++kz) {
					if (Catalog::gExtractsM[kpb[kz]] >= prodCeil) {
						kin = true;
						break;
					}
				}
				// KIN ON THE CONVERTER AXIS TOO. The unlock test now fires on
				// reaching a better converter as well as a better extractor,
				// but this divisor only ever looked at extraction -- so two
				// different T2 plants in flight each priced at the FULL
				// conversion unlock and neither counted the other (apexearth,
				// watched: "that game we did 2 t2 labs at the same time").
				if (!kin && (ConvRatioReach(Catalog::gBuildsList[kpd]) >= prodConv)
					&& (prodConv > 0.f))
					kin = true;
			}
			if (kin)
				++liveKin;
		}
		// A lab without follow-through is a statue: its price carries its
		// first constructor, and its VALUE scales with how funded the army
		// is -- an outgunned base defers tech exactly as much as it is
		// outgunned (apexearth: "we starve our army production by starting
		// a T2 lab too early... calculate the cost of making a lab's units
		// prior to making it"). No timer anywhere.
		// ...against the DEFENSIVE share, not the whole target (his T2-switch
		// ruling 2026-09-21: "enough army for a normal defence of ourselves and
		// then stop making army to focus on the switch", confirmed 2026-10-02):
		// read against the full target, the opening army is always short.
		// ...but only for a seat that has to go up by itself. Where another seat of the team is the one going up
		// (teamtech.as), this seat's job is army and ground: its own lab waits for the whole target (11-28 hosted
		// 8-seat games: every seat ordered a lab by minute 5 with 300-1,400 metal of army).
		const bool teamGoesUp = TeamTechActive() && !TeamTechIsSeat();
		// With the enemy unseen that target is a few hundred metal; the lab is also army not made, so such a seat holds at
		// least the lab's own cost in army first.
		float aT = ArmyTargetFull() * (teamGoesUp ? 1.f : T2_DEFENCE_SHARE);
		if (teamGoesUp && (Catalog::gCostM[d] > aT))
			aT = Catalog::gCostM[d];
		const float funded = (aT > 1.f) ? (ArmyValue() / aT) : 1.f;
		// The quiet rear is EXEMPT: its follow-through is mohos and
		// fusions, not an army -- gating its lab on the army it was told
		// not to build starved its whole mandate (measured: funded=0.024,
		// a 40x tech discount on the one player built to tech).
		float fundedMul = (funded > 1.f) ? 1.f : funded;
		if (EcoQuiet() || EcoOnly())
			fundedMul = 1.f;   // no army mandate to fund in the economy-only benchmark
		else
			fundedMul *= RushMul(Catalog::gCostM[d]);
		// ...and that seat's ground comes first: with the enemy unseen the army target is a few hundred metal, any
		// army funds it, and the lab went up at minute 4 while the team held 7% of the extractor spots. Its lab is
		// worth the share of our fair ground we hold.
		float groundMul = 1.f;
		if (teamGoesUp && !EcoQuiet() && !EcoOnly() && MapShareOn() && (gMsFair > 0.01f) && (gMsSweeps > 0)) {
			groundMul = gMsShare / gMsFair;
			if (groundMul > 1.f)
				groundMul = 1.f;
			fundedMul *= groundMul;
		}
		// BEING OUT-TECHED LIFTS THE FLOOR UNDER THAT DISCOUNT. apexearth: "if we
		// see the enemy has T2 then we should boost building our own T2. We will
		// 100% lose if we don't up to T2 to match them."
		//
		// The discount above is exactly backwards in this case: an army that
		// cannot match their units is UNDER-funded by construction, so the worse
		// they outclass us the harder it forbids the one thing that would let us
		// match -- measured funded=0.04, techStart=-1 in every game of a batch.
		// The floor is how far ahead they are, read from unit cost rather than a
		// tier table: dead level leaves the discount untouched, twice our best
		// halves it, ten times all but removes it. Never a boost above normal,
		// and it falls back to nothing the moment we can build their equal.
		// A WATER LAB IS FUNDED BY THE NAVY (his watched game 2026-09-28: a T2
		// yard started with no ship that could fight their subs). The land
		// target sits at zero under the T2 switch, which read as fully funded,
		// and their T2 fleet does not lift this floor: no fleet, no yard.
		// ...and the navy it needs is at least our share of the enemy army we
		// face, not the early target a couple of gunboats fill (his: a T2
		// yard at 3.5 minutes, "even with this bonus, way too early").
		// While we are blind the risk model's own prior stands in for their
		// fleet (SiegeExpect's basis). Below that navy the yard is not bought
		// at all -- a discount lost to a T2 gain this large (his: "3 minutes
		// in ... starting a tier 2 lab").
		float navyT = ArmyTargetFull() * NavyShare();
		const float foeShare = Military::EnemyArmyCost() * AnswerShare();
		if (foeShare > navyT)
			navyT = foeShare;
		const float foePrior = (gAssetsM - gProtM + ArmyValue())
				* ai.GetTunable("apex_enemy_prior", TUNE_ENEMY_PRIOR) * NavyShare();
		if (foePrior > navyT)
			navyT = foePrior;
		// The no-fleet-no-yard gate guards the too-early FIRST tier only; with
		// T2 standing on land it locked the water out for good.
		const bool firstTier = (prodCeil > ownCeil) || (prodConv > ownConv);
		if ((PlantClass(d) == PC_WATER) && (navyT > 1.f) && firstTier) {
			fundedMul = (NavyValue() >= navyT) ? 1.f : 0.f;
		} else {
			const float theirs = ai.GetEnemyMaxMobileCostM();
			const float ours = OwnedBestMobileCostM();
			if ((theirs > ours) && (theirs > 0.f)) {
				const float floorMul = 1.f - (ours / theirs);
				if (floorMul > fundedMul)
					fundedMul = floorMul;
			}
		}
		// Two plants can unlock the same thing; the one whose line is worth less (power per cost) is worth less for it.
		const float lineW = PlantLineWorth(d);
		float techGain = 0.f;
		const bool waterUnlock = WaterPlantUnlocks(d);
		// THE UNLOCK IS BOUGHT ONCE. A kin plant standing or ordered already brings the
		// T2 constructor; a second one adds a line, which the plant market prices, and no
		// unlock (his 10-18: a T2 air plant and a T2 vehicle plant at 40 m/s, the second
		// at half the unlock's value, 74, before the first T2 constructor was out).
		if ((prodCeil > ownCeil) || (prodConv > ownConv))
			techGain = (UnlockOnceOn() && (liveKin > 0)) ? 0.f
					: demand * pipe / float(1 + liveKin) * TeamTechMul(d, true);
		else if (waterUnlock)
			techGain = demand * pipe;
		else if ((ownMob > 0.f) && (prodMob > ownMob * 1.2f)) {
			// MOBILITY BUYS A PLANT ONLY WHEN IT BUYS WINGS. This channel was
			// written for one case -- the air lab, whose flying constructors are
			// the quiet rear's whole expansion plan because ground plants stop
			// pricing for it. Hovercraft clear the same 1.2x bar as collateral,
			// and a 750-metal platform arrived every game for a 23% walk-speed
			// edge, carrying a line of units that are not tough for their price
			// (apexearth: "yes it has mobility but the units are generally not
			// as tough for their price. So we shouldn't be making it. We can
			// work on logic like 'we NEED hovers' later on in the game").
			//
			// So the channel is scoped to what it was for: a flying builder we
			// do not own. Ground-to-ground mobility deltas buy nothing here --
			// they are a refinement of demand another plant already serves.
			// Needing hovers for ground we cannot otherwise reach is a real
			// want and a different one; it is not this.
			bool ownFlyingBuilder = false;
			for (uint fb = 1; fb < gOwnCount.length(); ++fb) {
				if ((gOwnCount[fb] > 0) && Catalog::gFlyer[int(fb)]
					&& Catalog::gBuilder[int(fb)] && Catalog::gMobile[int(fb)]) {
					ownFlyingBuilder = true;
					break;
				}
			}
			bool unlocksFlyer = false;
			for (uint pf = 0; pf < prods.length(); ++pf) {
				if (Catalog::gMobile[prods[pf]] && Catalog::gBuilder[prods[pf]]
					&& Catalog::gFlyer[prods[pf]]) {
					unlocksFlyer = true;
					break;
				}
			}
			if (!ownFlyingBuilder && unlocksFlyer) {
				// The quiet rear's wings are a full-demand want, not a
				// mobility-delta sliver.
				techGain = EcoQuiet() ? (demand * pipe)
						: (demand * pipe * (prodMob / ownMob - 1.f)
							/ float(1 + liveKin));
			}
		}
		// Channel 3, the GANTRY case: a plant whose products dwarf anything
		// we can currently produce is the overflow SINK -- its value is the
		// wasted income its production line would absorb.
		{
			float prodMax = 0.f;
			for (uint p3 = 0; p3 < prods.length(); ++p3) {
				if (Catalog::gMobile[prods[p3]]
					&& (Catalog::gCostM[prods[p3]] > prodMax))
					prodMax = Catalog::gCostM[prods[p3]];
			}
			// A PLANT THAT UNLOCKS NOTHING IS NOT A SINK. "Dwarfs anything we
			// can produce" is 2x the cost ceiling we own, which a 50-metal
			// pawn baseline clears trivially -- so an ordinary T1 plant took
			// the gantry's whole army-gap stream and a hovercraft platform
			// that reached NO better extractor and NO better converter was
			// bought every game on it (measured: corhp prodCeil==ownCeil,
			// prodConv==ownConv, gain 1.02, apexearth: "I don't want to see us
			// making hovers on a land only map"). This channel's own comment
			// says the gap it may claim is the one ONLY its products can fill;
			// the code claimed the full army gap regardless. A plant our
			// existing lines can substitute for gets neither the gap nor the
			// penetration term, and is left with real overflow only.
			const bool unlocksTier = (prodCeil > ownCeil) || (prodConv > ownConv) || waterUnlock;
			// ...and a seat that fields no army breaks no defences and fills no army gap with it: priced on both, a second
			// advanced lab was started beside the first at 45 metal a second, before any fusion
			if (!EcoSeatNoArmy() && (prodMax > 2.f * OwnedProdCostCeil())) {
				// The gantry's value is PENETRATION plus the army gap that
				// ONLY its products can fill: at 250 m/s nobody built one
				// because porc-and-overflow were its only terms (watched).
				// The gap reads the FULL target -- T3 is what the eco role
				// suppressed everything else for.
				const float porc = aiEnemyMgr.GetEnemyCost(RT::STATIC);
				const float pen = (porc / 300.f) * pipe;
				const float sink = OverflowM() * pipe;
				const float fillS3 = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
				const float gapF = ArmyTargetFull() - ArmyValue();
				// The lab adds only the flow the economy can feed it: while the
				// front is eating the army the spare is nil and the gap is the
				// lines' (apexearth: "a T2 lab while losing... never").
				float gapRate = (gapF > 0.f) ? gapF / ((fillS3 > 1.f) ? fillS3 : 60.f) : 0.f;
				if (gapRate > SpareMetalRate())
					gapRate = SpareMetalRate();
				const float gapStream = gapRate * pipe;
				// Unlock-only. Overflow is a poor reason to buy a production
				// LINE -- nanos, converters and storage are already wants for
				// exactly that, and they do not commit us to a unit mix. A
				// plant that reaches no better extractor and no better
				// converter has no tech value at all.
				if (!unlocksTier)
					continue;
				float g3 = (pen > sink) ? pen : sink;
				g3 += gapStream;
				if (g3 > techGain)
					techGain = g3;
			}
		}
		if (techGain <= 0.f)
			continue;
		// SURVIVING LONG ENOUGH TO BE PAID. Teching is a deferred purchase --
		// the lab, then its constructors, then their upgrades -- and none of
		// that stream arrives if the base is overrun first. The gain is
		// discounted by the risk borne over the pipeline's own latency, which
		// is why an outgunned, uncovered, cash-poor base defers T2 and resumes
		// it unaided once the front settles (apexearth, watched: "we are
		// starting T2 while our danger is very high"). Defence wants are not
		// discounted -- their return is loss prevented NOW, the same exemption
		// decide.as makes for the exposure charge.
		// Ground first (his 12-05): the tech route offered an air plant at minute 2.5 at a gain near zero and the
		// election's fall-through took it. Same condition as the plant route (want_plant.as).
		if ((PlantClass(d) == PC_AIR) && (Air::EvOpeningCaution() < 1.f))
			continue;
		techGain *= lineW * AirLineGroundMul(d);
		techGain *= TechSurvival(d, Catalog::gBuildPower[uid]);
		if (techGain <= 0.f)
			continue;
		// Overflowing metal escalates a justified tech want: the lab's
		// pipeline (mohos, fusion-building cons) is the spender the current
		// fleet lacks. Without this, 40-metal winds out-valued the 3300 tech
		// bill at argmax for five straight minutes of full storage.
		techGain += OverflowM() * pipe;
		if (ai.GetTunable("apex_techcand_diag", TUNE_TECHCAND_DIAG) > 0.f) {
			AiLog("apex: techcand " + Catalog::Def(d).GetName()
				+ " prodCeil=" + formatFloat(prodCeil, "", 0, 4)
				+ " ownCeil=" + formatFloat(ownCeil, "", 0, 4)
				+ " prodConv=" + formatFloat(prodConv, "", 0, 5)
				+ " ownConv=" + formatFloat(ownConv, "", 0, 5)
				+ " lineW=" + formatFloat(lineW, "", 0, 2)
				+ " kin=" + liveKin
				+ " gain=" + formatFloat(techGain, "", 0, 2)
				+ " costM=" + formatFloat(Catalog::gCostM[d], "", 0, 0));
		}
		// The lab lands at the interior anchor, so that -- not the asker's own
		// feet -- is the walk this want is priced against.
		const AIFloat3 lands = LatheSite(Catalog::Def(d),
				Catalog::Def(int(unit.circuitDef.id)),
				InteriorSite(here, Catalog::Def(int(unit.circuitDef.id))));
		Want c;
		ValueOf(d, techGain * fundedMul * StandoutPlantPull(d) * BreachPlantMul(d, Catalog::gBuildPower[uid])
					* PipeLatencyMult(d, Catalog::gBuildPower[uid]) * Builder::PlantSiteOdds(d),
				WalkSecTo(unit, lands), Catalog::gBuildPower[uid], c, true, 0.f, LabInheritOn());
		// the follow-through bill: cheapest constructor this lab produces
		{
			float conBill = 0.f;
			const array<int>@ pf = Catalog::gBuildsList[d];
			for (uint pi2 = 0; pi2 < pf.length(); ++pi2) {
				if (Catalog::gMobile[pf[pi2]] && Catalog::gBuilder[pf[pi2]]
					&& ((conBill <= 0.f) || (Catalog::gCostM[pf[pi2]] < conBill)))
					conBill = Catalog::gCostM[pf[pi2]];
			}
			if (conBill > 0.f) {
				c.mCost += conBill;
				c.value = c.gain / (c.mCost + c.tCost);
			}
		}
		PlantExpApply(d, c);
		c.funded = fundedMul;
		if (c.value > w.value) {
			// The tech lab is the most protection-hungry building we own:
			// at the base anchor, never at a forward asker (watched).
			// ...but a FLOATING one cannot stand there at all -- it needs
			// water within the same rear leash, which WetPlantSite already
			// answers for the T1 shipyard. Asked before it takes the slot: a
			// floater with no water left the want standing at (0,0).
			AIFloat3 at = lands;
			if (Catalog::gFloater[d]) {
				at = WetPlantSite(Catalog::Def(d), lands);
				if (!OnMap(at))
					continue;   // no reachable water: not a candidate here
			}
			w = c;
			w.kind = WK_TECH;
			@w.def = Catalog::Def(d);
			w.pos = at;
			NotePlantAsk(d, w.gain, w.value);
			// WHERE THE LAB ACTUALLY LANDS, and how deep that is toward the
			// enemy. Reported twice as wrong from a watched game, so it is
			// measured rather than reasoned about.
			AiLog("apex: techsite " + Catalog::Def(d).GetName()
				+ " v=" + formatFloat(w.value * 1000.f, "", 0, 2) + " gain=" + formatFloat(w.gain, "", 0, 2)
				+ " m=" + int(w.mCost) + " t=" + int(w.tCost)
				+ " at " + int(w.pos.x) + "," + int(w.pos.z)
				+ " fwd=" + formatFloat(Military::ForwardFraction(w.pos), "", 0, 2)
				+ " askerFwd=" + formatFloat(Military::ForwardFraction(here), "", 0, 2)
				+ " farmSet=" + (gFarmSet ? 1 : 0)
				+ " anchorSet=" + (Base::gAnchorSet ? 1 : 0)
				+ " axisSet=" + (Base::gAxisSet ? 1 : 0)
				+ " facs=" + Factory::gFactoryCount
				+ " anchorFwd=" + formatFloat(Base::gAnchorSet ? Military::ForwardFraction(Base::gAnchor) : -9.f, "", 0, 2)
				+ " farmFwd=" + formatFloat(gFarmSet ? Military::ForwardFraction(gFarmPos) : -9.f, "", 0, 2)
				+ " axisRearward=" + (Base::AxisIsRearward() ? 1 : 0)
				+ " armyOurs=" + formatFloat(ArmyValue(), "", 0, 0)
				+ " armyFoe=" + formatFloat(Military::EnemyArmyCost(), "", 0, 0)
				+ " funded=" + formatFloat(fundedMul, "", 0, 2)
				+ " ground=" + formatFloat(groundMul, "", 0, 2) + " teamUp=" + (teamGoesUp ? 1 : 0)
				+ " theirBest=" + formatFloat(ai.GetEnemyMaxMobileCostM(), "", 0, 0)
				+ " ourBest=" + formatFloat(OwnedBestMobileCostM(), "", 0, 0));
		}
	}
	return w;
}


}  // namespace Market
