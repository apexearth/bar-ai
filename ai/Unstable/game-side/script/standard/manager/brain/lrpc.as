namespace Brain {

// THE BATTERY FIRES AS ONE (apex_lrpc_focus; his 10-23: "When we make LRPC its kinda like nukes, we should have them
// all focusing specific enemy areas which we want to defeat"; "sometimes switching targets fully and suddenly will
// catch someone else off-guard"). Each gun used to shoot whatever the engine picked in its reach. Every 10 s the
// enemy buildings we know of (seen or remembered), and armies on our half, are summed per 256-elmo cell; a cell is
// worth its metal times the guns of ours that reach it, and every gun in reach of the chosen cell is ordered onto it.
// The battery holds the
// cell until it is spent (half its value gone) or another is worth half again as much, then moves whole.

const float LR_CELL = 256.f;
AIFloat3 gLrFocus;
bool gLrHave = false;
float gLrFocusV0 = 0.f;    // the cell's worth when chosen
float gLrFocusM0 = 0.f;    // its own metal then: spent is judged on this, an unlock comes and goes with the dome's charge
int gLrSerial = 0;         // bumped on every switch
array<int> gLrOrdered;     // gun ids ordered onto the current focus
array<int> gLrTarget;      // ...and the enemy id each was given (parallel)
int gLrNextAt = 0;
int gLrShotAt = -1;
array<int> gLrDmgId;       // targets shot at, and the damage sent at each (zeroed when seen again)
array<float> gLrDmg;
array<int> gLrDmgDef;      // the def the id had when first listed (ids are reused)
int gLrWrittenOff = 0;     // ledger targets presumed dead at the last look
int gLrDomeLogAt = 0;

// out of sight and already sent a kill's worth: presumed gone until seen again
bool LrPresumedDead(int id, int d, int los)
{
	const int k = gLrDmgId.find(id);
	if (k < 0)
		return false;
	if ((los & (1 | 2)) != 0) {
		gLrDmg[uint(k)] = 0.f;
		return false;
	}
	return gLrDmg[uint(k)] >= Catalog::gHealth[d];
}
int gLrLookSerial = -1;   // apex-patch (local): the focus last noted as a wanted look
int gLrLookNext = 0;      // apex-patch (local): when the same focus may be noted again

// An army on our half is a target, at its metal like a building (his 11-15: "if our artillery can severely damage an
// attacking army they should ... if the enemy is encroaching, sick the lrpc on them"). Seen or on radar now only.
bool LrWorth(int d, int los, const AIFloat3& in p)
{
	if (!Catalog::gMobile[d])
		return true;
	if (Catalog::gFlyer[d] || (Catalog::gSurfT[d] <= 0.01f) || ((los & (1 | 2)) == 0))
		return false;
	// apex-patch (local) 99v: a T3 unit is a target anywhere in reach (user 2026-12-10: "destroy solo T3 units")
	if ((ai.GetTunable("apex_lrpc_t3_any", TUNE_LRPC_T3_ANY) > 0.f) && (Market::DefTier(d) >= 3))
		return true;
	return Military::ForwardFraction(p) < 0.5f;
}

// apex-patch (local) 99r: a super gun is never held (user 2026-12-10: "keep the item on auto fire"): one held
// before is stopped and handed back to its own aim, once.
array<int> gLrFreed;
void LrFreeSuper(int d)
{
	array<CCircuitUnit@>@ lfUs = ai.GetOwnUnitsOfDef(Catalog::Def(d), Builder::gHomePos, 0.f);
	if (lfUs is null)
		return;
	for (uint k = 0; k < lfUs.length(); ++k) {
		if (lfUs[k] is null)
			continue;
		const int lfId = int(lfUs[k].id);
		if (gLrFreed.find(lfId) >= 0)
			continue;
		gLrFreed.insertLast(lfId);
		const int lfAt = gLrOrdered.find(lfId);
		if (lfAt >= 0) {
			lfUs[k].CmdStop();
			gLrOrdered.removeAt(uint(lfAt));
			gLrTarget.removeAt(uint(lfAt));
		}
		lfUs[k].SetScriptFree(false);
		AiLog(Factory::T() + "apex: super-gun t=" + ai.teamId + " id=" + lfId + " def=" + Catalog::Def(d).GetName()
			+ " auto=1 held=" + ((lfAt >= 0) ? 1 : 0));
	}
}

// hand every held gun back to its own aim (CSuperTask)
void LrLetGo(array<CCircuitUnit@>@ guns, bool stop)
{
	for (uint g = 0; g < guns.length(); ++g) {
		if (gLrOrdered.find(int(guns[g].id)) < 0)
			continue;
		if (stop)
			guns[g].CmdStop();
		guns[g].SetScriptFree(false);
	}
	gLrOrdered.resize(0);
	gLrTarget.resize(0);
}

// A seen dome over p still holding charge against these shells: what they hit there is the charge, not hp.
bool LrDomeUp(const AIFloat3 &in p, int shotMask)
{
	for (uint i = 0; (i < gCmK.length()) && (shotMask != 0); ++i) {
		const int d = gCmD[i];
		if ((gCmK[i] == CK_SHIELD) && (gCmQ[i] > 0.f) && ((Catalog::gShieldIT[d] & shotMask) != 0)
				&& (gCmP[i].SqDistance2D(p) < Catalog::gShieldR[d] * Catalog::gShieldR[d]))
			return true;
	}
	return false;
}

// The share of a cell's hit points our shells land per second fired, through domes of charge q recharging r per
// second: the domes drain at our damage to shields ds (a Bertha shell does half to a shield), then the cell takes d,
// so h / d bare becomes q / (ds - r) + h / d; nothing while the domes recharge as fast as we drain them.
float LrLand(float h, float d, float ds, float q, float r)
{
	if ((q <= 0.f) && (r <= 0.f))
		return 1.f;
	if ((ds <= r) || (d <= 0.f))
		return 0.f;
	if (h < 1.f)
		h = 1.f;
	return (h / d) / (q / (ds - r) + h / d);
}

bool LrpcFocusOn()
{
	return ai.GetTunable("apex_lrpc_focus", TUNE_LRPC_FOCUS) > 0.f;
}

void UpdateLrpc()
{
	if (!LrpcFocusOn() || (ai.frame < gLrNextAt))
		return;
	gLrNextAt = ai.frame + 10 * SECOND;
	// our guns
	array<CCircuitUnit@> guns;
	array<float> reach, gdps, gsdps;
	float splash = 0.f;
	int shotMask = 0;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (!Catalog::ValidId(d) || Catalog::gMobile[d] || (Market::SuperClassOf(d) != Market::SC_LRPC))
			continue;
		if (Market::IsSuperGun(d)) {   // apex-patch (local) 99r: auto fire
			LrFreeSuper(d);
			continue;
		}
		array<CCircuitUnit@>@ us = ai.GetOwnUnitsOfDef(Catalog::Def(d), Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if (us[k] is null)
				continue;
			guns.insertLast(us[k]);
			reach.insertLast(Catalog::gMaxRange[d]);
			gdps.insertLast(Catalog::gDps[d]);
			gsdps.insertLast(Catalog::gShieldDps[d]);
			shotMask |= Catalog::gShotSh[d];
			if (Catalog::gAoe[d] * 1.25f > splash)
				splash = Catalog::gAoe[d] * 1.25f;
		}
	}
	if (guns.length() == 0)
		return;
	// the damage the held guns sent since the last look, at their targets
	const float dt = (gLrShotAt < 0) ? 0.f : float(ai.frame - gLrShotAt) / float(SECOND);
	gLrShotAt = ai.frame;
	const bool domeUp = gLrHave && LrDomeUp(gLrFocus, shotMask);
	for (uint g = 0; (g < guns.length()) && (dt > 0.f) && !domeUp; ++g) {
		const int have = gLrOrdered.find(int(guns[g].id));
		if (have < 0)
			continue;
		const int t = gLrTarget[uint(have)];
		const int k = gLrDmgId.find(t);
		if (k < 0) {
			gLrDmgId.insertLast(t);
			gLrDmg.insertLast(gdps[g] * dt);
			gLrDmgDef.insertLast(-1);
		} else {
			gLrDmg[uint(k)] += gdps[g] * dt;
		}
	}
	// their buildings, per cell
	const int cols = int(AiTerrainWidth() / LR_CELL) + 1;
	const int rows = int(AiTerrainHeight() / LR_CELL) + 1;
	array<float> cm(cols * rows, 0.f), cam(cols * rows, 0.f), cx(cols * rows, 0.f), cz(cols * rows, 0.f), cr(cols * rows, 0.f), ch(cols * rows, 0.f);
	array<int> used;
	// a ledger entry lives while its id is still listed as the same def: the dead drop out, a reused id starts over
	array<bool> listed(gLrDmgId.length(), false);
	gLrWrittenOff = 0;
	const int total = aiEnemyMgr.GetEnemyUnitTotal();
	for (int i = 0; i < total; ++i) {
		const int d = aiEnemyMgr.GetEnemyUnitDefAt(i);
		if ((d <= 0) || (d > Catalog::gDefCount))
			continue;
		if (gLrDmgId.length() > 0) {
			const int k = gLrDmgId.find(aiEnemyMgr.GetEnemyUnitIdAt(i));
			if ((k >= 0) && (uint(k) < listed.length())) {
				listed[uint(k)] = true;
				if (gLrDmgDef[uint(k)] < 0)
					gLrDmgDef[uint(k)] = d;
				else if (gLrDmgDef[uint(k)] != d) {
					gLrDmgDef[uint(k)] = d;
					gLrDmg[uint(k)] = 0.f;
				}
			}
		}
		const int los = aiEnemyMgr.GetEnemyUnitLosAt(i);
		if ((los < 0) || ((los & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 p = aiEnemyMgr.GetEnemyUnitPosAt(i);
		if (!OnMap(p) || !LrWorth(d, los, p))
			continue;
		if (LrPresumedDead(aiEnemyMgr.GetEnemyUnitIdAt(i), d, los)) {
			++gLrWrittenOff;
			continue;
		}
		const int c = int(p.x / LR_CELL) + cols * int(p.z / LR_CELL);
		if ((c < 0) || (c >= cols * rows))
			continue;
		if (cm[c] <= 0.f)
			used.insertLast(c);
		const float m = Catalog::gCostM[d];
		cm[c] += m;
		ch[c] += Catalog::gHealth[d];
		if (Catalog::gMobile[d]) {
			cam[c] += m;
			const float walk = Catalog::gMaxRange[d] + Catalog::gSpeed[d] * 10.f;
			if (walk > cr[c])
				cr[c] = walk;
		}
		cx[c] += p.x * m;
		cz[c] += p.z * m;
	}
	for (int k = int(listed.length()) - 1; k >= 0; --k) {
		if (!listed[uint(k)]) {
			gLrDmgId.removeAt(uint(k));
			gLrDmg.removeAt(uint(k));
			gLrDmgDef.removeAt(uint(k));
		}
	}
	// THROUGH THEIR SHIELDS (his 12-10). A cell under domes that stop our shells is worth the share of its metal that
	// lands (LrLand); a shield generator also what its group's fall opens up, the metal in reach its domes keep from us.
	const uint nu = used.length();
	array<AIFloat3> uAt(nu);
	array<int> uN(nu, 0);
	array<float> uF(nu, 1.f), uV(nu, 0.f), uU(nu, 0.f);
	array<float> gUn(gCgK.length(), 0.f);
	int domed = 0;
	for (uint u = 0; u < nu; ++u) {
		const int c = used[u];
		const AIFloat3 at(cx[c] / cm[c], 0.f, cz[c] / cm[c]);
		uAt[u] = at;
		float dps = 0.f, sdps = 0.f;
		for (uint g = 0; g < guns.length(); ++g)
			if (guns[g].GetPos(ai.frame).distance2D(at) <= reach[g]) {
				++uN[u];
				dps += gdps[g];
				sdps += gsdps[g];
			}
		array<int> sg;
		array<float> sq, sr;
		float q = 0.f, r = 0.f;
		for (uint i = 0; (i < gCmK.length()) && (shotMask != 0); ++i) {
			const int d = gCmD[i];
			if ((gCmK[i] != CK_SHIELD) || ((Catalog::gShieldIT[d] & shotMask) == 0)
				|| (gCmP[i].SqDistance2D(at) >= Catalog::gShieldR[d] * Catalog::gShieldR[d]))
				continue;
			q += gCmQ[i];
			r += Catalog::gShieldRegen[d];
			const int k = sg.find(gCmG[i]);
			if (k < 0) {
				sg.insertLast(gCmG[i]);
				sq.insertLast(gCmQ[i]);
				sr.insertLast(Catalog::gShieldRegen[d]);
			} else {
				sq[uint(k)] += gCmQ[i];
				sr[uint(k)] += Catalog::gShieldRegen[d];
			}
		}
		uF[u] = LrLand(ch[c], dps, sdps, q, r);
		if ((sg.length() > 0) && (uN[u] > 0) && (ai.frame >= gLrDomeLogAt)) {
			gLrDomeLogAt = ai.frame + 60 * SECOND;
			AiLog(Factory::T() + "apex: lrpc-dome t=" + ai.teamId + " at=" + int(at.x) + "," + int(at.z) + " h=" + int(ch[c]) + " d=" + int(dps)
				+ " ds=" + int(sdps) + " q=" + int(q) + " r=" + int(r) + " land=" + formatFloat(uF[u], "", 0, 3) + " v=" + int(cm[c]));
		}
		if (sg.length() > 0)
			++domed;
		// an army is also worth what of ours it reaches before the next look (its reach plus ten seconds' walk), up to
		// its own metal: it trades about at par before it is stopped, so a lone raider near a rich base does not borrow
		// the base's value (review 11-16) (lrpc_army: 16 Hammers walked into four Berthas while the battery broke fusions)
		float threat = 0.f;
		if (cam[c] > 0.f) {
			threat = Market::StakeAt(at, cr[c]);
			if (threat > cam[c])
				threat = cam[c];
		}
		uV[u] = cm[c] + threat;
		if (uN[u] == 0)
			continue;
		for (uint k = 0; k < sg.length(); ++k)
			gUn[uint(sg[k])] += uV[u] * (LrLand(ch[c], dps, sdps, q - sq[k], r - sr[k]) - uF[u]);
	}
	for (uint i = 0; i < gCmK.length(); ++i) {
		const int g = gCmG[i];
		if ((gCmK[i] != CK_SHIELD) || (gUn[uint(g)] <= 0.f))
			continue;
		const int u = used.find(int(gCmP[i].x / LR_CELL) + cols * int(gCmP[i].z / LR_CELL));
		if (u < 0)
			continue;
		uU[uint(u)] += gUn[uint(g)] / float(gCgN[uint(g)]);
	}
	// the best cell, and the current focus's standing
	float bestS = 0.f, bestV = 0.f, bestA = 0.f, curS = 0.f, curV = 0.f, curM = 0.f, bestF = 1.f, bestU = 0.f;
	int bestN = 0, curN = 0;
	AIFloat3 bestAt;
	const int curC = gLrHave ? (int(gLrFocus.x / LR_CELL) + cols * int(gLrFocus.z / LR_CELL)) : -1;
	for (uint u = 0; u < nu; ++u) {
		const int c = used[u];
		const AIFloat3 at = uAt[u];
		const int n = uN[u];
		const float v = uV[u] + uU[u];
		const float s = v * float(n) * uF[u];
		if (c == curC) {
			curS = s;
			curV = v;
			curM = uV[u];
			curN = n;
		}
		if (s > bestS) {
			bestS = s;
			bestV = v;
			bestA = cam[c];
			bestN = n;
			bestAt = at;
			bestF = uF[u];
			bestU = uU[u];
		}
	}
	string why = "";
	if (!gLrHave && (bestS > 0.f))
		why = "first";
	else if (gLrHave && ((curN == 0) || (curM < 0.5f * gLrFocusM0)) && (bestS > 0.f))
		why = (curV <= 0.f) ? "spent" : ((curN == 0) ? "out-of-reach" : "spent");
	else if (gLrHave && (bestS >= 1.5f * curS) && (bestS > 0.f))
		why = "better";
	if (why != "") {
		LrLetGo(guns, false);
		gLrFocus = bestAt;
		gLrFocus.y = ai.GetElevationAt(gLrFocus);
		gLrHave = true;
		gLrFocusV0 = bestV;
		gLrFocusM0 = bestV - bestU;
		++gLrSerial;
		AiLog(Factory::T() + "apex: lrpc-focus t=" + ai.teamId + " guns=" + bestN + "/" + guns.length()
			+ " at=" + int(bestAt.x) + "," + int(bestAt.z) + " value=" + int(bestV) + " army=" + int(bestA) + " why=" + why
			+ " was=" + int(curV) + "/" + int(gLrFocusV0) + " writtenOff=" + gLrWrittenOff + " ledger=" + gLrDmgId.length()
			+ " land=" + formatFloat(bestF, "", 0, 2) + " unlock=" + int(bestU) + " domed=" + domed);
	} else if (gLrHave && (bestS <= 0.f)) {
		gLrHave = false;   // nothing of theirs left in reach: the guns pick their own targets again
		LrLetGo(guns, true);
		AiLog(Factory::T() + "apex: lrpc-focus t=" + ai.teamId + " released writtenOff=" + gLrWrittenOff + " ledger=" + gLrDmgId.length());
		return;
	}
	if (!gLrHave)
		return;
	// apex-patch (local): a focus out of sight is a wanted look (NoteLook drops one in sight): what the scout sees
	// clears a dead target from memory, so the battery moves on, or confirms it.
	// A new focus is noted at once; the same focus again at most once a minute, so a confirmed target does not
	// take a scout every pass. ACCEPTED: with no scout free the look is not flown and the battery fires as before.
	if ((ai.GetTunable("apex_lrpc_look", TUNE_LRPC_LOOK) > 0.f)
		&& ((gLrSerial != gLrLookSerial) || (ai.frame >= gLrLookNext))) {
		gLrLookSerial = gLrSerial;
		gLrLookNext = ai.frame + 60 * SECOND;
		Military::NoteLook(Military::LOOK_LRPC, gLrFocus, (why != "") ? bestV : curV, 20);
	}
	// an army walks out of a gun's order between looks; while one is the focus, look every 3 s (review 11-16)
	const int fc = int(gLrFocus.x / LR_CELL) + cols * int(gLrFocus.z / LR_CELL);
	if ((fc >= 0) && (fc < cols * rows) && (cam[fc] > 0.f))
		gLrNextAt = ai.frame + 3 * SECOND;
	// AIM AT THE BUILDINGS, NOT THE CELL: ground fire at its centre of mass splashed between them (lrpc_focus: fusions
	// at 11/23/23 s against 10/10/11 s for the engine's own picks). The cell's buildings, dearest first; each gun in
	// reach takes the next one, kept until it dies.
	array<int> tid;
	array<float> tm;
	for (int i = 0; i < total; ++i) {
		const int d = aiEnemyMgr.GetEnemyUnitDefAt(i);
		if ((d <= 0) || (d > Catalog::gDefCount))
			continue;
		const int los = aiEnemyMgr.GetEnemyUnitLosAt(i);
		if ((los < 0) || ((los & (8 | 32 | 64)) != 0))
			continue;
		const AIFloat3 q = aiEnemyMgr.GetEnemyUnitPosAt(i);
		if ((q.distance2D(gLrFocus) > LR_CELL) || !LrWorth(d, los, q) || LrPresumedDead(aiEnemyMgr.GetEnemyUnitIdAt(i), d, los))
			continue;
		// never into our own metal: the C++ aim's guard, which the director bypasses (review 11-16: an army in melee
		// with our line)
		if (ai.GetFriendlyCostIn(q, splash) > 0.f)
			continue;
		float m = Catalog::gCostM[d];
		for (uint k = 0; k < gCmK.length(); ++k) {
			if ((gCmK[k] == CK_SHIELD) && (gCmD[k] == d) && (gCmP[k].SqDistance2D(q) < 16.f)) {
				m += gUn[uint(gCmG[k])] / float(gCgN[uint(gCmG[k])]);
				break;
			}
		}
		uint at = tm.length();
		while ((at > 0) && (tm[at - 1] < m))
			--at;
		tm.insertAt(at, m);
		tid.insertAt(at, aiEnemyMgr.GetEnemyUnitIdAt(i));
	}
	if (tid.length() == 0) {
		LrLetGo(guns, true);   // nothing safe to shoot there: the guns aim themselves until the next look
		return;
	}
	uint next = 0;
	for (uint g = 0; g < guns.length(); ++g) {
		const int id = int(guns[g].id);
		const bool inReach = guns[g].GetPos(ai.frame).distance2D(gLrFocus) <= reach[g];
		const int have = gLrOrdered.find(id);
		if (!inReach) {
			if (have >= 0) {
				guns[g].CmdStop();
				guns[g].SetScriptFree(false);
				gLrOrdered.removeAt(uint(have));
				gLrTarget.removeAt(uint(have));
			}
			continue;
		}
		if ((have >= 0) && (tid.find(gLrTarget[uint(have)]) >= 0))
			continue;   // its target still stands
		const int t = tid[next % tid.length()];
		++next;
		if (!guns[g].CmdAttackEnemy(t))
			continue;
		guns[g].SetScriptFree(true);   // held: CSuperTask leaves it alone (a gun not held aims itself, as before)
		if (have >= 0) {
			gLrTarget[uint(have)] = t;
		} else {
			gLrOrdered.insertLast(id);
			gLrTarget.insertLast(t);
		}
	}
}

}  // namespace Brain
