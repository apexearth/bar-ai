namespace Air {

//------------------------------------------------------------------------------
// ONE WING, NOT FOUR HALF-WINGS (apexearth 2026-09-29: "share aircraft to
// somebody who's maybe got the most air already so that they can be the one to
// more quickly launch the next raid"). Not the elected lead -- there is not
// always one: the ally holding the most bomber weight at home receives, and
// every other seat hands it the bombers it holds that are not out on a strike.
// Same faction only (a wing counts its own faction's bombers), never while our
// own base is being defended, never the atomic bomber (its own strike). Human
// allies never publish, so nothing goes to a person.
//------------------------------------------------------------------------------

const string TV_AIRHELD = "airheld";
const string TV_AIRBDEF = "airbdef";
const string TV_AIRESCN = "airescn";
const string TV_AIRESCLACK = "airesclack";
const string TV_AIRESCDPS = "airescdps";
int gShareAt = 0;
int gShareGiven = 0;

// Fighters standing free: not in a wave, not covering, scouting or hunting. Up to `most` of them go in `out`.
uint FreeEscorts(array<CCircuitUnit@>@ into, uint most)
{
	uint n = 0;
	for (int pass = 0; pass < 2; ++pass) {
		CCircuitDef@ fd = (pass == 0) ? gFighter : gFighter1;
		if (fd is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(fd, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] is null) || InWave(us[k].id) || Covering(us[k].id) || (FlightOutIdx(us[k].id) >= 0)
				|| InList(gHunters, us[k].id))
				continue;
			++n;
			if ((into !is null) && (into.length() < most))
				into.insertLast(us[k]);
		}
	}
	return n;
}

// THE ESCORT GOES WHERE THE BOMBERS GO: the pooled wing flew with one seat's fighters while the rest of the team's
// stood at home. Each seat hands over its share, by free fighters held, of what the wing still lacks.
void GiveEscorts(int to, int spare)
{
	const float lack = ai.ReadTeamValue(to, TV_AIRESCLACK, 0.f);
	if ((lack < 1.f) || (spare <= 0))
		return;
	const float bdef = float(gBomber.id);
	float all = float(spare);
	array<Id>@ mates = ai.GetTeamIds();
	for (uint i = 0; (mates !is null) && (i < mates.length()); ++i) {
		const int t = int(mates[i]);
		if ((t != ai.teamId) && (t != to) && (ai.ReadTeamValue(t, TV_AIRBDEF, -1.f) == bdef))
			all += ai.ReadTeamValue(t, TV_AIRESCN, 0.f);
	}
	const int n = int(ceil(lack * float(spare) / all));
	array<CCircuitUnit@> give;
	FreeEscorts(give, uint((n < spare) ? n : spare));
	if (give.length() == 0)
		return;
	// join-arrive: row 18, the receiver's next wave takes them (not routed here)
	ai.GiveUnits(give, to);
	AiLog(Factory::T() + "apex: air share " + give.length() + " fighters -> t=" + to + " lack=" + int(lack)
		+ " spare=" + spare + " teamSpare=" + int(all));
}

void ShareWing()
{
	if (ai.frame < gShareAt)
		return;
	gShareAt = ai.frame + 10 * SECOND;
	const float mine = HeldMassAtHome();
	const float bdef = (gBomber !is null) ? float(gBomber.id) : -1.f;
	ai.PublishTeamValue(TV_AIRHELD, mine);
	ai.PublishTeamValue(TV_AIRBDEF, bdef);
	const int spare = (bdef >= 0.f) ? int(FreeEscorts(null, 0)) : 0;
	const int lack = (mine > 0.f) ? EvEscortWant() - spare : 0;
	ai.PublishTeamValue(TV_AIRESCN, float(spare));
	ai.PublishTeamValue(TV_AIRESCLACK, float((lack > 0) ? lack : 0));
	if ((bdef < 0.f) || gDefendHome)
		return;
	array<Id>@ mates = ai.GetTeamIds();
	if (mates is null)
		return;
	int to = -1;
	float best = mine;
	for (uint i = 0; i < mates.length(); ++i) {
		const int t = int(mates[i]);
		if ((t == ai.teamId) || (ai.ReadTeamValue(t, TV_AIRBDEF, -1.f) != bdef))
			continue;
		const float held = ai.ReadTeamValue(t, TV_AIRHELD, -1.f);
		// Equal wings pool on the lower team id, so two halves still become one.
		if ((held > best) || ((held == best) && (t < ai.teamId) && ((to < 0) || (t < to)))) {
			best = held;
			to = t;
		}
	}
	if (to < 0)
		return;
	GiveEscorts(to, spare);
	if (mine <= 0.f)
		return;
	array<CCircuitUnit@> give;
	for (int i = 0; i < StrikeN(); ++i) {   // advanced, basic -- not the atomic
		if (!StrikeShared(i))
			continue;
		CCircuitDef@ d = StrikeDef(i);
		if (d is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(d, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] !is null) && !InWave(us[k].id) && !Covering(us[k].id))
				give.insertLast(us[k]);
		}
	}
	if (give.length() == 0)
		return;
	// join-arrive: row 18, the receiver's wave launches them (not routed here)
	ai.GiveUnits(give, to);
	gShareGiven += int(give.length());
	AiLog(Factory::T() + "apex: air share " + give.length() + " bombers -> t=" + to
		+ " mine=" + int(mine) + " theirs=" + int(best) + " total=" + gShareGiven);
}

// The pooled wing: the largest held bomber weight any same-faction ally has
// published, ours included.
float TeamWingHeld()
{
	float best = HeldMassAtHome();
	const float bdef = (gBomber !is null) ? float(gBomber.id) : -1.f;
	array<Id>@ mates = ai.GetTeamIds();
	if ((mates is null) || (bdef < 0.f))
		return best;
	for (uint i = 0; i < mates.length(); ++i) {
		const int t = int(mates[i]);
		if ((t == ai.teamId) || (ai.ReadTeamValue(t, TV_AIRBDEF, -1.f) != bdef))
			continue;
		const float held = ai.ReadTeamValue(t, TV_AIRHELD, -1.f);
		if (held > best)
			best = held;
	}
	return best;
}

// Bomber weight at home that a strike could take, finished planes only.
float HeldMassAtHome()
{
	float m = 0.f;
	for (int i = 0; i < StrikeN(); ++i) {
		if (!StrikeShared(i))
			continue;
		CCircuitDef@ d = StrikeDef(i);
		if (d is null)
			continue;
		array<CCircuitUnit@>@ us = Commanded(d, Builder::gHomePos, 0.f);
		if (us is null)
			continue;
		for (uint k = 0; k < us.length(); ++k) {
			if ((us[k] !is null) && !InWave(us[k].id))
				m += BomberUnits(d);
		}
	}
	return m;
}

}  // namespace Air
