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

// Shared high-ground pairs for Last Stand Finale (c14m2_lighthouse)
local c14m2RoofCore =
[
	// House roof primary opposite diagonals (SE yard/road + NW north beach/cliff, off ladders)
	Vector(-4150.00, 3762.50, 1083.59),
	Vector(-4475.00, 4062.50, 1104.88)
];

local c14m2RoofExtra =
[
	// House roof secondary diagonals (NE directly above Set 3 & gen platform + SW cliffyard/house front)
	Vector(-4150.00, 3987.50, 1086.96),
	Vector(-4335.00, 3807.50, 1105.00)
];

local c14m2GenPlatform =
[
	// Platform above generator (North ammo/beach side + South cliff/yard edge, 250u apart)
	Vector(-3825.00, 4062.50, 946.65),
	Vector(-3812.50, 3812.50, 953.33)
];

local c14m2Lighthouse =
[
	// Lighthouse: 1 on main outer gallery z=1264 (SE yard/road) + 1 on upper balcony z=1400 (NE roof/beach)
	Vector(-4392.50, 3530.00, 1264.03),
	Vector(-4490.00, 3805.00, 1400.03)
];

local buildC14M2Hold = function(pairA, pairB, pairC, pairD)
{
	local hold = [];
	foreach (pair in [pairA, pairB, pairC, pairD])
	{
		foreach (v in pair)
		{
			hold.append(v);
		}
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

	// Last Stand (item_spawn_set1 platform above generator)
	// 4p: 2 roof + 2 platform above generator (resources)
	// 8p: 4 roof + 2 platform above generator + 2 lighthouse (main gallery + upper balcony)
	c14m2_lighthouse =
	{
		hold = buildC14M2Hold(
			c14m2RoofCore,
			c14m2GenPlatform,
			c14m2RoofExtra,
			c14m2Lighthouse
		),

		tank = c14m2TankSpread
	},

	// Last Stand (item_spawn_set2 south-west cliffside yard)
	// 4p: 2 roof + 2 cliffside yard near Set 2 resources (SE + SW cliff edges)
	// 8p: 2 roof + 2 cliffside yard + 2 platform above generator + 2 lighthouse (main gallery + upper balcony)
	c14m2_lighthouse_res2 =
	{
		hold = buildC14M2Hold(
			c14m2RoofCore,
			[
				Vector(-3987.50, 3425.00, 874.43),
				Vector(-4287.50, 3325.00, 875.05)
			],
			c14m2GenPlatform,
			c14m2Lighthouse
		),

		tank = c14m2TankSpread
	},

	// Last Stand (item_spawn_set3 house interior -> hold roof directly above resources)
	// 4p: 4 roof (all 4 high-ground roof quadrants directly above Set 3 resources)
	// 8p: 4 roof + 2 platform above generator + 2 lighthouse (main gallery + upper balcony)
	c14m2_lighthouse_res3 =
	{
		hold = buildC14M2Hold(
			c14m2RoofCore,
			c14m2RoofExtra,
			c14m2GenPlatform,
			c14m2Lighthouse
		),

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
	},

	// Death Toll (Boathouse 2nd-floor open wrap-around balcony + 1st-floor resource/dock veranda)
	c10m5_houseboat =
	{
		hold =
		[
			// Slots 0..3: Core 4-survivor high-ground squad (2nd-floor open balcony/awning 360-degree FOV)
			// NW front awning, NE minigun balcony, mid-East balcony, SW rear deck above medkits/ammo
			Vector(3790.00, -3975.00, -22.80),
			Vector(4012.50, -4000.00, -24.00),
			Vector(4075.00, -4275.00, -24.00),
			Vector(3800.00, -4462.50, -24.00),

			// Slots 4..7: Extended 8-survivor perimeter (2F SE corner + 1F NW/SW/SE veranda flanking resources & dock)
			Vector(4025.00, -4462.50, -24.00),
			Vector(3550.00, -4120.00, -152.00),
			Vector(3575.00, -4637.50, -152.00),
			Vector(4162.50, -4625.00, -152.00)
		],

		tank =
		[
			// Wide front courtyard & shoreline Tank-kiting ring
			Vector(3362.50, -3437.50, -146.90),
			Vector(3662.50, -3737.50, -209.90),
			Vector(3937.50, -3850.00, -201.10),
			Vector(4112.50, -3662.50, -210.00),
			Vector(3075.00, -3925.00, -191.10),
			Vector(3325.00, -4075.00, -184.80),
			Vector(3925.00, -3487.50, -152.30),
			Vector(4400.00, -4062.50, -204.80)
		]
	},

	// Dead Air (Fuel truck high ground + tarmac elevated perimeter)
	c11m5_runway =
	{
		hold =
		[
			// Slots 0..3: Core 4-survivor squad (Fuel truck roof, SE catwalk above radio, West container stack, ammo overlook)
			Vector(-5200.60, 9150.30, -113.40),
			Vector(-4987.50, 9012.50, -63.20),
			Vector(-5462.90, 9218.10, -83.50),
			Vector(-4800.00, 9200.00, -192.00),

			// Slots 4..7: Extended 8-survivor wide tarmac high-ground perimeter (SW scaffold, NW wing/jetway & rubble ridge)
			Vector(-5812.50, 8925.00, -61.10),
			Vector(-5512.50, 10337.50, 61.10),
			Vector(-5887.50, 10337.50, 87.90),
			Vector(-6062.50, 10075.00, 15.40)
		],

		tank =
		[
			// Wide open tarmac Tank-kiting ring
			Vector(-4462.50, 9450.00, -191.80),
			Vector(-4587.50, 10412.50, -192.00),
			Vector(-5775.00, 9887.50, -190.30),
			Vector(-5850.00, 9687.50, -191.50),
			Vector(-6375.00, 9712.50, -191.70),
			Vector(-6037.50, 8887.50, -192.00),
			Vector(-5200.00, 8807.50, -192.00),
			Vector(-3975.00, 9187.50, -192.00)
		]
	},

	// Blood Harvest Finale (c12m5_cornfield)
	// Farmhouse 1F has radio & button (6799, 1350, 274), ammo (6974, 1303, 273.9), and 4 medkits (6978, 1350, 274.8).
	// Core 4 hold the farmhouse wraparound 2F porch roofs (360-degree high-ground watch directly above ammo/medkits);
	// 8-player expands across the remaining farmhouse roofs and across the courtyard onto the Barn Loft (z=387).
	// Tank ring spreads across open courtyard and surrounding cornfields clear of nav_blocker_apc (7244..7640, 440..736).
	c12m5_cornfield =
	{
		hold =
		[
			// Core 4: Farmhouse 2F wraparound porch roofs (SW, E, NE, W)
			Vector(6497.50, 937.50, 409.20),   // South-West farmhouse roof (courtyard & APC lane)
			Vector(7187.50, 1175.00, 410.60),  // East farmhouse roof (east road & barn flank)
			Vector(7075.00, 1437.50, 413.20),  // North-East farmhouse back roof (north cornfield)
			Vector(6237.50, 1275.00, 411.10),  // West farmhouse roof (west field & approach)
			// Extended 8: Remaining farmhouse roof corners + Barn Loft crossfire
			Vector(7062.50, 931.50, 406.10),   // South-East farmhouse roof (APC & courtyard crossfire)
			Vector(6412.50, 1447.70, 408.30),  // North-West farmhouse back roof (NW cornfield)
			Vector(7137.50, 162.50, 387.00),   // Barn loft North overlook (courtyard & farmhouse sightline)
			Vector(7250.00, -175.00, 387.00)   // Barn loft South-East overlook (ladder & south field)
		],
		tank =
		[
			// Wide 8-point kiting ring around courtyard, barn, and outer cornfields
			Vector(6975.00, -87.50, 196.70),   // South courtyard outside barn entrance
			Vector(6050.00, -550.00, 196.70),  // South-West open field
			Vector(6225.00, 437.50, 207.10),   // West open yard
			Vector(5975.00, 1475.00, 220.30),  // North-West farmhouse yard
			Vector(6762.50, 2025.00, 201.30),  // North cornfield clearing
			Vector(7975.00, 1437.50, 194.60),  // North-East open field
			Vector(7950.00, 675.00, 197.80),   // East road / open field
			Vector(7937.50, -500.00, 196.70)   // South-East open field
		]
	}
};
