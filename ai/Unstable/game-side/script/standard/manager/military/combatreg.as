namespace Military {

// Our fighting units, registered as they are elected (NoteFightElection) and dropped as they die.
// No binding enumerates our own units, so this register is the only way to walk the army.
array<int> gCombatId;
dictionary gCombatIn;

void NoteCombatUnit(int id)
{
	const string k = "" + id;
	if (gCombatIn.exists(k))
		return;
	gCombatIn.set(k, true);
	gCombatId.insertLast(id);
}

void DropCombatUnit(int id)
{
	const string k = "" + id;
	if (!gCombatIn.exists(k))
		return;
	gCombatIn.delete(k);
	const int i = gCombatId.find(id);
	if (i >= 0)
		gCombatId.removeAt(i);
}

// the army's metal and where it stands, for every reader of OurArmyNow and of unit cover
void UpdateArmyRoll()
{
	float m = 0.f;
	for (uint i = 0; i < gCombatId.length(); ++i) {
		CCircuitUnit@ u = ai.GetTeamUnit(Id(gCombatId[i]));
		if ((u !is null) && (u.circuitDef !is null))
			m += Catalog::gCostM[int(u.circuitDef.id)];
	}
	gTrackedCost = m;
	ArmyCoverSample();
}

}  // namespace Military
