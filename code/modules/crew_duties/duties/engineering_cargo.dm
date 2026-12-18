// Engineering and cargo department crew duties

// ---- Engineering ----

/datum/crew_duty/supermatter
	name = "Stable Crystal"
	explanation_template = "Start the supermatter engine, and have its integrity at %TARGET%% or higher when the shift ends."
	job_types = list(/datum/job/station_engineer, /datum/job/chief_engineer, /datum/job/atmospheric_technician)
	base_target = 80

/datum/crew_duty/supermatter/can_assign(datum/mind/candidate)
	return !isnull(GLOB.main_supermatter_engine)

/datum/crew_duty/supermatter/check_completion()
	var/obj/machinery/power/supermatter_crystal/engine = GLOB.main_supermatter_engine
	if(QDELETED(engine) || !engine.activation_logged)
		return FALSE
	return engine.get_integrity_percent() >= target_amount

/datum/crew_duty/supermatter/get_progress_text()
	var/obj/machinery/power/supermatter_crystal/engine = GLOB.main_supermatter_engine
	if(QDELETED(engine))
		return "engine lost"
	return "[engine.activation_logged ? "started" : "not started"], [round(engine.get_integrity_percent(), 0.1)]% integrity"

/datum/crew_duty/station_power
	name = "Lights On"
	explanation_template = "Have at least %TARGET%% of the station's APCs working and charged when the shift ends."
	job_types = list(/datum/job/station_engineer, /datum/job/chief_engineer)
	base_target = 90

/// Returns list(working APCs, total APCs) on station levels
/datum/crew_duty/station_power/proc/count_apcs()
	var/working = 0
	var/total = 0
	for(var/obj/machinery/power/apc/apc as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/power/apc))
		if(!is_station_level(apc.z))
			continue
		total++
		if(apc.operating && !(apc.machine_stat & BROKEN) && apc.cell?.charge > 0)
			working++
	return list(working, total)

/datum/crew_duty/station_power/check_completion()
	var/list/counts = count_apcs()
	if(!counts[2])
		return FALSE
	return (counts[1] / counts[2]) * 100 >= target_amount

/datum/crew_duty/station_power/get_progress_text()
	var/list/counts = count_apcs()
	return "[counts[1]]/[counts[2]] APCs working"

/datum/crew_duty/breathable_air
	name = "Fresh Air"
	explanation_template = "Have at least %TARGET%% of the station's air alarms reporting no problems when the shift ends."
	job_types = list(/datum/job/atmospheric_technician)
	base_target = 85

/// Returns list(fine air alarms, total air alarms) on station levels
/datum/crew_duty/breathable_air/proc/count_air_alarms()
	var/fine = 0
	var/total = 0
	for(var/obj/machinery/airalarm/alarm as anything in GLOB.air_alarms)
		if(!is_station_level(alarm.z))
			continue
		total++
		if(!(alarm.machine_stat & BROKEN) && alarm.danger_level == AIR_ALARM_ALERT_NONE)
			fine++
	return list(fine, total)

/datum/crew_duty/breathable_air/check_completion()
	var/list/counts = count_air_alarms()
	if(!counts[2])
		return FALSE
	return (counts[1] / counts[2]) * 100 >= target_amount

/datum/crew_duty/breathable_air/get_progress_text()
	var/list/counts = count_air_alarms()
	return "[counts[1]]/[counts[2]] air alarms fine"

// ---- Cargo ----

/datum/crew_duty/cargo_budget
	name = "In the Black"
	explanation_template = "Have at least %TARGET% credits in the cargo budget when the shift ends."
	job_types = list(/datum/job/cargo_technician, /datum/job/quartermaster)
	base_target = 10000

/datum/crew_duty/cargo_budget/proc/get_budget()
	var/datum/bank_account/department/cargo_account = SSeconomy.get_dep_account(ACCOUNT_CAR)
	return cargo_account?.account_balance || 0

/datum/crew_duty/cargo_budget/check_completion()
	return get_budget() >= target_amount

/datum/crew_duty/cargo_budget/get_progress_text()
	return "[get_budget()]/[target_amount] credits"

/datum/crew_duty/counter/mine_rocks
	name = "Dig Deep"
	explanation_template = "Mine at least %TARGET% rock walls."
	job_types = list(/datum/job/shaft_miner)
	base_target = 150

/datum/crew_duty/counter/mine_rocks/track_mob(mob/new_mob)
	if(tracked_mob)
		UnregisterSignal(tracked_mob, COMSIG_MOB_MINED)
	. = ..()
	if(tracked_mob)
		RegisterSignal(tracked_mob, COMSIG_MOB_MINED, PROC_REF(on_mined))

/datum/crew_duty/counter/mine_rocks/proc/on_mined(mob/source, turf/closed/mineral/mined_turf, exp_multiplier)
	SIGNAL_HANDLER
	add_progress()
