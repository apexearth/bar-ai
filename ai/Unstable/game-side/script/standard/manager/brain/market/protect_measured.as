namespace Market {
// DEFENCE ON THE MEASURED ATTACK RATE (apex_def_measured; his 2026-10-15: "if
// they aren't pushing we can put our efforts into smarter places"). An arrival
// is a rising edge of seen armed enemy metal within apex_threat_r of a probe
// (home and each standing mex); probes are swept a fifth per update.

const int DM_MAX = 24;
array<float> gDmAX, gDmAZ, gDmAN;   // arrivals, decayed counts
array<float> gDmLX, gDmLZ, gDmLN;   // our structure deaths, decayed counts
int gDmLast = 0;
array<float> gDmPX, gDmPZ, gDmPPrev;   // per probe: the high-water mark of enemy metal, decaying toward the reading
array<int> gDmPAt;                      // ...and the frame it was last read
int gDmPL = -1, gDmPO = -1;
uint gDmPIdx = 0;
int gDmArrN = 0, gDmLossN = 0;
float gDmArrM = 0.f;
float gDmArrEN = 0.f, gDmArrEM = 0.f;   // arrivals and their metal, decayed like the counts
float gDmTgtRaw = 0.f, gDmTgtK = 1.f;
int gPfArrCapN = 0;   // sites whose sighted threat was capped at the mean arrival

// The recent mean arrival in metal; 0 before any has been measured.
float DmArriveMean()
{
	return (DefMeasuredOn() && (gDmArrEN > 0.01f)) ? gDmArrEM / gDmArrEN : 0.f;
}

bool gDmOnSet = false;
bool gDmOn = false;
float gDmR = 900.f;
float gDmH = 120.f;
bool DefMeasuredOn()
{
	if (!gDmOnSet) {
		gDmOnSet = true;
		gDmOn = ai.GetTunable("apex_def_measured", TUNE_DEF_MEASURED) > 0.5f;
		gDmR = ai.GetTunable("apex_threat_r", TUNE_THREAT_R);
		if (gDmR <= 1.f)
			gDmR = 900.f;
		gDmH = ai.GetTunable("apex_exposed_loss_s", TUNE_EXPOSED_LOSS_S);
		if (gDmH <= 1.f)
			gDmH = TUNE_EXPOSED_LOSS_S;
	}
	return gDmOn;
}

void DmDecay()
{
	const int step = ai.frame - gDmLast;
	if (step <= 0)
		return;
	gDmLast = ai.frame;
	float k = 1.f - (float(step) / 30.f) / LossTau();
	if (k < 0.f)
		k = 0.f;
	for (uint i = 0; i < gDmAN.length(); ++i)
		gDmAN[i] *= k;
	for (uint i = 0; i < gDmLN.length(); ++i)
		gDmLN[i] *= k;
	gDmArrEN *= k;
	gDmArrEM *= k;
}

void DmAdd(array<float>& inout xs, array<float>& inout zs, array<float>& inout ns, float x, float z, float w = 1.f)
{
	DmDecay();
	const float r2 = LOSS_MERGE_R * LOSS_MERGE_R;
	for (uint i = 0; i < ns.length(); ++i) {
		const float dx = xs[i] - x;
		const float dz = zs[i] - z;
		if (dx * dx + dz * dz < r2) {
			ns[i] += w;
			return;
		}
	}
	if (int(ns.length()) >= DM_MAX) {
		uint worst = 0;
		for (uint i = 1; i < ns.length(); ++i)
			if (ns[i] < ns[worst])
				worst = i;
		if (ns[worst] >= 1.f)
			return;
		xs.removeAt(worst);
		zs.removeAt(worst);
		ns.removeAt(worst);
	}
	xs.insertLast(x);
	zs.insertLast(z);
	ns.insertLast(w);
}

void DmNoteLoss(const AIFloat3& in at)
{
	++gDmLossN;
	DmAdd(gDmLX, gDmLZ, gDmLN, at.x, at.z);
}

// THE BARE EXTRACTOR'S LIFE (apex_bare_mex_hz; his 10-26): a guard is insurance on the extractor we walk away from,
// so it is priced on how fast ours die with no gun on them. Each spot row is sampled a slice per update: the
// seconds it stood bare go to its forward bin, and a death last sampled bare is a bare death.
const int BM_BINS = 16;
const float BM_F0 = -0.4f;
const float BM_W = 0.1f;
array<float> gBmExp(BM_BINS, 0.f), gBmDie(BM_BINS, 0.f);
const int BM_SPOTS = 1024;
array<int> gBmAt(BM_SPOTS, -1);        // per spot id: frame of the last sample
array<bool> gBmBare(BM_SPOTS, false);  // per spot id: our standing extractor with no gun, at that sample
int gBmBareN = 0;                       // how many of gBmBare are set
array<int> gBmBin(BM_SPOTS, 0);
array<float> gBmX(BM_SPOTS, 0.f), gBmZ(BM_SPOTS, 0.f);
array<int> gBmLive;                    // spot ids sampled bare, for the death match
// per spot id: its own bare seconds and bare deaths, aged like the bins, and the frame they were last aged
array<float> gBmSExp(BM_SPOTS, 0.f), gBmSDie(BM_SPOTS, 0.f);
array<int> gBmSAt(BM_SPOTS, -1);
array<int> gBmRec;                     // spot ids that hold a record
void BmSpotAge(int sp)
{
	if (gBmSAt[sp] < 0) {
		gBmRec.insertLast(sp);
	} else if (ai.frame > gBmSAt[sp]) {
		const float k = pow(2.718282f, -(float(ai.frame - gBmSAt[sp]) / 30.f) / (4.f * LossTau()));
		gBmSExp[sp] *= k;
		gBmSDie[sp] *= k;
	}
	gBmSAt[sp] = ai.frame;
}
uint gBmIdx = 0;
int gBmLast = 0;
int gBmDeathN = 0;
int gBmNextLog = 0;
bool gBmOnSet = false, gBmOn = false;
bool BareMexOn()
{
	if (!gBmOnSet) {
		gBmOnSet = true;
		gBmOn = ai.GetTunable("apex_bare_mex_hz", TUNE_BARE_MEX_HZ) > 0.f;
	}
	return gBmOn;
}

int BmBinOf(const AIFloat3& in at)
{
	int b = int((Military::ForwardFraction(at) - BM_F0) / BM_W);
	if (b < 0) b = 0;
	if (b >= BM_BINS) b = BM_BINS - 1;
	return b;
}

void BmDecay()
{
	const int step = ai.frame - gBmLast;
	if (step <= 0)
		return;
	gBmLast = ai.frame;
	float k = 1.f - (float(step) / 30.f) / (4.f * LossTau());
	if (k < 0.f)
		k = 0.f;
	for (int i = 0; i < BM_BINS; ++i) {
		gBmExp[i] *= k;
		gBmDie[i] *= k;
	}
}

string BmSpotNote()
{
	int hit = 0, top = -1;
	float topM = 0.f, lowM = 1.f;
	for (uint q = 0; q < gBmRec.length(); ++q) {
		const int sp = gBmRec[q];
		AIFloat3 at;
		at.x = gBmX[sp];
		at.y = 0.f;
		at.z = gBmZ[sp];
		const float hz = BareMexHzF(Military::ForwardFraction(at));
		BmSpotAge(sp);
		const float m = (1.f + gBmSDie[sp]) / (1.f + gBmSExp[sp] * hz);
		if (gBmSDie[sp] >= 0.5f)
			++hit;
		if (m > topM) {
			topM = m;
			top = sp;
		}
		if (m < lowM)
			lowM = m;
	}
	return " spots=" + gBmRec.length() + " hit=" + hit + " topMul=" + formatFloat(topM, "", 0, 2)
		+ ((top >= 0) ? ("@" + int(gBmX[top]) + "," + int(gBmZ[top]) + "/d" + formatFloat(gBmSDie[top], "", 0, 1) + "/e" + int(gBmSExp[top])) : "")
		+ " lowMul=" + formatFloat(lowM, "", 0, 2);
}

void BareMexStep()
{
	if (!BareMexOn() || !Builder::gHomeSet)
		return;
	BmDecay();
	uint n = gLSpot.length();
	if (gLPos.length() < n) n = gLPos.length();
	if (gLExtract.length() < n) n = gLExtract.length();
	const float r = Brain::LightTowerRange();
	uint todo = n / 5 + 1;
	while ((todo > 0) && (n > 0)) {
		--todo;
		if (gBmIdx >= n)
			gBmIdx = 0;
		const uint i = gBmIdx++;
		const int sp = gLSpot[i];
		if ((sp < 0) || (sp >= BM_SPOTS))
			continue;
		if (gBmBare[sp] && (gBmAt[sp] >= 0)) {
			gBmExp[gBmBin[sp]] += float(ai.frame - gBmAt[sp]) / 30.f;
			BmSpotAge(sp);
			gBmSExp[sp] += float(ai.frame - gBmAt[sp]) / 30.f;
		}
		gBmAt[sp] = ai.frame;
		const bool was = gBmBare[sp];
		// a gun only ordered stops nothing: counted as cover, 5 of 12 missed deaths had one (4v4 vs BARb hard, 12-19)
		gBmBare[sp] = (gLExtract[i] > 0.f) && !MexHasCover(gLPos[i], r, true);
		if (was != gBmBare[sp])
			gBmBareN += gBmBare[sp] ? 1 : -1;
		if (gBmBare[sp]) {
			gBmBin[sp] = BmBinOf(gLPos[i]);
			gBmX[sp] = gLPos[i].x;
			gBmZ[sp] = gLPos[i].z;
			if (!was)
				gBmLive.insertLast(sp);
		}
	}
	if (ai.frame >= gBmNextLog) {
		gBmNextLog = ai.frame + 60 * SECOND;
		AiLog("apex: baremex t=" + ai.teamId + " deaths=" + gBmDeathN + " bare=" + gBmBareN
			+ " hz(rear,mid,fwd)=" + formatFloat(BareMexHzF(0.f), "", 0, 5)
			+ "," + formatFloat(BareMexHzF(0.3f), "", 0, 5)
			+ "," + formatFloat(BareMexHzF(0.6f), "", 0, 5)
			+ " prior=" + formatFloat(1.f / gDmH, "", 0, 5) + BmSpotNote());
	}
}

// One of our finished extractors died here (main.as): a bare death if its spot was last sampled bare.
void BmNoteMexLoss(const AIFloat3& in at)
{
	if (!BareMexOn())
		return;
	int best = -1;
	float bestD2 = 150.f * 150.f;
	for (uint q = 0; q < gBmLive.length(); ) {
		const int sp = gBmLive[q];
		if (!gBmBare[sp]) {
			gBmLive.removeAt(q);
			continue;
		}
		const float dx = gBmX[sp] - at.x;
		const float dz = gBmZ[sp] - at.z;
		if (dx * dx + dz * dz < bestD2) {
			bestD2 = dx * dx + dz * dz;
			best = sp;
		}
		++q;
	}
	if (best < 0) {
		// one that died before its first sample, with no gun standing by it, was bare too
		const bool guarded = MexHasCover(at, Brain::LightTowerRange(), true);
		float coverM = 0.f;
		for (uint t = 0; t < gProtPos[PROT_DEF].length(); ++t)
			if (gProtPos[PROT_DEF][t].distance2D(at) < MexCoverR(Brain::LightTowerRange()))
				coverM += Catalog::gCostM[gProtDefId[PROT_DEF][t]];
		AiLog(Factory::T() + "apex: bm-miss t=" + ai.teamId + " at=" + int(at.x) + "," + int(at.z) + " guarded=" + (guarded ? 1 : 0)
			+ " coverM=" + int(coverM) + " foeM=" + int(ai.GetEnemyCostAt(at, 600.f)) + " wave=" + int(KnotWave((PnGuardDef() >= 0) ? Catalog::gCostM[PnGuardDef()] : 0.f))
			+ " fwd=" + formatFloat(Military::ForwardFraction(at), "", 0, 2));
		if (!guarded) {
			BmDecay();
			gBmDie[BmBinOf(at)] += 1.f;
			++gBmDeathN;
			int sp = -1;
			float spD = 150.f;
			for (uint s = 0; (s < gAllSpots.length()) && (s < uint(BM_SPOTS)); ++s) {
				const float dd = gAllSpots[s].distance2D(at);
				if (dd < spD) {
					spD = dd;
					sp = int(s);
				}
			}
			if (sp >= 0) {
				BmSpotAge(sp);
				gBmSDie[sp] += 1.f;
				gBmX[sp] = gAllSpots[sp].x;
				gBmZ[sp] = gAllSpots[sp].z;
			}
		}
		return;
	}
	BmDecay();
	gBmExp[gBmBin[best]] += float(ai.frame - gBmAt[best]) / 30.f;
	gBmDie[gBmBin[best]] += 1.f;
	BmSpotAge(best);
	gBmSExp[best] += float(ai.frame - gBmAt[best]) / 30.f;
	gBmSDie[best] += 1.f;
	gBmAt[best] = ai.frame;
	gBmBare[best] = false;
	--gBmBareN;
	++gBmDeathN;
}

// Deaths over bare seconds near this forward fraction (a kernel over the bins), with one prior death per
// exposure window so an empty bin reads the prior and evidence takes over as it accumulates. The prior death is his
// exposed-extractor life at the front, scaled down the way our extractors' measured death rate falls toward home
// (CbPrior): one flat prior read a home extractor as 18% kept at minute 1.5 and the commander raised six towers at
// the start before a seventh extractor (Comet Catcher vs v0.5.28: extractor starts by minute 5 5.1 vs 11.1)
float BareMexHzF(float f)
{
	BmDecay();
	DefMeasuredOn();
	// ...per extractor, as it was measured: divided over our bare count, it read home extractors 5-10 times safer than
	// the 4v4 Comet deaths (rear 0.0010-0.0024/s each, prior 0.0014) and no seat guarded one before minute 6 (12-19)
	// ONE RATE, THE FRONT'S, READ FROM EVERY BAND (12-21): a bare second at home is a front second scaled by how much
	// safer home is. Each band apart, a band we never built in read the prior forever (one death per two minutes),
	// every spot past our base read keep=0 and minutes 2-4 went to towers and solars while neither side lost an
	// extractor before minute 6 in three 4v4s
	const float s1 = CbPrior(0, 1.f);
	if (s1 <= 0.f)
		return 0.f;
	float d = 1.f, e = gDmH;
	for (int b = 0; b < BM_BINS; ++b) {
		const float sb = CbPrior(0, BM_F0 + (float(b) + 0.5f) * BM_W) / s1;
		d += gBmDie[b];
		e += gBmExp[b] * sb;
	}
	return d / e * (CbPrior(0, f) / s1) * ThreatMul();
}

// A SPOT IS READ ON ITS OWN RECORD, its band's rate the prior at one death's weight. On the band alone a home spot
// raided three times read as safe as the ten behind it that never were: its extractor was bought bare again each
// time and no gun came (24 home extractors to raiders by minute 14 on eight spots, 22 with no gun in reach; the
// release lost 5 there all game; 4v4 Comet against BARb hard, 12-27). A spot that has stood bare unharmed reads
// safer than its band by the same rule.
float BmSpotMul(const AIFloat3& in at, float hzBand)
{
	int best = -1;
	float bestD2 = 150.f * 150.f;
	for (uint q = 0; q < gBmRec.length(); ++q) {
		const int sp = gBmRec[q];
		const float dx = gBmX[sp] - at.x;
		const float dz = gBmZ[sp] - at.z;
		if (dx * dx + dz * dz < bestD2) {
			bestD2 = dx * dx + dz * dz;
			best = sp;
		}
	}
	if (best < 0)
		return 1.f;
	BmSpotAge(best);
	return (1.f + gBmSDie[best]) / (1.f + gBmSExp[best] * hzBand);
}

float BareMexHzAt(const AIFloat3& in at)
{
	const float hz = BareMexHzF(Military::ForwardFraction(at));
	return hz * BmSpotMul(at, hz);
}

void DmProbesRebuild()
{
	gDmPL = gLStamp;
	gDmPO = gOwnStamp;
	array<float> px, pz, pp;
	array<int> pa;
	px.insertLast(Builder::gHomePos.x);
	pz.insertLast(Builder::gHomePos.z);
	const array<int>@ rows = MexRows();
	for (uint q = 0; q < rows.length(); ++q) {
		px.insertLast(gLPos[uint(rows[q])].x);
		pz.insertLast(gLPos[uint(rows[q])].z);
	}
	// A probe that stood before keeps its last reading, or every rebuild would
	// re-arm an edge on a raid already counted.
	for (uint i = 0; i < px.length(); ++i) {
		float prev = -1.f;
		int at = ai.frame;
		for (uint j = 0; j < gDmPX.length(); ++j) {
			if ((gDmPX[j] == px[i]) && (gDmPZ[j] == pz[i])) {
				prev = gDmPPrev[j];
				at = gDmPAt[j];
				break;
			}
		}
		pp.insertLast(prev);
		pa.insertLast(at);
	}
	gDmPX = px;
	gDmPZ = pz;
	gDmPPrev = pp;
	gDmPAt = pa;
	if (gDmPIdx >= gDmPX.length())
		gDmPIdx = 0;
}

// Per update: a fifth of the probes, one grid query each.
void DefMeasuredStep()
{
	if (!Builder::gHomeSet)
		return;
	DefMeasuredOn();
	if ((gDmPL != gLStamp) || (gDmPO != gOwnStamp) || (gDmPX.length() == 0))
		DmProbesRebuild();
	const uint n = gDmPX.length();
	uint todo = n / 5 + 1;
	while ((todo > 0) && (n > 0)) {
		--todo;
		if (gDmPIdx >= n)
			gDmPIdx = 0;
		const uint i = gDmPIdx++;
		const AIFloat3 p(gDmPX[i], 0.f, gDmPZ[i]);
		const float m = ai.GetEnemyArmedCostNear(p, gDmR);
		// AN ARRIVAL IS NEW ENEMY METAL AT THE PROBE, not the first after a quiet read: a stream that never clears
		// was one arrival however much came (his 11-15 hosted 4v4: T1 spam ate t4's side from one direction while
		// this counted 3 arrivals, 564 m, to minute 27, and 0 of 63 tower bids won).
		// Measured above the probe's high-water mark, which decays toward the reading over the loss tau. Weighted by its
		// metal over the larger of the recent mean arrival and the metal already standing there: a late T3 wave is
		// compared with recent waves, not the opening, and a line pacing at the edge adds only the share of it that is
		// new on each swing, about one arrival per tau however it paces (any mean of the steps alone tends to the step,
		// so each swing weighed 1 again). The mean is weighted the same way, so the pacing steps do not drag it down
		// (reviews 11-15, 11-16).
		DmDecay();
		if ((gDmPPrev[i] >= 0.f) && (m >= gDmPPrev[i] + 1.f)) {
			const float d = m - gDmPPrev[i];
			const float mean = (gDmArrEN > 0.01f) ? gDmArrEM / gDmArrEN : d;
			const float w = d / ((gDmPPrev[i] > mean) ? gDmPPrev[i] : mean);
			DmAdd(gDmAX, gDmAZ, gDmAN, p.x, p.z, w);
			++gDmArrN;
			gDmArrM += d;
			gDmArrEN += w;
			gDmArrEM += w * d;
		}
		if ((gDmPPrev[i] < 0.f) || (m >= gDmPPrev[i])) {
			gDmPPrev[i] = m;
		} else {
			float k = 1.f - (float(ai.frame - gDmPAt[i]) / 30.f) / LossTau();
			if (k < 0.f)
				k = 0.f;
			gDmPPrev[i] = m + (gDmPPrev[i] - m) * k;
		}
		gDmPAt[i] = ai.frame;
	}
	DefMeasuredLog();
	BareMexStep();
}

// apex-patch (local) 131: A SIGHTING IS AN ATTACK ONLY AS OFTEN AS SIGHTINGS COST US SOMETHING (user 2026-12-18:
// "a lot of M wasted on defense which could be used on eco"). In team games armies, scouts and raiders pass the forward
// extractors constantly: t3 counted 33 sightings against 4 losses by minute 8 and priced each extractor as attacked
// every 30 s, so 1,500-metal batteries beat the economy. Sightings stay the input (the author's 11-15 4v4: losses
// alone missed a real raid); they count at recent losses / recent sightings, floored at apex_def_sight_floor.
int gDmShAt = -1;
float gDmSh = 1.f;
float DmLossShare()
{
	if (gDmShAt == ai.frame)
		return gDmSh;
	gDmShAt = ai.frame;
	gDmSh = 1.f;
	if (ai.GetTunable("apex_def_sight_share", TUNE_DEF_SIGHT_SHARE) <= 0.f)
		return gDmSh;
	DmDecay();
	float dlsA = 0.f, dlsL = 0.f;
	for (uint dlsI = 0; dlsI < gDmAN.length(); ++dlsI)
		dlsA += gDmAN[dlsI];
	for (uint dlsI = 0; dlsI < gDmLN.length(); ++dlsI)
		dlsL += gDmLN[dlsI];
	if (dlsA < 0.01f)
		return gDmSh;
	const float dlsF = ai.GetTunable("apex_def_sight_floor", TUNE_DEF_SIGHT_FLOOR);
	float dlsQ = dlsL / dlsA;
	if (dlsQ < dlsF)
		dlsQ = dlsF;
	if (dlsQ > 1.f)
		dlsQ = 1.f;
	gDmSh = dlsQ;
	return gDmSh;
}

// What the enemy has shown anywhere, as a per-site rate: every arrival and
// loss spread over our probes, plus their seen army against ours over the
// time the nearest of it needs to reach us.
int gDmFlAt = -1;
float gDmFloor = 0.f, gDmFlSpread = 0.f, gDmFlSeen = 0.f;
float DefMeasuredFloor()
{
	if (gDmFlAt == ai.frame)
		return gDmFloor;
	gDmFlAt = ai.frame;
	DmDecay();
	const float tau = LossTau();
	float a = 0.f, l = 0.f;
	for (uint i = 0; i < gDmAN.length(); ++i)
		a += gDmAN[i];
	for (uint i = 0; i < gDmLN.length(); ++i)
		l += gDmLN[i];
	const float np = float((gDmPX.length() > 0) ? gDmPX.length() : 1);
	const float dmShA = a * DmLossShare();   // 131
	gDmFlSpread = ((dmShA > l) ? dmShA : l) / tau / np;
	const float seen = Military::EnemyArmyCost() * AnswerShare();
	const float ours = Military::OurArmyNow();
	gDmFlSeen = 0.f;
	if (seen > 0.f) {
		const float eta = (Military::gDgNearEta >= 0.f) ? Military::gDgNearEta : tau;
		gDmFlSeen = (seen / (seen + ((ours > 0.f) ? ours : 0.f))) / (tau + eta);
	}
	gDmFloor = (gDmFlSpread + gDmFlSeen) * ThreatMul();
	return gDmFloor;
}

// Lethal arrivals per second at this ground: the arrivals or our losses within
// twice the loss-merge radius, whichever is more, over the loss window.
float DefMeasuredAt(const AIFloat3& in pos)
{
	DmDecay();
	const float rr2 = 4.f * LOSS_MERGE_R * LOSS_MERGE_R;
	float a = 0.f, l = 0.f;
	for (uint i = 0; i < gDmAN.length(); ++i) {
		const float dx = gDmAX[i] - pos.x;
		const float dz = gDmAZ[i] - pos.z;
		if (dx * dx + dz * dz < rr2)
			a += gDmAN[i];
	}
	for (uint i = 0; i < gDmLN.length(); ++i) {
		const float dx = gDmLX[i] - pos.x;
		const float dz = gDmLZ[i] - pos.z;
		if (dx * dx + dz * dz < rr2)
			l += gDmLN[i];
	}
	const float dmShA = a * DmLossShare();   // 131
	return ((dmShA > l) ? dmShA : l) / LossTau() * ThreatMul() + DefMeasuredFloor();
}

// The chance an attack lands inside the exposure window, as a share of the
// chance the 1/apex_exposed_loss_s prior assumed: 1 at the prior's rate.
float DefMeasuredPressure(float rate)
{
	DefMeasuredOn();
	const float x = rate * gDmH;
	if (x <= 0.f)
		return 0.f;
	return (1.f - pow(2.718282f, -x)) / (1.f - pow(2.718282f, -1.f));
}

// Mean over the probes, on a 5 s clock: the holding is sized for every site.
int gDmMeanAt = -999999;
float gDmMean = 0.f, gDmMexMean = 0.f;
float DefMeasuredMean()
{
	if (ai.frame < gDmMeanAt + 5 * SECOND)
		return gDmMean;
	gDmMeanAt = ai.frame;
	float s = 0.f, sm = 0.f;
	const uint n = gDmPX.length();
	for (uint i = 0; i < n; ++i) {
		const float r = DefMeasuredAt(AIFloat3(gDmPX[i], 0.f, gDmPZ[i]));
		s += r;
		if (i > 0)
			sm += r;
	}
	gDmMean = (n > 0) ? (s / float(n)) : DefMeasuredFloor();
	gDmMexMean = (n > 1) ? (sm / float(n - 1)) : gDmMean;
	return gDmMean;
}

int gDmNextLog = 0;
int gDmLastOffered = 0, gDmLastWon = 0, gDmLastBuilt = 0;
void DefMeasuredLog()
{
	if (ai.frame < gDmNextLog)
		return;
	gDmNextLog = ai.frame + 60 * SECOND;
	DefMeasuredMean();
	const float prior = 1.f / gDmH;
	const float homeM = DefMeasuredAt(Builder::gHomePos);
	DefenceTarget();
	AiLog(Factory::T() + "apex: defmeasured-stat t=" + ai.teamId + " on=" + (gDmOn ? 1 : 0)
		+ " prior=" + formatFloat(prior, "", 0, 5)
		+ " mexRate=" + formatFloat(gDmMexMean, "", 0, 5)
		+ " siege=" + formatFloat(SiegeExpect(Builder::gHomePos), "", 0, 5)
		+ " homeRate=" + formatFloat(homeM, "", 0, 5)
		+ " meanRate=" + formatFloat(gDmMean, "", 0, 5)
		+ " floor=" + formatFloat(gDmFlSpread, "", 0, 5) + "+" + formatFloat(gDmFlSeen, "", 0, 5)
		+ " k=" + formatFloat(DefMeasuredPressure(gDmMean), "", 0, 3)
		+ " share=" + formatFloat(DmLossShare(), "", 0, 3)   // 131
		+ " target=" + int(gDmTgtRaw) + "->" + int(gDmTgtRaw * gDmTgtK)
		+ " have=" + int(DefenceValue())
		+ " arrivals=" + gDmArrN + " arrM=" + int(gDmArrM) + " arrMean=" + int(DmArriveMean()) + " capped=" + gPfArrCapN + " losses=" + gDmLossN
		+ " probes=" + gDmPX.length()
		+ " offered=" + (gDmOffered - gDmLastOffered) + "/" + gDmOffered
		+ " won=" + (gDmWon - gDmLastWon) + "/" + gDmWon
		+ " built=" + (gDmBuilt - gDmLastBuilt) + "/" + gDmBuilt);
	gDmLastOffered = gDmOffered;
	gDmLastWon = gDmWon;
	gDmLastBuilt = gDmBuilt;
}

}  // namespace Market
