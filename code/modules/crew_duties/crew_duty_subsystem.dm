/// How many crew duties currently care about chemical reactions. Reactions are only attributed to mobs while this is above zero.
GLOBAL_VAR_INIT(crew_duty_reaction_listeners, 0)

/**
 * Hands out crew duties when crew members spawn into their jobs, and checks them at the end of the round.
 */
SUBSYSTEM_DEF(crew_duties)
	name = "Crew Duties"
	ss_flags = SS_NO_FIRE
	/// Job typepath -> list of duty prototypes that job can get
	var/list/duty_prototypes_by_job = list()
	/// Mind -> the crew duty it holds
	var/list/duties_by_mind = list()

/datum/controller/subsystem/crew_duties/Initialize()
	for(var/datum/crew_duty/duty_type as anything in valid_subtypesof(/datum/crew_duty))
		var/datum/crew_duty/prototype = new duty_type
		for(var/job_type in prototype.job_types)
			LAZYADDASSOCLIST(duty_prototypes_by_job, job_type, prototype)
	RegisterSignal(SSdcs, COMSIG_GLOB_JOB_AFTER_SPAWN, PROC_REF(on_job_after_spawn))
	return SS_INIT_SUCCESS

/datum/controller/subsystem/crew_duties/Recover()
	duty_prototypes_by_job = SScrew_duties.duty_prototypes_by_job
	duties_by_mind = SScrew_duties.duties_by_mind

/datum/controller/subsystem/crew_duties/proc/on_job_after_spawn(datum/source, datum/job/job, mob/living/spawned, client/player_client)
	SIGNAL_HANDLER
	if(!CONFIG_GET(flag/crew_duties_enabled))
		return
	assign_duty(spawned.mind, job, player_client)

/// Returns the duty types the passed mind could get for the passed job
/datum/controller/subsystem/crew_duties/proc/get_possible_duties(datum/mind/target_mind, datum/job/job)
	var/list/possible = list()
	for(var/datum/crew_duty/prototype as anything in duty_prototypes_by_job[job?.type])
		if(prototype.can_assign(target_mind))
			possible += prototype.type
	return possible

/**
 * Gives the passed mind a crew duty for the passed job, if it does not have one yet.
 *
 * Arguments:
 * * target_mind - Mind to give the duty to
 * * job - Job the duty is picked for
 * * notify - Client or mob to tell about the new duty, defaults to the mind's current mob
 * * forced_type - If set, this duty type is given instead of a random one
 *
 * Returns the new duty, or null if none was given.
 */
/datum/controller/subsystem/crew_duties/proc/assign_duty(datum/mind/target_mind, datum/job/job, notify, forced_type)
	if(isnull(target_mind) || duties_by_mind[target_mind])
		return null
	var/duty_type = forced_type
	if(isnull(duty_type))
		var/list/possible = get_possible_duties(target_mind, job)
		if(!length(possible))
			return null
		duty_type = pick(possible)
	var/datum/crew_duty/duty = new duty_type
	duties_by_mind[target_mind] = duty
	RegisterSignal(target_mind, COMSIG_QDELETING, PROC_REF(on_mind_deleted))
	duty.on_assign(target_mind, job)
	announce_duty(duty, notify || target_mind.current)
	return duty

/// Takes away the passed mind's crew duty, if any
/datum/controller/subsystem/crew_duties/proc/remove_duty(datum/mind/target_mind)
	var/datum/crew_duty/duty = duties_by_mind[target_mind]
	if(isnull(duty))
		return
	duties_by_mind -= target_mind
	UnregisterSignal(target_mind, COMSIG_QDELETING)
	target_mind.wipe_memory_type(/datum/memory/key/crew_duty)
	qdel(duty)

/datum/controller/subsystem/crew_duties/proc/on_mind_deleted(datum/mind/source)
	SIGNAL_HANDLER
	remove_duty(source)

/// Tells the duty's owner about it and adds it to their memories
/datum/controller/subsystem/crew_duties/proc/announce_duty(datum/crew_duty/duty, notify)
	duty.owner.add_memory(/datum/memory/key/crew_duty, duty_text = duty.explanation_text)
	if(isnull(notify))
		return
	to_chat(notify, boxed_message(span_notice("<b>Your crew duty for this shift:</b> [duty.explanation_text]<br>\
		<i>Get it done by the end of the shift and Nanotrasen will thank you by name. You can check it again with the Memories button on your HUD.</i>")))

/// Checks every duty once and caches the results. Returns the list of minds whose duty is complete.
/datum/controller/subsystem/crew_duties/proc/check_all_duties()
	var/list/successful_minds = list()
	for(var/datum/mind/duty_mind as anything in duties_by_mind)
		var/datum/crew_duty/duty = duties_by_mind[duty_mind]
		if(isnull(duty.completed))
			duty.completed = !!duty.check_completion()
		if(duty.completed)
			successful_minds += duty_mind
	return successful_minds

/// Round end report section: one thank you line naming everyone who completed their duty
/datum/controller/subsystem/crew_duties/proc/get_roundend_report()
	var/list/successful_minds = check_all_duties()
	if(!length(successful_minds))
		return null
	var/list/names = list()
	for(var/datum/mind/duty_mind as anything in successful_minds)
		var/datum/crew_duty/duty = duties_by_mind[duty_mind]
		names += "<b>[duty_mind.name]</b>[duty.job_title ? " ([duty.job_title])" : ""]"
	return "<div class='panel stationborder'><span class='header'>Crew Commendations</span><br>\
		Nanotrasen thanks the following crew members for going above and beyond in their duties: [english_list(names)].</div>"

/// Admin view of all duties and their progress
/datum/controller/subsystem/crew_duties/proc/get_admin_report()
	var/list/lines = list()
	for(var/datum/mind/duty_mind as anything in duties_by_mind)
		var/datum/crew_duty/duty = duties_by_mind[duty_mind]
		var/progress = duty.get_progress_text()
		var/status = duty.check_completion() ? "<font color='green'>done</font>" : "<font color='red'>not done</font>"
		lines += "<b>[duty_mind.name]</b> ([duty.job_title || "no job"]): [duty.explanation_text] [progress ? "\[[progress]\] " : ""]- [status]"
	if(!length(lines))
		return "No crew duties have been handed out."
	return lines.Join("<br>")

/// Memory entry so crew members can look their duty up again
/datum/memory/key/crew_duty
	var/duty_text

/datum/memory/key/crew_duty/New(
	datum/mind/memorizer_mind,
	atom/protagonist,
	atom/deuteragonist,
	atom/antagonist,
	duty_text,
)
	src.duty_text = duty_text
	return ..()

/datum/memory/key/crew_duty/get_names()
	return list("Crew duty of [protagonist_name]: [duty_text]")

/datum/memory/key/crew_duty/get_starts()
	return list(
		"[protagonist_name] reading a Nanotrasen memo that says: \"[duty_text]\"",
		"A sticky note on [protagonist_name]'s locker reading \"[duty_text]\"",
	)
