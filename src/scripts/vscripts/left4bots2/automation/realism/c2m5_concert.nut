// Left 4 Bots 2 automation script for Dark Carnival Concert Finale (c2m5_concert) with dynamic holdout formations.

IncludeScript("left4bots2/formations/formation_manager");

::Left4Bots.Automation.step <- 0;
::Left4Bots.Automation.checkpointleft <- false;
::Left4Bots.Automation.formationStarted <- false;

::Left4Bots.Automation.OnFlow <- function(prevFlowPercent, curFlowPercent)
{
	if (::Left4Bots.Automation.step == 0)
	{
		::Left4Bots.Automation.DoHealAndGoto([ Vector(-675.433411, 2177.320313, -255.968979) ]);
		::Left4Bots.Automation.step++;
	}
	else if (::Left4Bots.Automation.step == 1)
	{
		if (curFlowPercent >= 67 && ::L4BFormations.IsEntityEnabled("stage_lights_button") && ::Left4Bots.Automation.DoUse("bot", "stage_lights_button", Vector(-2281.586914, 2082.279541, 128.031250)))
		{
			::Left4Bots.Automation.step++;
		}
	}
	else if (::Left4Bots.Automation.step == 3)
	{
		if (::L4BFormations.IsEntityEnabled("stage_escape_button") && ::Left4Bots.Automation.DoUse("bot", "stage_escape_button", Vector(-1878.096558, 3376.330811, -175.968750)))
		{
			::Left4Bots.Automation.step++;
		}
	}
}

::Left4Bots.Automation.OnConcept <- function(who, subject, concept, query)
{
	if (concept == "SurvivorLeavingInitialCheckpoint")
	{
		if (!::Left4Bots.Automation.checkpointleft)
		{
			::Left4Bots.Automation.checkpointleft = true;
			::Left4Bots.Automation.DoLead("bots");
		}
	}
	else if (concept == "c2m5Button1")
	{
		::Left4Bots.Automation.ResetTasks();
		::Left4Bots.Automation.step = 3;
	}
	else if (concept == "FinaleTriggered")
	{
		if (!::Left4Bots.Automation.formationStarted)
		{
			::Left4Bots.Automation.formationStarted = true;
			::Left4Bots.Automation.DoHoldFormation("c2m5_concert");
			::Left4Bots.Automation.StartTasks(true);
		}
	}
	else if (concept == "FinalVehicleSpotted")
	{
		local stadium_exit_right_relay = Entities.FindByName(null, "stadium_exit_right_relay");
		local left = NetProps.GetPropInt(stadium_exit_right_relay, "m_bDisabled");
		local waitpos = left == 1 ? Vector(-1062.592041, 2497.011475, 24.165833) : Vector(-3686.272217, 3011.679688, -8.828863);
		::Left4Bots.Automation.DoWait("bots", waitpos);
	}
	else if (concept == "FinalVehicleArrived")
	{
		::Left4Bots.Automation.ResetTasks();
	}
}

::Left4Bots.Automation.Events.OnGameEvent_finale_start <- function(params)
{
	if (!::Left4Bots.Automation.formationStarted)
	{
		::Left4Bots.Automation.formationStarted = true;
		::Left4Bots.Automation.DoHoldFormation("c2m5_concert");
		::Left4Bots.Automation.StartTasks(true);
	}
}

::Left4Bots.Automation.Events.OnGameEvent_finale_vehicle_ready <- function(params)
{
	::Left4Bots.Automation.ResetTasks();
}
