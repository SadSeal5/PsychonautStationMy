/// Checks that the power transmission laser sells its charge, pays the departments and cleans up its beam
/datum/unit_test/power_transmission_laser

/datum/unit_test/power_transmission_laser/Run()
	var/turf/laser_turf = run_loc_floor_bottom_left
	// The laser covers 3x3 tiles and faces south, so its terminal sits in the middle of the row north of it
	var/obj/machinery/power/terminal/terminal = allocate(/obj/machinery/power/terminal, locate(laser_turf.x + 1, laser_turf.y + 3, laser_turf.z))
	var/obj/machinery/power/transmission_laser/laser = allocate(/obj/machinery/power/transmission_laser, laser_turf)
	TEST_ASSERT_EQUAL(laser.terminal, terminal, "The laser did not find the terminal behind it")

	var/datum/bank_account/engineering_account = SSeconomy.get_dep_account(ACCOUNT_ENG)
	var/starting_balance = engineering_account.account_balance

	laser.charge = 5 MW
	laser.output_number = 1
	laser.power_format_multi_output = 1 MW
	laser.turned_on = TRUE
	laser.firing = TRUE
	laser.process()

	TEST_ASSERT_EQUAL(laser.total_power, 1 MW, "The laser sold the wrong amount of power")
	TEST_ASSERT_EQUAL(laser.charge, 4 MW, "The laser did not use up the power it sold")
	TEST_ASSERT(laser.total_earnings > 0, "The laser earned nothing")
	TEST_ASSERT(engineering_account.account_balance > starting_balance, "Engineering was not paid")
	TEST_ASSERT(length(laser.laser_effects), "The firing laser has no beam")

	laser.firing = FALSE
	laser.process()
	TEST_ASSERT_EQUAL(length(laser.laser_effects), 0, "The beam stayed after the laser was turned off")

	qdel(terminal)
	TEST_ASSERT_NULL(laser.terminal, "The laser kept a reference to its deleted terminal")
	TEST_ASSERT(laser.machine_stat & BROKEN, "The laser still works without a terminal")
	laser.process()
