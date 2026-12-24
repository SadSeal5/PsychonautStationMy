/// Base type for the vampire antagonist tests, only holds helpers.
/datum/unit_test/vampire
	abstract_type = /datum/unit_test/vampire

/// Allocates a human with a mind who is already a vampire.
/datum/unit_test/vampire/proc/allocate_vampire() as /mob/living/carbon/human
	var/mob/living/carbon/human/vampire_mob = allocate(/mob/living/carbon/human/consistent)
	vampire_mob.mind_initialize()
	vampire_mob.mind.add_antag_datum(/datum/antagonist/vampire)
	return vampire_mob

/// Allocates a human with a mind.
/datum/unit_test/vampire/proc/allocate_victim() as /mob/living/carbon/human
	var/mob/living/carbon/human/victim = allocate(/mob/living/carbon/human/consistent)
	victim.mind_initialize()
	return victim

/// Tests that vampires unlock powers by drinking blood, and that they lose everything with their antag datum.
/datum/unit_test/vampire/progression

/datum/unit_test/vampire/progression/Run()
	var/mob/living/carbon/human/vampire_mob = allocate_vampire()
	var/mob/living/carbon/human/victim = allocate_victim()
	var/datum/antagonist/vampire/vampire = vampire_mob.mind.has_antag_datum(/datum/antagonist/vampire)
	TEST_ASSERT_NOTNULL(vampire, "A compatible human could not become a vampire.")
	TEST_ASSERT(HAS_TRAIT(vampire_mob, TRAIT_VAMPIRE) && HAS_TRAIT(vampire_mob, TRAIT_VAMPIRE_LIKE), "Vampire is missing its identity traits.")
	TEST_ASSERT_NOTNULL(vampire.get_ability(/datum/action/cooldown/spell/vampire_rejuvenate), "Vampire did not start with Rejuvenate.")
	TEST_ASSERT_NULL(vampire.get_ability(/datum/vampire_passive/unlock_specialization), "Vampire could pick a specialization without drinking blood.")

	TEST_ASSERT_EQUAL(vampire.adjust_blood(victim, BLOOD_DRAIN_LIMIT + 50), BLOOD_DRAIN_LIMIT, "The first victim gave more blood than the limit per victim.")
	TEST_ASSERT_EQUAL(vampire.adjust_blood(victim, 10), 0, "A fully drained victim still gave blood.")
	TEST_ASSERT_EQUAL(vampire.bloodtotal, BLOOD_DRAIN_LIMIT, "Total blood does not match what was drunk.")
	TEST_ASSERT_NOTNULL(vampire.get_ability(/datum/vampire_passive/unlock_specialization), "Vampire could not pick a specialization at [vampire.bloodtotal] blood.")
	TEST_ASSERT_NOTNULL(vampire.get_ability(/datum/action/cooldown/spell/pointed/vampire_lair), "Vampire did not get the lair spell at [vampire.bloodtotal] blood.")

	vampire.add_subclass(SUBCLASS_GARGANTUA, announce = FALSE, log_choice = FALSE)
	TEST_ASSERT_NOTNULL(vampire.get_ability(/datum/action/cooldown/spell/vampire_blood_swell), "Gargantua did not get Blood Swell.")
	TEST_ASSERT_NULL(vampire.get_ability(/datum/action/cooldown/spell/vampire_blood_rush), "Gargantua got Blood Rush below its blood requirement.")

	vampire_mob.mind.remove_antag_datum(/datum/antagonist/vampire)
	TEST_ASSERT(!HAS_TRAIT(vampire_mob, TRAIT_VAMPIRE) && !HAS_TRAIT(vampire_mob, TRAIT_VAMPIRE_LIKE), "Former vampire kept its identity traits.")
	TEST_ASSERT_NULL(vampire_mob.GetComponent(/datum/component/vampire_biter), "Former vampire can still bite.")
	for(var/datum/action/cooldown/spell/spell in vampire_mob.actions)
		TEST_FAIL("Former vampire kept the spell [spell.type].")

/// Tests that every subclass can be gained and lost, and that every power can be described in the antag panel.
/datum/unit_test/vampire/subclasses

/datum/unit_test/vampire/subclasses/Run()
	var/mob/living/carbon/human/vampire_mob = allocate_vampire()
	var/datum/antagonist/vampire/vampire = vampire_mob.mind.has_antag_datum(/datum/antagonist/vampire)
	vampire.adjust_blood(null, FULLPOWER_BLOODTOTAL_REQUIREMENT)

	for(var/subclass_type in subtypesof(/datum/vampire_subclass))
		vampire.change_subclass(subclass_type)
		vampire.subclass.full_power_override = TRUE
		vampire.check_full_power_upgrade()
		for(var/power_type in vampire.subclass.standard_powers + (vampire.subclass.fully_powered_abilities || list()))
			TEST_ASSERT_NOTNULL(vampire.get_ability(power_type), "[subclass_type] did not gain [power_type] at full power.")

		var/list/ui_data = vampire.subclass.get_ui_data()
		for(var/list/power_data as anything in ui_data["powers"] + ui_data["full_powers"])
			TEST_ASSERT(length(power_data["description"]), "[subclass_type] has a power without a description.")

	vampire.clear_subclass()
	TEST_ASSERT_NULL(vampire.subclass, "The subclass was not cleared.")
	TEST_ASSERT_NULL(vampire.get_ability(/datum/vampire_passive/full), "Vampire kept its full power after its subclass was cleared.")
	TEST_ASSERT_NOTNULL(vampire.get_ability(/datum/vampire_passive/unlock_specialization), "Vampire can't pick a new specialization after its subclass was cleared.")

/// Tests biting: who can be bitten, how much blood they lose and what the vampire gets for it.
/datum/unit_test/vampire/bite

/datum/unit_test/vampire/bite/Run()
	var/mob/living/carbon/human/vampire_mob = allocate_vampire()
	var/mob/living/carbon/human/victim = allocate_victim()
	var/datum/antagonist/vampire/vampire = vampire_mob.mind.has_antag_datum(/datum/antagonist/vampire)

	vampire_mob.zone_selected = BODY_ZONE_HEAD
	TEST_ASSERT(!vampire.can_bloodsuck(vampire_mob, victim), "Vampire could bite outside of combat mode.")
	vampire_mob.set_combat_mode(TRUE)
	TEST_ASSERT(vampire.can_bloodsuck(vampire_mob, victim), "Vampire could not bite a healthy human.")

	vampire_mob.set_nutrition(NUTRITION_LEVEL_HUNGRY)
	var/old_nutrition = vampire_mob.nutrition
	var/old_blood_volume = victim.get_blood_volume()
	TEST_ASSERT_EQUAL(vampire.bloodsuck_tick(vampire_mob, victim), 25, "Bite did not drain the expected amount of blood.")
	TEST_ASSERT_EQUAL(victim.get_blood_volume(), old_blood_volume - 25, "Victim did not lose the blood that was drained.")
	TEST_ASSERT(vampire_mob.nutrition > old_nutrition, "Drinking blood did not feed the vampire.")
	TEST_ASSERT_EQUAL(vampire.bloodusable, 0, "Vampire got usable blood from a victim that was never played.")

	ADD_TRAIT(victim, TRAIT_VAMPIRE_LIKE, INNATE_TRAIT)
	TEST_ASSERT(!vampire.can_bloodsuck(vampire_mob, victim), "Vampire could bite one of its own kind.")
	REMOVE_TRAIT(victim, TRAIT_VAMPIRE_LIKE, INNATE_TRAIT)
	victim.set_blood_volume(0)
	TEST_ASSERT(!vampire.can_bloodsuck(vampire_mob, victim), "Vampire could bite a victim without blood.")

/// Tests that spells cost blood, that nullification makes them more expensive, and that enough of it blocks them.
/datum/unit_test/vampire/blood_cost

/datum/unit_test/vampire/blood_cost/Run()
	var/mob/living/carbon/human/vampire_mob = allocate_vampire()
	var/datum/antagonist/vampire/vampire = vampire_mob.mind.has_antag_datum(/datum/antagonist/vampire)
	var/datum/action/cooldown/spell/vampire_blood_swell/swell = vampire.force_add_ability(/datum/action/cooldown/spell/vampire_blood_swell)
	TEST_ASSERT(!swell.can_cast_spell(feedback = FALSE), "Blood Swell could be cast without blood.")

	vampire.adjust_blood(null, 100)
	TEST_ASSERT(swell.can_cast_spell(feedback = FALSE), "Blood Swell could not be cast with enough blood.")
	swell.Activate(vampire_mob)
	TEST_ASSERT_EQUAL(vampire.bloodusable, 70, "Blood Swell did not cost 30 blood.")
	TEST_ASSERT_EQUAL(vampire.bloodtotal, 100, "Casting a spell lowered the total blood.")
	TEST_ASSERT(vampire_mob.has_status_effect(/datum/status_effect/vampire_blood_swell), "Blood Swell did not apply its status effect.")

	swell.ResetCooldown()
	vampire.adjust_nullification(50, 50)
	swell.Activate(vampire_mob)
	TEST_ASSERT_EQUAL(vampire.bloodusable, 25, "Blood Swell did not cost 45 blood at 50% nullification.")

	vampire.adjust_blood(null, 100)
	swell.ResetCooldown()
	vampire.adjust_nullification(VAMPIRE_COMPLETE_NULLIFICATION, VAMPIRE_COMPLETE_NULLIFICATION)
	TEST_ASSERT(!swell.can_cast_spell(feedback = FALSE), "Blood Swell could be cast while completely nullified.")

/// Tests that Dantalion vampires can enthrall people up to their cap, and that thralls are freed along with their master.
/datum/unit_test/vampire/thralls

/datum/unit_test/vampire/thralls/Run()
	var/mob/living/carbon/human/vampire_mob = allocate_vampire()
	var/mob/living/carbon/human/victim = allocate_victim()
	var/mob/living/carbon/human/bystander = allocate_victim()
	var/datum/antagonist/vampire/vampire = vampire_mob.mind.has_antag_datum(/datum/antagonist/vampire)
	vampire.adjust_blood(null, 150)
	vampire.add_subclass(SUBCLASS_DANTALION, announce = FALSE, log_choice = FALSE)
	var/datum/action/cooldown/spell/pointed/vampire_enthrall/enthrall = vampire.get_ability(/datum/action/cooldown/spell/pointed/vampire_enthrall)
	TEST_ASSERT_NOTNULL(enthrall, "Dantalion did not get Enthrall.")

	ADD_TRAIT(victim, TRAIT_MINDSHIELD, INNATE_TRAIT)
	TEST_ASSERT(!enthrall.can_enthrall(vampire_mob, victim), "Vampire could enthrall a mindshielded human.")
	REMOVE_TRAIT(victim, TRAIT_MINDSHIELD, INNATE_TRAIT)
	TEST_ASSERT(enthrall.can_enthrall(vampire_mob, victim), "Vampire could not enthrall a normal human.")

	SEND_SIGNAL(vampire_mob, COMSIG_VAMPIRE_ABILITY_ENTHRALL, victim)
	var/datum/antagonist/vampire_thrall/thrall = victim.mind.has_antag_datum(/datum/antagonist/vampire_thrall)
	TEST_ASSERT_NOTNULL(thrall, "Victim did not become a thrall.")
	TEST_ASSERT_EQUAL(thrall.get_master(), vampire, "Thrall has the wrong master.")
	TEST_ASSERT(!victim.affects_vampire(vampire_mob), "Vampire powers affect the vampire's own thrall.")
	TEST_ASSERT(bystander.affects_vampire(vampire_mob), "Vampire powers do not affect a normal human.")
	TEST_ASSERT(!enthrall.can_enthrall(vampire_mob, bystander), "Vampire could go over the thrall cap.")

	vampire_mob.mind.remove_antag_datum(/datum/antagonist/vampire)
	TEST_ASSERT_NULL(victim.mind.has_antag_datum(/datum/antagonist/vampire_thrall), "Thrall was not freed when the master stopped being a vampire.")
	TEST_ASSERT(!HAS_TRAIT(victim, TRAIT_VAMPIRE_LIKE), "Former thrall kept its trait.")

/// Tests the hooks outside of the vampire code: normal food, incompatible species and sleeping in the lair.
/datum/unit_test/vampire/core_hooks

/datum/unit_test/vampire/core_hooks/Run()
	var/mob/living/carbon/human/vampire_mob = allocate_vampire()
	var/datum/antagonist/vampire/vampire = vampire_mob.mind.has_antag_datum(/datum/antagonist/vampire)

	vampire_mob.set_nutrition(NUTRITION_LEVEL_HUNGRY)
	var/old_nutrition = vampire_mob.nutrition
	vampire_mob.adjust_nutrition(50)
	vampire_mob.set_nutrition(NUTRITION_LEVEL_FED)
	TEST_ASSERT_EQUAL(vampire_mob.nutrition, old_nutrition, "Vampire gained nutrition from something other than blood.")
	vampire_mob.adjust_nutrition(50, forced = TRUE)
	TEST_ASSERT_EQUAL(vampire_mob.nutrition, old_nutrition + 50, "Vampire did not gain nutrition when it was forced.")

	var/old_species = vampire_mob.dna.species.type
	vampire_mob.set_species(/datum/species/skeleton)
	TEST_ASSERT_EQUAL(vampire_mob.dna.species.type, old_species, "Vampire turned into a species without blood.")

	var/mob/living/carbon/human/skeleton = allocate_victim()
	skeleton.set_species(/datum/species/skeleton)
	skeleton.mind.add_antag_datum(/datum/antagonist/vampire)
	TEST_ASSERT_NULL(skeleton.mind.has_antag_datum(/datum/antagonist/vampire), "A species without blood became a vampire.")

	var/obj/structure/closet/crate/coffin/vampire/coffin = allocate(/obj/structure/closet/crate/coffin/vampire, run_loc_floor_bottom_left, vampire_mob)
	vampire_mob.forceMove(coffin)
	vampire_mob.adjust_fire_loss(30)
	var/old_fire_loss = vampire_mob.get_fire_loss()
	SEND_SIGNAL(vampire_mob, COMSIG_LIVING_STATUS_SLEEP_TICK, 2)
	TEST_ASSERT(vampire_mob.get_fire_loss() < old_fire_loss, "Sleeping in its own coffin did not heal the vampire.")
	vampire_mob.forceMove(run_loc_floor_bottom_left)

	var/datum/action/cooldown/spell/pointed/vampire_shadow_boxing/boxing = vampire.force_add_ability(/datum/action/cooldown/spell/pointed/vampire_shadow_boxing)
	TEST_ASSERT(boxing.is_valid_target(skeleton), "Shadow Boxing does not accept a living target.")
