/**
 * Stores an uplink item's base telecrystal cost on spawned contraband items
 * so the security contraband intake console can scale payouts by TC value
 * without double-counting loose sub-items packed inside bundles or cig packs.
 *
 * A tc_cost of 0 marks a sub-item that spawned inside a priced parent container.
 */
/datum/element/contraband_tc_value
	element_flags = ELEMENT_BESPOKE
	argument_hash_start_idx = 2
	var/tc_cost = 0

/datum/element/contraband_tc_value/Attach(datum/target, tc_cost = 0)
	. = ..()
	if(!isitem(target))
		return ELEMENT_INCOMPATIBLE
	src.tc_cost = tc_cost
	RegisterSignal(target, COMSIG_SECURITY_COIN_GET_TC, PROC_REF(on_get_tc))

/datum/element/contraband_tc_value/Detach(datum/target)
	UnregisterSignal(target, COMSIG_SECURITY_COIN_GET_TC)
	return ..()

/datum/element/contraband_tc_value/proc/on_get_tc(datum/source, list/out_tc)
	SIGNAL_HANDLER
	out_tc[1] = tc_cost
