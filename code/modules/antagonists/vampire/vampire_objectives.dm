/// Objectives that track the vampire datum rather than generic mob state.
/datum/objective/vampire
	abstract_type = /datum/objective/vampire

/datum/objective/vampire/blood
	name = "drink blood"

/datum/objective/vampire/blood/New()
	. = ..()
	target_amount = round(rand(150, 400) / 5) * 5

/datum/objective/vampire/blood/update_explanation_text()
	explanation_text = "Accumulate at least [target_amount] units of blood in total."

/datum/objective/vampire/blood/check_completion()
	for(var/datum/mind/vampire_mind as anything in get_owners())
		var/datum/antagonist/vampire/vampire = vampire_mind.has_antag_datum(/datum/antagonist/vampire)
		if(vampire?.bloodtotal >= target_amount)
			return TRUE
	return FALSE

/datum/objective/vampire/specialization
	name = "vampire specialization"
	var/specialization_objective

/datum/objective/vampire/specialization/update_explanation_text()
	var/datum/antagonist/vampire/vampire = owner?.has_antag_datum(/datum/antagonist/vampire)
	if(!vampire?.subclass)
		explanation_text = "Accumulate at least 150 units of blood and choose a specialization to receive further instructions."
		return
	if(!specialization_objective)
		var/static/list/departments = list("the security department", "the service department", "the science department", "the medical department", "the engineering department", "the cargo department")
		specialization_objective = replacetext(pick(vampire.subclass.unique_objectives), "%DEPARTMENT", pick(departments))
	explanation_text = specialization_objective

/datum/objective/vampire/specialization/check_completion()
	var/datum/antagonist/vampire/vampire = owner?.has_antag_datum(/datum/antagonist/vampire)
	return vampire?.subclass && vampire.bloodtotal >= 150

/datum/objective/vampire/lair
	name = "create a lair"
	explanation_text = "Create a lair by claiming a coffin as your resting place."

/datum/objective/vampire/lair/check_completion()
	for(var/datum/mind/vampire_mind as anything in get_owners())
		var/datum/antagonist/vampire/vampire = vampire_mind.has_antag_datum(/datum/antagonist/vampire)
		if(vampire?.has_lair)
			return TRUE
	return FALSE
