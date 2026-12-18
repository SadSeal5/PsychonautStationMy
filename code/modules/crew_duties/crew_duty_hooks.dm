// Small helpers called from the rest of the code to feed crew duty events.

/// Tells whoever made this food (see TRAIT_HANDMADE) that the passed mob enjoyed it
/datum/component/edible/proc/credit_crew_duty_chefs(mob/living/eater)
	var/atom/owner = parent
	for(var/source in GET_TRAIT_SOURCES(owner, TRAIT_HANDMADE))
		var/datum/mind/chef_mind = locate(source)
		if(!istype(chef_mind) || chef_mind == eater.mind || isnull(chef_mind.current))
			continue
		CREW_DUTY_EVENT(chef_mind.current, CREW_DUTY_EVENT_SERVED_FOOD, eater)

/**
 * Credits a reaction to whoever is responsible for it: the mob holding the container,
 * or else the last one to touch it (like someone who put a beaker into a dispenser).
 * Reactions inside mobs and their organs are ignored.
 */
/datum/reagents/proc/credit_crew_duty_reaction(datum/chemical_reaction/reaction)
	var/atom/holder_atom = my_atom
	if(!isatom(holder_atom) || ismob(holder_atom) || isorgan(holder_atom))
		return
	var/mob/responsible
	if(ismob(holder_atom.loc))
		responsible = holder_atom.loc
	else if(holder_atom.fingerprintslast)
		responsible = get_mob_by_ckey(holder_atom.fingerprintslast)
	if(isnull(responsible))
		return
	CREW_DUTY_EVENT(responsible, CREW_DUTY_EVENT_REACTION, reaction)
