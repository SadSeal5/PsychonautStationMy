/datum/vampire_passive/increment_thrall_cap
	var/new_cap = 2

/datum/vampire_passive/increment_thrall_cap/New()
	gain_desc = "You can now thrall one more person, up to a maximum of [new_cap]."
	. = ..()

/datum/vampire_passive/increment_thrall_cap/on_apply(datum/antagonist/vampire/vampire)
	vampire.subclass.thrall_cap = max(vampire.subclass.thrall_cap, new_cap)

/datum/vampire_passive/increment_thrall_cap/two
	new_cap = 3

/datum/vampire_passive/increment_thrall_cap/three
	new_cap = 4


/datum/action/cooldown/spell/pointed/vampire_enthrall
	name = "Enthrall"
	desc = "Use a large portion of your power to sway those loyal to none to be loyal to you only."
	button_icon = 'icons/psychonaut/mob/actions/actions_vampire.dmi'
	button_icon_state = "vampire_enthrall"
	cooldown_time = 1 MINUTES
	cast_range = 1

/datum/action/cooldown/spell/pointed/vampire_enthrall/New(Target)
	. = ..()
	add_vampire_ability(150, FALSE)

/datum/action/cooldown/spell/pointed/vampire_enthrall/is_valid_target(atom/cast_on)
	return ..() && ishuman(cast_on)

/datum/action/cooldown/spell/pointed/vampire_enthrall/cast(mob/living/carbon/human/target)
	. = ..()
	var/mob/living/user = owner
	user.visible_message(span_warning("[user] bites [target]'s neck!"), span_warning("You bite [target]'s neck and begin the flow of your vampiric power."))
	to_chat(target, span_warning("You feel the tendrils of evil invade your mind."))
	if(!do_after(user, 15 SECONDS, target = target))
		to_chat(user, span_warning("You or your target moved."))
		return
	if(QDELETED(user) || QDELETED(target) || !can_enthrall(user, target))
		return
	SEND_SIGNAL(src, COMSIG_VAMPIRE_ABILITY_DEDUCT_BLOOD)
	if(!(SEND_SIGNAL(owner, COMSIG_VAMPIRE_ABILITY_ENTHRALL, target) & COMPONENT_VAMPIRE_ABILITY_ENTHRALLED))
		to_chat(user, span_warning("[target]'s mind slips out of your grasp."))
		return
	target.Stun(4 SECONDS)
	log_combat(user, target, "vampire enthralled")

/datum/action/cooldown/spell/pointed/vampire_enthrall/proc/can_enthrall(mob/living/user, mob/living/carbon/human/target)
	if(!target.mind)
		to_chat(user, span_warning("[target]'s mind is not there for you to enthrall."))
		return FALSE
	if(!(SEND_SIGNAL(owner, COMSIG_VAMPIRE_ABILITY_CAN_ENTHRALL) & COMPONENT_VAMPIRE_ABILITY_CAN_ENTHRALL))
		to_chat(user, span_warning("You don't have enough power to enthrall any more people."))
		return FALSE
	if(HAS_TRAIT(target, TRAIT_MINDSHIELD) || HAS_TRAIT(target, TRAIT_VAMPIRE_LIKE) || HAS_MIND_TRAIT(target, TRAIT_HOLY))
		target.visible_message(span_warning("[target] seems to resist the takeover!"), span_notice("You feel a familiar sensation in your skull that quickly dissipates."))
		return FALSE
	return TRUE

/datum/action/cooldown/spell/vampire_commune
	name = "Commune"
	desc = "Telepathically talk to your thralls and your vampire master."
	button_icon = 'icons/psychonaut/mob/actions/actions_vampire.dmi'
	button_icon_state = "vamp_communication"
	cooldown_time = 2 SECONDS
	spell_requirements = NONE
	check_flags = AB_CHECK_INCAPACITATED|AB_CHECK_CONSCIOUS

/datum/action/cooldown/spell/vampire_commune/New(Target, granted_to_thrall = FALSE)
	. = ..()
	if(!granted_to_thrall)
		add_vampire_ability()

/datum/action/cooldown/spell/vampire_commune/cast(atom/cast_on)
	. = ..()
	var/mob/living/user = owner
	var/list/recipients = list()
	SEND_SIGNAL(owner, COMSIG_VAMPIRE_NETWORK_GET_RECIPIENTS, recipients)
	if(!length(recipients))
		to_chat(user, span_warning("Your link to your master has faded."))
		return

	var/message = tgui_input_text(user, "Enter a message to relay to your master's network.", "Thrall Commune", max_length = MAX_MESSAGE_LEN)
	if(!message || QDELETED(user))
		return

	var/list/filter_result = CAN_BYPASS_FILTER(user) ? null : is_ic_filtered(message)
	if(filter_result)
		REPORT_CHAT_FILTER_TO_USER(user, filter_result)
		return
	var/list/soft_filter_result = CAN_BYPASS_FILTER(user) ? null : is_soft_ic_filtered(message)
	if(soft_filter_result)
		if(tgui_alert(user, "Your message contains \"[soft_filter_result[CHAT_FILTER_INDEX_WORD]]\". \"[soft_filter_result[CHAT_FILTER_INDEX_REASON]]\", Are you sure you want to say it?", "Soft Blocked Word", list("Yes", "No")) != "Yes")
			return
		message_admins("[ADMIN_LOOKUPFLW(user)] has passed the soft filter for \"[soft_filter_result[CHAT_FILTER_INDEX_WORD]]\". Message: \"[html_encode(message)]\"")
		log_admin_private("[key_name(user)] has passed the soft filter for \"[soft_filter_result[CHAT_FILTER_INDEX_WORD]]\". Message: \"[message]\"")

	if(QDELETED(src) || QDELETED(user) || !length(recipients))
		if(!QDELETED(user))
			to_chat(user, span_warning("Your link to your master has faded."))
		return

	var/is_thrall = HAS_TRAIT(user, TRAIT_VAMPIRE_LIKE) && !HAS_TRAIT(user, TRAIT_VAMPIRE)
	var/title = is_thrall ? "Thrall" : "Vampire Master"
	var/speaker_name = user.name
	if(!findtextEx(speaker_name, user.real_name))
		speaker_name = "[user.real_name] (as [speaker_name])"

	var/formatted_message = "<b>[title] [speaker_name]:</b> [message]"
	if(is_thrall)
		formatted_message = span_italics(formatted_message)
	else
		formatted_message = span_bold(formatted_message)
	formatted_message = span_hypnophrase(formatted_message)

	for(var/mob/living/recipient in recipients)
		to_chat(recipient, formatted_message, type = MESSAGE_TYPE_RADIO, avoid_highlighting = recipient == user)
	for(var/mob/dead/ghost as anything in GLOB.dead_mob_list)
		to_chat(ghost, "[FOLLOW_LINK(ghost, user)] [formatted_message]", type = MESSAGE_TYPE_RADIO)
	user.log_talk(message, LOG_SAY, tag = "vampire")

/datum/action/cooldown/spell/pointed/vampire_pacify
	name = "Pacify"
	desc = "Pacify a target temporarily, making them unable to cause harm."
	button_icon = 'icons/psychonaut/mob/actions/actions_vampire.dmi'
	button_icon_state = "pacify"
	cooldown_time = 30 SECONDS
	cast_range = 7

/datum/action/cooldown/spell/pointed/vampire_pacify/New(Target)
	. = ..()
	add_vampire_ability(10)

/datum/action/cooldown/spell/pointed/vampire_pacify/is_valid_target(atom/cast_on)
	return ..() && ishuman(cast_on)

/datum/action/cooldown/spell/pointed/vampire_pacify/cast(mob/living/carbon/human/cast_on)
	. = ..()
	if(cast_on.affects_vampire(owner))
		cast_on.set_timed_status_effect(30 SECONDS, /datum/status_effect/pacify)

/datum/action/cooldown/spell/pointed/vampire_switch_places
	name = "Subspace Swap"
	desc = "Switch positions with a target."
	button_icon = 'icons/psychonaut/mob/actions/actions_vampire.dmi'
	button_icon_state = "subspace_swap"
	cooldown_time = 30 SECONDS
	cast_range = 7

/datum/action/cooldown/spell/pointed/vampire_switch_places/New(Target)
	. = ..()
	add_vampire_ability(30)

/datum/action/cooldown/spell/pointed/vampire_switch_places/is_valid_target(atom/cast_on)
	return ..() && isliving(cast_on)

/datum/action/cooldown/spell/pointed/vampire_switch_places/cast(mob/living/target)
	. = ..()
	var/mob/living/user = owner
	if(target.can_block_magic())
		to_chat(user, span_warning("The spell had no effect!"))
		to_chat(target, span_warning("You feel space bending, but it rapidly dissipates."))
		return
	var/turf/user_turf = get_turf(user)
	var/turf/target_turf = get_turf(target)
	if(!do_teleport(target, user_turf, channel = TELEPORT_CHANNEL_MAGIC) || !do_teleport(user, target_turf, channel = TELEPORT_CHANNEL_MAGIC))
		to_chat(user, span_warning("Space refuses to bend for the swap."))

/datum/action/cooldown/spell/vampire_decoy
	name = "Deploy Decoy"
	desc = "Briefly turn invisible and deploy a decoy illusion to fool your prey."
	button_icon = 'icons/psychonaut/mob/actions/actions_vampire.dmi'
	button_icon_state = "decoy"
	cooldown_time = 40 SECONDS

/datum/action/cooldown/spell/vampire_decoy/New(Target)
	. = ..()
	add_vampire_ability(30)

/datum/action/cooldown/spell/vampire_decoy/cast(atom/cast_on)
	. = ..()
	var/mob/living/user = owner
	var/mob/living/basic/illusion/escape/decoy = new(get_turf(user))
	decoy.full_setup(user, target_mob = user, life = 20 SECONDS, damage = 0)
	user.apply_status_effect(/datum/status_effect/vampire_decoy)

/datum/action/cooldown/spell/aoe/vampire_rally_thralls
	name = "Rally Thralls"
	desc = "Removes all incapacitating effects from your nearby thralls."
	button_icon = 'icons/psychonaut/mob/actions/actions_vampire.dmi'
	button_icon_state = "thralls_up"
	cooldown_time = 100 SECONDS
	aoe_radius = 7

/datum/action/cooldown/spell/aoe/vampire_rally_thralls/New(Target)
	. = ..()
	add_vampire_ability(100)

/datum/action/cooldown/spell/aoe/vampire_rally_thralls/get_things_to_cast_on(atom/center)
	. = list()
	SEND_SIGNAL(owner, COMSIG_VAMPIRE_ABILITY_GET_THRALLS_IN_RANGE, center, aoe_radius, .)

/datum/action/cooldown/spell/aoe/vampire_rally_thralls/cast_on_thing_in_aoe(mob/living/carbon/human/thrall, atom/caster)
	var/image/overlay = image('icons/psychonaut/effects/vampire_effects.dmi', "rallyoverlay", layer = EFFECTS_LAYER)
	playsound(thrall, 'sound/effects/magic/staff_healing.ogg', 30)
	thrall.SetAllImmobility(0)
	thrall.set_stamina_loss(0)
	thrall.set_resting(FALSE, instant = TRUE)
	thrall.add_overlay(overlay)
	addtimer(CALLBACK(thrall, TYPE_PROC_REF(/atom, cut_overlay), overlay), 6 SECONDS)

/datum/action/cooldown/spell/vampire_blood_bond
	name = "Blood Bond"
	desc = "Creates a net between you and your nearby thralls that evenly shares all damage received."
	button_icon = 'icons/psychonaut/mob/actions/actions_vampire.dmi'
	button_icon_state = "blood_bond"
	cooldown_time = 2 SECONDS

/datum/action/cooldown/spell/vampire_blood_bond/New(Target)
	. = ..()
	add_vampire_ability(5)

/datum/action/cooldown/spell/vampire_blood_bond/cast(atom/cast_on)
	. = ..()
	var/mob/living/user = owner
	var/datum/status_effect/vampire_thrall_net/net = user.has_status_effect(/datum/status_effect/vampire_thrall_net)
	if(net)
		qdel(net)
	else
		SEND_SIGNAL(owner, COMSIG_VAMPIRE_ABILITY_TOGGLE_THRALL_NET)

/datum/action/cooldown/spell/aoe/vampire_hysteria
	name = "Mass Hysteria"
	desc = "Cast a powerful illusion that briefly blinds everyone nearby, then makes them see each other as random animals."
	button_icon = 'icons/psychonaut/mob/actions/actions_vampire.dmi'
	button_icon_state = "hysteria"
	cooldown_time = 180 SECONDS
	aoe_radius = 8

/datum/action/cooldown/spell/aoe/vampire_hysteria/New(Target)
	. = ..()
	add_vampire_ability(70)

/datum/action/cooldown/spell/aoe/vampire_hysteria/get_things_to_cast_on(atom/center)
	. = list()
	for(var/mob/living/carbon/human/target in range(aoe_radius, center))
		if(target != owner && target.affects_vampire(owner))
			. += target

/datum/action/cooldown/spell/aoe/vampire_hysteria/cast_on_thing_in_aoe(mob/living/carbon/human/target, atom/caster)
	target.flash_act(1, TRUE, TRUE)
	var/list/animal_delusions = list(
		/datum/hallucination/delusion/preset/vampire_hysteria/monkey,
		/datum/hallucination/delusion/preset/vampire_hysteria/corgi,
		/datum/hallucination/delusion/preset/vampire_hysteria/carp,
		/datum/hallucination/delusion/preset/vampire_hysteria/skeleton,
		/datum/hallucination/delusion/preset/vampire_hysteria/zombie,
		/datum/hallucination/delusion/preset/vampire_hysteria/demon,
	)
	target.cause_hallucination(pick(animal_delusions), "vampire mass hysteria")
