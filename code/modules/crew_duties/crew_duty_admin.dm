ADMIN_VERB(show_crew_duties, R_ADMIN, "Show Crew Duties", "Shows every crew duty handed out this round and its progress.", ADMIN_CATEGORY_GAME)
	var/datum/browser/popup = new(user.mob, "crew_duties", "Crew Duties", 700, 500)
	popup.set_content(SScrew_duties.get_admin_report())
	popup.open()
	BLACKBOX_LOG_ADMIN_VERB("Show Crew Duties")

ADMIN_VERB_AND_CONTEXT_MENU(set_crew_duty, R_ADMIN, "Set Crew Duty", "Gives, changes or removes a mob's crew duty.", ADMIN_CATEGORY_GAME, /mob)
	VERB_ARG_TYPED(target, VERB_ARG_TYPE_MOB, VERB_ARG_SOURCE_WORLD, /mob)
	var/datum/mind/target_mind = target.mind
	if(isnull(target_mind))
		to_chat(user, span_warning("[target] has no mind."), confidential = TRUE)
		return

	var/list/options = list("Remove duty" = null)
	for(var/datum/crew_duty/duty_type as anything in valid_subtypesof(/datum/crew_duty))
		options["[initial(duty_type.name)] ([duty_type])"] = duty_type

	var/choice = tgui_input_list(user, "Pick a crew duty for [target_mind.name]", "Set Crew Duty", options)
	if(isnull(choice) || QDELETED(target_mind))
		return

	SScrew_duties.remove_duty(target_mind)
	var/duty_type = options[choice]
	if(duty_type)
		SScrew_duties.assign_duty(target_mind, target_mind.assigned_role, forced_type = duty_type)

	var/message = "[key_name_admin(user)] set the crew duty of [ADMIN_LOOKUPFLW(target)] to [duty_type ? choice : "nothing"]."
	message_admins(message)
	log_admin("[key_name(user)] set the crew duty of [key_name(target)] to [duty_type || "nothing"].")
	BLACKBOX_LOG_ADMIN_VERB("Set Crew Duty")
