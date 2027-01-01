namespace Market {

// THE ECO SEAT'S METAL GOES WHERE IT IS SHORT. The game shares only what no longer fits in a full bank: a seat on 1,613
// metal/s sat on thousands while seven allies on 78-204 had nearly none for 32-60% of the game. Metal its own jobs will
// not draw in the next ECOGIFT_S seconds earns it nothing meanwhile; in an ally's empty bank it is building at once.
const string TV_EG_NEED = "egneed";
const float ECOGIFT_S = 30.f;
int gEgAt = 0;
int gEgStatAt = 0;
float gEgSent = 0.f;
array<float> gEgTo;       // sent to each ally so far
float gEgGotSeen = 0.f;

bool EcoGiftOn() { return ai.GetTunable("apex_eco_gift", TUNE_ECO_GIFT) > 0.f; }

void EcoGiftTick()
{
	if (!EcoGiftOn() || (ai.frame < gEgAt))
		return;
	// a gift still on its way is in neither bank: asked again before it lands, the same need is paid twice
	const float landS = EcoRoleActive() ? (ai.GetOrderLagSec() + 2.f) : 0.f;
	gEgAt = ai.frame + int(((landS > 5.f) ? landS : 5.f) * SECOND);
	const float cur = Eco::MCur();
	if (!EcoRoleActive()) {
		// the engine counts what is received as income: a gift is metal once, not a stream
		float got = 0.f;
		array<Id>@ from = ai.GetTeamIds();
		for (uint i = 0; (from !is null) && (i < from.length()); ++i)
			got += ai.ReadTeamValue(int(from[i]), "egto" + ai.teamId, 0.f);
		const float own = Eco::MInc() - (got - gEgGotSeen) / 5.f;
		gEgGotSeen = got;
		float lack = (MPullSmooth() - ((own > 0.f) ? own : 0.f)) * ECOGIFT_S - cur;
		if (lack > Eco::MStor() - cur)
			lack = Eco::MStor() - cur;
		ai.PublishTeamValue(TV_EG_NEED, (lack > 0.f) ? lack : 0.f);
		return;
	}
	ai.PublishTeamValue(TV_EG_NEED, 0.f);
	const float over = MPullSmooth() - Eco::MInc();
	const float spare = cur - ((over > 0.f) ? over : 0.f) * ECOGIFT_S;
	array<Id>@ mates = ai.GetTeamIds();
	if ((spare < 1.f) || (mates is null))
		return;
	float all = 0.f;
	for (uint i = 0; i < mates.length(); ++i)
		if ((int(mates[i]) != ai.teamId) && TtAlive(int(mates[i])))
			all += ai.ReadTeamValue(int(mates[i]), TV_EG_NEED, 0.f);
	if (all < 1.f)
		return;
	const float share = (spare < all) ? (spare / all) : 1.f;
	for (uint i = 0; i < mates.length(); ++i) {
		const int id = int(mates[i]);
		if ((id == ai.teamId) || !TtAlive(id))
			continue;
		const float amt = share * ai.ReadTeamValue(id, TV_EG_NEED, 0.f);
		if (amt < 1.f)
			continue;
		ai.SendResources(amt, 0.f, id);
		gEgSent += amt;
		while (int(gEgTo.length()) <= id)
			gEgTo.insertLast(0.f);
		gEgTo[id] += amt;
		ai.PublishTeamValue("egto" + id, gEgTo[id]);
	}
	if (ai.frame >= gEgStatAt) {
		gEgStatAt = ai.frame + 60 * SECOND;
		AiLog(Factory::T() + "apex: ecogift-stat t=" + ai.teamId + " sent=" + int(gEgSent) + " spare=" + int(spare)
			+ " need=" + int(all) + " cur=" + int(cur) + " inc=" + int(Eco::MInc()) + " pull=" + int(MPullSmooth()));
	}
}

}  // namespace Market
