// Left 4 Bots 2 automation script for Dead Air Finale (c11m5_runway) with dynamic holdout formations.

IncludeScript("left4bots2/formations/formation_manager");

::Left4Bots.Automation.step <- 0;
::Left4Bots.Automation.checkpointleft <- false;
::Left4Bots.Automation.formationStarted <- false;

::Left4Bots.Automation._StartRunwayFormation <- function()
{
	if (::Left4Bots.Automation.formationStarted)
	{
		return;
	}
	::Left4Bots.Automation.formationStarted = true;
	::Left4Bots.Automation.DoHoldFormation("c11m5_runway");
	::Left4Bots.Automation.StartTasks(true);
	printl("[L4BFormations] Dead Air holding formation preset 'c11m5_runway'");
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
			if (curFlowPercent >= 85)
			{
				::Left4Bots.Automation.DoRegroupAt(Vector(-4997.125000, 9136.904297, -173.958755), 20);
				::Left4Bots.Automation.step = 2;
			}
			break;

		case 2:
			if (!::Left4Bots.Automation.TaskExists("bots", "RegroupAt") && ::L4BFormations.IsEntityEnabled("radio_fake_button"))
			{
				local target = ::L4BFormations.GetL4D1BotTarget(Vector(-4997.125000, 9136.904297, -173.958755), "bots");
				if (::Left4Bots.Automation.DoUse(target, "radio_fake_button", Vector(-4997.125000, 9136.904297, -173.958755)))
				{
					::Left4Bots.Automation.step = 3;
				}
			}
			break;

		case 4:
			if (::L4BFormations.IsEntityEnabled("radio"))
			{
				local target = ::L4BFormations.GetL4D1BotTarget(Vector(-4997.125000, 9136.904297, -173.958755));
				if (::Left4Bots.Automation.DoUse(target, "radio", Vector(-4997.125000, 9136.904297, -173.958755)))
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

		case "plane_radio_button1":
			::Left4Bots.Automation.ResetTasks();
			::Left4Bots.Automation.step = 4;
			break;

		case "plane_radio_button2":
			::Left4Bots.Automation._StartRunwayFormation();
			break;

		case "FinalVehicleSpotted":
		case "FinalVehicleArrived":
			::Left4Bots.Automation.ResetTasks();
			break;
	}
}

::Left4Bots.Automation.Events.OnGameEvent_finale_start <- function(params)
{
	::Left4Bots.Automation._StartRunwayFormation();
}

::Left4Bots.Automation.Events.OnGameEvent_finale_vehicle_ready <- function(params)
{
	::Left4Bots.Automation.ResetTasks();
}
