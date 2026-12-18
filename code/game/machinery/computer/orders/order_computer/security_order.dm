/// Coins for gear that came from an antagonist (uplinks, spellbooks, cult and heretic powers).
#define SECURITY_COIN_VALUE_ANTAGONIST 50
/// Coins for illegal goods bought from a black market.
#define SECURITY_COIN_VALUE_BLACK_MARKET 25
/// Coins for any other contraband (hacked vendors, contraband crates, drugs and so on).
#define SECURITY_COIN_VALUE_BASIC 5
/// Every earlier turn-in of the same item type this shift multiplies the value by this much.
#define SECURITY_COIN_DIMINISHING_MULTIPLIER 0.75
/// The most security coins one bank account can earn in a shift.
#define SECURITY_COIN_SHIFT_CAP 300

/// Assoc list of item typepath -> how many times that type was turned in at a contraband intake console this shift.
GLOBAL_LIST_EMPTY(security_coin_turn_ins)

/**
 * Security's contraband intake console.
 *
 * Security officers use confiscated contraband on it to destroy it and earn security coins,
 * which they spend on security equipment from the same console. Lethal equipment is only sold at red alert or higher.
 */
/obj/machinery/computer/order_console/security
	name = "contraband intake console"
	desc = "Confiscated contraband goes in, security coins come out. The coins buy security equipment from this very console."
	icon_state = MAP_SWITCH("computer", "/obj/machinery/computer/warrant")
	icon_screen = "security"
	icon_keyboard = "security_key"
	light_color = COLOR_SOFT_RED
	circuit = /obj/item/circuitboard/computer/order_console/security
	cooldown_time = 5 SECONDS
	forced_express = TRUE
	cargo_cost_multiplier = 1
	express_cost_multiplier = 1
	express_tooltip = @{"The console dispenses your purchases right away."}
	credit_type = MONEY_SECURITY_SYMBOL
	radio_channel = RADIO_CHANNEL_SECURITY
	order_categories = list(
		CATEGORY_SECURITY_NONLETHAL,
		CATEGORY_SECURITY_ARMOR,
		CATEGORY_SECURITY_UTILITY,
		CATEGORY_SECURITY_LETHAL,
	)

/obj/machinery/computer/order_console/security/examine(mob/user)
	. = ..()
	. += span_notice("Use confiscated contraband on it to turn it in. Contraband is destroyed, and anything legal stored inside it is returned.")
	. += span_notice("Antagonist gear is worth [SECURITY_COIN_VALUE_ANTAGONIST] coins, black market goods [SECURITY_COIN_VALUE_BLACK_MARKET] and other contraband [SECURITY_COIN_VALUE_BASIC]. \
		The same kind of item is worth less every time it is turned in.")
	. += span_notice("Only security personnel can turn in contraband, and each person can earn up to [SECURITY_COIN_SHIFT_CAP] coins a shift.")
	if(!lethals_available())
		. += span_warning("Lethal equipment is locked until red alert.")
	if(!isliving(user))
		return
	var/mob/living/living_user = user
	var/obj/item/card/id/id_card = living_user.get_idcard(TRUE)
	var/datum/bank_account/account = id_card?.registered_account
	if(account)
		. += span_notice("Your account holds [account.security_points] security coin\s. You can earn [max(SECURITY_COIN_SHIFT_CAP - account.security_points_earned, 0)] more this shift.")

/obj/machinery/computer/order_console/security/item_interaction(mob/living/user, obj/item/tool, list/modifiers)
	. = ..()
	if(.)
		return .
	if(!HAS_TRAIT(tool, TRAIT_CONTRABAND))
		return NONE
	turn_in_contraband(user, tool)
	return ITEM_INTERACT_SUCCESS

/obj/machinery/computer/order_console/security/subtract_points(final_cost, obj/item/card/id/card)
	if(final_cost <= card.registered_account.security_points)
		card.registered_account.security_points -= final_cost
		return TRUE
	return FALSE

/obj/machinery/computer/order_console/security/retrieve_points(obj/item/card/id/id_card)
	return round(id_card.registered_account?.security_points)

/obj/machinery/computer/order_console/security/purchase_items(obj/item/card/id/card, express = FALSE)
	if(!lethals_available())
		for(var/datum/orderable_item/item as anything in grocery_list)
			if(item.category_index == CATEGORY_SECURITY_LETHAL)
				say("Lethal equipment is only available at red alert or higher.")
				return FALSE
	return ..()

/obj/machinery/computer/order_console/security/deliver_express(mob/living/purchaser, list/ordered_paths)
	var/atom/drop_spot = drop_location()
	var/list/item_names = list()
	for(var/atom/movable/path as anything in ordered_paths)
		new path(drop_spot)
		item_names += path::name
	playsound(src, 'sound/machines/machine_vend.ogg', 50, TRUE, extrarange = -3)
	purchaser.log_message("bought [english_list(item_names)] with security coins at [src].", LOG_GAME)

/// Whether lethal equipment can be bought right now.
/obj/machinery/computer/order_console/security/proc/lethals_available()
	return SSsecurity_level.get_current_level_as_number() >= SEC_LEVEL_RED

/**
 * Destroys a piece of contraband and pays security coins for it into the user's account.
 * Legal items stored inside it are dropped next to the console instead.
 * Args:
 * user - The mob turning the contraband in
 * contraband - The item being turned in, must have TRAIT_CONTRABAND
 * Returns TRUE if the contraband was taken.
 */
/obj/machinery/computer/order_console/security/proc/turn_in_contraband(mob/living/user, obj/item/contraband)
	if(machine_stat & (NOPOWER|BROKEN))
		balloon_alert(user, "no power!")
		return FALSE
	var/obj/item/card/id/id_card = user.get_idcard(TRUE)
	var/datum/bank_account/account = id_card?.registered_account
	if(!account)
		say("No bank account detected!")
		return FALSE
	if(!(ACCESS_SECURITY in id_card.GetAccess()))
		say("Access denied. Only security personnel can turn in contraband.")
		return FALSE
	if(contraband.resistance_flags & INDESTRUCTIBLE)
		balloon_alert(user, "can't destroy that!")
		return FALSE
	if(locate(/mob) in contraband.get_all_contents())
		balloon_alert(user, "something is alive in there!")
		return FALSE
	if(!user.transferItemToLoc(contraband, src))
		balloon_alert(user, "can't let go of it!")
		return FALSE

	// Legal things stored inside the contraband go back to the user. Parts built into an item stay and are destroyed with it.
	var/atom/drop_spot = drop_location()
	for(var/obj/item/stored in contraband.get_all_contents() - contraband)
		if(HAS_TRAIT(stored, TRAIT_CONTRABAND) || !stored.loc.atom_storage || !is_held_within(stored, contraband))
			continue
		stored.forceMove(drop_spot)

	// The contraband itself and any contraband stored inside it is paid for.
	var/total_value = 0
	var/list/destroyed_names = list()
	for(var/obj/item/thing in contraband.get_all_contents())
		if(!HAS_TRAIT(thing, TRAIT_CONTRABAND))
			continue
		if(thing != contraband && !thing.loc.atom_storage)
			continue
		total_value += take_coin_value(thing)
		destroyed_names += thing.name

	var/awarded = min(total_value, max(SECURITY_COIN_SHIFT_CAP - account.security_points_earned, 0))
	account.security_points += awarded
	account.security_points_earned += awarded

	user.log_message("turned in [english_list(destroyed_names)] at [src] for [awarded] security coin\s (worth [total_value]).", LOG_GAME)
	SSblackbox.record_feedback("amount", "security_coins_earned", awarded)
	qdel(contraband)

	playsound(src, 'sound/machines/ping.ogg', 50, TRUE)
	if(awarded >= total_value)
		say("Contraband destroyed. [awarded] security coin\s added to [account.account_holder]'s account.")
	else if(awarded > 0)
		say("Contraband destroyed. [awarded] security coin\s added to [account.account_holder]'s account, which has now reached its limit for this shift.")
	else
		say("Contraband destroyed. [account.account_holder]'s account has already reached its security coin limit for this shift.")
	return TRUE

/**
 * Works out how many coins a piece of contraband is worth, and counts it towards diminishing returns for its type.
 * Args:
 * contraband - The item being turned in
 */
/obj/machinery/computer/order_console/security/proc/take_coin_value(obj/item/contraband)
	var/base_value = SECURITY_COIN_VALUE_BASIC
	if(HAS_TRAIT_FROM(contraband, TRAIT_CONTRABAND, ANTAGONIST_GEAR_TRAIT))
		base_value = SECURITY_COIN_VALUE_ANTAGONIST
	else if(HAS_TRAIT_FROM(contraband, TRAIT_CONTRABAND, BLACK_MARKET_TRAIT))
		base_value = SECURITY_COIN_VALUE_BLACK_MARKET

	var/times_turned_in = GLOB.security_coin_turn_ins[contraband.type] || 0
	GLOB.security_coin_turn_ins[contraband.type] = times_turned_in + 1
	return max(1, round(base_value * (SECURITY_COIN_DIMINISHING_MULTIPLIER ** times_turned_in)))

/// Whether thing is somewhere inside container, without passing through a turf on the way.
/obj/machinery/computer/order_console/security/proc/is_held_within(atom/movable/thing, atom/movable/container)
	var/atom/current_loc = thing.loc
	while(ismovable(current_loc))
		if(current_loc == container)
			return TRUE
		current_loc = current_loc.loc
	return FALSE

#undef SECURITY_COIN_VALUE_ANTAGONIST
#undef SECURITY_COIN_VALUE_BLACK_MARKET
#undef SECURITY_COIN_VALUE_BASIC
#undef SECURITY_COIN_DIMINISHING_MULTIPLIER
#undef SECURITY_COIN_SHIFT_CAP
