// Left 4 Bots 2 automation script for Swamp Fever Finale (c3m4_plantation) with resource-aware dynamic holdout formations.

IncludeScript("left4bots2/formations/formation_manager");

::Left4Bots.Automation.step <- 0;
::Left4Bots.Automation.checkpointleft <- false;
::Left4Bots.Automation.formationStarted <- false;
::Left4Bots.Automation.tanksKilled <- 0;

::Left4Bots.Automation._ClassifyPlantationAmmoPos <- function(org)
{
	if (org.z >= 300.0)
	{
		return "c3m4_plantation";
	}
	if (org.x >= 2200.0)
	{
		return "c3m4_plantation_res2";
	}
	if (org.y >= 1100.0)
	{
		return "c3m4_plantation_res1";
	}
	return null;
}

::Left4Bots.Automation.DetectPlantationPreset <- function()
{
	local fallbackPreset = null;
	local ent = null;
	while ((ent = Entities.FindByClassname(ent, "weapon_ammo_spawn")) != null)
	{
		if (!ent.IsValid())
		{
			continue;
		}

		local name = ent.GetName();
		if (name == "mansion_resources_1")
		{
			return "c3m4_plantation_res1";
		}
		if (name == "mansion_resources_2")
		{
			return "c3m4_plantation_res2";
		}
		if (name == "mansion_resources_3")
		{
			return "c3m4_plantation";
		}

		local org = ent.GetOrigin();
		if (name.find("mansion_resources") != null)
		{
			local byPos = ::Left4Bots.Automation._ClassifyPlantationAmmoPos(org);
			if (byPos != null)
			{
				return byPos;
			}
		}
		else if (fallbackPreset == null && org.x >= 800.0 && org.x <= 2900.0 && org.y >= -450.0 && org.y <= 2100.0)
		{
			fallbackPreset = ::Left4Bots.Automation._ClassifyPlantationAmmoPos(org);
		}
	}

	return (fallbackPreset != null) ? fallbackPreset : "c3m4_plantation";
}

::L4BFormations.MapPresetResolvers["c3m4_plantation"] <- ::Left4Bots.Automation.DetectPlantationPreset;

::Left4Bots.Automation._StartPlantationFormation <- function()
{
	if (::Left4Bots.Automation.formationStarted)
	{
		return;
	}

	::Left4Bots.Automation.formationStarted = true;
	local presetKey = ::Left4Bots.Automation.DetectPlantationPreset();
	::Left4Bots.Automation.DoHoldFormation(presetKey);
	::Left4Bots.Automation.StartTasks(true);
	::Left4Bots.Automation.step = 4;
	printl("[L4BFormations] Swamp Fever holding formation preset '" + presetKey + "'");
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
			if (curFlowPercent >= 90 && ::L4BFormations.IsEntityEnabled("escape_gate_button"))
			{
				::Left4Bots.Automation.DoUse("bot", "escape_gate_button", Vector(1519.158936, 1978.451660, 126.953949));
			}
			break;

		case 3:
			if (::L4BFormations.IsEntityEnabled("escape_gate_triggerfinale") && ::Left4Bots.Automation.DoUse("bot", "escape_gate_triggerfinale", Vector(1519.158936, 1978.451660, 126.953949)))
			{
				::Left4Bots.Automation.step++;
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

		case "C3M4Button1":
			::Left4Bots.Automation.ResetTasks();
			::Left4Bots.Automation.step = 3;
			break;

		case "FinaleTriggered":
			::Left4Bots.Automation._StartPlantationFormation();
			break;

		case "c3m4GateExplosion":
			::Left4Bots.Automation.DoGotoAndIdle(Vector(1665.984375, 4428.196289, -18.973595));
			break;
	}
}

::Left4Bots.Automation.Events.OnGameEvent_finale_start <- function(params)
{
	::Left4Bots.Automation._StartPlantationFormation();
}

::Left4Bots.Automation.Events.OnGameEvent_player_death <- function(params)
{
	if (::Left4Bots.Automation.step != 4 || !("userid" in params))
	{
		return;
	}

	local victim = g_MapScript.GetPlayerFromUserID(params["userid"]);
	if (!victim || !victim.IsValid() || NetProps.GetPropInt(victim, "m_iTeamNum") != TEAM_INFECTED || victim.GetZombieType() != Z_TANK)
	{
		return;
	}

	if (++::Left4Bots.Automation.tanksKilled < 2)
	{
		return;
	}

	::Left4Bots.Automation.DoWait("bots", Vector(1657.824097, 1906.584595, 119.602448));
	::Left4Bots.Automation.step++;
}
