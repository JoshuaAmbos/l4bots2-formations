// Dynamic 4- and 8-survivor holdout formation & Tank-spread manager for Left 4 Bots 2.

IncludeScript("left4bots2/formations/formation_presets");

if (!("L4BFormations" in getroottable()))
{
	::L4BFormations <- {};
}

if (!("CurrentPreset" in ::L4BFormations))
{
	::L4BFormations.CurrentPreset <- null;
}

if (!("MapPresetResolvers" in ::L4BFormations))
{
	::L4BFormations.MapPresetResolvers <- {};
}

if (!("MinigunEnabled" in ::L4BFormations))
{
	::L4BFormations.MinigunEnabled <- false;
}

if (!("RoamEnabled" in ::L4BFormations))
{
	::L4BFormations.RoamEnabled <- true;
}

if (!("RoamRadius" in ::L4BFormations))
{
	::L4BFormations.RoamRadius <- 55.0;
}

if (!("RoamMinStep" in ::L4BFormations))
{
	::L4BFormations.RoamMinStep <- 26.0;
}

if (!("RoamMaxZDiff" in ::L4BFormations))
{
	::L4BFormations.RoamMaxZDiff <- 24.0;
}

if (!("RoamDwellMin" in ::L4BFormations))
{
	::L4BFormations.RoamDwellMin <- 2.5;
}

if (!("RoamDwellMax" in ::L4BFormations))
{
	::L4BFormations.RoamDwellMax <- 6.5;
}

if (!("RoamMoveTimeout" in ::L4BFormations))
{
	::L4BFormations.RoamMoveTimeout <- 5.0;
}

if (!("RoamWalkChanceCalm" in ::L4BFormations))
{
	::L4BFormations.RoamWalkChanceCalm <- 65;
}

if (!("RoamWalkChanceCombat" in ::L4BFormations))
{
	::L4BFormations.RoamWalkChanceCombat <- 25;
}

if (!("RoamSlotClearance" in ::L4BFormations))
{
	::L4BFormations.RoamSlotClearance <- 52.0;
}

if (!("TankSupportEnabled" in ::L4BFormations))
{
	::L4BFormations.TankSupportEnabled <- true;
}

if (!("TankEngageMaxDist" in ::L4BFormations))
{
	::L4BFormations.TankEngageMaxDist <- 800.0;
}

if (!("TankLosEngageDist" in ::L4BFormations))
{
	::L4BFormations.TankLosEngageDist <- 480.0;
}

if (!("TankKiteTetherDist" in ::L4BFormations))
{
	::L4BFormations.TankKiteTetherDist <- 1050.0;
}

if (!("TankKiteTeamMaxDist" in ::L4BFormations))
{
	::L4BFormations.TankKiteTeamMaxDist <- 750.0;
}

if (!("_ActiveTask" in ::L4BFormations))
{
	::L4BFormations._ActiveTask <- null;
}

if (!("_GunBaseForwards" in ::L4BFormations))
{
	::L4BFormations._GunBaseForwards <- {};
}

::L4BFormations.SnapToNav <- function(pos)
{
	try
	{
		local area = NavMesh.GetNearestNavArea(pos, 220.0, false, true);
		if (area != null)
		{
			local center = area.GetCenter();
			local dz = center.z - pos.z;
			if (dz < 0)
			{
				dz = -dz;
			}
			if (dz < 64.0)
			{
				return Vector(center.x, center.y, center.z + 4.0);
			}
		}
	}
	catch (e)
	{
		printl("[L4BFormations] SnapToNav error: " + e);
	}
	return pos;
}

::L4BFormations.GetActiveSlotLimit <- function(totalSlots)
{
	local survivorCount = 0;
	if ("Left4Bots" in getroottable() && "Survivors" in ::Left4Bots)
	{
		survivorCount = ::Left4Bots.Survivors.len();
	}

	local maxCap = (survivorCount > 4) ? 8 : 4;
	return (totalSlots < maxCap) ? totalSlots : maxCap;
}

::L4BFormations.HasSurvivorInRay <- function(bot, rayDir, maxDist, clearanceRadius)
{
	if (!("Left4Bots" in getroottable()) || !("Survivors" in ::Left4Bots))
	{
		return false;
	}
	local eyePos = bot.EyePosition();
	local radSq = clearanceRadius * clearanceRadius;
	foreach (surv in ::Left4Bots.Survivors)
	{
		if (surv == null || !surv.IsValid() || surv == bot || surv.IsDead() || surv.IsDying())
		{
			continue;
		}
		local toSurv = surv.GetCenter() - eyePos;
		local proj = toSurv.Dot(rayDir);
		if (proj > 0.0 && proj < maxDist)
		{
			local perpSq = toSurv.LengthSqr() - (proj * proj);
			if (perpSq < radSq)
			{
				return true;
			}
		}
	}
	return false;
}

::L4BFormations.IsEntityEnabled <- function(entName)
{
	local ent = Entities.FindByName(null, entName);
	if (ent == null || !ent.IsValid())
	{
		return false;
	}
	if (NetProps.HasProp(ent, "m_bDisabled") && NetProps.GetPropInt(ent, "m_bDisabled") != 0)
	{
		return false;
	}
	return true;
}

::L4BFormations.HasClearTankTrace <- function(startPos, endPos, ignoreEnt, tank, mask)
{
	local tr = { start = startPos, end = endPos, ignore = ignoreEnt, mask = mask };
	TraceLine(tr);
	return tr.fraction >= 0.88 || ("enthit" in tr && tr.enthit == tank);
}

// Returns a comma-separated L4D1-only bot target string sorted closest-first to pos
// when >4 survivors are present, so L4D1 campaign finales play the proper L4D1 voice lines.
::L4BFormations.GetL4D1BotTarget <- function(pos, fallback = "bot")
{
	if (::Left4Bots.Survivors.len() <= 4)
	{
		return fallback;
	}

	local candidates = [];
	foreach (bot in ::Left4Bots.Bots)
	{
		if (bot == null || !bot.IsValid() || bot.IsDead() || bot.IsDying())
		{
			continue;
		}

		local charName = ::Left4Utils.GetCharacterName(bot).tolower();
		local charIdx = NetProps.GetPropInt(bot, "m_survivorCharacter");
		if (charIdx < 4 && charName != "bill" && charName != "zoey" && charName != "francis" && charName != "louis")
		{
			continue;
		}

		local resolveName = (::Left4Bots.GetBotByName(charName) == bot) ? charName : bot.GetPlayerName();
		if (::Left4Bots.GetBotByName(resolveName) != bot)
		{
			continue;
		}

		candidates.append({
			name = resolveName,
			distSq = (bot.GetOrigin() - pos).LengthSqr()
		});
	}

	if (candidates.len() == 0)
	{
		return fallback;
	}

	candidates.sort(@(a, b) a.distSq <=> b.distSq);
	local targetStr = candidates[0].name;
	for (local i = 1; i < candidates.len(); i++)
	{
		targetStr += "," + candidates[i].name;
	}
	return targetStr;
}

::Left4Bots.Automation.HoldFormation <- class extends ::Left4Bots.Automation.Task
{
	_holdSlots = null;
	_tankSlots = null;
	_arenaCenter = null;
	_botSlotMap = null;
	_botRoamState = null;
	_slotRoamAreas = null;
	_walkingBots = null;
	_botTankGoto = null;
	_ammoReplenishBots = null;
	_tankMode = false;
	_startTime = 0.0;
	_holdTime = 0.0;
	_canPause = true;
	_gunnerBot = null;
	_gunnerGun = null;
	_gunnerStandPos = null;
	_lastMountAttempt = 0.0;
	_gunCooling = false;
	_gunBurstStart = 0.0;
	_gunCooldownUntil = 0.0;
	_minigunTimerActive = false;

	constructor(holdSlots, tankSlots = null, holdTime = 0.0, canPause = true)
	{
		base.constructor("bots", "HoldFormation", null, null, null, holdTime, canPause);

		_holdSlots = [];
		if (holdSlots != null)
		{
			foreach (pos in holdSlots)
			{
				_holdSlots.append(::L4BFormations.SnapToNav(pos));
			}
		}

		_tankSlots = [];
		if (tankSlots != null)
		{
			foreach (pos in tankSlots)
			{
				_tankSlots.append(::L4BFormations.SnapToNav(pos));
			}
		}

		local centerRef = (_tankSlots.len() > 0) ? _tankSlots : _holdSlots;
		if (centerRef.len() > 0)
		{
			local sum = Vector(0, 0, 0);
			foreach (p in centerRef)
			{
				sum = sum + p;
			}
			_arenaCenter = sum * (1.0 / centerRef.len());
		}

		_botSlotMap = {};
		_botRoamState = {};
		_slotRoamAreas = {};
		_walkingBots = {};
		_botTankGoto = {};
		_ammoReplenishBots = {};
		_tankMode = false;
		_startTime = Time();
		_holdTime = holdTime;
		_canPause = canPause;
		_gunnerBot = null;
		_gunnerGun = null;
		_gunnerStandPos = null;
		_lastMountAttempt = 0.0;
		_gunCooling = false;
		_gunBurstStart = 0.0;
		_gunCooldownUntil = 0.0;
		_minigunTimerActive = false;
	}

	function _SetBotWalk(bot, enable)
	{
		if (bot == null || !bot.IsValid())
		{
			return;
		}
		local uid = bot.GetPlayerUserId();
		if (enable)
		{
			::Left4Utils.PlayerForceButton(bot, BUTTON_WALK);
			_walkingBots[uid] <- bot;
		}
		else
		{
			if (uid in _walkingBots)
			{
				::Left4Utils.PlayerUnForceButton(bot, BUTTON_WALK);
				delete _walkingBots[uid];
			}
		}
	}

	function _ClearAllBotWalks()
	{
		foreach (uid, bot in _walkingBots)
		{
			if (bot != null && bot.IsValid())
			{
				::Left4Utils.PlayerUnForceButton(bot, BUTTON_WALK);
			}
		}
		_walkingBots.clear();

		foreach (bot in _l4b.Survivors)
		{
			if (bot != null && bot.IsValid() && IsPlayerABot(bot))
			{
				::Left4Utils.PlayerUnForceButton(bot, BUTTON_WALK);
			}
		}
	}

	function _ResetAllRoamStates()
	{
		_ClearAllBotWalks();
		_botRoamState.clear();
	}

	function _GetValidBots()
	{
		local bots = [];
		foreach (bot in _l4b.Survivors)
		{
			if (bot != null && bot.IsValid() && IsPlayerABot(bot) && !bot.IsDead() && !bot.IsDying())
			{
				bots.append(bot);
			}
		}
		return bots;
	}

	function _CancelAllBotWaits()
	{
		_ClearAllBotWalks();
		foreach (bot in _l4b.Survivors)
		{
			if (bot != null && bot.IsValid() && IsPlayerABot(bot))
			{
				local scope = bot.GetScriptScope();
				if (scope != null && "BotCancelOrders" in scope)
				{
					scope.BotCancelOrders("wait");
					scope.BotCancelOrders("goto");
					if (bot.GetPlayerUserId() in _ammoReplenishBots)
					{
						scope.BotCancelOrders("use");
					}
				}
			}
		}
		_ammoReplenishBots.clear();
		_botRoamState.clear();
		_botTankGoto.clear();
	}

	function _BotNeedsAmmo(bot)
	{
		try
		{
			local pri = ::Left4Utils.GetInventoryItemInSlot(bot, INV_SLOT_PRIMARY);
			if (pri == null || !pri.IsValid())
			{
				return false;
			}
			return ::Left4Utils.GetAmmoPercent(pri) < _l4b.Settings.pickups_wep_ammo_replenish;
		}
		catch (e)
		{
			return false;
		}
	}

	function _IsCalmForAmmo(bot)
	{
		if (_l4b.Tanks.len() > 0)
		{
			return false;
		}
		if (bot.IsIncapacitated() || bot.IsIT() || bot.IsInCombat())
		{
			return false;
		}

		local pos = bot.GetOrigin();
		if (_l4b.HasVisibleSpecialInfectedWithin(bot, pos, 700))
		{
			return false;
		}
		if (_l4b.HasWitchesWithin(pos, 350, 100))
		{
			return false;
		}
		if (Entities.FindByClassnameNearest("infected", pos, 450.0) != null)
		{
			return false;
		}
		return true;
	}

	function _CalcNavPathDistance(botPos, targetPos, startArea, endArea)
	{
		if (startArea == null || endArea == null)
		{
			return -1.0;
		}
		if (startArea == endArea)
		{
			return (botPos - targetPos).Length();
		}

		local path = [];
		try
		{
			if (!::Left4Utils.GetNavAreasFromBuildPath(startArea, endArea, targetPos, 4000.0, 2, false, path))
			{
				return -1.0;
			}
		}
		catch (e)
		{
			return -1.0;
		}

		if (path.len() == 0)
		{
			return -1.0;
		}

		local totalDist = (targetPos - path[0].GetCenter()).Length();
		for (local i = 0; i < path.len() - 1; i++)
		{
			totalDist += (path[i].GetCenter() - path[i + 1].GetCenter()).Length();
		}
		totalDist += (botPos - path[path.len() - 1].GetCenter()).Length();
		return totalDist;
	}

	function _FindNearestAmmoPack(bot)
	{
		local botPos = bot.GetOrigin();
		local startArea = null;
		try
		{
			startArea = NavMesh.GetNearestNavArea(botPos, 220.0, false, true);
		}
		catch (e)
		{
		}

		local bestAmmo = null;
		local bestNavDist = -1.0;
		local fallbackAmmo = null;
		local fallbackDistSq = 0.0;

		local ent = null;
		while ((ent = Entities.FindByClassnameWithin(ent, "weapon_ammo_spawn", botPos, 3000.0)) != null)
		{
			if (!ent.IsValid())
			{
				continue;
			}

			local ammoPos = ent.GetOrigin();
			local distSq = (botPos - ammoPos).LengthSqr();
			if (fallbackAmmo == null || distSq < fallbackDistSq)
			{
				fallbackAmmo = ent;
				fallbackDistSq = distSq;
			}

			if (startArea != null)
			{
				local endArea = null;
				try
				{
					endArea = NavMesh.GetNearestNavArea(ammoPos, 220.0, false, true);
				}
				catch (e)
				{
				}

				local navDist = _CalcNavPathDistance(botPos, ammoPos, startArea, endArea);
				if (navDist >= 0.0 && (bestNavDist < 0.0 || navDist < bestNavDist))
				{
					bestNavDist = navDist;
					bestAmmo = ent;
				}
			}
		}

		return (bestAmmo != null) ? bestAmmo : fallbackAmmo;
	}

	function _IsBotMounted(bot)
	{
		return (bot != null && bot.IsValid() && NetProps.GetPropInt(bot, "m_usingMountedWeapon") > 0);
	}

	function _SetGunnerFire(bot, firing)
	{
		if (bot == null || !bot.IsValid())
		{
			return;
		}
		local scope = bot.GetScriptScope();
		if (scope != null && "AttackButtonForced" in scope)
		{
			scope.AttackButtonForced = firing;
		}
		if (firing)
		{
			::Left4Utils.PlayerForceButton(bot, BUTTON_ATTACK);
		}
		else
		{
			::Left4Utils.PlayerUnForceButton(bot, BUTTON_ATTACK);
		}
	}

	function _StartMinigunTimer()
	{
		if (_minigunTimerActive)
		{
			return;
		}
		_minigunTimerActive = true;
		local task = this;
		::Left4Timers.AddTimer("L4BFormations_Minigun", 0.05, @(params) params.task._UpdateMinigunThink(), { task = task }, true);
	}

	function _StopMinigunTimer()
	{
		if (!_minigunTimerActive)
		{
			return;
		}
		_minigunTimerActive = false;
		::Left4Timers.RemoveTimer("L4BFormations_Minigun");
	}

	function _DismountMinigun()
	{
		_StopMinigunTimer();

		if (_gunnerBot != null && _gunnerBot.IsValid())
		{
			_SetGunnerFire(_gunnerBot, false);
			local scope = _gunnerBot.GetScriptScope();
			if (scope != null)
			{
				if ("BotUnSetAim" in scope)
				{
					scope.BotUnSetAim();
				}
				if ("BotCancelOrders" in scope)
				{
					scope.BotCancelOrders("wait");
					scope.BotCancelOrders("use");
				}
			}
			if (_IsBotMounted(_gunnerBot))
			{
				_l4b.PlayerPressButton(_gunnerBot, BUTTON_USE);
			}
		}

		_gunnerBot = null;
		_gunnerGun = null;
		_gunnerStandPos = null;
		_gunCooling = false;
		_gunBurstStart = 0.0;
		_gunCooldownUntil = 0.0;
	}

	function _GetGunBaseForward(gun)
	{
		local idx = gun.GetEntityIndex();
		if (!(idx in ::L4BFormations._GunBaseForwards))
		{
			::L4BFormations._GunBaseForwards[idx] <- gun.GetAngles().Forward();
		}
		return ::L4BFormations._GunBaseForwards[idx];
	}

	function _IsHumanNearGun(gun, standPos)
	{
		local gunPos = gun.GetOrigin();
		foreach (surv in _l4b.Survivors)
		{
			if (surv == null || !surv.IsValid() || IsPlayerABot(surv) || surv.IsDead() || surv.IsDying())
			{
				continue;
			}
			if (NetProps.GetPropInt(surv, "m_usingMountedWeapon") > 0 && (surv.GetOrigin() - gunPos).LengthSqr() < (95.0 * 95.0))
			{
				return true;
			}
			if (standPos != null && (surv.GetOrigin() - standPos).LengthSqr() < (65.0 * 65.0))
			{
				return true;
			}
		}
		return false;
	}

	function _HasSpecialWithin(pos, radius)
	{
		local radSq = radius * radius;
		local ent = null;
		while ((ent = Entities.FindByClassname(ent, "player")) != null)
		{
			if (!ent.IsValid() || NetProps.GetPropInt(ent, "m_iTeamNum") != 3 || NetProps.GetPropInt(ent, "m_lifeState") != 0)
			{
				continue;
			}
			if (ent.IsGhost())
			{
				continue;
			}
			if ((ent.GetOrigin() - pos).LengthSqr() <= radSq)
			{
				return true;
			}
		}
		return false;
	}

	function _IsSafeForMinigun(bot, gun, standPos)
	{
		if (!::L4BFormations.MinigunEnabled || _tankMode)
		{
			return false;
		}
		if (bot == null || !bot.IsValid() || bot.IsDead() || bot.IsDying() || bot.IsIncapacitated() || bot.IsIT())
		{
			return false;
		}
		if (gun == null || !gun.IsValid())
		{
			return false;
		}
		if (_IsHumanNearGun(gun, standPos))
		{
			return false;
		}

		local botPos = bot.GetOrigin();
		if (Entities.FindByClassnameWithin(null, "infected", botPos, 145.0) != null)
		{
			return false;
		}
		if (_HasSpecialWithin(botPos, 220.0))
		{
			return false;
		}
		return true;
	}

	function _FindFormationMountedGun(activeSlots, slotLimit)
	{
		local bestGun = null;
		local bestStandPos = null;
		local bestDistSq = 650.0 * 650.0;
		local classes = ["prop_minigun", "prop_minigun_l4d1", "prop_mounted_machine_gun"];

		foreach (cls in classes)
		{
			local ent = null;
			while ((ent = Entities.FindByClassname(ent, cls)) != null)
			{
				if (!ent.IsValid())
				{
					continue;
				}
				local baseFwd = _GetGunBaseForward(ent);
				local standPos = ::L4BFormations.SnapToNav(ent.GetOrigin() - (baseFwd * 48.0));
				if (_IsHumanNearGun(ent, standPos))
				{
					continue;
				}

				for (local i = 0; i < slotLimit; i++)
				{
					local dSq = (activeSlots[i] - standPos).LengthSqr();
					if (dSq < bestDistSq)
					{
						bestDistSq = dSq;
						bestGun = ent;
						bestStandPos = standPos;
					}
				}
			}
		}

		if (bestGun == null)
		{
			return null;
		}
		return { gun = bestGun, standPos = bestStandPos };
	}

	function _CheckGunOverheat(gun)
	{
		local now = Time();
		if (NetProps.HasProp(gun, "m_overheated") && NetProps.GetPropInt(gun, "m_overheated") > 0)
		{
			_gunCooling = true;
			_gunCooldownUntil = now + 1.5;
			return true;
		}
		if (NetProps.HasProp(gun, "m_heat"))
		{
			local heat = NetProps.GetPropFloat(gun, "m_heat");
			if (heat >= 0.85)
			{
				_gunCooling = true;
			}
			else if (_gunCooling && heat <= 0.40)
			{
				_gunCooling = false;
			}
			return _gunCooling;
		}

		// Fallback burst cycle if netprops aren't exposed
		if (_gunCooling)
		{
			if (now >= _gunCooldownUntil)
			{
				_gunCooling = false;
				_gunBurstStart = 0.0;
			}
			return _gunCooling;
		}
		if (_gunBurstStart > 0.0 && (now - _gunBurstStart) >= 4.5)
		{
			_gunCooling = true;
			_gunCooldownUntil = now + 1.2;
			return true;
		}
		return false;
	}

	function _HasSurvivorInFiringLine(bot, aimDir, targetDist)
	{
		return ::L4BFormations.HasSurvivorInRay(bot, aimDir, targetDist + 60.0, 52.0);
	}

	function _IssueFormationWait(bot, pos, canPause)
	{
		local scope = bot.GetScriptScope();
		if (scope != null && "BotCancelOrders" in scope)
		{
			scope.BotCancelOrders("wait");
		}
		local prevWaitRadius = _l4b.Settings.move_end_radius_wait;
		_l4b.Settings.move_end_radius_wait = 16;
		try
		{
			_l4b.BotOrderAdd(bot, "wait", null, null, pos, null, 0.0, canPause);
		}
		catch (e)
		{
			_l4b.Settings.move_end_radius_wait = prevWaitRadius;
			throw e;
		}
		_l4b.Settings.move_end_radius_wait = prevWaitRadius;
	}

	function _AreasMutuallyConnected(areaA, areaB, dirFromA)
	{
		local oppDir = (dirFromA + 2) % 4;
		local back = {};
		try
		{
			areaB.GetAdjacentAreas(oppDir, back);
		}
		catch (e)
		{
			return false;
		}
		local idA = areaA.GetID();
		foreach (k, v in back)
		{
			if (v != null && v.IsValid() && v.GetID() == idA)
			{
				return true;
			}
		}
		return false;
	}

	function _AreaHasLadders(area)
	{
		local lads = {};
		try
		{
			::Left4Utils.GetAllLaddersOfArea(area, lads);
		}
		catch (e)
		{
			return false;
		}
		return lads.len() > 0;
	}

	function _GetSafeRoamAreas(slotIdx, anchorPos)
	{
		if (slotIdx in _slotRoamAreas)
		{
			return _slotRoamAreas[slotIdx];
		}

		local result = [];
		local anchorArea = null;
		try
		{
			anchorArea = NavMesh.GetNearestNavArea(anchorPos, 120.0, false, true);
		}
		catch (e)
		{
		}

		if (anchorArea == null || !anchorArea.IsValid())
		{
			_slotRoamAreas[slotIdx] <- result;
			return result;
		}

		local visited = {};
		visited[anchorArea.GetID()] <- true;
		result.append(anchorArea);

		local maxCenterDistSq = (::L4BFormations.RoamRadius + 45.0) * (::L4BFormations.RoamRadius + 45.0);
		local maxZDiff = ::L4BFormations.RoamMaxZDiff;

		// 2-hop BFS over mutually connected, same-elevation, ladder-free NavAreas
		local frontier = [anchorArea];
		for (local depth = 0; depth < 2; depth++)
		{
			local nextFrontier = [];
			foreach (cur in frontier)
			{
				for (local dir = 0; dir < 4; dir++)
				{
					local adjTbl = {};
					try
					{
						cur.GetAdjacentAreas(dir, adjTbl);
					}
					catch (e)
					{
						continue;
					}

					foreach (k, adj in adjTbl)
					{
						if (adj == null || !adj.IsValid())
						{
							continue;
						}
						local adjId = adj.GetID();
						if (adjId in visited)
						{
							continue;
						}
						visited[adjId] <- true;

						try
						{
							if (adj.IsBlocked(TEAM_SURVIVORS, false) || adj.IsDamaging() || adj.IsUnderwater())
							{
								continue;
							}
						}
						catch (e)
						{
						}

						if (!_AreasMutuallyConnected(cur, adj, dir))
						{
							continue;
						}

						local c = adj.GetCenter();
						local dz = c.z - anchorPos.z;
						if (dz < 0.0)
						{
							dz = -dz;
						}
						if (dz > maxZDiff)
						{
							continue;
						}

						local dx = c.x - anchorPos.x;
						local dy = c.y - anchorPos.y;
						if ((dx * dx + dy * dy) > maxCenterDistSq)
						{
							continue;
						}

						if (_AreaHasLadders(adj))
						{
							continue;
						}

						result.append(adj);
						nextFrontier.append(adj);
					}
				}
			}
			frontier = nextFrontier;
			if (frontier.len() == 0)
			{
				break;
			}
		}

		_slotRoamAreas[slotIdx] <- result;
		return result;
	}

	function _IsRoamPosClear(cand, bot, uid, slotIdx, activeSlots, slotLimit)
	{
		local minClearSq = ::L4BFormations.RoamSlotClearance * ::L4BFormations.RoamSlotClearance;
		for (local i = 0; i < slotLimit; i++)
		{
			if (i == slotIdx)
			{
				continue;
			}
			if ((cand - activeSlots[i]).LengthSqr() < minClearSq)
			{
				return false;
			}
		}

		foreach (otherUid, st in _botRoamState)
		{
			if (otherUid == uid || st == null || st.pos == null)
			{
				continue;
			}
			if ((cand - st.pos).LengthSqr() < minClearSq)
			{
				return false;
			}
		}

		local startPos = bot.GetOrigin() + Vector(0, 0, 38);
		local endPos = cand + Vector(0, 0, 38);
		local tr = { start = startPos, end = endPos, ignore = bot, mask = _l4b.Settings.tracemask_others };
		TraceLine(tr);
		return tr.fraction >= 0.85;
	}

	function _PickRoamPoint(bot, uid, slotIdx, anchorPos, activeSlots, slotLimit)
	{
		local botPos = bot.GetOrigin();
		local minStepSq = ::L4BFormations.RoamMinStep * ::L4BFormations.RoamMinStep;
		local maxRadSq = ::L4BFormations.RoamRadius * ::L4BFormations.RoamRadius;
		local maxZDiff = ::L4BFormations.RoamMaxZDiff;

		// Occasionally step back to the exact anchor slot if drifted away from it
		local adx = botPos.x - anchorPos.x;
		local ady = botPos.y - anchorPos.y;
		if ((adx * adx + ady * ady) >= minStepSq && RandomInt(1, 100) <= 25)
		{
			if (_IsRoamPosClear(anchorPos, bot, uid, slotIdx, activeSlots, slotLimit))
			{
				return anchorPos;
			}
		}

		local areas = _GetSafeRoamAreas(slotIdx, anchorPos);
		if (areas.len() == 0)
		{
			return null;
		}

		local inset = 16.0;
		for (local attempt = 0; attempt < 16; attempt++)
		{
			local area = areas[RandomInt(0, areas.len() - 1)];
			if (area == null || !area.IsValid())
			{
				continue;
			}

			local c = area.GetCenter();
			local hx = (area.GetSizeX() * 0.5) - inset;
			local hy = (area.GetSizeY() * 0.5) - inset;
			if (hx < 0.0)
			{
				hx = 0.0;
			}
			if (hy < 0.0)
			{
				hy = 0.0;
			}

			local rx = c.x + ((hx > 0.0) ? RandomFloat(-hx, hx) : 0.0);
			local ry = c.y + ((hy > 0.0) ? RandomFloat(-hy, hy) : 0.0);

			local dAnchX = rx - anchorPos.x;
			local dAnchY = ry - anchorPos.y;
			if ((dAnchX * dAnchX + dAnchY * dAnchY) > maxRadSq)
			{
				continue;
			}

			local dBotX = rx - botPos.x;
			local dBotY = ry - botPos.y;
			if ((dBotX * dBotX + dBotY * dBotY) < minStepSq)
			{
				continue;
			}

			local rz = c.z;
			try
			{
				rz = area.GetZ(Vector(rx, ry, c.z));
			}
			catch (e)
			{
			}

			local dz = rz - anchorPos.z;
			if (dz < 0.0)
			{
				dz = -dz;
			}
			if (dz > maxZDiff)
			{
				continue;
			}

			local cand = Vector(rx, ry, rz + 4.0);
			if (_IsRoamPosClear(cand, bot, uid, slotIdx, activeSlots, slotLimit))
			{
				return cand;
			}
		}

		if ((adx * adx + ady * ady) >= minStepSq && _IsRoamPosClear(anchorPos, bot, uid, slotIdx, activeSlots, slotLimit))
		{
			return anchorPos;
		}
		return null;
	}

	function _IsUnderRoamCombatPressure(bot)
	{
		if (bot.IsInCombat())
		{
			return true;
		}
		local pos = bot.GetOrigin();
		if (Entities.FindByClassnameNearest("infected", pos, 350.0) != null)
		{
			return true;
		}
		if (_l4b.HasVisibleSpecialInfectedWithin(bot, pos, 500))
		{
			return true;
		}
		return false;
	}

	function _UpdateBotRoamTarget(bot, uid, slotIdx, anchorPos, activeSlots, slotLimit)
	{
		local now = Time();
		if (!(uid in _botRoamState))
		{
			_botRoamState[uid] <- {
				pos = anchorPos,
				nextMoveTime = 0.0,
				moveStartTime = now,
				walking = false,
				atAnchorOnce = false
			};
		}

		local st = _botRoamState[uid];
		local botPos = bot.GetOrigin();
		local scope = bot.GetScriptScope();
		local isWaiting = (scope != null && ("Waiting" in scope) && scope.Waiting);
		local isPaused = (scope != null && ("Paused" in scope) && scope.Paused != 0);
		local onLadder = (NetProps.GetPropInt(bot, "movetype") == 9);
		local cantRoam = (bot.IsIncapacitated() || bot.IsIT() || isPaused || onLadder);

		// Never force walk while paused, climbing a ladder, incapped, or returning from far away
		local distToAnchorSq = (botPos - anchorPos).LengthSqr();
		if (!::L4BFormations.RoamEnabled || cantRoam)
		{
			_SetBotWalk(bot, false);
			st.walking = false;
			if (!::L4BFormations.RoamEnabled)
			{
				st.pos = anchorPos;
				st.nextMoveTime = 0.0;
			}
			return st.pos;
		}

		if (distToAnchorSq > (105.0 * 105.0))
		{
			_SetBotWalk(bot, false);
			st.walking = false;
			st.pos = anchorPos;
			st.moveStartTime = now;
			st.nextMoveTime = 0.0;
			return st.pos;
		}

		local arrived = (isWaiting || (botPos - st.pos).LengthSqr() <= (24.0 * 24.0));
		if (!st.atAnchorOnce)
		{
			_SetBotWalk(bot, false);
			st.walking = false;
			if (arrived)
			{
				st.atAnchorOnce = true;
				st.nextMoveTime = now + RandomFloat(1.5, 5.0);
			}
			return st.pos;
		}

		if (arrived)
		{
			if (st.walking)
			{
				_SetBotWalk(bot, false);
				st.walking = false;
			}
			if (st.nextMoveTime <= 0.0)
			{
				st.nextMoveTime = now + RandomFloat(::L4BFormations.RoamDwellMin, ::L4BFormations.RoamDwellMax);
			}
			else if (now >= st.nextMoveTime)
			{
				local nextPos = _PickRoamPoint(bot, uid, slotIdx, anchorPos, activeSlots, slotLimit);
				if (nextPos != null)
				{
					local walkChance = _IsUnderRoamCombatPressure(bot) ? ::L4BFormations.RoamWalkChanceCombat : ::L4BFormations.RoamWalkChanceCalm;
					local shouldWalk = (RandomInt(1, 100) <= walkChance);
					st.pos = nextPos;
					st.walking = shouldWalk;
					st.moveStartTime = now;
					st.nextMoveTime = 0.0;
					_SetBotWalk(bot, shouldWalk);
				}
				else
				{
					st.nextMoveTime = now + RandomFloat(::L4BFormations.RoamDwellMin, ::L4BFormations.RoamDwellMax);
				}
			}
		}
		else
		{
			// Drop walk if a close threat appears mid-step or if move timed out
			if (st.walking && Entities.FindByClassnameNearest("infected", botPos, 160.0) != null)
			{
				_SetBotWalk(bot, false);
				st.walking = false;
			}
			else if ((now - st.moveStartTime) >= ::L4BFormations.RoamMoveTimeout)
			{
				_SetBotWalk(bot, false);
				st.walking = false;
				st.pos = anchorPos;
				st.moveStartTime = now;
				st.nextMoveTime = now + RandomFloat(::L4BFormations.RoamDwellMin, ::L4BFormations.RoamDwellMax);
			}
		}

		return st.pos;
	}

	function _HasActiveTank()
	{
		if (!("Tanks" in _l4b) || _l4b.Tanks.len() == 0)
		{
			return false;
		}
		foreach (tank in _l4b.Tanks)
		{
			if (tank != null && tank.IsValid() && NetProps.GetPropInt(tank, "m_lifeState") == 0 && !tank.IsDead() && !tank.IsDying() && !tank.IsIncapacitated())
			{
				return true;
			}
		}
		return false;
	}

	function _GetActiveTanks()
	{
		local active = [];
		if (!("Tanks" in _l4b))
		{
			return active;
		}
		foreach (tank in _l4b.Tanks)
		{
			if (tank != null && tank.IsValid() && NetProps.GetPropInt(tank, "m_lifeState") == 0 && !tank.IsDead() && !tank.IsDying() && !tank.IsIncapacitated())
			{
				active.append(tank);
			}
		}
		return active;
	}

	function _IsTankEngaged(tank, survivors)
	{
		if (NetProps.HasProp(tank, "m_lookatPlayer") && NetProps.GetPropInt(tank, "m_lookatPlayer") >= 0)
		{
			return true;
		}
		local tankOrg = tank.GetOrigin();
		local tankAim = tank.GetCenter();
		local mask = _l4b.Settings.tracemask_others;
		foreach (surv in survivors)
		{
			local dSq = (surv.GetOrigin() - tankOrg).LengthSqr();
			if (dSq <= (950.0 * 950.0))
			{
				return true;
			}
			if (dSq <= (1400.0 * 1400.0) && ::L4BFormations.HasClearTankTrace(surv.EyePosition(), tankAim, surv, tank, mask))
			{
				return true;
			}
		}
		return false;
	}

	function _PickTankSupportPos(botPos, tank)
	{
		local tankOrg = tank.GetOrigin();
		local tankAim = tank.GetCenter();
		local mask = _l4b.Settings.tracemask_others;
		local bestPos = null;
		local bestScore = 1e9;

		foreach (slot in _tankSlots)
		{
			local tankDist = (slot - tankOrg).Length();
			if (tankDist < 420.0 || tankDist > 780.0)
			{
				continue;
			}
			local hasLos = ::L4BFormations.HasClearTankTrace(slot + Vector(0, 0, 48), tankAim, null, tank, mask);
			local score = (botPos - slot).Length() + (hasLos ? 0.0 : 500.0);
			if (score < bestScore)
			{
				bestScore = score;
				bestPos = slot;
			}
		}

		if (bestPos != null)
		{
			return bestPos;
		}
		return ::L4BFormations.SnapToNav(tankOrg);
	}

	function _PickKiteTetherPos(botPos, tankOrg)
	{
		local toTank = tankOrg - botPos;
		local toTankLen = toTank.Length();
		local tankDir = (toTankLen > 1.0) ? (toTank * (1.0 / toTankLen)) : Vector(0, 0, 0);

		local bestPos = null;
		local bestScore = 1e9;
		foreach (slot in _tankSlots)
		{
			local tankDist = (slot - tankOrg).Length();
			if (tankDist < 480.0)
			{
				continue;
			}
			local toSlot = slot - botPos;
			local toSlotLen = toSlot.Length();
			if (toSlotLen > 1.0 && toTankLen > 1.0)
			{
				local cosAng = (toSlot * (1.0 / toSlotLen)).Dot(tankDir);
				if (cosAng > 0.65 && toTankLen < toSlotLen)
				{
					continue;
				}
			}
			local score = (slot - _arenaCenter).Length() + (toSlotLen * 0.35);
			if (score < bestScore)
			{
				bestScore = score;
				bestPos = slot;
			}
		}

		if (bestPos != null)
		{
			return bestPos;
		}
		return null;
	}

	function _CancelTankGoto(bot, uid)
	{
		local scope = bot.GetScriptScope();
		if (scope != null && "BotCancelOrders" in scope)
		{
			scope.BotCancelOrders("goto");
		}
		if (uid in _botTankGoto)
		{
			delete _botTankGoto[uid];
		}
	}

	function _IssueTankGoto(bot, uid, targetPos)
	{
		local now = Time();
		if (uid in _botTankGoto)
		{
			local prev = _botTankGoto[uid];
			if ((prev.pos - targetPos).LengthSqr() <= (110.0 * 110.0) && (now - prev.time) < 2.0 && _l4b.BotHasOrder(bot, "goto"))
			{
				return;
			}
		}

		local scope = bot.GetScriptScope();
		if (scope != null && "BotCancelOrders" in scope)
		{
			scope.BotCancelOrders("goto");
		}
		_l4b.BotOrderAdd(bot, "goto", null, null, targetPos, null, 0.0, false);
		_botTankGoto[uid] <- { pos = targetPos, time = now };
	}

	function _UpdateTankCombat(bots)
	{
		if (!::L4BFormations.TankSupportEnabled)
		{
			return;
		}

		local tanks = _GetActiveTanks();
		if (tanks.len() == 0)
		{
			return;
		}

		local standingSurvs = [];
		foreach (surv in _l4b.Survivors)
		{
			if (surv != null && surv.IsValid() && !surv.IsDead() && !surv.IsDying() && !surv.IsIncapacitated())
			{
				standingSurvs.append(surv);
			}
		}

		local engagedTanks = [];
		foreach (tank in tanks)
		{
			if (_IsTankEngaged(tank, standingSurvs))
			{
				engagedTanks.append(tank);
			}
		}

		if (engagedTanks.len() == 0)
		{
			foreach (bot in bots)
			{
				_CancelTankGoto(bot, bot.GetPlayerUserId());
			}
			return;
		}

		local mask = _l4b.Settings.tracemask_others;
		local engageMax = ::L4BFormations.TankEngageMaxDist;
		local losMinDist = ::L4BFormations.TankLosEngageDist;
		local tetherDist = ::L4BFormations.TankKiteTetherDist;
		local teamMaxDist = ::L4BFormations.TankKiteTeamMaxDist;

		foreach (bot in bots)
		{
			local uid = bot.GetPlayerUserId();
			if (bot.IsIncapacitated() || bot.IsIT())
			{
				_CancelTankGoto(bot, uid);
				continue;
			}

			local aw = bot.GetActiveWeapon();
			local isHealing = (aw != null && aw.IsValid() && aw.GetClassname() == "weapon_first_aid_kit");
			local isReviving = (NetProps.HasProp(bot, "m_reviveTarget") && NetProps.GetPropEntity(bot, "m_reviveTarget") != null);
			local scope = bot.GetScriptScope();
			local busyHighMove = (scope != null && ("MoveType" in scope) && ("AI_MOVE_TYPE" in getroottable()) && scope.MoveType > AI_MOVE_TYPE.Order);
			if (isHealing || isReviving || busyHighMove)
			{
				continue;
			}

			local botPos = bot.GetOrigin();
			local nearestTank = null;
			local nearestDist = 1e9;
			foreach (tank in engagedTanks)
			{
				local d = (botPos - tank.GetOrigin()).Length();
				if (d < nearestDist)
				{
					nearestDist = d;
					nearestTank = tank;
				}
			}

			if (nearestTank == null)
			{
				continue;
			}

			local hasLos = ::L4BFormations.HasClearTankTrace(bot.EyePosition(), nearestTank.GetCenter(), bot, nearestTank, mask);
			local nearestMateDist = 1e9;
			foreach (surv in standingSurvs)
			{
				if (surv == bot)
				{
					continue;
				}
				local md = (botPos - surv.GetOrigin()).Length();
				if (md < nearestMateDist)
				{
					nearestMateDist = md;
				}
			}

			if (nearestDist > engageMax || (!hasLos && nearestDist > losMinDist))
			{
				local supportPos = _PickTankSupportPos(botPos, nearestTank);
				_IssueTankGoto(bot, uid, supportPos);
			}
			else if (nearestDist >= 675.0 && _arenaCenter != null && (botPos - _arenaCenter).Length() > tetherDist && nearestMateDist > teamMaxDist)
			{
				local tetherPos = _PickKiteTetherPos(botPos, nearestTank.GetOrigin());
				if (tetherPos != null)
				{
					_IssueTankGoto(bot, uid, tetherPos);
				}
				else
				{
					_CancelTankGoto(bot, uid);
				}
			}
			else
			{
				_CancelTankGoto(bot, uid);
			}
		}
	}

	function _SteerGunnerAim(bot, aimPos)
	{
		local scope = bot.GetScriptScope();
		if (scope != null && "BotSetAim" in scope && "AI_AIM_TYPE" in getroottable())
		{
			scope.BotSetAim(AI_AIM_TYPE.Order, aimPos, 0.25);
		}
		else
		{
			::Left4Utils.BotLookAt(bot, aimPos);
		}
	}

	function _IsCandidateInGunCone(bot, ent, eyePos, gunFwd, maxDist)
	{
		local hitPos = _l4b.GetHitPos(ent, false);
		local delta = hitPos - eyePos;
		local dist = delta.Length();
		if (dist < 110.0 || dist > maxDist)
		{
			return null;
		}
		local dir = delta * (1.0 / dist);
		if (gunFwd.Dot(dir) < 0.50 || dir.z < -0.65 || dir.z > 0.65)
		{
			return null;
		}
		if (!::Left4Utils.CanTraceToEntPos(bot, ent, hitPos, _l4b.Settings.tracemask_others))
		{
			return null;
		}
		return { pos = hitPos, dist = dist };
	}

	function _FindMinigunTarget(bot, gun)
	{
		local eyePos = bot.EyePosition();
		local gunFwd = _GetGunBaseForward(gun);
		local bestPos = null;
		local bestScore = 1000000.0;

		// Priority 1: Visible Special Infected in firing cone
		local si = null;
		while ((si = Entities.FindByClassname(si, "player")) != null)
		{
			if (!si.IsValid() || NetProps.GetPropInt(si, "m_iTeamNum") != 3 || NetProps.GetPropInt(si, "m_lifeState") != 0 || si.IsGhost())
			{
				continue;
			}
			local match = _IsCandidateInGunCone(bot, si, eyePos, gunFwd, 2000.0);
			if (match != null && match.dist < bestScore)
			{
				bestScore = match.dist;
				bestPos = match.pos;
			}
		}

		if (bestPos != null)
		{
			return bestPos;
		}

		// Priority 2: Visible common infected in firing cone
		local ci = null;
		while ((ci = Entities.FindByClassnameWithin(ci, "infected", gun.GetOrigin(), 1800.0)) != null)
		{
			if (!ci.IsValid() || NetProps.GetPropInt(ci, "m_lifeState") != 0)
			{
				continue;
			}
			local match = _IsCandidateInGunCone(bot, ci, eyePos, gunFwd, 1800.0);
			if (match != null && match.dist < bestScore)
			{
				bestScore = match.dist;
				bestPos = match.pos;
			}
		}

		return bestPos;
	}

	function _UpdateMinigunThink()
	{
		if (!_started || !::L4BFormations.MinigunEnabled)
		{
			_DismountMinigun();
			return;
		}

		local bot = _gunnerBot;
		local gun = _gunnerGun;
		if (bot == null || !bot.IsValid() || gun == null || !gun.IsValid())
		{
			_DismountMinigun();
			return;
		}

		if (!_IsBotMounted(bot))
		{
			_SetGunnerFire(bot, false);
			local scope = bot.GetScriptScope();
			if (scope != null && "BotUnSetAim" in scope)
			{
				scope.BotUnSetAim();
			}
			_StopMinigunTimer();
			return;
		}

		if (!_IsSafeForMinigun(bot, gun, _gunnerStandPos))
		{
			_DismountMinigun();
			return;
		}

		local targetPos = _FindMinigunTarget(bot, gun);
		if (_CheckGunOverheat(gun) || targetPos == null)
		{
			_gunBurstStart = 0.0;
			_SetGunnerFire(bot, false);
			_SteerGunnerAim(bot, (targetPos != null) ? targetPos : (gun.GetOrigin() + (_GetGunBaseForward(gun) * 400.0)));
			return;
		}

		local aimDelta = targetPos - bot.EyePosition();
		local targetDist = aimDelta.Length();
		if (targetDist <= 1.0)
		{
			_SetGunnerFire(bot, false);
			return;
		}

		local aimDir = aimDelta * (1.0 / targetDist);
		_SteerGunnerAim(bot, targetPos);

		if (_HasSurvivorInFiringLine(bot, aimDir, targetDist))
		{
			_gunBurstStart = 0.0;
			_SetGunnerFire(bot, false);
			return;
		}

		if (_gunBurstStart == 0.0)
		{
			_gunBurstStart = Time();
		}
		_SetGunnerFire(bot, true);
	}

	function Think()
	{
		if (!_started)
		{
			return;
		}

		if (_holdTime > 0.0 && (Time() - _startTime) >= _holdTime)
		{
			_CancelAllBotWaits();
			_l4b.Automation.DeleteTasks(_target, _order, _destEnt, _destPos, _destLookAtPos);
			return;
		}

		local bots = _GetValidBots();
		local hasTank = _HasActiveTank();
		if (hasTank != _tankMode)
		{
			_tankMode = hasTank;
			_botSlotMap.clear();
			_DismountMinigun();
			_CancelAllBotWaits();
		}

		if (_tankMode)
		{
			_UpdateTankCombat(bots);
			return;
		}

		local activeSlots = _holdSlots;
		if (activeSlots.len() == 0)
		{
			return;
		}

		local slotLimit = ::L4BFormations.GetActiveSlotLimit(activeSlots.len());
		if (slotLimit <= 0)
		{
			return;
		}

		local aliveById = {};
		foreach (bot in bots)
		{
			aliveById[bot.GetPlayerUserId()] <- bot;
		}

		// Prune dead, invalid, or out-of-range bot assignments
		local toRemove = [];
		local usedSlots = {};
		foreach (uid, slotIdx in _botSlotMap)
		{
			if (!(uid in aliveById) || slotIdx < 0 || slotIdx >= slotLimit)
			{
				toRemove.append(uid);
			}
			else
			{
				usedSlots[slotIdx] <- true;
			}
		}
		foreach (uid in toRemove)
		{
			delete _botSlotMap[uid];
			if (uid in _botRoamState)
			{
				delete _botRoamState[uid];
			}
			if (uid in _walkingBots)
			{
				local oldBot = _walkingBots[uid];
				if (oldBot != null && oldBot.IsValid())
				{
					::Left4Utils.PlayerUnForceButton(oldBot, BUTTON_WALK);
				}
				delete _walkingBots[uid];
			}
		}

		// Assign newly joined/revived bots to the nearest unoccupied active slot
		foreach (bot in bots)
		{
			local uid = bot.GetPlayerUserId();
			if (!(uid in _botSlotMap))
			{
				local botPos = bot.GetOrigin();
				local bestIdx = -1;
				local bestDistSq = 0.0;

				for (local i = 0; i < slotLimit; i++)
				{
					if (i in usedSlots)
					{
						continue;
					}

					local distSq = (botPos - activeSlots[i]).LengthSqr();
					if (bestIdx == -1 || distSq < bestDistSq)
					{
						bestIdx = i;
						bestDistSq = distSq;
					}
				}

				if (bestIdx != -1)
				{
					_botSlotMap[uid] <- bestIdx;
					usedSlots[bestIdx] <- true;
				}
			}
		}

		// Manage optional mounted gun / minigun gunner during holdout
		if (::L4BFormations.MinigunEnabled)
		{
			local foundGun = _FindFormationMountedGun(activeSlots, slotLimit);
			if (foundGun != null)
			{
				_gunnerGun = foundGun.gun;
				_gunnerStandPos = foundGun.standPos;

				if (_gunnerBot != null && (!(_gunnerBot.GetPlayerUserId() in aliveById) || (_gunnerBot.GetPlayerUserId() in _ammoReplenishBots) || !_IsSafeForMinigun(_gunnerBot, _gunnerGun, _gunnerStandPos)))
				{
					_DismountMinigun();
					_gunnerGun = foundGun.gun;
					_gunnerStandPos = foundGun.standPos;
				}

				if (_gunnerBot == null)
				{
					local bestGunner = null;
					local bestDistSq = 0.0;
					foreach (bot in bots)
					{
						local uid = bot.GetPlayerUserId();
						if ((uid in _ammoReplenishBots) || !_IsSafeForMinigun(bot, _gunnerGun, _gunnerStandPos))
						{
							continue;
						}
						local dSq = (bot.GetOrigin() - _gunnerStandPos).LengthSqr();
						if (bestGunner == null || dSq < bestDistSq)
						{
							bestGunner = bot;
							bestDistSq = dSq;
						}
					}
					_gunnerBot = bestGunner;
				}
			}
			else
			{
				_DismountMinigun();
			}
		}
		else
		{
			_DismountMinigun();
		}

		// Issue ammo replenish during calm windows, otherwise hold formation slot (or man minigun)
		foreach (bot in bots)
		{
			local uid = bot.GetPlayerUserId();
			if (!(uid in _botSlotMap))
			{
				continue;
			}

			if (_gunnerBot != null && bot == _gunnerBot && _gunnerGun != null && _gunnerGun.IsValid())
			{
				_SetBotWalk(bot, false);
				if (uid in _botRoamState)
				{
					delete _botRoamState[uid];
				}
				if (_IsBotMounted(bot))
				{
					_StartMinigunTimer();
					continue;
				}

				if ((bot.GetOrigin() - _gunnerStandPos).Length() <= 60.0)
				{
					if ((Time() - _lastMountAttempt) >= 1.0)
					{
						_lastMountAttempt = Time();
						bot.GetScriptScope().BotCancelOrders("wait");
						::Left4Utils.BotLookAt(bot, _gunnerGun.GetCenter());
						_l4b.PlayerPressButton(bot, BUTTON_USE, 0.0, _gunnerGun.GetCenter(), 0, 0, false);
					}
				}
				else if (!_l4b.BotHasOrder(bot, "wait", null, _gunnerStandPos))
				{
					_IssueFormationWait(bot, _gunnerStandPos, false);
				}
				continue;
			}

			if (uid in _ammoReplenishBots)
			{
				_SetBotWalk(bot, false);
				if (!_IsCalmForAmmo(bot) || !_BotNeedsAmmo(bot) || !_l4b.BotHasOrder(bot, "use"))
				{
					local scope = bot.GetScriptScope();
					if (scope != null && "BotCancelOrders" in scope)
					{
						scope.BotCancelOrders("use");
					}
					delete _ammoReplenishBots[uid];
				}
				else
				{
					continue;
				}
			}
			else if (_IsCalmForAmmo(bot) && _BotNeedsAmmo(bot))
			{
				local ammo = _FindNearestAmmoPack(bot);
				if (ammo != null && ammo.IsValid())
				{
					_SetBotWalk(bot, false);
					if (uid in _botRoamState)
					{
						delete _botRoamState[uid];
					}
					bot.GetScriptScope().BotCancelOrders("wait");
					_l4b.BotOrderAdd(bot, "use", null, ammo, ammo.GetOrigin(), null, 0.0, true);
					_ammoReplenishBots[uid] <- true;
					continue;
				}
			}

			local slotIdx = _botSlotMap[uid];
			local anchorPos = activeSlots[slotIdx];
			local targetPos = _UpdateBotRoamTarget(bot, uid, slotIdx, anchorPos, activeSlots, slotLimit);
			if (!_l4b.BotHasOrder(bot, "wait", null, targetPos))
			{
				_IssueFormationWait(bot, targetPos, _canPause);
				if ((uid in _botRoamState) && _botRoamState[uid].walking)
				{
					_SetBotWalk(bot, true);
				}
			}
		}
	}

	function Stop()
	{
		_DismountMinigun();
		if (::L4BFormations._ActiveTask == this)
		{
			::L4BFormations._ActiveTask = null;
		}
		_CancelAllBotWaits();
		_botSlotMap.clear();
		try
		{
			base.Stop();
		}
		catch (e)
		{
		}
	}
};

::Left4Bots.Automation.DoHoldFormation <- function(presetKey, holdTime = 0.0, canPause = true)
{
	if (!(presetKey in ::L4BFormations.Presets))
	{
		printl("[L4BFormations] Unknown preset key: " + presetKey);
		return;
	}

	local preset = ::L4BFormations.Presets[presetKey];
	local tankSlots = ("tank" in preset) ? preset.tank : null;

	::L4BFormations.CurrentPreset = presetKey;
	::Left4Bots.Automation.ResetTasks();
	local task = ::Left4Bots.Automation.HoldFormation(preset.hold, tankSlots, holdTime, canPause);
	::L4BFormations._ActiveTask = task;
	return ::Left4Bots.Automation.AddCustomTask(task);
}

::L4BFormations._GetMapPresetKey <- function()
{
	if (::L4BFormations.CurrentPreset != null && (::L4BFormations.CurrentPreset in ::L4BFormations.Presets))
	{
		return ::L4BFormations.CurrentPreset;
	}

	local mapName = Director.GetMapName();
	if (mapName in ::L4BFormations.MapPresetResolvers)
	{
		local resolved = ::L4BFormations.MapPresetResolvers[mapName]();
		if (resolved != null && (resolved in ::L4BFormations.Presets))
		{
			return resolved;
		}
	}

	if (mapName in ::L4BFormations.Presets)
	{
		return mapName;
	}
	return null;
}

::L4BFormations._DrawFormationSlots <- function(slots, isTank = false)
{
	local duration = 20.0;
	local mins = Vector(-12, -12, 0);
	local maxs = Vector(12, 12, 24);

	for (local i = 0; i < slots.len(); i++)
	{
		local snapped = ::L4BFormations.SnapToNav(slots[i]);
		local r = 0;
		local g = 255;
		local b = 0;
		local label = "Slot " + i;

		if (isTank)
		{
			r = 255;
			g = 80;
			b = 80;
			label = "Tank " + i;
		}
		else if (i >= 4)
		{
			// 8-player-only slots in amber
			r = 255;
			g = 175;
			b = 0;
			label = "Slot " + i + " (8p)";
		}

		DebugDrawBox(snapped, mins, maxs, r, g, b, 120, duration);
		DebugDrawText(snapped + Vector(0, 0, 32), label, false, duration);
	}
}

::L4BFormations._GetScavengePourPos <- function()
{
	if ("scavengePourPos" in ::Left4Bots.Automation && ::Left4Bots.Automation.scavengePourPos != null)
	{
		return ::Left4Bots.Automation.scavengePourPos;
	}
	if (Director.GetMapName() == "c14m2_lighthouse")
	{
		return Vector(-3855.748535, 4038.760742, 704.031250);
	}
	local useTarget = Entities.FindByClassname(null, "point_prop_use_target");
	if (useTarget != null && useTarget.IsValid())
	{
		return ::L4BFormations.SnapToNav(useTarget.GetOrigin());
	}
	return null;
}

::L4BFormations._TriggerReform <- function(prefixMsg)
{
	local key = ::L4BFormations._GetMapPresetKey();
	if (key == null)
	{
		Say(null, "[L4BFormations] No preset found for this map.", false);
		return true;
	}
	::Left4Bots.Automation.DoHoldFormation(key);
	::Left4Bots.Automation.StartTasks(true);
	Say(null, "[L4BFormations] " + prefixMsg + " '" + key + "'.", false);
	return true;
}

::L4BFormations._PrintChatHelp <- function()
{
	local lines = [
		"[L4BFormations] Commands: !help | !form (!form_debug) - draw slots | !pos (!form_pos) - print Nav pos",
		"[L4BFormations] Flow: !reform - re-enter formation | !forceform - force holdout | !scavenge - resume gascans | !tankform - Tank AI info",
		"[L4BFormations] Toggles: !minigun [on|off] - mounted gun use | !roam [on|off] - local walk/run roaming"
	];
	foreach (line in lines)
	{
		Say(null, line, false);
		printl(line);
	}
}

::L4BFormations._DispatchChatCommand <- function(player, rawText)
{
	if (player == null || !player.IsValid() || rawText == null)
	{
		return false;
	}

	local text = strip(rawText).tolower();

	if (text == "!help" || text == "!form_help")
	{
		::L4BFormations._PrintChatHelp();
		return true;
	}
	else if (text == "!form" || text == "!form_debug")
	{
		local key = ::L4BFormations._GetMapPresetKey();
		if (key == null)
		{
			Say(null, "[L4BFormations] No preset found for this map.", false);
			return true;
		}
		::L4BFormations._DrawFormationSlots(::L4BFormations.Presets[key].hold, false);
		Say(null, "[L4BFormations] Drew holdout slots for '" + key + "' (20s).", false);
		return true;
	}
	else if (text == "!tankform")
	{
		Say(null, "[L4BFormations] Tanks use vanilla Left 4 Bots 2 AI (free kiting/retreat); holdout resumes when Tanks die.", false);
		return true;
	}
	else if (text == "!pos" || text == "!form_pos")
	{
		local snapped = ::L4BFormations.SnapToNav(player.GetOrigin());
		local vecStr = format("Vector(%.2f, %.2f, %.2f),", snapped.x, snapped.y, snapped.z);
		Say(null, "[L4BFormations] " + vecStr, false);
		printl("[L4BFormations] " + vecStr);
		return true;
	}
	else if (text == "!reform")
	{
		if (("scavengeActive" in ::Left4Bots.Automation && ::Left4Bots.Automation.scavengeActive) || ::Left4Bots.Automation.TaskExists("bots", "Scavenge"))
		{
			local pourPos = ::L4BFormations._GetScavengePourPos();
			if (pourPos != null)
			{
				::Left4Bots.Automation.DoScavenge(pourPos);
				::Left4Bots.Automation.StartTasks(true);
			}
			Say(null, "[L4BFormations] Scavenge phase is active; keeping bots on gascans (use !forceform to override).", false);
			return true;
		}
		return ::L4BFormations._TriggerReform("Re-entering formation");
	}
	else if (text == "!forceform")
	{
		return ::L4BFormations._TriggerReform("Forced formation");
	}
	else if (text == "!scavenge")
	{
		local pourPos = ::L4BFormations._GetScavengePourPos();
		if (pourPos != null)
		{
			if ("scavengeActive" in ::Left4Bots.Automation)
			{
				::Left4Bots.Automation.scavengeActive = true;
			}
			else
			{
				::Left4Bots.Automation.scavengeActive <- true;
			}
			::Left4Bots.Automation.DoScavenge(pourPos);
			::Left4Bots.Automation.StartTasks(true);
			Say(null, "[L4BFormations] Resumed gascan scavenge.", false);
		}
		else
		{
			Say(null, "[L4BFormations] No scavenge pour target defined for this map.", false);
		}
		return true;
	}
	else if (text == "!minigun" || text == "!minigun on" || text == "!minigun off")
	{
		if (text == "!minigun on")
		{
			::L4BFormations.MinigunEnabled = true;
		}
		else if (text == "!minigun off")
		{
			::L4BFormations.MinigunEnabled = false;
		}
		else
		{
			::L4BFormations.MinigunEnabled = !::L4BFormations.MinigunEnabled;
		}

		if (!::L4BFormations.MinigunEnabled && ::L4BFormations._ActiveTask != null)
		{
			::L4BFormations._ActiveTask._DismountMinigun();
		}

		local stateStr = ::L4BFormations.MinigunEnabled ? "ENABLED" : "DISABLED";
		Say(null, "[L4BFormations] Bot minigun/turret use " + stateStr + ".", false);
		return true;
	}
	else if (text == "!roam" || text == "!roam on" || text == "!roam off")
	{
		if (text == "!roam on")
		{
			::L4BFormations.RoamEnabled = true;
		}
		else if (text == "!roam off")
		{
			::L4BFormations.RoamEnabled = false;
		}
		else
		{
			::L4BFormations.RoamEnabled = !::L4BFormations.RoamEnabled;
		}

		if (!::L4BFormations.RoamEnabled && ::L4BFormations._ActiveTask != null)
		{
			::L4BFormations._ActiveTask._ResetAllRoamStates();
		}

		local stateStr = ::L4BFormations.RoamEnabled ? "ENABLED" : "DISABLED";
		Say(null, "[L4BFormations] Holdout local roaming " + stateStr + ".", false);
		return true;
	}

	return false;
}

::L4BFormations._OnInterceptChat <- function(msg, speaker)
{
	if (speaker == null || !speaker.IsValid() || msg == null)
	{
		return true;
	}

	local text = msg;
	local name = speaker.GetPlayerName() + ": ";
	local idx = msg.find(name);
	if (idx != null)
	{
		text = msg.slice(idx + name.len());
	}
	else
	{
		local colon = msg.find(": ");
		if (colon != null)
		{
			text = msg.slice(colon + 2);
		}
	}

	::L4BFormations._DispatchChatCommand(speaker, text);
	return true;
}

::L4BFormations._HandlePlayerSay <- function(params)
{
	if (!("text" in params) || !("userid" in params))
	{
		return;
	}

	local player = g_MapScript.GetPlayerFromUserID(params.userid);
	::L4BFormations._DispatchChatCommand(player, params.text);
}

if (!("EventsRegistered" in ::L4BFormations))
{
	::L4BFormations.EventsRegistered <- true;
	if ("HooksHub" in getroottable() && "SetInterceptChat" in ::HooksHub)
	{
		::HooksHub.SetInterceptChat("L4BFormations", ::L4BFormations._OnInterceptChat);
		Msg("[L4BFormations] Registered HooksHub.SetInterceptChat\n");
	}
	else if ("Left4Bots" in getroottable() && "Events" in ::Left4Bots && "OnGameEvent_player_say" in ::Left4Bots.Events)
	{
		::L4BFormations._OrigOnPlayerSay <- ::Left4Bots.Events.OnGameEvent_player_say;
		::Left4Bots.Events.OnGameEvent_player_say = function(params)
		{
			::L4BFormations._HandlePlayerSay(params);
			if (::L4BFormations._OrigOnPlayerSay != null)
			{
				::L4BFormations._OrigOnPlayerSay(params);
			}
		};
		Msg("[L4BFormations] Wrapped Left4Bots.Events.OnGameEvent_player_say\n");
	}
}

::L4BFormations._IsSafeTankThrow <- function(bot, tank, throwClass)
{
	if (bot == null || !bot.IsValid() || bot.IsDead() || bot.IsDying() || bot.IsIncapacitated() || bot.IsIT())
	{
		return false;
	}
	if (NetProps.GetPropInt(bot, "m_usingMountedWeapon") > 0)
	{
		return false;
	}
	if (tank == null || (typeof tank) != "instance" || !tank.IsValid() || tank.IsDead() || tank.IsDying() || tank.IsIncapacitated())
	{
		return false;
	}

	local l4b = ::Left4Bots;
	if (tank.GetHealth() < l4b.Settings.tank_throw_min_health)
	{
		return false;
	}

	if (throwClass == "weapon_molotov")
	{
		if (tank.IsOnFire() || NetProps.GetPropInt(tank, "m_nWaterLevel") > 0)
		{
			return false;
		}
	}
	else if (throwClass == "weapon_vomitjar")
	{
		if (tank.IsIT())
		{
			return false;
		}
	}
	else
	{
		return false;
	}

	local botOrg = bot.GetOrigin();
	local tankOrg = tank.GetOrigin();
	local dist = (botOrg - tankOrg).Length();
	local minSelfDist = (throwClass == "weapon_molotov") ? 320.0 : 260.0;
	local minTeamDist = (throwClass == "weapon_molotov") ? 300.0 : 240.0;
	if (dist < minSelfDist || dist > 1250.0)
	{
		return false;
	}

	local minTeamDistSq = minTeamDist * minTeamDist;
	foreach (surv in l4b.Survivors)
	{
		if (surv == null || !surv.IsValid() || surv == bot || surv.IsDead() || surv.IsDying())
		{
			continue;
		}
		if ((surv.GetOrigin() - tankOrg).LengthSqr() < minTeamDistSq)
		{
			return false;
		}
	}

	// Ensure overhead clearance so high-arc throws don't bounce off ceilings/doorways
	local eyePos = bot.EyePosition();
	local mask = l4b.Settings.tracemask_others;
	local upTrace = { start = eyePos, end = eyePos + Vector(0, 0, 72), ignore = bot, mask = mask };
	TraceLine(upTrace);
	if (upTrace.fraction < 0.90)
	{
		return false;
	}

	// Ensure clear forward trajectory without hitting railings, pillars, or teammates
	local aimTarget = tank.GetCenter() + Vector(0, 0, 24);
	local fwdStart = eyePos + Vector(0, 0, 12);
	local fwdDelta = aimTarget - fwdStart;
	local fwdDist = fwdDelta.Length();
	if (fwdDist <= 1.0)
	{
		return false;
	}

	if (!::L4BFormations.HasClearTankTrace(fwdStart, aimTarget, bot, tank, mask))
	{
		return false;
	}

	local rayDir = fwdDelta * (1.0 / fwdDist);
	if (::L4BFormations.HasSurvivorInRay(bot, rayDir, fwdDist + 40.0, 75.0))
	{
		return false;
	}

	return true;
}

if (!("ThrowHooksInstalled" in ::L4BFormations) && ("Left4Bots" in getroottable()) && ("GetThrowTarget" in ::Left4Bots) && ("ShouldStillThrow" in ::Left4Bots))
{
	::L4BFormations.ThrowHooksInstalled <- true;
	if ("Settings" in ::Left4Bots)
	{
		if ("throw_molotov" in ::Left4Bots.Settings)
		{
			::Left4Bots.Settings.throw_molotov = 1;
		}
		else
		{
			::Left4Bots.Settings.throw_molotov <- 1;
		}
		if ("throw_vomitjar" in ::Left4Bots.Settings)
		{
			::Left4Bots.Settings.throw_vomitjar = 1;
		}
		else
		{
			::Left4Bots.Settings.throw_vomitjar <- 1;
		}
		if ("tank_vomitjar_chance" in ::Left4Bots.Settings)
		{
			if (::Left4Bots.Settings.tank_vomitjar_chance < 25)
			{
				::Left4Bots.Settings.tank_vomitjar_chance = 25;
			}
		}
		else
		{
			::Left4Bots.Settings.tank_vomitjar_chance <- 25;
		}
	}

	::L4BFormations._OrigGetThrowTarget <- ::Left4Bots.GetThrowTarget;
	::L4BFormations._OrigShouldStillThrow <- ::Left4Bots.ShouldStillThrow;
	::L4BFormations._OrigCancelReviveAndThrowNade <- ("CancelReviveAndThrowNade" in ::Left4Bots) ? ::Left4Bots.CancelReviveAndThrowNade : null;

	::Left4Bots.GetThrowTarget <- function(bot, userid, orig, throwableClass)
	{
		if (throwableClass == "weapon_molotov" || throwableClass == "weapon_vomitjar")
		{
			if (IsSomeoneElseHolding(userid, throwableClass))
			{
				return null;
			}

			local now = Time();
			if (throwableClass == "weapon_molotov")
			{
				if (!Settings.throw_molotov || (now - LastMolotovTime) < Settings.throw_molotov_interval)
				{
					return null;
				}
				if (RandomInt(1, 100) > Settings.tank_molotov_chance)
				{
					return null;
				}
			}
			else
			{
				if (!Settings.throw_vomitjar || (now - LastNadeTime) < Settings.throw_nade_interval)
				{
					return null;
				}
				if (RandomInt(1, 100) > Settings.tank_vomitjar_chance)
				{
					return null;
				}
			}

			local minDist = (throwableClass == "weapon_molotov") ? 320 : 260;
			local nearestTank = GetNearestVisibleTankWithin(bot, orig, minDist, 1250);
			if (::L4BFormations._IsSafeTankThrow(bot, nearestTank, throwableClass))
			{
				return nearestTank;
			}
			return null;
		}

		return ::L4BFormations._OrigGetThrowTarget(bot, userid, orig, throwableClass);
	};

	::Left4Bots.ShouldStillThrow <- function(bot, userid, orig, throwType, throwTarget, throwClass)
	{
		if (throwClass == "weapon_molotov" || throwClass == "weapon_vomitjar")
		{
			if (throwType == AI_THROW_TYPE.Manual)
			{
				return ::L4BFormations._OrigShouldStillThrow(bot, userid, orig, throwType, throwTarget, throwClass);
			}
			if (throwType != AI_THROW_TYPE.Tank)
			{
				return false;
			}
			if (IsSomeoneElseHolding(userid, throwClass))
			{
				return false;
			}

			local now = Time();
			if (throwClass == "weapon_molotov" && (!Settings.throw_molotov || (now - LastMolotovTime) < Settings.throw_molotov_interval))
			{
				return false;
			}
			if (throwClass == "weapon_vomitjar" && (!Settings.throw_vomitjar || (now - LastNadeTime) < Settings.throw_nade_interval))
			{
				return false;
			}

			return ::L4BFormations._IsSafeTankThrow(bot, throwTarget, throwClass);
		}

		return ::L4BFormations._OrigShouldStillThrow(bot, userid, orig, throwType, throwTarget, throwClass);
	};

	if (::L4BFormations._OrigCancelReviveAndThrowNade != null)
	{
		::Left4Bots.CancelReviveAndThrowNade <- function(bot, subject, pos)
		{
			if (bot != null && bot.IsValid())
			{
				local item = ::Left4Utils.GetInventoryItemInSlot(bot, INV_SLOT_THROW);
				if (item != null && item.IsValid())
				{
					local cls = item.GetClassname();
					if (cls == "weapon_molotov" || cls == "weapon_vomitjar")
					{
						return;
					}
				}
			}
			return ::L4BFormations._OrigCancelReviveAndThrowNade(bot, subject, pos);
		};
	}
}
