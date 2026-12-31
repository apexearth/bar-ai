namespace Military {

// THE NET OVER OUR GROUND (11-28, instrument only: nothing here orders a unit). Per bearing of the team hull: can
// their ground walk in, and how much of our army and guns reaches the edge there. Their groups inside the hull are
// breaches; one that outweighs what of ours reaches it is bare. `apex: net` every 30 s.
const int SN_PER_CALL = 3;
const float SN_STANDOFF = 300.f;
array<int8> gSnWalk;
array<float> gSnArmy;
array<float> gSnGuns;
int gSnCursor = 0;
int gSnLogAt = 0;
int gSnLastAt = -1;
float gSnBreachS = 0.f, gSnBareS = 0.f;
float gSnOwed = 0.f;
float gSnBareMS = 0.f;   // metal-seconds of theirs standing inside the hull outweighing what reaches it
const float SN_NEAR = 1000.f;
array<float> gSnUX, gSnUZ, gSnUM;
int gSnSampleAt = -100000;
int gSnJobLogAt = 0;

const array<string> SN_JOB = {"rally", "guard", "defend", "scout", "raid", "attack", "bomb", "melee", "arty", "aa", "ah",
		"support", "super", "siege", "nil", "player", "idle", "wait", "retreat", "builder", "factory", "none"};
int SnJob(CCircuitUnit@ u)
{
	IUnitTask@ t = u.task;
	if (t is null)
		return 21;
	const int ty = int(t.GetType());
	if (ty == int(Task::Type::FIGHTER)) {
		const int ft = t.GetFightType();
		return ((ft >= 0) && (ft < 14)) ? ft : 21;
	}
	return ((ty >= 0) && (ty < 7)) ? 14 + ty : 21;
}

void SnSample()
{
	if (ai.frame - gSnSampleAt < 10 * SECOND)
		return;
	gSnSampleAt = ai.frame;
	gSnUX.resize(0);
	gSnUZ.resize(0);
	gSnUM.resize(0);
	const bool jobLog = (ai.frame >= gSnJobLogAt);
	array<float> jm(SN_JOB.length(), 0.f), jx(SN_JOB.length(), 0.f), jz(SN_JOB.length(), 0.f), jp(SN_JOB.length(), 0.f);
	array<int> jn(SN_JOB.length(), 0);
	for (uint i = 0; i < gCombatId.length(); ++i) {
		CCircuitUnit@ u = ai.GetTeamUnit(Id(gCombatId[i]));
		if ((u is null) || (u.circuitDef is null))
			continue;
		const AIFloat3 p = u.GetPos(ai.frame);
		if (!OnMap(p))
			continue;
		const float um = Catalog::gCostM[int(u.circuitDef.id)];
		gSnUX.insertLast(p.x);
		gSnUZ.insertLast(p.z);
		gSnUM.insertLast(um);
		if (jobLog) {
			const int j = SnJob(u);
			jm[j] += um;
			jx[j] += um * p.x;
			jz[j] += um * p.z;
			++jn[j];
			if (OnMap(gArcFront) && (p.distance2D(gArcFront) < SN_NEAR))
				jp[j] += um;
		}
	}
	if (jobLog) {
		gSnJobLogAt = ai.frame + 60 * SECOND;
		string line = "apex: army-jobs t=" + ai.teamId + " post=" + int(gArcFront.x) + "," + int(gArcFront.z);
		for (uint j = 0; j < SN_JOB.length(); ++j) {
			if ((jn[j] == 0) || (jm[j] <= 0.f))
				continue;
			line += " " + SN_JOB[j] + "=" + jn[j] + "/" + int(jm[j]) + "m@" + int(jx[j] / jm[j]) + "," + int(jz[j] / jm[j])
					+ "/post" + int(100.f * jp[j] / jm[j]) + "%";
		}
		AiLog(Factory::T() + line);
	}
}

float SnArmyNear(const AIFloat3& in pos)
{
	float m = 0.f;
	for (uint i = 0; i < gSnUX.length(); ++i) {
		const float dx = gSnUX[i] - pos.x, dz = gSnUZ[i] - pos.z;
		if (dx * dx + dz * dz <= SN_NEAR * SN_NEAR)
			m += gSnUM[i];
	}
	return m;
}

// THE NET ACTS (apex_safety_net). A breach that outweighs what reaches it draws our pools, nearest first, until
// what is sent beats it by the answer's parity: home pools always, attack groups while on our half. With no such
// breach the home pools stand on the hull's edge at the walkable bearings facing them, the least gunned first.
// The order is a fight-move the stock task repeats (C++ SetNetMove); promotion and merging stay stock's.
array<IUnitTask@> gSnT;
array<float> gSnTX, gSnTZ, gSnTM;
array<int> gSnTN;
int gSnActLogAt = 0;
int gSnSentBreach = 0, gSnSentGap = 0;

void SnTasks()
{
	gSnT.resize(0);
	gSnTX.resize(0);
	gSnTZ.resize(0);
	gSnTM.resize(0);
	gSnTN.resize(0);
	for (uint i = 0; i < gCombatId.length(); ++i) {
		CCircuitUnit@ u = ai.GetTeamUnit(Id(gCombatId[i]));
		if ((u is null) || (u.circuitDef is null))
			continue;
		IUnitTask@ t = u.task;
		if ((t is null) || (t.GetType() != Task::Type::FIGHTER))
			continue;
		const int ft = t.GetFightType();
		if ((ft != Task::FightType::DEFEND) && (ft != Task::FightType::ATTACK))
			continue;
		const AIFloat3 p = u.GetPos(ai.frame);
		if (!OnMap(p))
			continue;
		int k = -1;
		for (uint j = 0; j < gSnT.length(); ++j) {
			if (gSnT[j] is t) {
				k = int(j);
				break;
			}
		}
		if (k < 0) {
			k = int(gSnT.length());
			gSnT.insertLast(t);
			gSnTX.insertLast(0.f);
			gSnTZ.insertLast(0.f);
			gSnTM.insertLast(0.f);
			gSnTN.insertLast(0);
		}
		gSnTX[k] += p.x;
		gSnTZ[k] += p.z;
		gSnTM[k] += Catalog::gCostM[int(u.circuitDef.id)];
		++gSnTN[k];
	}
	for (uint j = 0; j < gSnT.length(); ++j) {
		gSnTX[j] /= float(gSnTN[j]);
		gSnTZ[j] /= float(gSnTN[j]);
	}
}

const string TV_SN_PM = "snpm";

// A BREACH IS ANSWERED BY THE SEATS NEAREST IT FIRST (his 12-21 watch). Every seat reads the same biggest breach and
// each sent its own full answer, so the top seats' pools walked half the map to a breach the bottom seats stood beside,
// and the top stood open. What this seat owes is the answer less the pools of every mate whose post is nearer it.
float SnOwed(float answer, const AIFloat3& in to)
{
	float own = 0.f;
	for (uint j = 0; j < gSnT.length(); ++j)
		own += gSnTM[j];
	ai.PublishTeamValue(TV_SN_PM, own);
	if (!OnMap(gArcFront))
		return answer;
	const float myD = gArcFront.distance2D(to);
	array<Id>@ mates = ai.GetTeamIds();
	for (uint m = 0; (mates !is null) && (m < mates.length()); ++m) {
		const int t = int(mates[m]);
		const float at = ai.ReadTeamValue(t, TV_ARC_AT, -1.f);
		if ((t == ai.teamId) || (at < 0.f) || (float(ai.frame) - at > 30.f * float(SECOND)))
			continue;
		const AIFloat3 post(ai.ReadTeamValue(t, TV_ARC_FX, -1.f), 0.f, ai.ReadTeamValue(t, TV_ARC_FZ, -1.f));
		if (OnMap(post) && (post.distance2D(to) < myD))
			answer -= ai.ReadTeamValue(t, TV_SN_PM, 0.f);
	}
	return answer;
}

void SnAct(float topM, const AIFloat3& in topAt, const AIFloat3& in mid, const AIFloat3& in foe, bool foeOk)
{
	SnTasks();
	const int until = ai.frame + 6 * SECOND;
	int sent = 0;
	float sentM = 0.f;
	const float owed = (topM > 0.f) ? SnOwed(topM * ANSWER_PARITY, topAt) : 0.f;
	gSnOwed = owed;
	if (owed > 0.f) {
		AIFloat3 to = topAt;
		to.y = ai.GetElevationAt(to);
		array<bool> used(gSnT.length(), false);
		const bool snMassive = !LaneOwnOn() || RaidMassive(to, topM);
		while (sentM < owed) {
			int bi = -1;
			float bd = 0.f;
			for (uint j = 0; j < gSnT.length(); ++j) {
				if (used[j])
					continue;
				const AIFloat3 c(gSnTX[j], 0.f, gSnTZ[j]);
				if (!snMassive && FrontGroup(c))   // 114: the front holds unless the raid is massive
					continue;
				if ((gSnT[j].GetFightType() == Task::FightType::ATTACK) && !OnOurGround(c))
					continue;
				const float d = c.distance2D(to);
				if ((bi < 0) || (d < bd)) {
					bi = int(j);
					bd = d;
				}
			}
			if (bi < 0)
				break;
			used[bi] = true;
			gSnT[bi].SetNetMove(to, until, true);
			sentM += gSnTM[bi];
			++sent;
		}
		gSnSentBreach += sent;
	} else if (OnMap(gArcFront)) {
		// no breach: each pool stands at this seat's post on the front line, straight across from its base. The hull's
		// edge facing them, from the centre of the whole team's ground, stood every seat's pools in one fan around the
		// middle of our half (his 12-21 watch: new units walked straight to the middle)
		AIFloat3 to = gArcFront;
		to.y = ai.GetElevationAt(to);
		for (uint j = 0; j < gSnT.length(); ++j) {
			if (gSnT[j].GetFightType() != Task::FightType::DEFEND)
				continue;
			gSnT[j].SetNetMove(to, until, true);
			sentM += gSnTM[j];
			++sent;
		}
		gSnSentGap += sent;
	} else if (foeOk) {
		// facing walkable bearings, least gunned first, then nearest the line to them
		const int N = Market::PF_RAYS;
		const float wedge = 6.2831853f / float(N);
		const float fa = atan2(foe.z - mid.z, foe.x - mid.x);
		array<int> order;
		array<float> key;
		for (int b = 0; b < N; ++b) {
			if (gSnWalk[b] == 0)
				continue;
			float da = wedge * (float(b) + 0.5f) - fa;
			while (da > 3.14159265f) da -= 6.2831853f;
			while (da < -3.14159265f) da += 6.2831853f;
			if (da < 0.f)
				da = -da;
			if (da >= 1.0472f)
				continue;
			const float kv = gSnGuns[b] + da;
			uint at = 0;
			while ((at < key.length()) && (key[at] <= kv))
				++at;
			key.insertAt(at, kv);
			order.insertAt(at, b);
		}
		int pool = 0;
		for (uint j = 0; (order.length() > 0) && (j < gSnT.length()); ++j) {
			if (gSnT[j].GetFightType() != Task::FightType::DEFEND)
				continue;
			// review 114: a group on a front stays on it; the gap answer is for the rest
			if (LaneOwnOn() && FrontGroup(AIFloat3(gSnTX[j], 0.f, gSnTZ[j])))
				continue;
			const int b = order[uint(pool) % order.length()];
			++pool;
			const float ang = wedge * (float(b) + 0.5f);
			AIFloat3 to = mid + AIFloat3(cos(ang), 0.f, sin(ang)) * (Market::gThR[b] + SN_STANDOFF);
			if (!OnMap(to))
				continue;
			to.y = ai.GetElevationAt(to);
			gSnT[j].SetNetMove(to, until, true);
			sentM += gSnTM[j];
			++sent;
		}
		gSnSentGap += sent;
	}
	if (ai.frame >= gSnActLogAt) {
		gSnActLogAt = ai.frame + 15 * SECOND;
		AiLog(Factory::T() + "apex: net-act t=" + ai.teamId + " " + ((owed > 0.f) ? "breach" : ((topM > 0.f) ? "mates" : "gap"))
			+ " topM=" + int(topM) + " at=" + int(topAt.x) + "," + int(topAt.z) + " owed=" + int(owed)
			+ " tasks=" + gSnT.length() + " sent=" + sent + " sentM=" + int(sentM) + " breachOrders=" + gSnSentBreach
			+ " gapOrders=" + gSnSentGap);
	}
}

void SafetyNetStat()
{
	Market::TeamHullPrep();
	if (!Market::gThOk || (Market::gThR.length() != uint(Market::PF_RAYS)))
		return;
	const int N = Market::PF_RAYS;
	if (gSnWalk.length() != uint(N)) {
		gSnWalk.resize(N);
		gSnArmy.resize(N);
		gSnGuns.resize(N);
	}
	SnSample();
	const AIFloat3 mid = Market::gThMid;
	const AIFloat3 foe = Front::FoeAnchor();
	const bool foeOk = OnMap(foe);
	const float wedge = 6.2831853f / float(N);
	const int bEnd = (gSnCursor + SN_PER_CALL < N) ? (gSnCursor + SN_PER_CALL) : N;
	for (int b = gSnCursor; b < bEnd; ++b) {
		const float ang = wedge * (float(b) + 0.5f);
		const AIFloat3 e = mid + AIFloat3(cos(ang), 0.f, sin(ang)) * (Market::gThR[b] + SN_STANDOFF);
		const bool on = OnMap(e);
		gSnWalk[b] = (on && foeOk && ai.GroundConnected(e, foe)) ? 1 : 0;
		gSnArmy[b] = on ? SnArmyNear(e) : 0.f;
		const float g = on ? GunsAt(e) : 0.f;
		gSnGuns[b] = (g > 0.f) ? g : 0.f;
	}
	gSnCursor = (bEnd >= N) ? 0 : bEnd;

	// breaches: their ground groups inside the hull
	const float dt = (gSnLastAt < 0) ? 0.f : float(ai.frame - gSnLastAt) / float(SECOND);
	gSnLastAt = ai.frame;
	int nBr = 0, nBare = 0;
	float brM = 0.f, bareM = 0.f, metM = 0.f, topM = 0.f;
	AIFloat3 topAt;
	const int ng = aiEnemyMgr.GetEnemyGroupCount();
	for (int g = 0; g < ng; ++g) {
		const AIFloat3 gp = aiEnemyMgr.GetEnemyGroupPos(g);
		if (!OnMap(gp) || (gp.distance2D(mid) > Market::gThR[Market::TeamRayOf(gp)]))
			continue;
		float sl = 0.f;
		const float m = GroundArmyOf(g, sl);
		if (m <= 0.f)
			continue;
		const float gun = GunsAt(gp);
		const float met = SnArmyNear(gp) + ((gun > 0.f) ? gun : 0.f);
		++nBr;
		brM += m;
		metM += met;
		if (met < m) {
			++nBare;
			bareM += m;
			if (m > topM) {
				topM = m;
				topAt = gp;
			}
		}
	}
	// THEIR BUILDINGS ON OUR SIDE OF THE LINE ARE A BREACH TOO (his 12-21): BARb raised a base in our bottom third, 16
	// buildings by minute 8 with towers, and it was nobody's to answer because only army groups counted here
	{
		const int nE = aiEnemyMgr.GetEnemyUnitTotal();
		array<float> bx, bz, bm;
		// a gun there stops its own metal in units several times over (the trade our own towers are priced at): sized
		// by building metal, 140 of bots went at a tower post of 290 and the post stood to minute 14 at 2,050
		const float trade = ai.GetTunable("apex_def_trade", TUNE_DEF_TRADE);
		for (int i = 0; i < nE; ++i) {
			const int d = aiEnemyMgr.GetEnemyUnitDefAt(i);
			if (!Catalog::ValidId(d) || Catalog::gMobile[d])
				continue;
			const AIFloat3 p = aiEnemyMgr.GetEnemyUnitPosAt(i);
			if (!OnMap(p) || !ArcOurSide(p))
				continue;
			bx.insertLast(p.x);
			bz.insertLast(p.z);
			bm.insertLast(Catalog::gCostM[d] * ((Catalog::gHitsLand[d] && (Catalog::gSurfDps[d] > 0.f)) ? trade : 1.f));
		}
		for (uint i = 0; i < bx.length(); ++i) {
			float m = 0.f;
			for (uint k = 0; k < bx.length(); ++k) {
				const float dx = bx[k] - bx[i], dz = bz[k] - bz[i];
				if (dx * dx + dz * dz <= SN_NEAR * SN_NEAR)
					m += bm[k];
			}
			const AIFloat3 bp(bx[i], 0.f, bz[i]);
			if ((m > SnArmyNear(bp)) && (m > topM)) {
				++nBr;
				topM = m;
				topAt = bp;
			}
		}
	}
	if (nBr > 0)
		gSnBreachS += dt;
	if (nBare > 0) {
		gSnBareS += dt;
		gSnBareMS += bareM * dt;
	}
	if (ai.GetTunable("apex_safety_net", TUNE_SAFETY_NET) > 0.f)
		SnAct(topM, topAt, mid, foe, foeOk);
	if (ai.frame < gSnLogAt)
		return;
	gSnLogAt = ai.frame + 30 * SECOND;
	int walk = 0, open = 0, face = 0, faceOpen = 0;
	float armyEdge = 0.f, armyFace = 0.f;
	const float fa = foeOk ? atan2(foe.z - mid.z, foe.x - mid.x) : 0.f;
	for (int b = 0; b < N; ++b) {
		if (gSnWalk[b] == 0)
			continue;
		++walk;
		const bool bare = (gSnArmy[b] + gSnGuns[b]) < 1.f;
		if (bare)
			++open;
		armyEdge += gSnArmy[b];
		float da = wedge * (float(b) + 0.5f) - fa;
		while (da > 3.14159265f) da -= 6.2831853f;
		while (da < -3.14159265f) da += 6.2831853f;
		if (foeOk && (da > -1.0472f) && (da < 1.0472f)) {
			++face;
			if (bare)
				++faceOpen;
			armyFace += gSnArmy[b];
		}
	}
	AiLog(Factory::T() + "apex: net t=" + ai.teamId + " walk=" + walk + " open=" + open + " face=" + face
		+ " faceOpen=" + faceOpen + " armyEdge=" + int(armyEdge) + " armyFace=" + int(armyFace)
		+ " army=" + int(OurArmyM()) + " breach=" + nBr + " brM=" + int(brM) + " metM=" + int(metM)
		+ " bare=" + nBare + " bareM=" + int(bareM) + " breachS=" + int(gSnBreachS) + " bareS=" + int(gSnBareS)
		+ " bareMS=" + int(gSnBareMS));
}

}  // namespace Military
