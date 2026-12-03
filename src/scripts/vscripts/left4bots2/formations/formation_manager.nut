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

::Left4Bots.Automation.HoldFormation <- class extends ::Left4Bots.Automation.Task
{
	_holdSlots = null;
	_tankSlots = null;
	_botSlotMap = null;
	_ammoReplenishBots = null;
	_tankMode = false;
	_startTime = 0.0;
	_holdTime = 0.0;
	_canPause = true;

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

		_botSlotMap = {};
		_ammoReplenishBots = {};
		_tankMode = false;
		_startTime = Time();
		_holdTime = holdTime;
		_canPause = canPause;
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
		foreach (bot in _l4b.Survivors)
		{
			if (bot != null && bot.IsValid() && IsPlayerABot(bot))
			{
				local scope = bot.GetScriptScope();
				if (scope != null && "BotCancelOrders" in scope)
				{
					scope.BotCancelOrders("wait");
					if (bot.GetPlayerUserId() in _ammoReplenishBots)
					{
						scope.BotCancelOrders("use");
					}
				}
			}
		}
		_ammoReplenishBots.clear();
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

		local hasTank = (_l4b.Tanks.len() > 0 && _tankSlots.len() > 0);
		if (hasTank != _tankMode)
		{
			_tankMode = hasTank;
			_botSlotMap.clear();
		}

		local activeSlots = _tankMode ? _tankSlots : _holdSlots;
		if (activeSlots.len() == 0)
		{
			return;
		}

		local slotLimit = ::L4BFormations.GetActiveSlotLimit(activeSlots.len());
		if (slotLimit <= 0)
		{
			return;
		}

		local bots = _GetValidBots();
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

		// Issue ammo replenish during calm windows, otherwise hold formation slot
		foreach (bot in bots)
		{
			local uid = bot.GetPlayerUserId();
			if (!(uid in _botSlotMap))
			{
				continue;
			}

			if (uid in _ammoReplenishBots)
			{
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
					bot.GetScriptScope().BotCancelOrders("wait");
					_l4b.BotOrderAdd(bot, "use", null, ammo, ammo.GetOrigin(), null, 0.0, true);
					_ammoReplenishBots[uid] <- true;
					continue;
				}
			}

			local pos = activeSlots[_botSlotMap[uid]];
			if (!_l4b.BotHasOrder(bot, "wait", null, pos))
			{
				bot.GetScriptScope().BotCancelOrders("wait");
				_l4b.BotOrderAdd(bot, "wait", null, null, pos, null, 0.0, _canPause);
			}
		}
	}

	function Stop()
	{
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
	return ::Left4Bots.Automation.AddCustomTask(::Left4Bots.Automation.HoldFormation(preset.hold, tankSlots, holdTime, canPause));
}

::L4BFormations._GetMapPresetKey <- function()
{
	if (::L4BFormations.CurrentPreset != null && (::L4BFormations.CurrentPreset in ::L4BFormations.Presets))
	{
		return ::L4BFormations.CurrentPreset;
	}

	local mapName = Director.GetMapName();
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

::L4BFormations._DispatchChatCommand <- function(player, rawText)
{
	if (player == null || !player.IsValid() || rawText == null)
	{
		return false;
	}

	local text = strip(rawText).tolower();

	if (text == "!form" || text == "!form_debug")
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
		local key = ::L4BFormations._GetMapPresetKey();
		if (key == null || !("tank" in ::L4BFormations.Presets[key]))
		{
			Say(null, "[L4BFormations] No tank-spread preset found for this map.", false);
			return true;
		}
		::L4BFormations._DrawFormationSlots(::L4BFormations.Presets[key].tank, true);
		Say(null, "[L4BFormations] Drew tank-spread slots for '" + key + "' (20s).", false);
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
		local key = ::L4BFormations._GetMapPresetKey();
		if (key == null)
		{
			Say(null, "[L4BFormations] No preset found for this map.", false);
			return true;
		}
		::Left4Bots.Automation.DoHoldFormation(key);
		::Left4Bots.Automation.StartTasks(true);
		Say(null, "[L4BFormations] Re-entering formation '" + key + "'.", false);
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
