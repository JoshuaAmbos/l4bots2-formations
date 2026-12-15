// Left 4 Bots 2 automation script for Blood Harvest Finale (c12m5_cornfield) with dynamic holdout formations.

IncludeScript("left4bots2/formations/formation_manager");

::Left4Bots.Automation.step <- 0;
::Left4Bots.Automation.checkpointleft <- false;
::Left4Bots.Automation.formationStarted <- false;

::Left4Bots.Automation._StartCornfieldFormation <- function()
{
	if (::Left4Bots.Automation.formationStarted)
	{
		return;
	}
	::Left4Bots.Automation.formationStarted = true;
	::Left4Bots.Automation.step = 7;
	::Left4Bots.Automation.DoHoldFormation("c12m5_cornfield");
	::Left4Bots.Automation.StartTasks(true);
	printl("[L4BFormations] Blood Harvest holding formation preset 'c12m5_cornfield'");
}

::Left4Bots.Automation.OnFlow <- function(prevFlowPercent, curFlowPercent)
{
	switch (::Left4Bots.Automation.step)
	{
		case 0:
			::Left4Bots.Automation.DoHealInSaferoom();
			::Left4Bots.Automation.step = 1;
			break;

		case 1:
			if (curFlowPercent >= 47)
			{
				::Left4Bots.Automation.DoRegroupAt(Vector(8987.512695, 3842.188477, 404.604614));
				::Left4Bots.Automation.step = 2;
			}
			break;

		case 2:
			if (curFlowPercent >= 65 || !::Left4Bots.Automation.TaskExists("bots", "RegroupAt"))
			{
				::Left4Bots.Automation.DoLead("bots");
				::Left4Bots.Automation.step = 3;
			}
			break;

		case 3:
			if (curFlowPercent >= 95)
			{
				::Left4Bots.Automation.DoRegroupAt(Vector(6802.366211, 1310.517944, 238.031250), 20);
				::Left4Bots.Automation.step = 4;
			}
			break;

		case 4:
			if (!::Left4Bots.Automation.TaskExists("bots", "RegroupAt") && ::L4BFormations.IsEntityEnabled("radio_button"))
			{
				local target = ::L4BFormations.GetL4D1BotTarget(Vector(6802.366211, 1310.517944, 238.031250), "bots");
				if (::Left4Bots.Automation.DoUse(target, "radio_button", Vector(6802.366211, 1310.517944, 238.031250)))
				{
					::Left4Bots.Automation.step = 5;
				}
			}
			break;

		case 6:
			if (::L4BFormations.IsEntityEnabled("radio"))
			{
				local target = ::L4BFormations.GetL4D1BotTarget(Vector(6802.366211, 1310.517944, 238.031250));
				if (::Left4Bots.Automation.DoUse(target, "radio", Vector(6802.366211, 1310.517944, 238.031250)))
				{
					::Left4Bots.Automation.step = 7;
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

		case "farm_radio_button1":
			::Left4Bots.Automation.ResetTasks();
			::Left4Bots.Automation.step = 6;
			break;

		case "farm_radio_button2":
			::Left4Bots.Automation._StartCornfieldFormation();
			break;

		case "FinalVehicleSpotted":
		case "FinalVehicleArrived":
			::Left4Bots.Automation.ResetTasks();
			break;
	}
}

::Left4Bots.Automation.Events.OnGameEvent_finale_start <- function(params)
{
	::Left4Bots.Automation._StartCornfieldFormation();
}

::Left4Bots.Automation.Events.OnGameEvent_finale_vehicle_ready <- function(params)
{
	::Left4Bots.Automation.ResetTasks();
}
