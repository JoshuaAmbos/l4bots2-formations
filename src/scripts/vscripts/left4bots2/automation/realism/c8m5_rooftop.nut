// Left 4 Bots 2 automation script for No Mercy Finale (c8m5_rooftop) with dynamic holdout formations.

IncludeScript("left4bots2/formations/formation_manager");

::Left4Bots.Automation.step <- 0;
::Left4Bots.Automation.checkpointleft <- false;
::Left4Bots.Automation.formationStarted <- false;

::Left4Bots.Automation.OnFlow <- function(prevFlowPercent, curFlowPercent)
{
	if (::Left4Bots.Automation.step == 0)
	{
		::Left4Bots.Automation.DoHealInSaferoom();
		::Left4Bots.Automation.step++;
	}
	else if (::Left4Bots.Automation.step == 1)
	{
		if (curFlowPercent >= 90 && ::L4BFormations.IsEntityEnabled("radio_button"))
		{
			local target = ::L4BFormations.GetL4D1BotTarget(Vector(5813.912109, 8373.925781, 5920.031250));
			if (::Left4Bots.Automation.DoUse(target, "radio_button", Vector(5813.912109, 8373.925781, 5920.031250)))
			{
				::Left4Bots.Automation.step++;
			}
		}
	}
	else if (::Left4Bots.Automation.step == 3)
	{
		if (::L4BFormations.IsEntityEnabled("radio"))
		{
			local target = ::L4BFormations.GetL4D1BotTarget(Vector(5813.912109, 8373.925781, 5920.031250));
			if (::Left4Bots.Automation.DoUse(target, "radio", Vector(5813.912109, 8373.925781, 5920.031250)))
			{
				::Left4Bots.Automation.step++;
			}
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
	else if (concept == "hospital_radio_button1")
	{
		::Left4Bots.Automation.step = 3;
	}
	else if (concept == "concepthospitalpilotontheway")
	{
		if (!::Left4Bots.Automation.formationStarted)
		{
			::Left4Bots.Automation.formationStarted = true;
			::Left4Bots.Automation.DoHoldFormation("c8m5_rooftop");
			::Left4Bots.Automation.StartTasks(true);
		}
	}
	else if (concept == "FinalVehicleSpotted")
	{
		::Left4Bots.Automation.ResetTasks();
	}
}

::Left4Bots.Automation.Events.OnGameEvent_finale_start <- function(params)
{
	if (!::Left4Bots.Automation.formationStarted)
	{
		::Left4Bots.Automation.formationStarted = true;
		::Left4Bots.Automation.DoHoldFormation("c8m5_rooftop");
		::Left4Bots.Automation.StartTasks(true);
	}
}

::Left4Bots.Automation.Events.OnGameEvent_finale_vehicle_ready <- function(params)
{
	::Left4Bots.Automation.ResetTasks();
}
