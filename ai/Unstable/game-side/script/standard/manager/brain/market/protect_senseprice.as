namespace Market {

// THE SENSE AND AIR-DEFENCE PRICES -- radar, jammer, shield, AA and targeting
// facility. Lifted out of ProposeProtectHalf's candidate loop with the
// arithmetic untouched; `false` is that loop's `continue`, and every one of
// them is still counted by the same gate, so the census reads as before.
int gNextShieldLog = 0;

// apex-patch (local) 103: SHIELDS ON THE SHELLED FRONT, STACKED AS THEIR LONG-RANGE GUNS GROW (user 2026-12-11:
// "shields need to start appear on the front and start doubling up once more enemy long range artillery is placed").
// Each of the protection field's 24 rim bearings offers a site half a dome radius inside the rim. Domes wanted there:
// one per apex_shield_shell_m of enemy super-weapons within their range of it, and one more than stand there while
// buildings under them keep dying to shelling (the live charge is not readable from the script: losses stand in for
// "drained"). The site is the bearing short of its domes with the most of ours under it.
// ACCEPTED: guns in the fog count once seen; a dome near empty but holding looks fine until something under it dies.
array<int> gShFDefs;
bool gShFDefsOk = false;
int gShFAt = -999999, gShFLogAt = 0;
float gShFR = -1.f;   // review 103: the cache is the dome radius's, not the def's (land and sea domes alternate)
bool gShFOk = false;
AIFloat3 gShFQ;
float gShFG = 0.f;
bool ShFOn()
{
	return ai.GetTunable("apex_shield_front", TUNE_SHIELD_FRONT) > 0.f;
}
bool ShFSite(int sfD, float sfR, AIFloat3& out sfAt, float& out sfGain)
{
	sfAt = gShFQ;
	sfGain = 0.f;
	if ((abs(sfR - gShFR) < 1.f) && (ai.frame - gShFAt < 2 * SECOND)) {
		sfGain = gShFG;
		return gShFOk;
	}
	gShFR = sfR;
	gShFAt = ai.frame;
	gShFOk = false;
	gShFG = 0.f;
	if (!gShFDefsOk) {
		gShFDefsOk = true;
		for (int sfK = 1; sfK <= Catalog::gDefCount; ++sfK)
			if (IsSuperWeapon(sfK) && !Catalog::gStock[sfK])
				gShFDefs.insertLast(sfK);
	}
	PfRebuild();
	if (!gPfRimOk || (gPfRimR.length() < uint(PF_RAYS)))
		return false;
	float sfShellM = ai.GetTunable("apex_shield_shell_m", TUNE_SHIELD_SHELL_M);
	if (sfShellM < 100.f)
		sfShellM = 100.f;
	int sfMax = int(ai.GetTunable("apex_shield_stack_max", TUNE_SHIELD_STACK_MAX));
	if (sfMax < 1)
		sfMax = 1;
	const float sfPlasma = Military::PlasmaLossRate();
	float sfTotL = 0.f;
	for (uint sfL = 0; sfL < gLossM.length(); ++sfL)
		sfTotL += gLossM[sfL];
	float sfBestV = 0.f, sfBestP = 0.f, sfBestS = 0.f, sfBestL = 0.f;
	int sfBestW = 0, sfBestH = 0;
	bool sfBestDr = false;
	AIFloat3 sfBestQ;
	// review 103: THE FACING SIDE. A long-range gun reaches the whole base, so in-reach alone rings it with domes. A
	// bearing faces their guns when one stands within its own range of the point a gun's range out along it (within
	// about 60-70 degrees of the bearing); while any bearing faces one, only those do.
	array<float> sfFace(PF_RAYS, 0.f);
	bool sfAnyFace = false;
	for (int sfB = 0; sfB < PF_RAYS; ++sfB) {
		const float sfFa = (6.2831853f / float(PF_RAYS)) * (float(sfB) + 0.5f);
		for (uint sfK = 0; sfK < gShFDefs.length(); ++sfK) {
			CCircuitDef@ sfFd = Catalog::Def(gShFDefs[sfK]);
			if (sfFd is null)
				continue;
			const float sfFr = Catalog::gMaxRange[gShFDefs[sfK]];
			const AIFloat3 sfOut(gPfMid.x + cos(sfFa) * sfFr, 0.f, gPfMid.z + sin(sfFa) * sfFr);
			if (ai.CountEnemyDefNear(sfFd.id, sfOut, sfFr) > 0) {
				sfFace[sfB] = 1.f;
				sfAnyFace = true;
				break;
			}
		}
	}
	for (int sfB = 0; sfB < PF_RAYS; ++sfB) {
		if (sfAnyFace && (sfFace[sfB] <= 0.f))
			continue;
		const float sfA = (6.2831853f / float(PF_RAYS)) * (float(sfB) + 0.5f);
		float sfIn = gPfRimR[sfB] - sfR * 0.5f;
		if (sfIn < 0.f)
			sfIn = 0.f;
		const AIFloat3 sfQ(gPfMid.x + cos(sfA) * sfIn, 0.f, gPfMid.z + sin(sfA) * sfIn);
		if (!OnMap(sfQ))
			continue;
		float sfP = 0.f;
		for (uint sfK = 0; sfK < gShFDefs.length(); ++sfK) {
			CCircuitDef@ sfCd = Catalog::Def(gShFDefs[sfK]);
			if (sfCd is null)
				continue;
			const int sfN = ai.CountEnemyDefNear(sfCd.id, sfQ, Catalog::gMaxRange[gShFDefs[sfK]] + sfR);
			if (sfN > 0)
				sfP += float(sfN) * Catalog::gCostM[gShFDefs[sfK]];
		}
		int sfW = int(ceil(sfP / sfShellM));
		const int sfH = ProtCoverCount(PROT_SHIELD, sfQ, sfR * 0.75f);   // review 103: a dome the site search shifted still counts
		const float sfLoss = LossNearM(sfQ, sfR);
		// review 103: drained = a real share of what we are losing dies under it, not one raid's kill
		const bool sfDrain = (sfH > 0) && (sfPlasma > 0.f) && (sfTotL > 1.f) && (sfLoss >= 0.25f * sfTotL);
		if (sfDrain && (sfW < sfH + 1))
			sfW = sfH + 1;
		if (sfW > sfMax)
			sfW = sfMax;
		if (sfH >= sfW)
			continue;
		const float sfS = PfStakeAt(sfQ, sfR);
		if (sfS <= 1.f)
			continue;
		const float sfV = sfS * float(sfW - sfH) / float(sfW);
		if (sfV > sfBestV) {
			sfBestV = sfV;
			sfBestQ = sfQ;
			sfBestP = sfP;
			sfBestS = sfS;
			sfBestL = sfLoss;
			sfBestW = sfW;
			sfBestH = sfH;
			sfBestDr = sfDrain;
		}
	}
	if (sfBestV <= 0.f)
		return false;
	const float sfHor = ai.GetTunable("apex_exposed_loss_s", TUNE_EXPOSED_LOSS_S);
	const float sfGs = sfBestV / ((sfHor > 1.f) ? sfHor : 120.f)
			* ai.GetTunable("apex_shield_urgency", TUNE_SHIELD_URGENCY);
	const float sfGm = (sfTotL > 1.f) ? (sfPlasma * sfBestL / sfTotL * float(sfBestW - sfBestH) / float(sfBestW)) : 0.f;
	gShFQ = sfBestQ;
	gShFG = (sfGm > sfGs) ? sfGm : sfGs;
	gShFOk = gShFG > 0.f;
	sfAt = gShFQ;
	sfGain = gShFG;
	if (ai.frame >= gShFLogAt) {
		gShFLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: shield-front t=" + ai.teamId + " def=" + Catalog::Def(sfD).GetName() + " face=" + (sfAnyFace ? 1 : 0)
			+ " at=" + int(sfBestQ.x) + "," + int(sfBestQ.z) + " P=" + int(sfBestP) + " W=" + sfBestW + " H=" + sfBestH
			+ " drained=" + (sfBestDr ? 1 : 0) + " S=" + int(sfBestS) + " gain=" + formatFloat(gShFG, "", 0, 2));
	}
	return gShFOk;
}

// Our guns with at least three within 300 elmos (themselves included), in gProtPos order. Rebuilt
// when a gun joins or leaves: asked per jammer price it was guns squared on every sense election.
array<AIFloat3> gJamCl;
int gJamClStamp = -1;
const array<AIFloat3>@ JamClusters()
{
	if (gJamClStamp == gProtDefStamp)
		return gJamCl;
	gJamClStamp = gProtDefStamp;
	gJamCl.resize(0);
	const array<AIFloat3>@ g = gProtPos[PROT_DEF];
	for (uint jd = 0; jd < g.length(); ++jd) {
		int nearDef = 0;
		for (uint jk = 0; (jk < g.length()) && (nearDef < 3); ++jk) {
			if (g[jd].distance2D(g[jk]) < 300.f)
				++nearDef;
		}
		if (nearDef >= 3)
			gJamCl.insertLast(g[jd]);
	}
	return gJamCl;
}

// The engine's site search for one jammer at one cluster, until the ledger moves: the answer does
// not depend on who asks, and every sense election of every builder asked it again.
array<int> gJsnStamp;
array<float> gJsnX, gJsnZ, gJsnR;
array<AIFloat3> gJsnSite;
AIFloat3 JamSiteNear(int d, const AIFloat3& in at, float r)
{
	if (int(gJsnStamp.length()) <= Catalog::gDefCount) {
		const uint n = uint(Catalog::gDefCount + 1);
		gJsnStamp.resize(n);
		gJsnX.resize(n);
		gJsnZ.resize(n);
		gJsnR.resize(n);
		gJsnSite.resize(n);
		for (uint i = 0; i < n; ++i)
			gJsnStamp[i] = -1;
	}
	if ((d < 0) || (d > Catalog::gDefCount))
		return ai.FindBuildSiteNear(Catalog::Def(d), at, r);
	if ((gJsnStamp[d] == gComStamp) && (gJsnX[d] == at.x) && (gJsnZ[d] == at.z) && (gJsnR[d] == r))
		return gJsnSite[d];
	gJsnStamp[d] = gComStamp;
	gJsnX[d] = at.x;
	gJsnZ[d] = at.z;
	gJsnR[d] = r;
	gJsnSite[d] = ai.FindBuildSiteNear(Catalog::Def(d), at, r);
	return gJsnSite[d];
}

int gHomeRadarLog = -1000;

// THEIR CANNONS, FROM THEIR SIDE (his 12-10: our counters are worth the loss they prevent). Their seen long-range
// guns shell the cell of ours where metal falls fastest, at the battery's own landing arithmetic (Brain::LrLand);
// a dome of def sd over that cell is worth the drop in that best rate, since they turn to the next cell.
int gStcAt = -1000000, gStcDef = -1, gStcLogAt = 0;
float gStcGain = 0.f;
AIFloat3 gStcPos;
float ShieldStopsCannons(int sd, AIFloat3& out at)
{
	if ((gStcDef == sd) && (ai.frame - gStcAt < 2 * SECOND)) {
		at = gStcPos;
		return gStcGain;
	}
	gStcAt = ai.frame;
	gStcDef = sd;
	gStcGain = 0.f;
	const uint ng = Brain::gFgP.length();
	const float R = Catalog::gShieldR[sd];
	if ((ng == 0) || (R <= 1.f))
		return 0.f;
	const int cols = int(AiTerrainWidth() / Brain::LR_CELL) + 1;
	array<int> cell;
	array<float> cm, ch, cx, cz;
	for (uint i = 0; i < gOwnBig.length(); ++i) {
		CCircuitUnit@ u = gOwnBig[i];
		if ((u is null) || (u.circuitDef is null))
			continue;
		const AIFloat3 p = u.GetPos(ai.frame);
		if (!OnMap(p))
			continue;
		const int ud = int(u.circuitDef.id);
		const int c = int(p.x / Brain::LR_CELL) + cols * int(p.z / Brain::LR_CELL);
		int k = cell.find(c);
		if (k < 0) {
			k = int(cell.length());
			cell.insertLast(c);
			cm.insertLast(0.f); ch.insertLast(0.f); cx.insertLast(0.f); cz.insertLast(0.f);
		}
		const float m = Catalog::gCostM[ud];
		cm[k] += m;
		ch[k] += Catalog::gHealth[ud];
		cx[k] += p.x * m;
		cz[k] += p.z * m;
	}
	const uint nc = cell.length();
	array<float> rate0(nc, 0.f), d(nc, 0.f), ds(nc, 0.f), q(nc, 0.f), r(nc, 0.f);
	array<int> mask(nc, 0);
	float best0 = 0.f;
	int k0 = -1;
	for (uint k = 0; k < nc; ++k) {
		if (cm[k] <= 0.f)
			continue;
		const AIFloat3 c(cx[k] / cm[k], 0.f, cz[k] / cm[k]);
		for (uint g = 0; g < ng; ++g) {
			const int gd = Brain::gFgD[g];
			if (Brain::gFgP[g].distance2D(c) > Catalog::gMaxRange[gd])
				continue;
			d[k] += Catalog::gDps[gd];
			ds[k] += Catalog::gShieldDps[gd];
			mask[k] |= Catalog::gShotSh[gd];
		}
		if (d[k] <= 0.f)
			continue;
		for (uint s = 0; s < gProtUnit[PROT_SHIELD].length(); ++s) {
			CCircuitUnit@ su = gProtUnit[PROT_SHIELD][s];
			if ((su is null) || (su.circuitDef is null))
				continue;
			const int od = int(su.circuitDef.id);
			if (((Catalog::gShieldIT[od] & mask[k]) == 0) || (su.GetPos(ai.frame).distance2D(c) >= Catalog::gShieldR[od]))
				continue;
			q[k] += Catalog::gShieldP[od];
			r[k] += Catalog::gShieldRegen[od];
		}
		rate0[k] = d[k] * Brain::LrLand(ch[k], d[k], ds[k], q[k], r[k]) * cm[k] / ch[k];
		if (rate0[k] > best0) {
			best0 = rate0[k];
			k0 = int(k);
		}
	}
	if (k0 < 0)
		return 0.f;
	gStcPos = AIFloat3(cx[k0] / cm[k0], 0.f, cz[k0] / cm[k0]);
	float best1 = 0.f;
	for (uint k = 0; k < nc; ++k) {
		if (rate0[k] <= 0.f)
			continue;
		float rk = rate0[k];
		const AIFloat3 c(cx[k] / cm[k], 0.f, cz[k] / cm[k]);
		if (((Catalog::gShieldIT[sd] & mask[k]) != 0) && (c.distance2D(gStcPos) < R))
			rk = d[k] * Brain::LrLand(ch[k], d[k], ds[k], q[k] + Catalog::gShieldP[sd], r[k] + Catalog::gShieldRegen[sd])
					* cm[k] / ch[k];
		if (rk > best1)
			best1 = rk;
	}
	gStcGain = best0 - best1;
	at = gStcPos;
	if (ai.frame >= gStcLogAt) {
		gStcLogAt = ai.frame + 30 * SECOND;
		AiLog(Factory::T() + "apex: shield-cannon t=" + ai.teamId + " def=" + Catalog::Def(sd).GetName() + " guns=" + ng
			+ " cells=" + nc + " best0=" + formatFloat(best0, "", 0, 2) + " best1=" + formatFloat(best1, "", 0, 2)
			+ " at=" + int(gStcPos.x) + "," + int(gStcPos.z) + " cellM=" + int(cm[k0]) + " d=" + int(d[k0])
			+ " ds=" + int(ds[k0]) + " q=" + int(q[k0]) + " r=" + int(r[k0]));
	}
	return gStcGain;
}

// A gate on the bombardment term closed: the shield still stands on what it stops of their cannons.
bool ShieldCannonOnly(float cannonG, const AIFloat3& in cAt, AIFloat3& out at, float& out gain)
{
	if (cannonG <= 0.f)
		return false;
	gain = cannonG;
	at = cAt;
	return true;
}

bool SenseGainOf(CCircuitUnit@ unit, int d, int cls, const AIFloat3& in core,
		float rate, AIFloat3& out at, float& out gain)
{
	at = core;
	gain = 0.f;
	// THE HELD LINE GETS ITS EYES, ITS JAMMER AND ITS AA FIRST (his doctrine:
	// "T2 radar and T2 jammer... only after all that, AA flak", and after the
	// 4v4 whose line stood ten minutes without any: "One thing we didn't do
	// well that game was making Jammers/radar up front, and anti air"). One
	// of each per line section, sited a pitch behind the guns, only on quiet
	// ground; the base's own logic below is untouched once the line has them.
	AIFloat3 lineAt;
	int lineN = 0;
	// ...and only ground our army plainly owns.
	const bool lineUp = WallLineQuiet(lineAt, lineN);
	if (cls == PROT_RADAR) {
		AIFloat3 gapAt;
		float unseenFrac = 0.f;
		float fill = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
		if (fill <= 1.f)
			fill = 180.f;
		// THE SURPRISE IT PREVENTS: the enemy army we cannot see now, over the
		// army horizon. Before we have seen any of it, a player assumes they
		// field about what we do.
		float foeEst = Military::FoeBelievedM();
		foeEst = (ArmyValue() > foeEst) ? ArmyValue() : foeEst;
		float foeUnseen = foeEst - Military::FoeLiveM();
		foeUnseen = (foeUnseen > 0.f) ? foeUnseen : 0.f;
		const float surprise = foeUnseen / fill;
		// an unwatched line is the approach itself, blind: the whole surprise
		const float watch = Catalog::gRadarR[d] * ai.GetTunable("apex_radar_overlap", TUNE_RADAR_OVERLAP);
		// HOME IS NEVER BLIND (his 11-20: "radar should be up before the commander leaves the home base", and at 5
		// minutes still none). The warning is worth what we own over the army's fill horizon, the currency EyesSavedM
		// uses. Offered at home itself, ahead of the gap search: sited from the builder's gap, the home clause never
		// fired in the 11-20 watch game (no mast all game, the radar want priced 25 times in 6 minutes).
		if (Builder::gHomeSet && (ai.GetTunable("apex_home_radar", TUNE_HOME_RADAR) > 0.f) && (Catalog::gRadarR[d] > 1.f)
			&& !RadarSees(Builder::gHomePos)
			&& !ai.SensorRedundantAt(Catalog::Def(d), Builder::gHomePos))
		{
			at = Builder::gHomePos;
			// the commander is the stake a home warning guards most (measured without him: gain 2.6-3.7, the mast
			// second in the auction at v 21-77 under extractors all 7 minutes, never built)
			float comM = 0.f;
			if (Builder::gComm !is null)
				comM = Catalog::gCostM[int(Builder::gComm.circuitDef.id)];
			gain = (gAssetsM + comM) / fill + surprise;
			// A WARNING PAYS FROM THE FIRST ARRIVAL: until anything of theirs can walk here it warns of nothing, and
			// priced from now the mast took the commander from his second extractor at minute 0.7 with nothing
			// within 180 s of home (Carrot 12-13; v0.5.28 raises it at 1.5)
			float wait = Military::NearestFoeEtaS();
			const float spd = FoeSpeedCap();
			const float walk = ((Military::FoeBaseDist() > 0.f) && (spd > 1.f)) ? (Military::FoeBaseDist() / spd) : 0.f;
			if ((wait < 0.f) || (walk < wait))
				wait = walk;
			gain *= (wait < fill) ? (1.f - wait / fill) : 0.f;
			if (ai.frame - gHomeRadarLog > 300) {
				gHomeRadarLog = ai.frame;
				AiLog("apex: radar-home t=" + ai.teamId + " g=" + gain + " assets=" + gAssetsM + " wait=" + int(wait));
			}
			return gain > 0.f;
		}
		// A mast the radar task would abort on its first update -- a friendly radar within 500 -- is no want
		// (the 16-AI benchmark: corrad decided 587 times in 4 minutes, placed 29).
		if (lineUp && (Catalog::gRadarR[d] > 1.f) && !ai.SensorRedundantAt(Catalog::Def(d), lineAt)
			&& !ProtCovered(PROT_RADAR, lineAt, Catalog::gRadarR[d] * 0.6f))
		{
			at = lineAt;
			gain = (gProtM + ArmyValue()) * rate + surprise;
			if (RadarPriceOn()) {
				float armyShare = 0.f;
				const float armyNew = RadarArmyNewM(lineAt, watch, armyShare);
				const float g = (armyNew + RadarGroundNewM(lineAt, watch)) * rate + surprise * armyShare;
				RadarPriceNote(gain, g);
				gain = g;
			}
			return gain > 0.f;
		}
		if (Gate(GATE_RADAR_GAP,
				!RadarGap(unit.GetPos(ai.frame), Catalog::gRadarR[d], gapAt, unseenFrac)))
			return false;
		// The gap is watched FROM SAFETY, never stood in. Gap sites past
		// the front or on hot ground ate constructors all game (2,069
		// sense elections, 33 radars standing at once never; 84 radar
		// frames died) -- the same "never send a con to build a tower in a
		// dangerous place" ruling every other static build already obeys.
		if (Gate(GATE_RADAR_FRONT,
				Front::FoeKnown() && Builder::PastFront(gapAt)))
			return false;
		if (Gate(GATE_RADAR_HOT, ai.GetEnemyCostAt(gapAt, 900.f)
				> Catalog::gCostM[int(unit.circuitDef.id)]))
			return false;
		if (ai.SensorRedundantAt(Catalog::Def(d), gapAt))
			return false;
		at = gapAt;
		// Eyes for the army too: blind units chase shadows (apexearth:
		// "build radars so our units have intelligence"). Worth what is
		// still unwatched, so coverage follows the front instead of one
		// tower sitting at home for the whole game.
		gain = (gAssetsM + ArmyValue()) * rate * unseenFrac;
		// THE WARNING IS COVER. A guard reaches what it can get to before
		// the building dies, and radar warning extends that reach for every
		// guard at once, so the base needs fewer light units to be covered.
		// The metal of units the mast makes unnecessary, over the army's
		// fill horizon, is its gain -- the same currency ArmyGapStream uses
		// (apexearth: "we need vision and speed in order to properly defend
		// ourselves"; "it's cheap and we should make it").
		gain += Military::EyesSavedM() / fill * unseenFrac;
		gain += surprise * unseenFrac;
		// WHAT THE EYES ARE WORTH TO THE ARMY (his 10-14: 10-13% of constructor
		// time went on radar): the army and the buildings this mast newly
		// watches, not a share of everything we own wherever any gap is open.
		if (RadarPriceOn()) {
			float armyShare = 0.f;
			const float armyNew = RadarArmyNewM(gapAt, watch, armyShare);
			const float groundShare = (gRcTotalM > 1.f) ? (gRgNewM / gRcTotalM) : 0.f;
			const float g = (armyNew + gRgNewM) * rate
					+ Military::EyesSavedM() / fill * groundShare
					+ surprise * armyShare;
			RadarPriceNote(gain, g);
			gain = g;
		}
	} else if (cls == PROT_JAM) {
		CCircuitDef@ bestJam = Military::JammerDef(unit.circuitDef);
		if (Gate(GATE_JAM_SHORT, (bestJam !is null) && (int(bestJam.id) != d)
				&& (JamReach(int(bestJam.id)) > JamReach(d))))
			return false;
		AIFloat3 shAt;
		const float shG = JamShelledGain(d, shAt);
		if (shG > 0.f) {
			// the engine's site, spaced like the cluster path below (11-15: asked at 7024,5968, stood 33 from a jammer)
			const AIFloat3 shSite = JamSiteNear(d, shAt, JamReach(d));
			if (OnMap(shSite) && (shSite.distance2D(shAt) <= JamReach(d))
				&& !ProtCovered(PROT_JAM, shSite, JamSpacing(d)))
			{
				JamSiteLog(d, shSite, 3, JamReach(d));
				at = shSite;
				gain = shG;
				return true;
			}
		}
		// Tower concentrations want jamming first (apexearth): find a
		// cluster of >=3 defenses with no jammer in reach.
		//
		// THE SPACING NEVER TRUSTS THE BINDING ALONE. Every overlap test
		// here is CCircuitDef::GetJammerRadius, and a binding that reads
		// zero makes `distance < 0` false for every standing jammer, so
		// nothing is ever covered and each election sites another one on
		// top of the last (apexearth, watched: "purple has 11 jammers
		// too, many of them right next to each other. they provide no
		// coverage benefit"). Floored by the 300-elmo cluster radius this
		// same rule uses to decide what a cluster IS -- one jammer per
		// cluster is the stated intent, so a dead radius degrades to that
		// instead of to no limit at all. The raw value is logged once.
		const float jr = JamSpacing(d);
		// A point is covered by the jammer's REAL radius, and the tower is
		// sited where it can stand inside it: the engine may place up to 1600
		// elmos from the ask, so a cover test at the ask alone never closes.
		const float jamR = JamReach(d);
		AIFloat3 jat = core;
		bool found = false;
		int how = 0;
		if (lineUp && !ProtCovered(PROT_JAM, lineAt, jamR)) {
			jat = lineAt;
			found = true;
			how = 2;
		}
		const array<AIFloat3>@ clusters = JamClusters();
		for (uint jd = 0; jd < clusters.length() && !found; ++jd) {
			if (!ProtCovered(PROT_JAM, clusters[jd], jamR)) {
				jat = clusters[jd];
				found = true;
				how = 1;
			}
		}
		if (Gate(GATE_JAM_COVER, !found && ProtCovered(PROT_JAM, core, jamR)))
			return false;
		const AIFloat3 jsite = JamSiteNear(d, jat, jamR);
		if (Gate(GATE_JAM_SITE, !OnMap(jsite) || (jsite.distance2D(jat) > jamR)))
			return false;
		// A SECOND JAMMER MUST CLEAR THE FIRST wherever it is going.
		if (Gate(GATE_JAM_COVER, ProtCovered(PROT_JAM, jsite, jr)))
			return false;
		jat = jsite;
		JamSiteLog(d, jat, how, jamR);
		if (how == 2) {
			at = jat;
			gain = gProtM * rate * 0.8f;
			return gain > 0.f;
		}
		// A JAMMER DENIES RADAR, so it is worth nothing until something is
		// USING radar against us -- indirect fire that shoots what it cannot
		// see. Priced on assets alone it won an early sense ticket over the
		// sentries and mexes we actually needed (apexearth, watched: "we're
		// making a jammer long before it would ever provide value"). Same
		// shape as the shield gate below, and for the same reason.
		const float indirect = Military::EnemyCostOf(Unit::Role::ARTY.type)
				+ Military::EnemyCostOf(Unit::Role::SKIRM.type) * 0.5f;
		if (Gate(GATE_JAM_ARTY, indirect < 200.f))
			return false;
		at = jat;
		gain = ((indirect < gAssetsM) ? indirect : gAssetsM)
				* rate * (found ? 0.8f : 0.5f);
	} else if (cls == PROT_SHIELD) {
		// Shields answer bombardment: worth the arty mass they blank,
		// covering the interior (the stock feature our gap survey ranked
		// first; their arty ground our statics 38k:7k).
		// An enemy LRPC fires from across the map, so no gate below applies to it: its dome is priced on its own
		// (ShieldStopsCannons, every gate's fallback), and the shells already landing are the floor at the end.
		AIFloat3 cAt;
		const float cannonG = ShieldStopsCannons(d, cAt);
		float artyS = Military::EnemyCostOf(Unit::Role::ARTY.type)
				+ Military::EnemyCostOf(Unit::Role::SKIRM.type) * 0.5f;
		// THE SHIELD IN THE LINE. A shield behind the mains stops the shells
		// of their tanks as well as their artillery: against a tank army the
		// line holds with shields and does not without. Sited on the support
		// row where the most gun worth stands in its radius and no shield is
		// committed yet; the shells it answers there are their assault metal
		// too, and the stake is the guns it keeps alive.
		AIFloat3 lineAtS;
		float lineGuns = 0.f;
		const float shR = (Catalog::gShieldR[d] > 1.f) ? Catalog::gShieldR[d] : 400.f;
		const bool onLine = WallSupportSlot(shR, lineAtS, lineGuns, PROT_SHIELD)
				&& (lineGuns > 1.f);
		if (onLine) {
			artyS += Military::EnemyCostOf(Unit::Role::ASSAULT.type);
			at = lineAtS;
		}
		// apex-patch (local) 103: the shelled front first, past the core's gates. v0.5.28's arty census no longer counts
		// an LRPC, so this comes before the arty gate; its own dome pricing (ShieldStopsCannons) needs their guns seen.
		const bool sfFront = (LrpcStake() > 0.f) && ShFOn() && !onLine;   // review 103: the held line's dome keeps its slot
		if (sfFront) {
			AIFloat3 sfSite;
			float sfG = 0.f;
			if (ShFSite(d, shR, sfSite, sfG)) {
				at = sfSite;
				gain = sfG;
				return true;
			}
		}
		if (Gate(GATE_SHLD_ARTY, artyS < 200.f))
			return ShieldCannonOnly(cannonG, cAt, at, gain);
		// ...and only when a threat is actually NEAR: a global arty
		// census bought shield stacks in a base nothing could reach
		// (apexearth: "too many shields while theres still no threat
		// very close"). The bombardier must be within twice its reach
		// of what the shield would cover -- unless it is an LRPC, whose
		// reach covers everything.
		if (!onLine && Gate(GATE_SHLD_FAR, ai.GetEnemyCostAt(core, 1800.f) < 200.f))
			return ShieldCannonOnly(cannonG, cAt, at, gain);
		// apex-patch (local) 103: under their guns a dome at the core no longer bars the worst-hit siting below
		const bool sfCoreCov = !onLine && ProtCovered(PROT_SHIELD, core, 400.f);
		if (!onLine && Gate(GATE_SHLD_COVER, sfCoreCov && !sfFront))
			return ShieldCannonOnly(cannonG, cAt, at, gain);
		// THE SAME THREE TERMS AS AA BELOW: what is at risk, how often it is
		// being hit, and the share THIS dome newly blanks. What stood here
		// was an insurance rate with a x4 fudge -- the shape AA was rewritten
		// away from, and it lost every auction for the same reason.
		// Saturation is arithmetic: each dome raises cover, which lowers both
		// the arrival rate and the next dome's share, so no cap is needed.
		float shFrac = ai.GetTunable("apex_shield_cover_frac", TUNE_SHIELD_COVER_FRAC);
		if (shFrac < 0.01f)
			shFrac = 0.01f;
		const float shTrade = 1.f / shFrac;
		float shCover = 0.f;
		for (uint si = 0; si < gProtDefId[PROT_SHIELD].length(); ++si)
			shCover += Catalog::gCostM[gProtDefId[PROT_SHIELD][si]] * shTrade;
		const float shAdds = Catalog::gCostM[d] * shTrade;
		float sShort0 = (artyS - shCover) / artyS;
		if (sShort0 < 0.f)
			sShort0 = 0.f;
		float sShort1 = (artyS - (shCover + shAdds)) / artyS;
		if (sShort1 < 0.f)
			sShort1 = 0.f;
		const float stoppedS = sShort0 - sShort1;
		if (Gate(GATE_SHLD_SAT, stoppedS <= 0.f))
			return ShieldCannonOnly(cannonG, cAt, at, gain);
		// Turrets are excluded from the stake for the same reason AA and
		// SiegeRiskAt exclude them: defence must not be its own reason.
		float econS = onLine ? lineGuns : (gAssetsM - gProtM);
		if (econS < 0.f)
			econS = 0.f;
		const float horizS = ai.GetTunable("apex_exposed_loss_s", TUNE_EXPOSED_LOSS_S);
		const float anchorS = 1.f / ((horizS > 1.f) ? horizS : 120.f);
		const float shHz = anchorS * (artyS / (artyS + shCover))
				* ai.GetTunable("apex_shield_urgency", TUNE_SHIELD_URGENCY);
		const float gainS = econS * shHz * stoppedS;
		// Measured bombardment losses are a FLOOR, not the whole price --
		// they are what plasma has already cost us, which arrives after the
		// mex is dead. Exactly AA's use of AirLossRate.
		const float measuredS = Military::PlasmaLossRate() * stoppedS;
		gain = (measuredS > gainS) ? measuredS : gainS;
		if (cannonG > gain) {
			gain = cannonG;
			at = cAt;
		}
		// Under LRPC fire a dome is worth the shells that land in it: the
		// bombardment rate times the share of our recent structure losses inside
		// its radius, sited on the worst-hit unshielded spot.
		const float plasma = Military::PlasmaLossRate();
		if ((LrpcStake() > 0.f) && (plasma > 0.f)) {
			float totL = 0.f;
			for (uint li = 0; li < gLossM.length(); ++li)
				totL += gLossM[li];
			float bestL = 0.f;
			AIFloat3 bestP;
			for (uint li = 0; (li < gLossPos.length()) && (totL > 1.f); ++li) {
				if (ProtCovered(PROT_SHIELD, gLossPos[li], shR * 0.5f))
					continue;
				const float l = LossNearM(gLossPos[li], shR);
				if (l > bestL) {
					bestL = l;
					bestP = gLossPos[li];
				}
			}
			const float gainL = (totL > 1.f) ? (plasma * bestL / totL) : 0.f;
			if (gainL > gain) {
				gain = gainL;
				at = bestP;
			}
			if (ai.frame >= gNextShieldLog) {
				gNextShieldLog = ai.frame + 30 * SECOND;
				AiLog(Factory::T() + "apex: shield-lrpc t=" + ai.teamId + " plasma=" + formatFloat(plasma, "", 0, 2)
					+ " dome=" + int(bestL) + "/" + int(totL) + " gainL=" + formatFloat(gainL, "", 0, 2)
					+ " gainS=" + formatFloat(gainS, "", 0, 2) + " measuredS=" + formatFloat(measuredS, "", 0, 2)
					+ " at=" + int(at.x) + "," + int(at.z));
			}
		}
		// apex-patch (local) 103: past a covered core only to a worst-hit spot, never another dome on the core
		if (Gate(GATE_SHLD_COVER, sfCoreCov && (at.distance2D(core) < 1.f)))
			return false;
	} else if (cls == PROT_AA) {
		if (AatOn()) {
			AIFloat3 pAt;
			float pGain = 0.f;
			if (AatStaticPrice(d, pAt, pGain)) {
				at = pAt;
				gain = pGain;
				return true;
			}
		}
		// On the perimeter, not the anchor: AA set no position at all, so
		// every battery landed on the start position.
		{
			// ...A WAYS OUTSIDE (apexearth 2026-09-18: "enemy bombers have to
			// be killed before they reach inside our base"): one of its own
			// ranges beyond the rim gap on that bearing.
			AIFloat3 aat;
			if (RimGapSite(PROT_AA, aat))
				at = AaTowardFoe(aat, d);   // toward their base, not outward from ours: a rear gap pushed it further back
			// ...and the held line before the rim, once air has been seen
			// (the gate below), while nothing that shoots up covers it.
			if (lineUp && (Catalog::gMaxRange[d] > 1.f)
				&& !ProtCovered(PROT_AA, lineAt, Catalog::gMaxRange[d] * 0.8f))
				at = lineAt;
		}
		const float aaTrade = 1.f / AACoverFrac();
		const float air = StaticAAAirM();
		if (Gate(GATE_AA_NOAIR, air <= 0.f))
			return false;
		// WHAT THE BOMBS ARE ACTUALLY COSTING US, priced like a turret:
		// the metal/s we are measurably losing to aircraft, times the
		// share of their air this tower newly stops. The old form was an
		// insurance rate on the base with a x4 urgency fudge bolted on,
		// which read ~1 metal/s while bombers ate the economy -- and it
		// lost every auction (apexearth, watched: "T1 anti air is very
		// cheap yet we still have not made it... I estimate a team cost
		// of around 250-300 would have saved us more than that").
		// AA metal counted against air metal at the cover ratio, so cover
		// reaches the target -- and the want prices itself out -- at
		// exactly apex_aa_cover_frac of our share of the air we have seen.
		// No count, no cap. Mobile AA over the base counts here too, so the
		// two AA budgets saturate against each other instead of both
		// answering the same bombers.
		// STATIC AA ONLY covers the base: the mobile AA is where the army is
		// (his watch: 8 AA posts against 44 heavy guns, the fighters counted
		// as the base's cover).
		float aaCover = 0.f;
		for (uint ai2 = 0; ai2 < gProtDefId[PROT_AA].length(); ++ai2)
			aaCover += Catalog::gCostM[gProtDefId[PROT_AA][ai2]] * aaTrade;
		const float aaAdds = Catalog::gCostM[d] * aaTrade;
		float aShort0 = (air - aaCover) / air;
		if (aShort0 < 0.f)
			aShort0 = 0.f;
		float aShort1 = (air - (aaCover + aaAdds)) / air;
		if (aShort1 < 0.f)
			aShort1 = 0.f;
		const float stopped = aShort0 - aShort1;
		if (Gate(GATE_AA_SAT, stopped <= 0.f))
			return false;
		// THE SAME THREE TERMS AS A GROUND TURRET: what is at risk, how
		// often it gets hit, and the share this tower newly stops. AA used
		// an insurance rate on min(their air, our base), which capped the
		// value at risk by the SIZE of their air force -- and `stopped`
		// already measures our cover against exactly that force. That is
		// the double count ThreatM records and rejects on the ground side,
		// and it is why AA priced at gain=0.09 against energy's 4.75 and we
		// fielded exactly one Nettle per game however many bombers came.
		//
		// Turrets are excluded from the stake for the same reason
		// SiegeRiskAt excludes them: defence must not be its own reason.
		// Saturation is arithmetic -- every tower raises aaCover, which
		// lowers both the arrival rate and the next tower's share.
		float econA = gAssetsM - gProtM;
		if (econA < 0.f)
			econA = 0.f;
		const float horizA = ai.GetTunable("apex_exposed_loss_s", TUNE_EXPOSED_LOSS_S);
		const float anchorA = 1.f / ((horizA > 1.f) ? horizA : 120.f);
		const float airHz = anchorA * (air / (air + aaCover))
				* ai.GetTunable("apex_aa_urgency", TUNE_AA_URGENCY);
		float gainA = econA * airHz * stopped;
		// Measured losses are a FLOOR, not the whole price: they are what
		// air has already cost us, which arrives after the mex is dead.
		const float measured = Military::TeamAirLossRate() * stopped;
		gain = (measured > gainA) ? measured : gainA;
	} else if (cls == PROT_TARGFAC) {
		// apexearth's spec: three wanted per alliance, diminishing.
		const int have = int(gProtPos[PROT_TARGFAC].length()) + AllyTargFacs();
		const int want3 = int(ai.GetTunable("apex_targfac_want", TUNE_TARGFAC_WANT));
		if (Gate(GATE_TF_ENOUGH, have >= want3))
			return false;
		gain = gAssetsM * rate * float(want3 - have) / float(want3);
	}
	return true;
}

int gAllyTfN = 0;
int gAllyTfAt = -1000000;
int AllyTargFacs()
{
	if (ai.frame - gAllyTfAt < 10 * SECOND)
		return gAllyTfN;
	gAllyTfAt = ai.frame;
	gAllyTfN = 0;
	const array<float>@ al = ai.GetAllyStatics();
	if (al is null)
		return 0;
	for (uint i = 2; i < al.length(); i += 3) {
		const int d = int(al[i]);
		if ((d >= 0) && (d < int(Catalog::gTargFac.length())) && Catalog::gTargFac[d])
			++gAllyTfN;
	}
	return gAllyTfN;
}

float AACoverFrac()
{
	const float f = ai.GetTunable("apex_aa_cover_frac", TUNE_AA_COVER_FRAC);
	return (f < 0.01f) ? 0.01f : f;
}

// The air the static AA is sized against. AS SOON AS WE HAVE SEEN ANY
// (apexearth: "just make the AA if we've seen enemy air... it doesn't have to be
// a ton"): AirSeenEver has no AA_IGNORE floor and no freshness window -- a bomber
// that has flown home is still a bomber. OUR SHARE of a side-wide reading, as
// RoleTarget divides it on the mobile side. The rear specialist is a fatter
// target and carries a larger share. LATER BY ECONOMY, FLAK WHETHER OR NOT AIR
// HAS SHOWN (docs/doctrine.md): HeavyAAWant's income floor was only a ceiling, never a
// purchase; here it is the air those flak saturate against at the cover ratio.
// x the anti-air head.
// THEIR AIR BEFORE IT IS SEEN IS NOT NONE: it is the share of the army we expect (the ground towers' prior) that
// their plants could put in the air, one plant kind among those this map lets them build. Read as zero, no AA stood
// until the first bombers had already hit the energy (his 12-14 watch).
float gAaKindShare = 0.f;
bool gAaKindSet = false;
float AirKindShare()
{
	if (gAaKindSet)
		return gAaKindShare;
	array<bool> kind = {false, false, false};
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::gAvailable[d] || Catalog::gMobile[d] || (Catalog::gBuildsList[d].length() == 0) || (PlantTier(d) != 1))
			continue;
		const int c = PlantClass(d);
		if ((c < 0) || (c > 2) || ((c == PC_WATER) && !MapHasWater()))
			continue;
		kind[c] = true;
	}
	const int n = (kind[0] ? 1 : 0) + (kind[1] ? 1 : 0) + (kind[2] ? 1 : 0);
	if (n == 0)
		return 0.f;
	gAaKindShare = kind[PC_AIR] ? (1.f / float(n)) : 0.f;
	gAaKindSet = true;
	return gAaKindShare;
}

// Their air a player assumes before seeing it: our side of the prior wave, the share of it a plant kind the map
// allows them would field.
float AirPriorM()
{
	return ArmyTargetFull() * ai.GetTunable("apex_def_prior_share", TUNE_DEF_PRIOR_SHARE) * TeamExposure()
			* AirKindShare();
}

float StaticAAAirM()
{
	const float allies = Military::AllyCount();
	float air = Military::AirSeenEver() / ((allies > 1.f) ? allies : 1.f);
	const float prior = AirPriorM();
	if (prior > air)
		air = prior;
	if (EcoRoleActive())
		air *= ai.GetTunable("apex_eco_aa_mult", TUNE_ECO_AA_MULT);
	const float floorAir = (Military::gFlak !is null)
			? float(Military::FlakFloorN()) * Military::gFlak.costM / AACoverFrac() : 0.f;
	if (floorAir > air)
		air = floorAir;
	return air * gAAMul;
}

float StaticAAHaveM()
{
	float m = 0.f;
	for (uint i = 0; i < gProtDefId[PROT_AA].length(); ++i)
		m += Catalog::gCostM[gProtDefId[PROT_AA][i]];
	return m;
}

}  // namespace Market
