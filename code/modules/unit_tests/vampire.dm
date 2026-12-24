/// Tests that the vampire antagonist gains powers from blood, and leaves nothing behind when removed.
/datum/unit_test/vampire_progression

/datum/unit_test/vampire_progression/Run()
	var/mob/living/carbon/human/bloodsucker = allocate(/mob/living/carbon/human/consistent)
	bloodsucker.mind_initialize()
	bloodsucker.mock_client = new()

	var/datum/antagonist/vampire/vampire = bloodsucker.mind.add_antag_datum(/datum/antagonist/vampire)
	TEST_ASSERT_NOTNULL(vampire, "Could not make a human into a vampire.")
	TEST_ASSERT(HAS_TRAIT(bloodsucker, TRAIT_VAMPIRE), "Vampire did not gain TRAIT_VAMPIRE.")
	TEST_ASSERT_NOTNULL(vampire.get_ability(/datum/action/cooldown/spell/vampire_rejuvenate), "Vampire did not start with rejuvenate.")

	// Only blood feeds a vampire
	bloodsucker.set_nutrition(100, forced = TRUE)
	bloodsucker.adjust_nutrition(50)
	TEST_ASSERT_EQUAL(bloodsucker.nutrition, 100, "Vampire gained nutrition from an ordinary source.")

	vampire.adjust_blood(null, 150)
	TEST_ASSERT_NOTNULL(vampire.get_ability(/datum/vampire_passive/unlock_specialization), "Vampire with 150 blood can't choose a specialization.")
	vampire.adjust_blood(null, FULLPOWER_BLOODTOTAL_REQUIREMENT)

	for(var/subclass_type in list(SUBCLASS_UMBRAE, SUBCLASS_HEMOMANCER, SUBCLASS_GARGANTUA, SUBCLASS_DANTALION, SUBCLASS_ANCIENT))
		vampire.change_subclass(subclass_type)
		vampire.subclass.full_power_override = TRUE
		vampire.check_vampire_upgrade(FALSE)
		for(var/power_type in assoc_to_keys(vampire.subclass.standard_powers) | vampire.subclass.fully_powered_abilities)
			if(isnull(power_type)) // The ancient subclass has no separate full power list
				continue
			var/datum/vampire_passive/power = vampire.get_ability(power_type)
			if(isnull(power))
				TEST_FAIL("[subclass_type] did not grant [power_type].")
				continue
			var/datum/vampire_passive/grant_spell/spell_power = power
			if(istype(spell_power) && !(spell_power.get_granted_spell() in bloodsucker.actions))
				TEST_FAIL("[power_type] did not grant its spell.")
		vampire.clear_subclass()

	bloodsucker.mind.remove_antag_datum(/datum/antagonist/vampire)
	TEST_ASSERT(!HAS_TRAIT(bloodsucker, TRAIT_VAMPIRE), "TRAIT_VAMPIRE stayed after the antagonist was removed.")
	TEST_ASSERT(!HAS_TRAIT(bloodsucker, TRAIT_THERMAL_VISION), "Vampiric vision stayed after the antagonist was removed.")
	for(var/datum/action/cooldown/spell/spell in bloodsucker.actions)
		TEST_FAIL("[spell.type] stayed after the antagonist was removed.")

/// Tests that a vampire can drain a human, and that the drain respects what the vampire is doing.
/datum/unit_test/vampire_bite

/datum/unit_test/vampire_bite/Run()
	var/mob/living/carbon/human/bloodsucker = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human/consistent)
	bloodsucker.mind_initialize()
	bloodsucker.mock_client = new()
	var/datum/antagonist/vampire/vampire = bloodsucker.mind.add_antag_datum(/datum/antagonist/vampire)

	bloodsucker.zone_selected = BODY_ZONE_HEAD
	var/starting_blood = victim.get_blood_volume()
	TEST_ASSERT(!vampire.bloodsuck_tick(bloodsucker, victim), "Vampire drained blood without combat mode.")
	bloodsucker.set_combat_mode(TRUE)
	bloodsucker.set_nutrition(100, forced = TRUE)
	TEST_ASSERT(vampire.bloodsuck_tick(bloodsucker, victim), "Vampire could not drain blood from a human.")
	TEST_ASSERT(victim.get_blood_volume() < starting_blood, "Victim did not lose blood.")
	TEST_ASSERT(bloodsucker.nutrition > 100, "Vampire was not fed by blood.")
	TEST_ASSERT_EQUAL(vampire.bloodtotal, 0, "Vampire gained usable blood from a victim without a player.")

/// Tests that thralls are bound to their vampire, and are freed with them.
/datum/unit_test/vampire_thrall

/datum/unit_test/vampire_thrall/Run()
	var/mob/living/carbon/human/bloodsucker = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human/consistent)
	for(var/mob/living/carbon/human/person as anything in list(bloodsucker, victim))
		person.mind_initialize()
		person.mock_client = new()
	var/datum/antagonist/vampire/vampire = bloodsucker.mind.add_antag_datum(/datum/antagonist/vampire)
	vampire.bloodtotal = 150
	vampire.add_subclass(SUBCLASS_DANTALION, announce = FALSE)

	SEND_SIGNAL(bloodsucker, COMSIG_VAMPIRE_ABILITY_ENTHRALL, victim)
	TEST_ASSERT_NOTNULL(victim.mind.has_antag_datum(/datum/antagonist/vampire_thrall), "Victim was not enthralled.")
	TEST_ASSERT_EQUAL(length(vampire.get_thralls()), 1, "Vampire does not know their thrall.")
	var/list/recipients = list()
	SEND_SIGNAL(victim, COMSIG_VAMPIRE_NETWORK_GET_RECIPIENTS, recipients)
	TEST_ASSERT(bloodsucker in recipients, "Thrall can't commune with their master.")

	bloodsucker.mind.remove_antag_datum(/datum/antagonist/vampire)
	TEST_ASSERT_NULL(victim.mind.has_antag_datum(/datum/antagonist/vampire_thrall), "Thrall was not freed when their master stopped being a vampire.")
	TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_VAMPIRE_LIKE), "TRAIT_VAMPIRE_LIKE stayed on a freed thrall.")

/// Tests that sleeping in a coffin heals a vampire. This needs the signal that sleeping sends each tick.
/datum/unit_test/vampire_coffin

/datum/unit_test/vampire_coffin/Run()
	var/mob/living/carbon/human/bloodsucker = allocate(/mob/living/carbon/human/consistent)
	bloodsucker.mind_initialize()
	bloodsucker.mock_client = new()
	bloodsucker.mind.add_antag_datum(/datum/antagonist/vampire)
	var/obj/structure/closet/crate/coffin/vampire/coffin = allocate(/obj/structure/closet/crate/coffin/vampire, run_loc_floor_bottom_left, bloodsucker)
	bloodsucker.adjust_tox_loss(20, forced = TRUE)
	bloodsucker.forceMove(coffin)
	var/datum/status_effect/incapacitating/sleeping/sleep = bloodsucker.apply_status_effect(/datum/status_effect/incapacitating/sleeping, 10 SECONDS)
	sleep.tick(2)
	TEST_ASSERT(bloodsucker.get_tox_loss() <= 17, "Vampire was not healed by sleeping in their coffin.")

/// Casts the vampire spells that need no input from a player, to find runtimes and spells that do nothing.
/datum/unit_test/vampire_spells

/datum/unit_test/vampire_spells/Run()
	var/mob/living/carbon/human/bloodsucker = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human/consistent, get_step(run_loc_floor_bottom_left, EAST))
	for(var/mob/living/carbon/human/person as anything in list(bloodsucker, victim))
		person.mind_initialize()
		person.mock_client = new()
	var/datum/antagonist/vampire/vampire = bloodsucker.mind.add_antag_datum(/datum/antagonist/vampire)
	vampire.bloodtotal = 9999
	vampire.bloodusable = 9999
	vampire.add_subclass(SUBCLASS_ANCIENT, announce = FALSE)

	cast_vampire_spell(vampire, /datum/action/cooldown/spell/vampire_rejuvenate, bloodsucker)
	TEST_ASSERT(bloodsucker.has_status_effect(/datum/status_effect/vampire_rejuvenation), "Rejuvenate does not heal over time.")
	bloodsucker.setDir(EAST)
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/aoe/vampire_glare, bloodsucker)
	TEST_ASSERT(victim.IsKnockdown(), "Glare did not knock down someone in front of the vampire.")
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/vampire_blood_swell, bloodsucker)
	TEST_ASSERT(HAS_TRAIT(bloodsucker, TRAIT_NOGUNS), "Blood swell did not apply.")
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/vampire_blood_rush, bloodsucker)
	TEST_ASSERT(bloodsucker.has_movespeed_modifier(/datum/movespeed_modifier/vampire_blood_rush), "Blood rush did not apply.")
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/vampire_overwhelming_force, bloodsucker)
	TEST_ASSERT(bloodsucker.has_status_effect(/datum/status_effect/vampire_overwhelming_force), "Overwhelming force did not apply.")
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/vampire_cloak, bloodsucker)
	TEST_ASSERT(vampire.iscloaking, "Cloak of darkness did not turn on.")
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/vampire_cloak, bloodsucker)
	TEST_ASSERT(!vampire.iscloaking, "Cloak of darkness did not turn off.")
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/vampire_eternal_darkness, bloodsucker)
	TEST_ASSERT(bloodsucker.has_status_effect(/datum/status_effect/vampire_eternal_darkness), "Eternal darkness did not apply.")
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/vampire_blood_spill, bloodsucker)
	TEST_ASSERT(bloodsucker.has_status_effect(/datum/status_effect/vampire_blood_spill), "The blood bringer's rite did not apply.")
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/pointed/vampire_pacify, victim)
	TEST_ASSERT(victim.has_status_effect(/datum/status_effect/pacify), "Pacify did not apply.")
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/pointed/vampire_shadow_boxing, victim)
	TEST_ASSERT(victim.has_status_effect(/datum/status_effect/vampire_shadow_boxing), "Shadow boxing did not apply.")
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/aoe/vampire_extinguish, bloodsucker)
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/aoe/vampire_hysteria, bloodsucker)
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/vampire_decoy, bloodsucker)
	TEST_ASSERT_EQUAL(bloodsucker.alpha, 0, "Deploy decoy did not hide the vampire.")
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/pointed/vampire_shadow_snare, get_turf(victim))
	TEST_ASSERT(locate(/obj/item/restraints/legcuffs/beartrap/vampire_shadow_snare) in get_turf(victim), "Shadow snare was not placed.")
	var/turf/old_turf = get_turf(bloodsucker)
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/pointed/vampire_switch_places, victim)
	TEST_ASSERT_EQUAL(get_turf(victim), old_turf, "Subspace swap did not move the victim.")
	cast_vampire_spell(vampire, /datum/action/cooldown/spell/vampire_vamp_claws, bloodsucker)
	TEST_ASSERT(istype(bloodsucker.get_active_held_item(), /obj/item/vamp_claws), "Vampiric claws were not put in the vampire's hands.")

/// Casts one spell of the vampire without its cost or cooldown. Pointed spells must accept the target.
/datum/unit_test/vampire_spells/proc/cast_vampire_spell(datum/antagonist/vampire/vampire, spell_type, atom/target)
	var/datum/action/cooldown/spell/spell = vampire.get_ability(spell_type)
	if(isnull(spell))
		TEST_FAIL("The ancient vampire does not have [spell_type].")
		return
	if(istype(spell, /datum/action/cooldown/spell/pointed))
		TEST_ASSERT(spell.is_valid_target(target), "[spell_type] does not accept [target] as a target.")
	spell.cast(target)
