/// Every crew duty that can be handed out has jobs, a name and text, and is registered for its jobs
/datum/unit_test/crew_duty_definitions

/datum/unit_test/crew_duty_definitions/Run()
	for(var/datum/crew_duty/duty_type as anything in valid_subtypesof(/datum/crew_duty))
		var/datum/crew_duty/duty = allocate(duty_type)
		TEST_ASSERT(length(duty.job_types), "[duty_type] has no job_types, so it can never be handed out")
		TEST_ASSERT(duty.explanation_text || duty.explanation_template, "[duty_type] has no explanation text")
		for(var/job_type in duty.job_types)
			TEST_ASSERT(ispath(job_type, /datum/job), "[duty_type] lists [job_type], which is not a job")
			var/registered = FALSE
			for(var/datum/crew_duty/prototype as anything in SScrew_duties.duty_prototypes_by_job[job_type])
				if(prototype.type == duty_type)
					registered = TRUE
					break
			TEST_ASSERT(registered, "[duty_type] is not registered for [job_type]")
		if(duty.explanation_template)
			duty.target_amount = 7
			duty.update_explanation_text()
			TEST_ASSERT(findtext(duty.explanation_text, "7"), "[duty_type] explanation template does not show its target")

/// The janitor's blood duty only counts large blood pools, and only in its area
/datum/unit_test/crew_duty_clean_area

/datum/unit_test/crew_duty_clean_area/Run()
	var/area/test_area = get_area(run_loc_floor_bottom_left)
	var/datum/crew_duty/clean_area/duty = allocate(/datum/crew_duty/clean_area)
	duty.target_area_type = test_area.type

	TEST_ASSERT(duty.check_completion(), "Clean area duty failed with no blood around")

	allocate(/obj/effect/decal/cleanable/blood/drip, run_loc_floor_bottom_left)
	allocate(/obj/effect/decal/cleanable/blood/footprints, run_loc_floor_bottom_left)
	TEST_ASSERT(duty.check_completion(), "Clean area duty failed because of small blood decals, which should not count")

	var/obj/effect/decal/cleanable/blood/pool = allocate(/obj/effect/decal/cleanable/blood, run_loc_floor_top_right)
	TEST_ASSERT_EQUAL(duty.count_large_blood_pools(), 1, "Clean area duty did not count exactly one blood pool")
	TEST_ASSERT(!duty.check_completion(), "Clean area duty succeeded with a pool of blood in the area")

	duty.allowed_pools = 1
	TEST_ASSERT(duty.check_completion(), "Clean area duty failed with exactly the allowed amount of blood pools")
	duty.allowed_pools = 0

	qdel(pool)
	TEST_ASSERT(duty.check_completion(), "Clean area duty failed after the blood pool was cleaned")

/// Counter duties count events from their owner's current body, count unique keys once, and follow mind transfers
/datum/unit_test/crew_duty_counter

/datum/unit_test/crew_duty_counter/Run()
	var/mob/living/carbon/human/consistent/botanist = allocate(/mob/living/carbon/human/consistent)
	botanist.mind_initialize()
	var/datum/crew_duty/counter/harvest_variety/duty = allocate(/datum/crew_duty/counter/harvest_variety)
	duty.on_assign(botanist.mind, SSjob.get_job_type(/datum/job/botanist))
	duty.target_amount = 2

	var/obj/item/food/grown/apple = allocate(/obj/item/food/grown/apple)
	var/obj/item/food/grown/apple/another_apple = allocate(/obj/item/food/grown/apple)
	var/obj/item/food/grown/banana = allocate(/obj/item/food/grown/banana)

	CREW_DUTY_EVENT(botanist, CREW_DUTY_EVENT_HARVESTED, apple)
	CREW_DUTY_EVENT(botanist, CREW_DUTY_EVENT_HARVESTED, another_apple)
	TEST_ASSERT_EQUAL(duty.get_progress(), 1, "Harvesting the same kind of produce twice counted more than once")
	TEST_ASSERT(!duty.check_completion(), "Counter duty completed before reaching its target")

	// Events of other types are ignored
	CREW_DUTY_EVENT(botanist, CREW_DUTY_EVENT_BLESSED, banana)
	TEST_ASSERT_EQUAL(duty.get_progress(), 1, "Counter duty counted an unrelated event")

	// Move to a new body, the duty should follow
	var/mob/living/carbon/human/consistent/new_body = allocate(/mob/living/carbon/human/consistent)
	botanist.mind.transfer_to(new_body)
	CREW_DUTY_EVENT(botanist, CREW_DUTY_EVENT_HARVESTED, banana)
	TEST_ASSERT_EQUAL(duty.get_progress(), 1, "Counter duty still counted events from the owner's old body")
	CREW_DUTY_EVENT(new_body, CREW_DUTY_EVENT_HARVESTED, banana)
	TEST_ASSERT_EQUAL(duty.get_progress(), 2, "Counter duty did not follow its owner into a new body")
	TEST_ASSERT(duty.check_completion(), "Counter duty did not complete after reaching its target")

/// The subsystem hands out duties for the right job, and the round end report only thanks those who succeeded
/datum/unit_test/crew_duty_assignment

/datum/unit_test/crew_duty_assignment/Run()
	var/mob/living/carbon/human/consistent/janitor = allocate(/mob/living/carbon/human/consistent)
	janitor.mind_initialize()
	janitor.mind.name = "Unit Test Janitor"
	var/datum/job/janitor_job = SSjob.get_job_type(/datum/job/janitor)

	var/datum/crew_duty/duty = SScrew_duties.assign_duty(janitor.mind, janitor_job)
	TEST_ASSERT_NOTNULL(duty, "The janitor did not get a crew duty")
	TEST_ASSERT(duty.type in janitor_job_duties(), "The janitor got a duty that is not a janitor duty: [duty.type]")
	TEST_ASSERT_NULL(SScrew_duties.assign_duty(janitor.mind, janitor_job), "A mind got a second crew duty")
	TEST_ASSERT_NOTNULL(janitor.mind.memories[/datum/memory/key/crew_duty], "The janitor's duty was not added to their memories")

	duty.completed = TRUE
	TEST_ASSERT(findtext(SScrew_duties.get_roundend_report(), "Unit Test Janitor"), "A crew member who completed their duty was not thanked")
	duty.completed = FALSE
	TEST_ASSERT(!findtext(SScrew_duties.get_roundend_report() || "", "Unit Test Janitor"), "A crew member who failed their duty was thanked")

	SScrew_duties.remove_duty(janitor.mind)
	TEST_ASSERT_NULL(SScrew_duties.duties_by_mind[janitor.mind], "Removing a crew duty did not remove it from the subsystem")
	TEST_ASSERT_NULL(janitor.mind.memories[/datum/memory/key/crew_duty], "Removing a crew duty did not remove its memory")

/datum/unit_test/crew_duty_assignment/proc/janitor_job_duties()
	var/list/types = list()
	for(var/datum/crew_duty/prototype as anything in SScrew_duties.duty_prototypes_by_job[/datum/job/janitor])
		types += prototype.type
	return types
