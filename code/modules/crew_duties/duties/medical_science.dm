// Medical and science department crew duties

// ---- Medical ----

/datum/crew_duty/crew_survival
	name = "Nobody Left Behind"
	explanation_template = "Have at least %TARGET%% of the crew alive when the shift ends."
	job_types = list(/datum/job/doctor, /datum/job/chief_medical_officer)
	base_target = 75

/// Returns list(living crew, total crew)
/datum/crew_duty/crew_survival/proc/count_crew()
	var/alive = 0
	var/total = 0
	for(var/datum/mind/crew_mind as anything in get_crewmember_minds())
		total++
		var/mob/living/body = crew_mind.current
		if(istype(body) && !isbrain(body) && body.stat != DEAD)
			alive++
	return list(alive, total)

/datum/crew_duty/crew_survival/check_completion()
	var/list/counts = count_crew()
	if(!counts[2])
		return FALSE
	return (counts[1] / counts[2]) * 100 >= target_amount

/datum/crew_duty/crew_survival/get_progress_text()
	var/list/counts = count_crew()
	return "[counts[1]]/[counts[2]] crew alive"

/datum/crew_duty/counter/revive_patients
	name = "Second Chances"
	explanation_template = "Bring at least %TARGET% different people back from the dead, with a defibrillator or revival surgery."
	job_types = list(/datum/job/doctor, /datum/job/paramedic, /datum/job/chief_medical_officer)
	base_target = 3
	count_unique = TRUE

/datum/crew_duty/counter/revive_patients/handle_event(mob/source, event_type, datum/subject)
	if(event_type != CREW_DUTY_EVENT_REVIVED || subject == source)
		return
	add_progress(REF(subject))

/datum/crew_duty/recover_bodies
	name = "Bring Them Home"
	explanation_text = "When the shift ends, no dead crew member's body may be left on the station outside of medbay. Bring them all to medbay or the morgue."
	job_types = list(/datum/job/paramedic)

/// Counts dead crew bodies on station levels outside of medbay
/datum/crew_duty/recover_bodies/proc/count_stray_bodies()
	var/stray_bodies = 0
	for(var/datum/mind/crew_mind as anything in get_crewmember_minds())
		var/mob/living/carbon/human/body = crew_mind.current
		if(!istype(body) || body.stat != DEAD)
			continue
		var/turf/body_turf = get_turf(body)
		if(isnull(body_turf) || !is_station_level(body_turf.z))
			continue
		if(istype(get_area(body_turf), /area/station/medical))
			continue
		stray_bodies++
	return stray_bodies

/datum/crew_duty/recover_bodies/check_completion()
	return count_stray_bodies() == 0

/datum/crew_duty/recover_bodies/get_progress_text()
	return "[count_stray_bodies()] bodies outside medbay"

/datum/crew_duty/counter/brew_medicine
	name = "Pharmacist"
	explanation_template = "Make at least %TARGET% different medicines."
	job_types = list(/datum/job/chemist)
	base_target = 8
	count_unique = TRUE
	tracks_reactions = TRUE

/datum/crew_duty/counter/brew_medicine/handle_event(mob/source, event_type, datum/subject)
	if(event_type != CREW_DUTY_EVENT_REACTION || !istype(subject, /datum/chemical_reaction/medicine))
		return
	add_progress(subject.type)

/datum/crew_duty/counter/autopsies
	name = "Cause of Death"
	explanation_template = "Perform autopsies on at least %TARGET% different bodies."
	job_types = list(/datum/job/coroner)
	base_target = 3
	count_unique = TRUE

/datum/crew_duty/counter/autopsies/handle_event(mob/source, event_type, datum/subject)
	if(event_type != CREW_DUTY_EVENT_AUTOPSY || isnull(subject))
		return
	add_progress(REF(subject))

// ---- Science ----

/// Base for duties that track the station's science techweb
/datum/crew_duty/delta/science
	abstract_type = /datum/crew_duty/delta/science

/datum/crew_duty/delta/science/proc/get_science_techweb()
	return locate(/datum/techweb/science) in SSresearch.techwebs

/datum/crew_duty/delta/science/can_assign(datum/mind/candidate)
	return !isnull(get_science_techweb())

/datum/crew_duty/delta/science/research_nodes
	name = "Pushing the Frontier"
	explanation_template = "Get at least %TARGET% new technology nodes researched."
	job_types = list(/datum/job/scientist, /datum/job/research_director)
	base_target = 15

/datum/crew_duty/delta/science/research_nodes/get_current_value()
	var/datum/techweb/science/techweb = get_science_techweb()
	return length(techweb?.researched_nodes)

/datum/crew_duty/delta/science/experiments
	name = "Scientific Method"
	explanation_template = "Get at least %TARGET% new experiments completed."
	job_types = list(/datum/job/scientist, /datum/job/research_director)
	base_target = 5

/datum/crew_duty/delta/science/experiments/get_current_value()
	var/datum/techweb/science/techweb = get_science_techweb()
	return length(techweb?.completed_experiments)

/datum/crew_duty/delta/science/mutations
	name = "Genome Mapper"
	explanation_template = "Get at least %TARGET% new genetic mutations discovered."
	job_types = list(/datum/job/geneticist)
	base_target = 6

/datum/crew_duty/delta/science/mutations/get_current_value()
	var/datum/techweb/science/techweb = get_science_techweb()
	return length(techweb?.discovered_mutations)

/datum/crew_duty/exosuits
	name = "Mech Bay"
	explanation_template = "Have at least %TARGET% exosuits that were built during this shift still in one piece when it ends."
	job_types = list(/datum/job/roboticist)
	base_target = 2

/datum/crew_duty/exosuits/proc/count_built_mechs()
	var/built = 0
	for(var/obj/vehicle/sealed/mecha/mech as anything in GLOB.mechas_list)
		if(!QDELETED(mech) && HAS_TRAIT(mech, TRAIT_MECHA_CREATED_NORMALLY))
			built++
	return built

/datum/crew_duty/exosuits/check_completion()
	return count_built_mechs() >= target_amount

/datum/crew_duty/exosuits/get_progress_text()
	return "[count_built_mechs()]/[target_amount] exosuits"
