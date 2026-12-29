namespace Market {

// WHERE THE ARMY RESTS (his 12-21: armies stood in the middle of the map, in front of no base, the bases open). Stock
// army control rests at our extractor cluster nearest the lane point, and stock put every seat's lane point on a line
// through the map's centre: in two 20-minute 4v4s on Comet, from minute 8 half to two thirds of the army metal stood
// more than 1,500 from all four starts. Each seat now stands where the buildings it covers would lose the most: every
// eco, nano and lab building of our side (ours and the allies') weighted by its metal and by how often buildings die
// at its depth (the measured prior, front to home), within reach of a stand just in front of one of them; ground a
// teammate's army already holds counts once among those standing there. A stand far from our own lab is worth the share of
// the exposure window its walk leaves (at minute 1 two seats chose stands at the far end of the team)

const string TV_REST_X = "restx", TV_REST_Z = "restz", TV_REST_AT = "restat";
int gRsAt = -999999;
AIFloat3 gRsStand(-1.f, 0.f, -1.f);

// Depth on the team's axis: 0 at our starts' centre, 1 at theirs. Each seat's own forward fraction read an ally's base at
// the far end of the team as 1.5, past the front, and two seats rested at the other end of the team
float RsDepth(float x, float z)
{
	const float half = gPnFrontMid.distance2D(gPnFrontBase);
	if (half < 1.f)
		return 0.f;
	return 0.5f + ((x - gPnFrontMid.x) * gPnFrontAx.x + (z - gPnFrontMid.z) * gPnFrontAx.z) / (2.f * half);
}

void RestStandUpdate()
{
	if ((ai.frame - gRsAt < 10 * SECOND) || !Builder::gHomeSet || !gPnFrontOk)
		return;
	gRsAt = ai.frame;
	double _p = Perf::T0();
	array<float> px, pz, pw;
	array<CCircuitUnit@>@ st = ai.GetOwnStructsNear(Builder::gHomePos, 0.f);
	for (uint i = 0; (st !is null) && (i < st.length()); ++i) {
		CCircuitUnit@ u = st[i];
		if ((u is null) || (u.circuitDef is null) || !KoSensitive(int(u.circuitDef.id)))
			continue;
		const AIFloat3 p = u.GetPos(ai.frame);
		if (!OnMap(p))
			continue;
		px.insertLast(p.x);
		pz.insertLast(p.z);
		pw.insertLast(Catalog::gCostM[int(u.circuitDef.id)]);
	}
	const array<float>@ al = ai.GetAllyStatics();
	for (uint k = 0; (al !is null) && (k + 2 < al.length()); k += 3) {
		if (!KoSensitive(int(al[k + 2])))
			continue;
		px.insertLast(al[k]);
		pz.insertLast(al[k + 1]);
		pw.insertLast(Catalog::gCostM[int(al[k + 2])]);
	}
	const uint n = px.length();
	if (n == 0)
		return;
	const float R = 900.f, R2 = R * R;
	const float s1 = CbPrior(0, 1.f);
	array<float> w(n);
	for (uint i = 0; i < n; ++i)
		w[i] = pw[i] * ((s1 > 0.f) ? CbPrior(0, RsDepth(px[i], pz[i])) / s1 : 1.f);
	array<float> mx, mz;
	if (gFlMates !is null) {
		for (uint m = 0; m < gFlMates.length(); ++m) {
			const int t = int(gFlMates[m]);
			const float at = ai.ReadTeamValue(t, TV_REST_AT, -1.f);
			if ((t == ai.teamId) || (at < 0.f) || (float(ai.frame) - at > 30.f * float(SECOND)))
				continue;
			mx.insertLast(ai.ReadTeamValue(t, TV_REST_X, -1.f));
			mz.insertLast(ai.ReadTeamValue(t, TV_REST_Z, -1.f));
		}
	}
	const float vArmy = ((gSmhWalkDef > 0) && (Catalog::gSpeed[gSmhWalkDef] > 1.f)) ? Catalog::gSpeed[gSmhWalkDef] : 60.f;
	const uint step = (n > 60) ? (n / 60) : 1;
	float best = 0.f;
	AIFloat3 bestAt(-1.f, 0.f, -1.f);
	for (uint c = 0; c < n; c += step) {
		const AIFloat3 s(px[c] + gPnFrontAx.x * 200.f, 0.f, pz[c] + gPnFrontAx.z * 200.f);
		if (!OnMap(s))
			continue;
		float v = 0.f;
		for (uint i = 0; i < n; ++i) {
			const float dx = px[i] - s.x, dz = pz[i] - s.z;
			if (dx * dx + dz * dz <= R2)
				v += w[i];
		}
		int held = 0;
		for (uint m = 0; m < mx.length(); ++m)
			if ((mx[m] - s.x) * (mx[m] - s.x) + (mz[m] - s.z) * (mz[m] - s.z) <= R2)
				++held;
		v /= float(1 + held);
		v *= gDmH / (gDmH + Builder::gHomePos.distance2D(s) / vArmy);
		if (v > best) {
			best = v;
			bestAt = s;
		}
	}
	Perf::Add("pn.rest", _p);
	if (!OnMap(bestAt))
		return;
	gRsStand = bestAt;
	aiSetupMgr.SetLanePos(bestAt);
	ai.PublishTeamValue(TV_REST_X, bestAt.x);
	ai.PublishTeamValue(TV_REST_Z, bestAt.z);
	ai.PublishTeamValue(TV_REST_AT, float(ai.frame));
	if (ai.frame % (60 * SECOND) < 10 * SECOND)
		AiLog(Factory::T() + "apex: rest-stand t=" + ai.teamId + " at=" + int(bestAt.x) + "," + int(bestAt.z)
			+ " v=" + int(best) + " pts=" + n + " mates=" + mx.length()
			+ " fwd=" + formatFloat(RsDepth(bestAt.x, bestAt.z), "", 0, 2));
}

}  // namespace Market
