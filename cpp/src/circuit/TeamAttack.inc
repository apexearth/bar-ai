/*
 * apex_team_attack: lanes say who defends where; an attack is one decision for every seat this process runs on the side.
 * A seat alone weighs its own squads against an enemy that can bring all of its army, so it waits alone or goes alone.
 * Here every place of theirs is priced for the squads of all seats: what dies there, less what we lose to all that can be there
 * in time, less what their free army takes from us meanwhile, over the time it takes. Included after SquadNet.inc.
 */
#include <cmath>
#include <unordered_map>

namespace circuit {

namespace {

constexpr float TA_CELL = 512.f;
constexpr float TA_SPOT = 900.f;      // what one fight covers
constexpr float TA_STREAM_S = 300.f;  // an extractor is worth this long of its metal, as the risk model has it

struct STeamAtk {
	enum class Phase : int { NONE, GATHER, GO };
	Phase phase = Phase::NONE;
	int op = 0;
	int at = 0;       // next look
	int since = 0;
	int logAt = 0;
	int whereAt = 0;
	AIFloat3 spot, rally;
	float power = 0.f;
	float speed = 0.f;
	float freeS = -1.f;  // the share of our army free to go
	struct SFrom { float d0; int f0; };
	std::map<const IFighterTask*, SFrom> from;  // by address, never read through
};
std::map<int, STeamAtk> gTeamAtk;  // by ally team

struct STaSquad {
	CCircuitAI* ai;
	ISquadTask* task;
	AIFloat3 pos;
	float metal, power, dps, hp, speed, eta;
	bool isOp;
};

struct STaCell {
	AIFloat3 pos;
	int n = 0;
	float worth = 0.f;
	float mobM = 0.f, mobP = 0.f, mobHp = 0.f, mobV = 0.f, mobDps = 0.f;
};

struct STaGun { AIFloat3 pos; float reach, power, metal, hp, dps; };

struct STaFoe {
	std::vector<STaCell> cells;
	std::vector<STaGun> guns;
	float mobP = 0.f, mobM = 0.f;
};

struct STaPrice { float net = 0.f, rate = 0.f, gain = 0.f, loss = 0.f, away = 0.f, foe = 0.f, t = 0.f, leave = 0.f; };

// of a side of power a that beats one of power b, the share left (the square law)
inline float Left(float a, float b) { return (a > b) ? std::sqrt(1.f - SQUARE(b / a)) : 0.f; }

void TaReadFoe(CCircuitAI* ai, STaFoe& f)
{
	std::unordered_map<int, int> at;
	for (const auto& kv : ai->GetEnemyInfos()) {
		CEnemyInfo* e = kv.second;
		CCircuitDef* d = e->GetCircuitDef();
		if (e->IsHidden() || (d == nullptr) || d->IsAbleToFly()) {
			continue;
		}
		const AIFloat3& p = e->GetPos();
		const int key = int(p.z / TA_CELL) * 4096 + int(p.x / TA_CELL);
		auto it = at.find(key);
		if (it == at.end()) {
			it = at.emplace(key, (int)f.cells.size()).first;
			f.cells.emplace_back();
			f.cells.back().pos = p;
		}
		STaCell& c = f.cells[it->second];
		c.pos += (p - c.pos) / float(++c.n);
		if (d->IsMobile()) {
			if (!d->IsAttacker() || d->IsBuilder() || d->IsRoleComm()) {
				c.worth += d->GetCostM();
				continue;
			}
			c.mobM += d->GetCostM();
			c.mobP += d->GetPower();
			c.mobHp += d->GetHealth();
			c.mobDps += ai->DpsVs(d, false);
			c.mobV += d->GetPower() * d->GetSpeed();
			f.mobM += d->GetCostM();
			f.mobP += d->GetPower();
			continue;
		}
		c.worth += d->GetCostM() + TA_STREAM_S * ai->GetMetalManager()->GetSpotAvgIncome() * d->GetExtractsM();
		if (d->IsAttacker() && !e->IsBeingBuilt() && (ai->DpsVs(d, false) > 0.f)) {
			f.guns.push_back({p, d->GetMaxRange(), d->GetPower(), d->GetCostM(), d->GetHealth(), ai->DpsVs(d, false)});
		}
	}
	for (STaCell& c : f.cells) {
		c.mobV = (c.mobP > 0.f) ? c.mobV / c.mobP : 0.f;
	}
}

float TaWorthAt(const STaFoe& f, const AIFloat3& spot)
{
	float w = 0.f;
	for (const STaCell& c : f.cells) {
		w += (c.pos.SqDistance2D(spot) < SQUARE(TA_SPOT)) ? c.worth : 0.f;
	}
	return w;
}

// the squads given, standing together at `from`, go to `spot`
STaPrice TaPrice(const STaFoe& f, const AIFloat3& spot, const AIFloat3& from, float worth, float waitS, float ourM, float ourP, float ourDps,
		float ourHp, float ourV, float teamP, float homeP, float freeS)
{
	STaPrice r;
	if (ourP <= 0.f) {
		return r;
	}
	const float walk = from.distance2D(spot);
	const float walkS = walk / std::max(ourV, 1.f);
	float sP = 0.f, sM = 0.f, sHp = 0.f, sDps = 0.f, sReach = 0.f;
	for (const STaGun& g : f.guns) {
		// a gun that reaches where they stand now costs the same whether they go or not
		const float d = g.pos.distance2D(spot);
		if ((d > g.reach + TA_SPOT) || (g.pos.SqDistance2D(from) < SQUARE(g.reach))) {
			continue;
		}
		sP += g.power;
		sM += (d < TA_SPOT) ? 0.f : g.metal;  // near ones are in the worth already
		sHp += g.hp;
		sDps += g.dps;
		sReach += g.power * g.reach;
	}
	float mP = 0.f, mM = 0.f, mHp = 0.f, mDps = 0.f, fightS = 0.f;
	for (int k = 0; k < 2; ++k) {  // who is there when it starts, then who comes while it lasts
		mP = mM = mHp = mDps = 0.f;
		for (const STaCell& c : f.cells) {
			if (c.mobP <= 0.f) {
				continue;
			}
			// who comes late is in the fight for what is left of it
			const float off = c.pos.distance2D(spot) - TA_SPOT;
			const float late = std::max(off, 0.f) / std::max(c.mobV, 1.f) - walkS;
			// and as many of them are tied up elsewhere as of ours
			const float in = (off <= 0.f) ? 1.f : freeS * ((late <= 0.f) ? 1.f : (late < fightS) ? 1.f - late / fightS : 0.f);
			mP += in * c.mobP;
			mM += in * c.mobM;
			mHp += in * c.mobHp;
			mDps += in * c.mobDps;
		}
		fightS = (sHp + mHp) / std::max(ourDps, 1.f);
	}
	// what is not known of them: an army as large as ours less what we know, spread over their half of the map
	const float half = 0.5f * CTerrainManager::GetTerrainWidth() * CTerrainManager::GetTerrainHeight();
	const float r0 = TA_SPOT + ourV * walkS, r1 = r0 + ourV * fightS;  // whole inside r0, falling to nothing at r1, as above
	const float part = std::min(1.f, float(M_PI) * (r0 * r0 + r0 * r1 + r1 * r1) / 3.f / half);
	const float unkP = std::max(teamP - f.mobP, 0.f) * part * freeS;
	const float foeP = sP + mP + unkP, foeM = sM + mM;  // what may not be there is a danger and no prize
	r.foe = foeP;
	// what is there is an estimate, and near even odds a small miss turns all of it: the mean over how far off it can be
	constexpr float OFF[] = {0.6f, 0.8f, 1.f, 1.25f, 1.67f};
	for (float off : OFF) {
		const float fp = foeP * off;
		const bool isWin = ourP > fp;
		const float left = isWin ? Left(ourP, fp) : Left(fp, ourP);
		r.gain += (isWin ? worth + foeM : foeM * (1.f - left)) / 5.f;
		r.loss += (isWin ? ourM * (1.f - left) : ourM) / 5.f;
	}
	// their army that is not at the spot, past what stays at home, takes from us at the rate we take from them
	const float restP = std::max(f.mobP, teamP) * freeS - mP - unkP;
	r.away = worth * std::min(std::max(restP - homeP, 0.f) / ourP, 1.f);
	r.net = r.gain - r.loss - r.away;
	r.t = waitS + walkS + fightS + 1.f;
	r.rate = r.net / r.t;
	// turning round under their fire costs the walk out of their reach
	if (walk < TA_SPOT * 1.5f) {
		const float outS = ((sP > 0.f) ? sReach / sP : TA_SPOT) / std::max(ourV, 1.f);
		r.leave = ourM * std::min(1.f, (sDps + mDps) * outS / std::max(ourHp, 1.f));
	}
	return r;
}

void TaToPool(const STaSquad& s)
{
	CMilitaryManager* mil = s.ai->GetMilitaryManager();
	IFighterTask* pool = mil->Enqueue(TaskF::Defend(IFighterTask::FightType::ATTACK, 1e6f));
	s.task->teamOp = -1;
	const std::vector<CCircuitUnit*> units(s.task->GetAssignees().begin(), s.task->GetAssignees().end());
	for (CCircuitUnit* u : units) {
		mil->AssignTask(u, pool);
	}
}

void TaEnlist(const STaSquad& s, int op)
{
	CMilitaryManager* mil = s.ai->GetMilitaryManager();
	IFighterTask* t = s.task;
	if (t->GetFightType() != IFighterTask::FightType::ATTACK) {
		t = mil->Enqueue(TaskF::Common(IFighterTask::FightType::ATTACK));
		const std::vector<CCircuitUnit*> units(s.task->GetAssignees().begin(), s.task->GetAssignees().end());
		for (CCircuitUnit* u : units) {
			mil->AssignTask(u, t);
		}
	}
	t->teamOp = op;
}

// the squads in the order they can be at `rally`; the best number of them, by the metal it makes a second
struct STaPick { STaPrice p; AIFloat3 spot, rally; int n = 0; STaPrice missed; float nearP = 0.f; int nearN = 0; AIFloat3 nearSpot; };  // missed: the best refused

} // namespace

static void TeamAttackStep(CCircuitAI* ai, int frame, STeamAtk& a)
{
	std::vector<STaSquad> sq;
	float teamP = 0.f, gunP = 0.f, busyP = 0.f;
	std::map<int, float> where;  // our army by fight type, 100 and up: by task type
	for (CCircuitAI* peer : ai->GetGameAttribute()->GetCircuits()) {
		if ((peer == nullptr) || !peer->IsInitialized() || (peer->GetAllyTeamId() != ai->GetAllyTeamId()) || (peer->GetMilitaryManager() == nullptr)
			|| (peer->GetTunable("apex_team_attack", 0.f) <= 0.f))
		{
			continue;
		}
		for (const auto& kv : peer->GetTeamUnits()) {
			CCircuitUnit* u = kv.second;
			CCircuitDef* d = (u != nullptr) ? u->GetCircuitDef() : nullptr;
			if ((d == nullptr) || !d->IsAttacker() || d->IsAbleToFly() || d->IsBuilder() || d->IsRoleComm()) {
				continue;
			}
			(d->IsMobile() ? teamP : gunP) += d->GetPower();
			if (d->IsMobile()) {
				const IUnitTask* t = u->GetTask();
				const bool isFight = (t != nullptr) && (t->GetType() == IUnitTask::Type::FIGHTER);
				where[isFight ? int(static_cast<const IFighterTask*>(t)->GetFightType()) : (t != nullptr) ? 100 + int(t->GetType()) : 99] += d->GetPower();
			}
		}
		auto add = [&](IFighterTask* t) {
			if (t->GetAssignees().empty()) {
				return;
			}
			ISquadTask* s = static_cast<ISquadTask*>(t);
			CCircuitUnit* lead = s->GetLeader();
			if ((lead == nullptr) || lead->GetCircuitDef()->IsAbleToFly() || lead->GetCircuitDef()->IsRoleComm()) {
				return;
			}
			const bool isOp = (t->teamOp >= 0) && (t->teamOp == a.op) && (a.phase != STeamAtk::Phase::NONE);
			if (!isOp && t->IsEngaged()) {
				busyP += t->GetAttackPower();
				return;  // not free to go
			}
			STaSquad q{peer, s, lead->GetPos(frame), 0.f, 0.f, 0.f, 0.f, lead->GetCircuitDef()->GetSpeed(), 0.f, isOp};
			for (CCircuitUnit* u : t->GetAssignees()) {
				CCircuitDef* d = u->GetCircuitDef();
				q.metal += d->GetCostM();
				q.power += d->GetPower();
				q.dps += peer->DpsVs(d, false);
				q.hp += d->GetHealth();
				q.speed = std::min(q.speed, d->GetSpeed());
			}
			sq.push_back(q);
		};
		for (IFighterTask* t : peer->GetMilitaryManager()->GetTasks(IFighterTask::FightType::ATTACK)) {
			add(t);
		}
		for (IFighterTask* t : peer->GetMilitaryManager()->GetTasks(IFighterTask::FightType::DEFEND)) {
			if (static_cast<CDefendTask*>(t)->GetPromote() == IFighterTask::FightType::ATTACK) {
				add(t);
			}
		}
	}
	float freeP = 0.f;
	for (const STaSquad& s : sq) {
		freeP += s.power;
	}
	// over the last minute: read at one moment, an attack was planned whenever it happened to read low
	const float freeNow = std::min(freeP / std::max(teamP, 1e-3f), 1.f);
	a.freeS = (a.freeS < 0.f) ? freeNow : a.freeS + (freeNow - a.freeS) * 4.f / 60.f;
	const float freeS = a.freeS;
	STaFoe foe;
	TaReadFoe(ai, foe);

	// the best price over the places for squads of `who`; isHere: they stand together already, so there is nothing to gather
	auto choose = [&](const std::vector<STaSquad>& who, bool isHere) {
		STaPick best;
		float cP = 0.f;
		AIFloat3 mid(0.f, 0.f, 0.f);
		for (const STaSquad& s : who) {
			mid += s.pos * s.power;
			cP += s.power;
		}
		if (cP <= 0.f) {
			return best;
		}
		mid /= cP;
		for (const STaCell& c : foe.cells) {
			if (c.worth + c.mobM <= 0.f) {
				continue;
			}
			const AIFloat3& spot = c.pos;
			const float worth = TaWorthAt(foe, spot);
			// gather on the way there, at the last point none of their guns reach and a fight at the spot does not touch
			AIFloat3 rally = mid;
			if (!isHere) {
				const float len = mid.distance2D(spot);
				float go = std::max(len - 2.f * TA_SPOT, 0.f);
				bool isMoved = true;
				for (int k = 0; (k < 8) && isMoved && (go > 0.f); ++k) {
					isMoved = false;
					rally = mid + (spot - mid) * (go / std::max(len, 1.f));
					for (const STaGun& g : foe.guns) {
						if (g.pos.SqDistance2D(rally) < SQUARE(g.reach + 200.f)) {
							go = std::max(go - 300.f, 0.f);
							isMoved = true;
							break;
						}
					}
				}
				rally = mid + (spot - mid) * (go / std::max(len, 1.f));
				CTerrainManager::CorrectPosition(rally);
			}
			std::vector<STaSquad> by;
			for (STaSquad s : who) {
				CCircuitUnit* lead = s.task->GetLeader();
				CTerrainManager* ter = s.ai->GetTerrainManager();
				if (!ter->CanMobileReachAt(lead->GetArea(), spot, lead->GetCircuitDef()->GetMaxRange())
					|| (!isHere && !ter->CanMobileReachAt(lead->GetArea(), rally, TA_SPOT * 0.5f)))
				{
					continue;
				}
				s.eta = isHere ? 0.f : s.pos.distance2D(rally) / std::max(s.speed, 1.f);
				by.push_back(s);
			}
			std::sort(by.begin(), by.end(), [](const STaSquad& x, const STaSquad& y) { return x.eta < y.eta; });
			float m = 0.f, p = 0.f, dps = 0.f, hp = 0.f, v = 1e6f;
			for (size_t i = 0; i < by.size(); ++i) {
				m += by[i].metal;
				p += by[i].power;
				dps += by[i].dps;
				hp += by[i].hp;
				v = std::min(v, by[i].speed);
				if (isHere && (i + 1 < by.size())) {
					continue;  // all of them or none
				}
				const STaPrice pr = TaPrice(foe, spot, rally, worth, by[i].eta, m, p, dps, hp, v, teamP, std::max(teamP - p, 0.f) + gunP, freeS);
				if ((pr.net <= 0.f) && ((best.nearN == 0) || (p * best.missed.foe > best.nearP * pr.foe))) {
					best.missed = pr;
					best.nearP = p;
					best.nearN = i + 1;
					best.nearSpot = spot;
				}
				if ((pr.net > 0.f) && (pr.rate > best.p.rate)) {
					best.p = pr;
					best.spot = spot;
					best.rally = rally;
					best.n = i + 1;
				}
			}
		}
		return best;
	};
	auto say = [&](const char* what, const STaPrice& p, int n, float ourP) {
		ai->LOG("apex: team-attack a=%i f=%i op=%i %s squads=%i ours=%.0f foe=%.0f team=%.0f known=%.0f gain=%.0f loss=%.0f away=%.0f net=%.0f s=%.0f spot=%.0f,%.0f rally=%.0f,%.0f busy=%.0f free=%.0f",
				ai->GetAllyTeamId(), frame, a.op, what, n, ourP, p.foe, teamP, foe.mobP, p.gain, p.loss, p.away, p.net, p.t, a.spot.x, a.spot.z, a.rally.x, a.rally.z, busyP, freeP);
	};

	if (frame >= a.whereAt) {
		a.whereAt = frame + FRAMES_PER_SEC * 60;
		std::string s;
		for (const auto& kv : where) {
			s += " " + std::to_string(kv.first) + "=" + std::to_string(int(kv.second));
		}
		ai->LOG("apex: team-army a=%i f=%i team=%.0f free=%.0f busy=%.0f by%s", ai->GetAllyTeamId(), frame, teamP, freeP, busyP, s.c_str());
	}

	if (a.phase == STeamAtk::Phase::NONE) {
		const STaPick b = choose(sq, false);
		if (b.n == 0) {
			if (frame >= a.logAt) {
				a.logAt = frame + FRAMES_PER_SEC * 20;
				a.spot = b.nearSpot;
				say("none", b.missed, (int)sq.size(), b.nearP);
			}
			return;
		}
		++a.op;
		a.phase = STeamAtk::Phase::GATHER;
		a.since = frame;
		a.spot = b.spot;
		a.rally = b.rally;
		a.from.clear();
		for (STaSquad& s : sq) {
			s.eta = s.pos.distance2D(a.rally) / std::max(s.speed, 1.f);
			CCircuitUnit* lead = s.task->GetLeader();
			if (!s.ai->GetTerrainManager()->CanMobileReachAt(lead->GetArea(), a.spot, lead->GetCircuitDef()->GetMaxRange())
				|| !s.ai->GetTerrainManager()->CanMobileReachAt(lead->GetArea(), a.rally, TA_SPOT * 0.5f))
			{
				s.eta = 1e6f;
			}
		}
		std::sort(sq.begin(), sq.end(), [](const STaSquad& x, const STaSquad& y) { return x.eta < y.eta; });
		a.power = 0.f;
		a.speed = 1e6f;
		for (int i = 0; i < b.n; ++i) {
			a.power += sq[i].power;
			a.speed = std::min(a.speed, sq[i].speed);
		}
		say("gather", b.p, b.n, a.power);
		for (int i = 0; i < b.n; ++i) {
			TaEnlist(sq[i], a.op);
		}
		return;
	}

	std::vector<STaSquad> in;
	for (const STaSquad& s : sq) {
		if (s.isOp) {
			in.push_back(s);
		}
	}
	auto sum = [&](const std::vector<STaSquad>& v, float& m, float& p, float& dps, float& hp, float& spd, AIFloat3& mid) {
		m = p = dps = hp = 0.f;
		spd = 1e6f;
		mid = AIFloat3(0.f, 0.f, 0.f);
		for (const STaSquad& s : v) {
			m += s.metal;
			p += s.power;
			dps += s.dps;
			hp += s.hp;
			spd = std::min(spd, s.speed);
			mid += s.pos * s.power;
		}
		mid /= std::max(p, 1e-3f);
	};
	auto end = [&](const char* what, const STaPrice& p) {
		say(what, p, (int)in.size(), a.power);
		for (const STaSquad& s : in) {
			TaToPool(s);
		}
		a.phase = STeamAtk::Phase::NONE;
		a.from.clear();
	};
	if (in.empty()) {
		end("gone", STaPrice());
		return;
	}
	// what it goes for may walk; buildings do not
	if (TaWorthAt(foe, a.spot) <= 0.f) {
		const STaCell* to = nullptr;
		for (const STaCell& c : foe.cells) {
			if ((c.pos.SqDistance2D(a.spot) < SQUARE(TA_SPOT)) && ((to == nullptr) || (c.worth + c.mobM > to->worth + to->mobM))) {
				to = &c;
			}
		}
		if (to != nullptr) {
			a.spot = to->pos;
		}
	}
	const float worth = TaWorthAt(foe, a.spot);
	float m, p, dps, hp, v;
	AIFloat3 mid;
	sum(in, m, p, dps, hp, v, mid);
	a.power = p;
	a.speed = v;

	if (a.phase == STeamAtk::Phase::GATHER) {
		std::vector<STaSquad> here;
		float waitS = 0.f;
		for (const STaSquad& s : in) {
			const float d = s.pos.distance2D(a.rally);
			if (d < TA_SPOT * 0.7f) {
				here.push_back(s);
				continue;
			}
			// once overdue, at the speed it has shown since it set off: one that is stuck is not waited for
			auto it = a.from.emplace(s.task, STeamAtk::SFrom{d, frame}).first;
			const float went = (frame - it->second.f0) / float(FRAMES_PER_SEC);
			const float pace = (went < it->second.d0 / std::max(s.speed, 1.f)) ? s.speed : std::min(s.speed, std::max((it->second.d0 - d) / went, 1.f));
			waitS = std::max(waitS, d / std::max(pace, 1.f));
		}
		const STaPrice all = TaPrice(foe, a.spot, a.rally, worth, waitS, m, p, dps, hp, v, teamP, std::max(teamP - p, 0.f) + gunP, freeS);
		STaPrice now;
		if (!here.empty()) {
			float hm, hp2, hd, hh, hv;
			AIFloat3 at;
			sum(here, hm, hp2, hd, hh, hv, at);
			now = TaPrice(foe, a.spot, a.rally, worth, 0.f, hm, hp2, hd, hh, hv, teamP, std::max(teamP - hp2, 0.f) + gunP, freeS);
		}
		if ((all.net <= 0.f) && (now.net <= 0.f)) {
			end("dropped", all);
			return;
		}
		if ((here.size() == in.size()) || ((now.net > 0.f) && (now.rate >= all.rate))) {
			a.phase = STeamAtk::Phase::GO;
			say("go", now, (int)here.size(), p);
			a.since = frame;
			for (const STaSquad& s : in) {
				bool isHere = false;
				for (const STaSquad& h : here) {
					isHere |= (h.task == s.task);
				}
				if (!isHere) {
					TaToPool(s);  // it would walk in alone
				}
			}
		} else if (frame >= a.logAt) {
			a.logAt = frame + FRAMES_PER_SEC * 20;
			say("gathering", all, (int)here.size(), p);
		}
		return;
	}

	bool isDone = worth <= 0.f;
	for (const STaCell& c : foe.cells) {
		isDone &= (c.mobM <= 0.f) || (c.pos.SqDistance2D(a.spot) > SQUARE(TA_SPOT));
	}
	const STaPrice go = TaPrice(foe, a.spot, mid, worth, 0.f, m, p, dps, hp, v, teamP, std::max(teamP - p, 0.f) + gunP, freeS);
	if (!isDone && (go.net > -go.leave)) {
		if (frame >= a.logAt) {
			a.logAt = frame + FRAMES_PER_SEC * 20;
			say("going", go, (int)in.size(), p);
		}
		return;
	}
	// it is together and deep in their ground: the next place from here, before anyone walks home
	const STaPick next = choose(in, true);
	if (next.n > 0) {
		a.spot = next.spot;
		a.rally = mid;
		say(isDone ? "next" : "other", next.p, (int)in.size(), p);
		return;
	}
	end(isDone ? "done" : "broken-off", go);
}

// a unit that goes from the team's attack to something else
void TeamAttackLeft(CCircuitAI* ai, CCircuitUnit* unit, const IUnitTask* to)
{
	const bool isFight = to->GetType() == IUnitTask::Type::FIGHTER;
	const float hp = unit->GetUnit()->GetHealth() / std::max(unit->GetUnit()->GetMaxHealth(), 1.f);
	ai->LOG("apex: team-left t=%i f=%i %s to=%i hp=%.2f", ai->GetTeamId(), ai->GetLastFrame(), unit->GetCircuitDef()->GetDef()->GetName(),
			isFight ? int(static_cast<const IFighterTask*>(to)->GetFightType()) : 100 + int(to->GetType()), hp);
}

// true: attacks are the team's, so no lane pushes of its own
static bool UpdateTeamAttack(CCircuitAI* ai, int frame)
{
	if (ai->GetTunable("apex_team_attack", 0.f) <= 0.f) {
		return false;
	}
	STeamAtk& a = gTeamAtk[ai->GetAllyTeamId()];
	if (frame < a.at - FRAMES_PER_SEC * 60) {
		a = STeamAtk();  // another game in the same process
	}
	if (frame >= a.at) {
		a.at = frame + FRAMES_PER_SEC * 4;
		TeamAttackStep(ai, frame, a);
	}
	return true;
}

// Where a squad of the team's attack is sent, and what it counts as its own strength there; false: it is in none
bool TeamAttackPlace(int allyTeamId, int op, AIFloat3& to, float& power, float& speed, bool& isGo)
{
	auto it = gTeamAtk.find(allyTeamId);
	if ((op < 0) || (it == gTeamAtk.end()) || (it->second.op != op) || (it->second.phase == STeamAtk::Phase::NONE)) {
		return false;
	}
	isGo = it->second.phase == STeamAtk::Phase::GO;
	to = isGo ? it->second.spot : it->second.rally;
	power = it->second.power;
	speed = it->second.speed;
	return true;
}

} // namespace circuit
