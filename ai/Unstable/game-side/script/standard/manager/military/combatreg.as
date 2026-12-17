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

}  // namespace Military
