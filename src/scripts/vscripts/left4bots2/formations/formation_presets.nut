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

// Shared wide courtyard Tank-kiting ring for Swamp Fever Finale (c3m4_plantation)
local c3m4TankSpread =
[
	// Slots 0..3: 4-corner main courtyard diamond (open lawn crossfire)
	Vector(1112.50, 650.00, 128.03),
	Vector(2225.00, 600.00, 128.03),
	Vector(1312.50, 1075.00, 128.03),
	Vector(1962.50, 1100.00, 128.03),

	// Slots 4..7: Extended 8-survivor outer courtyard kiting ring
	Vector(887.50, 612.50, 128.03),
	Vector(1675.00, 1650.00, 128.03),
	Vector(1662.50, 987.50, 128.03),
	Vector(2587.50, 862.50, 128.03)
];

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
	},

	// Swamp Fever (mansion_resources_3 upstairs mansion / default fallback)
	c3m4_plantation =
	{
		hold =
		[
			// Slots 0..3: 2nd-floor balcony (.50 cal overlook + wings) & grand-stair hall
			Vector(1650.00, 475.00, 416.03),
			Vector(1412.50, 387.50, 416.03),
			Vector(1900.00, 387.50, 416.03),
			Vector(2025.00, -50.00, 416.03),

			// Slots 4..7: 1st-floor front porch crossfire + 2nd-floor west wing/rear cover
			Vector(1412.50, 387.50, 224.03),
			Vector(1900.00, 387.50, 224.03),
			Vector(1225.00, 337.50, 416.03),
			Vector(1362.50, -25.00, 416.03)
		],

		tank = c3m4TankSpread
	},

	// Swamp Fever (mansion_resources_1 north courtyard gazebo)
	c3m4_plantation_res1 =
	{
		hold =
		[
			// Slots 0..3: Tight gazebo & gate-clearing crossfire around front ammo
			Vector(1612.50, 1362.50, 128.03),
			Vector(1675.00, 1187.50, 128.03),
			Vector(1887.50, 1275.00, 128.03),
			Vector(1675.00, 1650.00, 128.03),

			// Slots 4..7: Outer gatehouse corners & south lawn screen
			Vector(1475.00, 1675.00, 128.03),
			Vector(1912.50, 1675.00, 128.03),
			Vector(1312.50, 1075.00, 128.03),
			Vector(1825.00, 1137.50, 128.03)
		],

		tank = c3m4TankSpread
	},

	// Swamp Fever (mansion_resources_2 east gazebo & mansion east wing)
	c3m4_plantation_res2 =
	{
		hold =
		[
			// Slots 0..3: East gazebo perimeter + elevated east porch overwatch
			Vector(2612.50, 700.00, 128.21),
			Vector(2487.50, 575.00, 128.29),
			Vector(2612.50, 487.50, 128.72),
			Vector(2587.50, 125.00, 224.03),

			// Slots 4..7: Full east porch line + north-east & center-east lawn screen
			Vector(2462.50, 125.00, 224.03),
			Vector(2712.50, 125.00, 224.03),
			Vector(2587.50, 862.50, 128.03),
			Vector(2325.00, 725.00, 128.03)
		],

		tank = c3m4TankSpread
	}
};
