/**
 * # Crew duty
 *
 * A small, positive, job based objective given to regular crew members, like an antagonist objective
 * but for doing your job well. Checked at the end of the round, the ones who succeed are thanked by name in the round end report.
 *
 * Every crew member with a matching job gets exactly one duty, see [/datum/controller/subsystem/crew_duties].
 */
/datum/crew_duty
	/// Short name, shown to admins
	var/name = "crew duty"
	/// What the crew member is asked to do, shown to them when they get it
	var/explanation_text = "Do your job."
	abstract_type = /datum/crew_duty
	/// Job typepaths (exact types) that can be given this duty
	var/list/job_types = list()
	/// Mind that holds this duty
	var/datum/mind/owner
	/// Title of the job the owner had when they got this duty, used in the round end thanks
	var/job_title
	/// The mob we registered our signals on, if any
	var/mob/tracked_mob
	/// Whether this duty listens for COMSIG_MOB_CREW_DUTY_EVENT on the owner's mob
	var/tracks_events = FALSE
	/// Whether this duty listens for chemical reactions. Reactions are only reported when at least one duty does.
	var/tracks_reactions = FALSE
	/// Cached result of the round end check, null until checked
	var/completed = null
	/// If set, explanation_text is built from this, with "%TARGET%" replaced by target_amount
	var/explanation_template
	/// Target for someone who is there for the whole shift, for duties that have one
	var/base_target = 0
	/// Actual target, after latejoin scaling if scales_with_join_time is set
	var/target_amount = 0
	/// If TRUE, latejoiners get a smaller target, scaled by how much of the shift is left
	var/scales_with_join_time = FALSE

/datum/crew_duty/Destroy(force)
	on_remove()
	owner = null
	return ..()

/**
 * Whether this duty can be given to the passed mind right now.
 * Called on prototype instances, so do not store anything here.
 */
/datum/crew_duty/proc/can_assign(datum/mind/candidate)
	return TRUE

/// Sets up the duty for its new owner. Called once, right after creation.
/datum/crew_duty/proc/on_assign(datum/mind/new_owner, datum/job/job)
	SHOULD_CALL_PARENT(TRUE)
	owner = new_owner
	job_title = job?.title || new_owner.assigned_role?.title
	target_amount = scales_with_join_time ? get_scaled_target(base_target) : base_target
	update_explanation_text()
	if(tracks_reactions)
		GLOB.crew_duty_reaction_listeners++
	if(tracks_events)
		RegisterSignal(owner, COMSIG_MIND_TRANSFERRED, PROC_REF(on_mind_transferred))
		track_mob(owner.current)

/// Undoes on_assign, called when the duty is deleted
/datum/crew_duty/proc/on_remove()
	SHOULD_CALL_PARENT(TRUE)
	if(isnull(owner))
		return
	if(tracks_reactions)
		GLOB.crew_duty_reaction_listeners = max(GLOB.crew_duty_reaction_listeners - 1, 0)
	if(tracks_events)
		UnregisterSignal(owner, COMSIG_MIND_TRANSFERRED)
		track_mob(null)

/// Rebuilds explanation_text, for duties whose text depends on their targets
/datum/crew_duty/proc/update_explanation_text()
	if(explanation_template)
		explanation_text = replacetext(explanation_template, "%TARGET%", "[target_amount]")

/// Scales a target down for latejoiners, by how much of the expected shift has already passed
/datum/crew_duty/proc/get_scaled_target(full_target)
	if(SSticker.current_state != GAME_STATE_PLAYING || !SSticker.round_start_time)
		return full_target
	var/scale = clamp(1 - (STATION_TIME_PASSED() / CREW_DUTY_EXPECTED_ROUND_LENGTH), CREW_DUTY_MIN_TARGET_SCALE, 1)
	return max(1, round(full_target * scale))

/// Whether the duty is currently fulfilled. The round end report uses this.
/datum/crew_duty/proc/check_completion()
	return FALSE

/// Extra progress info shown to admins, like "3/5"
/datum/crew_duty/proc/get_progress_text()
	return null

/// Moves our event listening over to the passed mob
/datum/crew_duty/proc/track_mob(mob/new_mob)
	if(tracked_mob)
		UnregisterSignal(tracked_mob, list(COMSIG_MOB_CREW_DUTY_EVENT, COMSIG_QDELETING))
		tracked_mob = null
	if(isnull(new_mob))
		return
	tracked_mob = new_mob
	RegisterSignal(tracked_mob, COMSIG_MOB_CREW_DUTY_EVENT, PROC_REF(on_duty_event))
	RegisterSignal(tracked_mob, COMSIG_QDELETING, PROC_REF(on_tracked_mob_deleted))

/datum/crew_duty/proc/on_mind_transferred(datum/mind/source, mob/previous_body)
	SIGNAL_HANDLER
	track_mob(source.current)

/datum/crew_duty/proc/on_tracked_mob_deleted(datum/source)
	SIGNAL_HANDLER
	track_mob(null)

/datum/crew_duty/proc/on_duty_event(mob/source, event_type, datum/subject)
	SIGNAL_HANDLER
	handle_event(source, event_type, subject)

/// Override to react to crew duty events (see CREW_DUTY_EVENT_* defines). Must not sleep.
/datum/crew_duty/proc/handle_event(mob/source, event_type, datum/subject)
	return

/**
 * # Counter crew duty
 *
 * A duty that needs something to be done a number of times during the shift, counted through crew duty events.
 * Latejoiners get a smaller target, scaled by how much of the shift is left.
 */
/datum/crew_duty/counter
	abstract_type = /datum/crew_duty/counter
	tracks_events = TRUE
	scales_with_join_time = TRUE
	base_target = 5
	/// If TRUE, every unique key only counts once (for "N different things" duties)
	var/count_unique = FALSE
	/// Keys counted so far, with count_unique
	var/list/progress_keys = list()
	/// Progress counter, without count_unique
	var/progress = 0

/// Adds progress. With count_unique, the same key only counts once.
/datum/crew_duty/counter/proc/add_progress(key, amount = 1)
	if(!count_unique)
		progress += amount
		return
	if(isnull(key) || (key in progress_keys))
		return
	progress_keys += key

/datum/crew_duty/counter/proc/get_progress()
	return count_unique ? length(progress_keys) : progress

/datum/crew_duty/counter/check_completion()
	return get_progress() >= target_amount

/datum/crew_duty/counter/get_progress_text()
	return "[get_progress()]/[target_amount]"

/**
 * # Delta crew duty
 *
 * A duty that needs some station wide number to grow by a target amount after the duty was given,
 * like researched technology nodes. Latejoiners get a smaller target.
 */
/datum/crew_duty/delta
	abstract_type = /datum/crew_duty/delta
	scales_with_join_time = TRUE
	base_target = 5
	/// Value of get_current_value() when the duty was given
	var/baseline = 0

/datum/crew_duty/delta/on_assign(datum/mind/new_owner, datum/job/job)
	baseline = get_current_value()
	return ..()

/// The station wide number this duty watches
/datum/crew_duty/delta/proc/get_current_value()
	return 0

/datum/crew_duty/delta/proc/get_progress()
	return max(get_current_value() - baseline, 0)

/datum/crew_duty/delta/check_completion()
	return get_progress() >= target_amount

/datum/crew_duty/delta/get_progress_text()
	return "[get_progress()]/[target_amount]"
