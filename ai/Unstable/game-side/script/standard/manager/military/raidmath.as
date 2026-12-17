namespace Military {

// What the deleted raid director (nnraid.as, gone 12-17 with the stock army) left that live pricing reads.

float gNrEcoLostM = 0.f;     // our mexes and constructors killed by their mobile units
float gNrConSpd = -1.f;
float gNrConBP = 1.f;

// mean speed and build power of an unarmed ground constructor in this game
float NrConSpeed()
{
	if (gNrConSpd > 0.f)
		return gNrConSpd;
	float s = 0.f, bp = 0.f;
	int n = 0;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		if (Catalog::gBuilder[d] && Catalog::gMobile[d] && !Catalog::gFlyer[d]
			&& (Catalog::gMaxRange[d] <= 0.f) && (Catalog::gSpeed[d] > 0.f)
			&& (Catalog::gBuildPower[d] > 0.f)) {
			s += Catalog::gSpeed[d];
			bp += Catalog::gBuildPower[d];
			++n;
		}
	}
	gNrConSpd = (n > 0) ? s / float(n) : 1.f;
	gNrConBP = (n > 0) ? bp / float(n) : 1.f;
	return gNrConSpd;
}

int gNrMexDef = -1;
// the plainest extractor the game offers: what stands on a spot we never saw
int NrMexDef()
{
	if (gNrMexDef > 0)
		return gNrMexDef;
	float e = 0.f;
	int best = 0;
	for (int d = 1; d <= Catalog::gDefCount; ++d) {
		const float x = Catalog::gExtractsM[d];
		if (Catalog::gAvailable[d] && (x > 0.f) && ((e <= 0.f) || (x < e))) {
			e = x;
			best = d;
		}
	}
	if (best > 0)
		gNrMexDef = best;
	return best;
}

// Lanchester square law: the share of a force of strength F lost beating E.
float NrLossFrac(float E, float F)
{
	if (F <= 0.f)
		return 1.f;
	if (E >= F)
		return 1.f;
	const float r = E / F;
	return 1.f - sqrt(1.f - r * r);
}

void NrNoteEnemyDeath(const CCircuitDef@ edef, const AIFloat3& in pos, bool byUs)
{
	Market::SmallHardNoteDeath(int(edef.id), byUs);
	Market::EarlyBallNoteKill(int(edef.id), pos, byUs);
	Market::SpotRaceNoteKill(edef.costM, byUs);
}

// our economy killed by their mobile units
void NrNoteOwnLoss(CCircuitUnit@ unit, const CCircuitDef@ attackerDef)
{
	if ((unit is null) || (unit.circuitDef is null) || (attackerDef is null) || !attackerDef.IsMobile())
		return;
	const CCircuitDef@ cdef = unit.circuitDef;
	const int d = int(cdef.id);
	if ((Catalog::gExtractsM[d] > 0.f)
		|| (Catalog::gBuilder[d] && Catalog::gMobile[d] && (Catalog::gMaxRange[d] <= 0.f)))
		gNrEcoLostM += cdef.costM;
}

}  // namespace Military
