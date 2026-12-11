// Left 4 Bots 2 automation script for Hard Rain Finale (c4m5_milltown_escape) with dynamic holdout formations.

IncludeScript("left4bots2/formations/formation_manager");

::Left4Bots.Automation.step <- 0;
::Left4Bots.Automation.checkpointleft <- false;
::Left4Bots.Automation.formationStarted <- false;

::Left4Bots.Automation._StartMilltownFormation <- function()
{
	if (::Left4Bots.Automation.formationStarted)
	{
		return;
	}

	::Left4Bots.Automation.formationStarted = true;
	::Left4Bots.Automation.DoHoldFormation("c4m5_milltown_escape");
	::Left4Bots.Automation.StartTasks(true);
}

::Left4Bots.Automation.OnFlow <- function(prevFlowPercent, curFlowPercent)
{
	if (::Left4Bots.Automation.step == 0)
	{
		::Left4Bots.Automation.DoHealInSaferoom();
		::Left4Bots.Automation.step++;
	}
	else if (::Left4Bots.Automation.step == 1)
	{
		if (curFlowPercent >= 90 && ::L4BFormations.IsEntityEnabled("radio") && ::Left4Bots.Automation.DoUse("bot", "radio", Vector(-5825.094727, 7453.081055, 292.031250)))
		{
			::Left4Bots.Automation.step++;
		}
	}
}

::Left4Bots.Automation.OnConcept <- function(who, subject, concept, query)
{
	switch (concept)
	{
		case "SurvivorLeavingInitialCheckpoint":
			if (!::Left4Bots.Automation.checkpointleft)
			{
				::Left4Bots.Automation.checkpointleft = true;
				::Left4Bots.Automation.DoLead("bots");
			}
			break;

		case "FinaleTriggered":
			::Left4Bots.Automation._StartMilltownFormation();
			break;

		case "FinalVehicleSpotted":
			::Left4Bots.Automation.DoGotoAndIdle(Vector(-7103.986328, 7704.025879, 114.324547));
			break;

		case "FinalVehicleArrived":
			::Left4Bots.Automation.ResetTasks();
			break;
	}
}

::Left4Bots.Automation.Events.OnGameEvent_finale_start <- function(params)
{
	::Left4Bots.Automation._StartMilltownFormation();
}

::Left4Bots.Automation.Events.OnGameEvent_finale_vehicle_ready <- function(params)
{
	::Left4Bots.Automation.ResetTasks();
}
