/// Shared vampire casting policy for native tg spell actions.
/datum/component/vampire_ability
	var/required_blood
	var/deduct_blood_on_cast
	/// The vampire that granted this action.
	var/datum/weakref/vampire_ref

/datum/component/vampire_ability/Initialize(required_blood = 0, deduct_blood_on_cast = TRUE)
	if(!istype(parent, /datum/action/cooldown/spell))
		return COMPONENT_INCOMPATIBLE
	var/datum/action/cooldown/spell/spell = parent
	spell.spell_requirements = NONE
	src.required_blood = required_blood
	src.deduct_blood_on_cast = deduct_blood_on_cast
	RegisterSignal(parent, COMSIG_SPELL_CAN_CAST_CHECK, PROC_REF(can_cast))
	RegisterSignal(parent, COMSIG_SPELL_CAST, PROC_REF(on_cast))
	RegisterSignal(parent, COMSIG_SPELL_AFTER_CAST, PROC_REF(after_cast))
	RegisterSignal(parent, COMSIG_VAMPIRE_ABILITY_DEDUCT_BLOOD, PROC_REF(deduct_blood))
	RegisterSignal(parent, COMSIG_VAMPIRE_ABILITY_CONSUME_BLOOD, PROC_REF(consume_blood))

/datum/component/vampire_ability/proc/set_vampire(datum/antagonist/vampire/vampire)
	vampire_ref = WEAKREF(vampire)
	var/datum/action/cooldown/spell/spell = parent
	spell.build_all_button_icons(UPDATE_BUTTON_STATUS)

/datum/component/vampire_ability/proc/get_vampire()
	return vampire_ref?.resolve()

/datum/component/vampire_ability/proc/calculate_blood_cost(datum/antagonist/vampire/vampire)
	return round(required_blood * (1 + vampire.nullified / 100))

/datum/component/vampire_ability/proc/can_cast(datum/action/cooldown/spell/spell, feedback)
	SIGNAL_HANDLER
	var/datum/antagonist/vampire/vampire = get_vampire()
	if(!vampire)
		return SPELL_CANCEL_CAST
	if(spell.owner.stat >= DEAD)
		if(feedback)
			to_chat(spell.owner, span_warning("You can't do that while dead!"))
		return SPELL_CANCEL_CAST
	var/fullpower = vampire.get_ability(/datum/vampire_passive/full)
	if(vampire.nullified >= VAMPIRE_COMPLETE_NULLIFICATION && !fullpower)
		if(feedback)
			to_chat(spell.owner, span_warning("Something is blocking your powers!"))
		return SPELL_CANCEL_CAST
	var/blood_cost = calculate_blood_cost(vampire)
	if(vampire.bloodusable < blood_cost)
		if(feedback)
			to_chat(spell.owner, span_warning("You need at least [blood_cost] units of usable blood for this!"))
		return SPELL_CANCEL_CAST
	if(istype(get_area(spell.owner), /area/station/service/chapel) && !fullpower)
		if(feedback)
			to_chat(spell.owner, span_warning("Your powers are useless on this holy ground."))
		return SPELL_CANCEL_CAST
	return NONE

/// Payment happens after all before_cast overrides have accepted the target.
/datum/component/vampire_ability/proc/on_cast(datum/action/cooldown/spell/spell, atom/cast_on)
	SIGNAL_HANDLER
	if(deduct_blood_on_cast)
		SEND_SIGNAL(spell, COMSIG_VAMPIRE_ABILITY_DEDUCT_BLOOD)

/datum/component/vampire_ability/proc/deduct_blood(datum/action/cooldown/spell/spell)
	SIGNAL_HANDLER
	if(!required_blood)
		return
	var/datum/antagonist/vampire/vampire = get_vampire()
	vampire?.subtract_usable_blood(calculate_blood_cost(vampire))

/datum/component/vampire_ability/proc/consume_blood(datum/action/cooldown/spell/spell, blood_amount)
	SIGNAL_HANDLER
	var/datum/antagonist/vampire/vampire = get_vampire()
	if(!vampire?.bloodusable)
		return
	vampire.subtract_usable_blood(blood_amount)
	return COMPONENT_VAMPIRE_ABILITY_BLOOD_CONSUMED

/datum/component/vampire_ability/proc/after_cast(datum/action/cooldown/spell/spell, atom/cast_on)
	SIGNAL_HANDLER
	if(!required_blood)
		return
	var/datum/antagonist/vampire/vampire = get_vampire()
	if(!vampire)
		return
	to_chat(spell.owner, span_boldnotice("You have [vampire.bloodusable] units of usable blood left."))
	SSblackbox.record_feedback("tally", "vampire_powers_used", 1, "[spell.type]")

/datum/action/cooldown/spell/proc/add_vampire_ability(required_blood = 0, deduct_blood_on_cast = TRUE)
	if(required_blood)
		name += " ([required_blood])"
	background_icon = 'icons/psychonaut/mob/actions/actions_vampire.dmi'
	background_icon_state = "bg_vampire"
	overlay_icon = 'icons/psychonaut/mob/actions/actions_vampire.dmi'
	overlay_icon_state = "bg_vampire_border"
	AddComponent(/datum/component/vampire_ability, required_blood, deduct_blood_on_cast)
