// Left 4 Bots 2 automation script for Death Toll Finale (c10m5_houseboat) with dynamic holdout formations.

IncludeScript("left4bots2/formations/formation_manager");

::Left4Bots.Automation.step <- 0;
::Left4Bots.Automation.checkpointleft <- false;
::Left4Bots.Automation.formationStarted <- false;

::Left4Bots.Automation._PickHouseboatRadioTarget <- function()
{
	if (::Left4Bots.Survivors.len() <= 4)
	{
		return "bot";
	}

	local radioPos = Vector(3895.501465, -4133.611328, -151.968750);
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
			distSq = (bot.GetOrigin() - radioPos).LengthSqr()
		});
	}

	if (candidates.len() == 0)
	{
		return "bot";
	}

	candidates.sort(@(a, b) a.distSq <=> b.distSq);
	local targetStr = candidates[0].name;
	for (local i = 1; i < candidates.len(); i++)
	{
		targetStr += "," + candidates[i].name;
	}
	return targetStr;
}

::Left4Bots.Automation._StartHouseboatFormation <- function()
{
	if (::Left4Bots.Automation.formationStarted)
	{
		return;
	}
	::Left4Bots.Automation.formationStarted = true;
	::Left4Bots.Automation.step = 6;
	::Left4Bots.Automation.DoHoldFormation("c10m5_houseboat");
	::Left4Bots.Automation.StartTasks(true);
	printl("[L4BFormations] Death Toll holding formation preset 'c10m5_houseboat'");
}

::Left4Bots.Automation.OnFlow <- function(prevFlowPercent, curFlowPercent)
{
	switch (::Left4Bots.Automation.step)
	{
		case 0:
			::Left4Bots.Automation.DoHealInSaferoom();
			::Left4Bots.Automation.step++;
			break;

		case 1:
			if (curFlowPercent >= 75)
			{
				::Left4Bots.Automation.DoRegroupAt(Vector(3360.168945, -2811.396973, -84.968750));
				::Left4Bots.Automation.step++;
			}
			break;

		case 2:
			if (!::Left4Bots.Automation.TaskExists("bots", "RegroupAt"))
			{
				::Left4Bots.Automation.DoRegroupAt(Vector(3895.501465, -4133.611328, -151.968750), 20);
				::Left4Bots.Automation.step++;
			}
			break;

		case 3:
			if (!::Left4Bots.Automation.TaskExists("bots", "RegroupAt") && ::L4BFormations.IsEntityEnabled("radio_button"))
			{
				local target = ::Left4Bots.Automation._PickHouseboatRadioTarget();
				if (::Left4Bots.Automation.DoUse(target, "radio_button", Vector(3895.501465, -4133.611328, -151.968750)))
				{
					::Left4Bots.Automation.step++;
				}
			}
			break;

		case 5:
			if (::L4BFormations.IsEntityEnabled("radio"))
			{
				local target = ::Left4Bots.Automation._PickHouseboatRadioTarget();
				if (::Left4Bots.Automation.DoUse(target, "radio", Vector(3895.501465, -4133.611328, -151.968750)))
				{
					::Left4Bots.Automation.step++;
				}
			}
			break;
	}
}

::Left4Bots.Automation.OnConcept <- function(who, subject, concept, query)
{
	switch (concept)
	{
		case "SurvivorLeavingInitialCheckpoint":
			if (::Left4Bots.Automation.checkpointleft)
			{
				return;
			}
			::Left4Bots.Automation.checkpointleft = true;
			::Left4Bots.Automation.DoLead("bots");
			break;

		case "boat_radio_button1":
			::Left4Bots.Automation.ResetTasks();
			::Left4Bots.Automation.step = 5;
			break;

		case "boat_radio_button2":
			::Left4Bots.Automation._StartHouseboatFormation();
			break;

		case "FinalVehicleSpotted":
		case "FinalVehicleArrived":
			::Left4Bots.Automation.ResetTasks();
			break;
	}
}

::Left4Bots.Automation.Events.OnGameEvent_finale_start <- function(params)
{
	::Left4Bots.Automation._StartHouseboatFormation();
}

::Left4Bots.Automation.Events.OnGameEvent_finale_vehicle_ready <- function(params)
{
	::Left4Bots.Automation.ResetTasks();
}
