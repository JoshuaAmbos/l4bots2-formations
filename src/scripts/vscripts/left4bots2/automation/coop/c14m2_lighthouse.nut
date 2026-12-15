// Left 4 Bots 2 automation script for The Last Stand Finale (c14m2_lighthouse) with resource-aware dynamic holdout formations.

IncludeScript("left4bots2/formations/formation_manager");

::Left4Bots.Automation.step <- 0;
::Left4Bots.Automation.checkpointleft <- false;
::Left4Bots.Automation.phase1Started <- false;
::Left4Bots.Automation.phase2Started <- false;
::Left4Bots.Automation.scavengeActive <- false;
::Left4Bots.Automation.scavengePourPos <- Vector(-3855.748535, 4038.760742, 704.031250);
::Left4Bots.Automation.tanksKilled <- 0;

::Left4Bots.Automation._ClassifyLighthouseAmmoPos <- function(org)
{
	if (org.z >= 920.0)
	{
		return "c14m2_lighthouse";
	}
	if (org.y <= 3700.0)
	{
		return "c14m2_lighthouse_res2";
	}
	if (org.z >= 820.0)
	{
		return "c14m2_lighthouse_res3";
	}
	return null;
}

::Left4Bots.Automation.DetectLighthousePreset <- function()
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
		if (name == "item_spawn_set1")
		{
			return "c14m2_lighthouse";
		}
		if (name == "item_spawn_set2")
		{
			return "c14m2_lighthouse_res2";
		}
		if (name == "item_spawn_set3")
		{
			return "c14m2_lighthouse_res3";
		}

		local org = ent.GetOrigin();
		if (name.find("item_spawn_set") != null)
		{
			local byPos = ::Left4Bots.Automation._ClassifyLighthouseAmmoPos(org);
			if (byPos != null)
			{
				return byPos;
			}
		}
		else if (fallbackPreset == null && org.x >= -5000.0 && org.x <= -3200.0 && org.y >= 3100.0 && org.y <= 4600.0 && org.z >= 820.0)
		{
			fallbackPreset = ::Left4Bots.Automation._ClassifyLighthouseAmmoPos(org);
		}
	}

	return (fallbackPreset != null) ? fallbackPreset : "c14m2_lighthouse";
}

::L4BFormations.MapPresetResolvers["c14m2_lighthouse"] <- ::Left4Bots.Automation.DetectLighthousePreset;

::Left4Bots.Automation._StartLighthouseFormation <- function(isPostScavenge)
{
	if (isPostScavenge)
	{
		if (::Left4Bots.Automation.phase2Started)
		{
			return;
		}
		::Left4Bots.Automation.phase2Started = true;
	}
	else
	{
		if (::Left4Bots.Automation.phase1Started)
		{
			return;
		}
		::Left4Bots.Automation.phase1Started = true;
	}

	local presetKey = ::Left4Bots.Automation.DetectLighthousePreset();
	::Left4Bots.Automation.DoHoldFormation(presetKey);
	::Left4Bots.Automation.StartTasks(true);
	printl("[L4BFormations] Last Stand holding formation preset '" + presetKey + "' (postScavenge=" + isPostScavenge + ")");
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
			if (curFlowPercent >= 43)
			{
				::Left4Bots.Automation.DoRegroupAt(Vector(-632.052429, 1340.705200, 143.861420));
				::Left4Bots.Automation.step++;
			}
			break;

		case 2:
			if (!::Left4Bots.Automation.TaskExists("bots", "RegroupAt"))
			{
				::Left4Bots.Automation.DoLead("bots");
				::Left4Bots.Automation.step++;
			}
			break;

		case 3:
			if (curFlowPercent >= 90)
			{
				::Left4Bots.Automation.DoRegroupAt(Vector(-3865.083984, 3945.311523, 704.031250), 20);
				::Left4Bots.Automation.step = 4;
			}
			break;

		case 4:
			if (!::Left4Bots.Automation.TaskExists("bots", "RegroupAt") && ::L4BFormations.IsEntityEnabled("radio"))
			{
				local target = ::L4BFormations.GetL4D1BotTarget(Vector(-3865.083984, 3945.311523, 704.031250), "bots");
				if (::Left4Bots.Automation.DoUse(target, "radio", Vector(-3865.083984, 3945.311523, 704.031250)))
				{
					::Left4Bots.Automation.step = 5;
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

		case "FinaleTriggered":
			::Left4Bots.Automation._StartLighthouseFormation(false);
			break;

		case "C14M2PowerOutAgain":
			::Left4Bots.Automation.scavengeActive = true;
			::Left4Bots.Automation.DoScavenge(::Left4Bots.Automation.scavengePourPos);
			::Left4Bots.Automation.StartTasks(true);
			break;

		case "PlayerPourFinished":
			{
				local towin = ("towin" in query) ? query.towin.tointeger() : null;
				if (towin == 0 && (::Left4Bots.Automation.scavengeActive || ::Left4Bots.Automation.TaskExists("bots", "Scavenge")))
				{
					::Left4Bots.Automation.scavengeActive = false;
					::Left4Bots.Automation.ResetTasks();
					::Left4Bots.Automation._StartLighthouseFormation(true);
					::Left4Bots.Automation.step = 5;
				}
			}
			break;

		case "FinalVehicleSpotted":
			::Left4Bots.Automation.ResetTasks();
			break;
	}
}

::Left4Bots.Automation.Events.OnGameEvent_finale_start <- function(params)
{
	::Left4Bots.Automation._StartLighthouseFormation(false);
}

::Left4Bots.Automation.Events.OnGameEvent_finale_vehicle_ready <- function(params)
{
	::Left4Bots.Automation.ResetTasks();
}

::Left4Bots.Automation.Events.OnGameEvent_player_death <- function(params)
{
	if (::Left4Bots.Automation.step != 5 || !("userid" in params))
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

	::Left4Bots.Automation.DoWait("bots", Vector(-3983.620850, 4843.479492, -38.816288));
	::Left4Bots.Automation.StartTasks(true);
	::Left4Bots.Automation.step++;
}
