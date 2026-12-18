// Service department crew duties

// ---- Janitor ----

/**
 * Keep an area free of large blood pools (pools, gibs, old dried pools).
 * Small stuff like drips, footprints, trails and splatters does not count.
 */
/datum/crew_duty/clean_area
	abstract_type = /datum/crew_duty/clean_area
	/// Area type (subtypes included) that has to be clean
	var/area/target_area_type
	/// Area types (subtypes included) inside target_area_type that are left out
	var/list/excluded_area_types = list()
	/// How many large blood pools are allowed to be left
	var/allowed_pools = 0

/// Blood decal types that count as large blood pools
/datum/crew_duty/clean_area/proc/get_large_blood_typecache()
	var/static/list/large_blood_typecache
	if(isnull(large_blood_typecache))
		large_blood_typecache = typecacheof(/obj/effect/decal/cleanable/blood) - typecacheof(list(
			/obj/effect/decal/cleanable/blood/drip,
			/obj/effect/decal/cleanable/blood/footprints,
			/obj/effect/decal/cleanable/blood/hitsplatter,
			/obj/effect/decal/cleanable/blood/oil,
			/obj/effect/decal/cleanable/blood/gibs/robot_debris,
			/obj/effect/decal/cleanable/blood/splatter,
			/obj/effect/decal/cleanable/blood/tracks,
			/obj/effect/decal/cleanable/blood/trail,
			/obj/effect/decal/cleanable/blood/trail_holder,
		))
	return large_blood_typecache

/datum/crew_duty/clean_area/can_assign(datum/mind/candidate)
	return length(get_target_areas()) > 0

/// Station areas this duty covers
/datum/crew_duty/clean_area/proc/get_target_areas()
	var/list/target_areas = list()
	var/list/excluded_cache = typecacheof(excluded_area_types)
	for(var/area/station_area as anything in GLOB.areas)
		if(!istype(station_area, target_area_type) || excluded_cache[station_area.type])
			continue
		target_areas += station_area
	return target_areas

/// Counts the large blood pools left in the covered areas
/datum/crew_duty/clean_area/proc/count_large_blood_pools()
	var/list/large_blood_typecache = get_large_blood_typecache()
	var/pools = 0
	for(var/area/target_area as anything in get_target_areas())
		for(var/turf/area_turf as anything in target_area.get_turfs_from_all_zlevels())
			for(var/obj/effect/decal/cleanable/blood/blood in area_turf)
				if(large_blood_typecache[blood.type])
					pools++
	return pools

/datum/crew_duty/clean_area/check_completion()
	return count_large_blood_pools() <= allowed_pools

/datum/crew_duty/clean_area/get_progress_text()
	return "[count_large_blood_pools()] pool(s) left, [allowed_pools] allowed"

/datum/crew_duty/clean_area/medbay
	name = "Spotless Medbay"
	explanation_text = "Medbay must be free of pools of blood and gibs when the shift ends. Small drops and footprints are fine."
	job_types = list(/datum/job/janitor)
	target_area_type = /area/station/medical
	excluded_area_types = list(/area/station/medical/abandoned)

/datum/crew_duty/clean_area/hallways
	name = "Clean Hallways"
	explanation_text = "The station's hallways must be free of pools of blood and gibs when the shift ends. Small drops and footprints are fine."
	job_types = list(/datum/job/janitor)
	target_area_type = /area/station/hallway

// ---- Cook ----

/datum/crew_duty/counter/serve_meals
	name = "Feed the Crew"
	explanation_template = "Make food that at least %TARGET% different crew members enjoy eating."
	job_types = list(/datum/job/cook)
	base_target = 8
	count_unique = TRUE

/datum/crew_duty/counter/serve_meals/handle_event(mob/source, event_type, datum/subject)
	if(event_type != CREW_DUTY_EVENT_SERVED_FOOD)
		return
	var/mob/living/eater = subject
	if(!istype(eater) || isnull(eater.mind))
		return
	add_progress(REF(eater.mind))

// ---- Bartender ----

/datum/crew_duty/counter/mix_drinks
	name = "Mixologist"
	explanation_template = "Mix at least %TARGET% different drinks."
	job_types = list(/datum/job/bartender)
	base_target = 10
	count_unique = TRUE
	tracks_reactions = TRUE

/datum/crew_duty/counter/mix_drinks/handle_event(mob/source, event_type, datum/subject)
	if(event_type != CREW_DUTY_EVENT_REACTION || !istype(subject, /datum/chemical_reaction/drink))
		return
	add_progress(subject.type)

// ---- Botanist ----

/datum/crew_duty/counter/harvest_variety
	name = "Green Thumb"
	explanation_template = "Harvest at least %TARGET% different kinds of produce."
	job_types = list(/datum/job/botanist)
	base_target = 10
	count_unique = TRUE

/datum/crew_duty/counter/harvest_variety/handle_event(mob/source, event_type, datum/subject)
	if(event_type != CREW_DUTY_EVENT_HARVESTED || isnull(subject))
		return
	add_progress(subject.type)

// ---- Chaplain ----

/datum/crew_duty/counter/bless_crew
	name = "Healing Hands"
	explanation_template = "Heal at least %TARGET% different crew members with blessings from your holy book."
	job_types = list(/datum/job/chaplain)
	base_target = 5
	count_unique = TRUE

/datum/crew_duty/counter/bless_crew/handle_event(mob/source, event_type, datum/subject)
	if(event_type != CREW_DUTY_EVENT_BLESSED)
		return
	var/mob/living/blessed = subject
	if(!istype(blessed) || isnull(blessed.mind))
		return
	add_progress(REF(blessed.mind))

// ---- Clown ----

/datum/crew_duty/clown_spirit
	name = "Honk Until the End"
	explanation_text = "Be alive at the end of the shift, still wearing your clown mask and clown shoes."
	job_types = list(/datum/job/clown)

/datum/crew_duty/clown_spirit/check_completion()
	var/mob/living/carbon/human/clown = owner?.current
	if(!istype(clown) || clown.stat == DEAD)
		return FALSE
	return istype(clown.wear_mask, /obj/item/clothing/mask/gas/clown_hat) && istype(clown.shoes, /obj/item/clothing/shoes/clown_shoes)

// ---- Mime ----

/datum/crew_duty/vow_of_silence
	name = "Vow of Silence"
	explanation_text = "Do not say a single word during the whole shift, and be alive at the end of it."
	job_types = list(/datum/job/mime)
	tracks_events = TRUE
	/// Set once the mime speaks
	var/broke_vow = FALSE

/datum/crew_duty/vow_of_silence/track_mob(mob/new_mob)
	if(tracked_mob)
		UnregisterSignal(tracked_mob, COMSIG_MOB_SAY)
	. = ..()
	if(tracked_mob)
		RegisterSignal(tracked_mob, COMSIG_MOB_SAY, PROC_REF(on_say))

/datum/crew_duty/vow_of_silence/proc/on_say(mob/source, list/speech_args)
	SIGNAL_HANDLER
	// Forced speech (curses, hypnosis...) is not the mime's fault, and pure custom emotes have no words in them
	if(speech_args[SPEECH_FORCED])
		return
	var/list/message_mods = speech_args[SPEECH_MODS]
	if(message_mods?[MODE_CUSTOM_SAY_ERASE_INPUT])
		return
	broke_vow = TRUE

/datum/crew_duty/vow_of_silence/check_completion()
	var/mob/living/mime = owner?.current
	return !broke_vow && istype(mime) && mime.stat != DEAD

/datum/crew_duty/vow_of_silence/get_progress_text()
	return broke_vow ? "vow broken" : "silent so far"
