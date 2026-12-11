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

// Extended 8-survivor positions for c14m2_lighthouse: 2 on house roof + 2 on lighthouse gallery
local c14m2ExtendedRoofAndLighthouse =
[
	// House roof (2 well-spaced opposite diagonals, off ladders)
	Vector(-4150.00, 3762.50, 1083.60),
	Vector(-4475.00, 4062.50, 1104.90),

	// Lighthouse outer gallery z=1264 (2 opposite corners: SE yard + North beach/generator)
	Vector(-4392.50, 3530.00, 1264.00),
	Vector(-4590.00, 3885.00, 1264.00)
];

local buildC14M2Hold = function(coreSlots)
{
	local hold = [];
	foreach (v in coreSlots)
	{
		hold.append(v);
	}
	foreach (v in c14m2ExtendedRoofAndLighthouse)
	{
		hold.append(v);
	}
	return hold;
};

// Shared wide courtyard Tank-kiting ring for Last Stand Finale (c14m2_lighthouse)
local c14m2TankSpread =
[
	// Slots 0..3: Open cliffside yard & raised deck corners
	Vector(-4200.00, 3550.00, 872.20),
	Vector(-3987.50, 3425.00, 874.40),
	Vector(-4225.00, 3912.50, 888.00),
	Vector(-3850.00, 3900.00, 704.00),

	// Slots 4..7: Extended perimeter across south cliff & north courtyard
	Vector(-4437.50, 3375.00, 873.30),
	Vector(-4500.00, 3787.50, 888.00),
	Vector(-3825.00, 4350.00, 701.80),
	Vector(-3487.50, 3862.50, 696.10)
];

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

			// Slots 4..7: Extended 8-survivor high-ground positions (in-game !pos)
			Vector(6500.00, 8262.50, 6125.14),
			Vector(6000.00, 9350.00, 6084.03),
			Vector(6328.71, 8256.65, 6072.03),
			Vector(5781.00, 8381.00, 6084.03)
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
	},

	// Last Stand (item_spawn_set1 upper barn/boathouse loft)
	c14m2_lighthouse =
	{
		hold = buildC14M2Hold([
			// Slots 0..3: High-ground loft defense around ammo/medkits covering yard, generator & cliff
			Vector(-3825.00, 4062.50, 946.70),
			Vector(-3912.50, 3812.50, 953.80),
			Vector(-3875.00, 4175.00, 949.30),
			Vector(-3737.50, 3975.00, 951.70)
		]),

		tank = c14m2TankSpread
	},

	// Last Stand (item_spawn_set2 south-west cliffside yard)
	c14m2_lighthouse_res2 =
	{
		hold = buildC14M2Hold([
			// Slots 0..3: Interlocking cliffyard & raised-deck overwatch around set2 ammo/medkits
			Vector(-4200.00, 3550.00, 872.20),
			Vector(-3987.50, 3425.00, 874.40),
			Vector(-4437.50, 3375.00, 873.30),
			Vector(-4225.00, 3912.50, 888.00)
		]),

		tank = c14m2TankSpread
	},

	// Last Stand (item_spawn_set3 raised lighthouse terrace)
	c14m2_lighthouse_res3 =
	{
		hold = buildC14M2Hold([
			// Slots 0..3: Elevated terrace perimeter around set3 ammo overlooking generator & cliffs
			Vector(-4075.00, 3900.00, 888.00),
			Vector(-4225.00, 3912.50, 888.00),
			Vector(-4500.00, 3787.50, 888.00),
			Vector(-4112.50, 4175.00, 866.10)
		]),

		tank = c14m2TankSpread
	},

	// Hard Rain (Burger Tank rooftop)
	c4m5_milltown_escape =
	{
		hold =
		[
			// Slots 0..3: Core 4-survivor squad (SE/radio Burger Tank roof)
			Vector(-5750.00, 7447.50, 292.03),
			Vector(-5725.00, 7307.50, 292.03),
			Vector(-5787.50, 7200.00, 292.03),
			Vector(-6000.00, 7200.00, 292.03),

			// Slots 4..7: Extended 8-survivor perimeter (SW/west & NW Burger Tank roof)
			Vector(-6187.50, 7187.50, 292.03),
			Vector(-6287.50, 7262.50, 292.03),
			Vector(-6125.00, 7675.00, 288.03),
			Vector(-5962.50, 7562.50, 288.03)
		],

		tank =
		[
			// Wide street & parking-lot Tank-kiting ring around Burger Tank
			Vector(-6450.00, 7350.00, 96.03),
			Vector(-6412.50, 7675.00, 95.79),
			Vector(-6025.00, 7925.00, 96.03),
			Vector(-5800.00, 7912.50, 98.39),
			Vector(-5625.00, 7887.50, 105.22),
			Vector(-5306.25, 7418.75, 99.30),
			Vector(-5812.50, 6795.00, 96.03),
			Vector(-6112.50, 6845.00, 96.03)
		]
	}
};
