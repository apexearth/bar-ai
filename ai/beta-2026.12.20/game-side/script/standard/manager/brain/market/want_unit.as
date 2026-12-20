namespace Market {

// BUILDERS THAT MAKE UNITS (11-26, Battle Blitz: the commander and constructors have mobile units in their build
// lists). Two offers, the better one returned. A builder with no mobile unit in its list offers nothing, so normal
// games are unchanged.
// - An armed unit, as army flow on the production half's scale (want_plant.as): the metal of army its build power
//   turns out per second, capped by the army gap's share of the lines and by the metal nothing spends.
// - A constructor (11-27: the commander can make the Butler there, and without it the seat is short of build power),
//   while the constructor floor is short: the metal a second that hand spends, no more than we earn.
int gBuWho = -1;      // the builder def the best units below were found for
int gBuBest = -1;
int gBuHand = -1;
int gBuAt = -1000;
int gNextBuLog = 0;
void BuilderBestRefresh(int uid)
{
	if ((uid == gBuWho) && (ai.frame - gBuAt < 10 * SECOND))
		return;
	gBuWho = uid;
	gBuAt = ai.frame;
	gBuBest = -1;
	gBuHand = -1;
	float best = 0.f, bestHand = 0.f;
	const array<int>@ bl = Catalog::BuildsOf(uid);
	for (uint i = 0; i < bl.length(); ++i) {
		const int d = bl[i];
		if ((d <= 0) || (d > Catalog::gDefCount) || !Catalog::gAvailable[d] || !Catalog::gMobile[d]
			|| (Catalog::gCostM[d] <= 0.f) || (Catalog::gBuildTime[d] <= 0.f))
			continue;
		CCircuitDef@ cd = Catalog::Def(d);
		if ((cd is null) || (cd.maxThisUnit <= cd.count))
			continue;
		if (Catalog::gBuilder[d]) {
			if ((Catalog::gDps[d] > 0.f) || cd.IsRoleAny(Unit::Role::COMM.mask) || IsAssistDef(d)
				|| !BuildsExtractor(d) || ConPoolFull(d))
				continue;
			const float hv = HandValue(d);
			if (hv > bestHand) {
				bestHand = hv;
				gBuHand = d;
			}
			continue;
		}
		if (Catalog::gDps[d] <= 0.f)
			continue;
		const float v = UnitPPC(d);
		if (v > best) {
			best = v;
			gBuBest = d;
		}
	}
}

Want@ ProposeBuilderUnit(CCircuitUnit@ unit)
{
	Want w;
	w.kind = WK_UNIT;
	if ((unit is null) || (unit.circuitDef is null))
		return w;
	const int uid = int(unit.circuitDef.id);
	const float bp = Catalog::gBuildPower[uid];
	if (bp <= 0.f)
		return w;
	BuilderBestRefresh(uid);
	if ((gBuBest <= 0) && (gBuHand <= 0))
		return w;
	const AIFloat3 at = unit.GetPos(ai.frame);
	if (!OnMap(at))
		return w;
	Want hand;
	hand.kind = WK_HAND;
	int need = 0;
	if (gBuHand > 0) {
		need = ConsNeedAny();
		if (need > 0) {
			float gain = Catalog::gBuildPower[gBuHand] * (7.f / 80.f);
			const float inc = Eco::MInc();
			if (gain > inc)
				gain = inc;
			if (gain > 0.f) {
				ValueOf(gBuHand, gain, 0.f, bp, hand);
				hand.kind = WK_HAND;
				@hand.def = Catalog::Def(gBuHand);
				hand.pos = at;
			}
		}
	}
	float aGap = 0.f, flow = 0.f, demand = 0.f;
	int lines = 0;
	// A plant ordered and not yet standing is the line: the hand that would make army itself belongs on that frame
	// (11-28 online: a seat lost its last lab, the new one sat ordered, and the commander built combat units beside it).
	if ((gBuBest > 0) && !EcoOnly() && !AnyPlantInFlight()) {
		aGap = ArmyTarget() - ArmyValue();
		if (aGap > 0.f) {
			const float fill = ai.GetTunable("apex_army_fill_s", TUNE_ARMY_FILL_S);
			lines = (Factory::gFactoryCount > 0) ? Factory::gFactoryCount : 0;
			demand = (aGap / ((fill > 1.f) ? fill : 180.f)) / float(1 + lines);
			// metal nothing spends is army this builder can field on its own: his 11-26 Blitz watch, banks full
			// 47-90% of the time with income 150-170 and spend 56-117 (want_plant's lineless case takes the spare
			// the same way)
			const float spare = SpareMetalRate();
			if (spare > demand)
				demand = spare;
			flow = bp * Catalog::gCostM[gBuBest] / Catalog::gBuildTime[gBuBest];
			const float gain = (flow < demand) ? flow : demand;
			if (gain > 0.f) {
				ValueOf(gBuBest, gain, 0.f, bp, w);
				w.kind = WK_UNIT;
				@w.def = Catalog::Def(gBuBest);
				w.pos = at;
			}
		}
	}
	if (ai.frame >= gNextBuLog) {
		gNextBuLog = ai.frame + 30 * SECOND;
		AiLog("apex: builder-unit t=" + ai.teamId + " " + unit.circuitDef.GetName() + " #" + unit.id
			+ " army=" + ((gBuBest > 0) ? Catalog::Def(gBuBest).GetName() : "-") + " v=" + NnF(w.value * 1000.f, 2)
			+ " flow=" + NnF(flow, 2) + " demand=" + NnF(demand, 2) + " gap=" + int(aGap) + " lines=" + lines
			+ " hand=" + ((gBuHand > 0) ? Catalog::Def(gBuHand).GetName() : "-") + " v=" + NnF(hand.value * 1000.f, 2)
			+ " need=" + need);
	}
	return (hand.value > w.value) ? hand : w;
}

}  // namespace Market
