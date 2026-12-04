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
	// No Mercy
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
	},

	// Dark Carnival
	c2m5_concert =
	{
		hold =
		[
			// Slots 0..3: Core 4-survivor squad (upper bleachers right)
			Vector(-1862.50, 2475.00, 304.46),
			Vector(-1937.50, 2462.50, 195.03),
			Vector(-1950.00, 2362.50, 83.82),
			Vector(-1862.50, 2362.50, 83.66),

			// Slots 4..7: Extended 8-survivor perimeter (upper bleachers left)
			Vector(-2737.50, 2475.00, 195.03),
			Vector(-2825.00, 2350.00, 83.85),
			Vector(-2762.50, 2350.00, 83.96),
			Vector(-2737.50, 2475.00, 195.03)
		],

		tank =
		[
			// Wide stadium-floor kiting spread around (-2118, 2938, -256)
			Vector(-2520, 2720, -256),
			Vector(-2520, 3020, -256),
			Vector(-2320, 2860, -256),
			Vector(-2120, 2680, -256),
			Vector(-2120, 3060, -256),
			Vector(-1920, 2760, -256),
			Vector(-1920, 2980, -256),
			Vector(-1760, 2860, -256)
		]
	}

	
};
