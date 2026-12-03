// Finale holdout and Tank-kiting formation presets for Left 4 Bots 2.
//
// Each map entry defines:
//   hold: 8 Vector(x, y, z) slots.
//         0..3 = core 4-survivor squad
//         4..7 = extended 8-survivor perimeter
//   tank: 8 Vector(x, y, z) slots for wide Tank-kiting spread.

if (!("L4BFormations" in getroottable()))
{
	::L4BFormations <- {};
}

::L4BFormations.Presets <-
{
	c8m5_rooftop =
	{
		hold =
		[
			// Slots 0..3: Core 4-survivor squad (in-game !pos high-ground positions)
			Vector(6000.00, 9087.50, 6084.03),
			Vector(5856.00, 8556.00, 6084.03),
			Vector(6137.50, 7937.50, 6084.03),
			Vector(5968.50, 8318.50, 6084.03),

			// Slots 4..7: Extended 8-survivor perimeter on main roof below radio shack
			Vector(6040, 8460, 5920),
			Vector(6040, 8300, 5920),
			Vector(6165, 8530, 5920),
			Vector(6165, 8240, 5920)
		],

		tank =
		[
			// Wide main-roof kiting spread (z = 5920, x = 6020..6580, y = 8200..8650)
			Vector(6020, 8220, 5920),
			Vector(6020, 8620, 5920),
			Vector(6200, 8420, 5920),
			Vector(6340, 8200, 5920),
			Vector(6340, 8650, 5920),
			Vector(6480, 8340, 5920),
			Vector(6480, 8520, 5920),
			Vector(6580, 8420, 5920)
		]
	}
};
