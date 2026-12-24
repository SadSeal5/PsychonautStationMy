/// A progression passive that grants and owns one vampire spell action.
/datum/vampire_passive/grant_spell
	var/spell_type
	var/datum/weakref/vampire_ref
	var/datum/weakref/granted_spell_ref

/datum/vampire_passive/grant_spell/on_apply(datum/antagonist/vampire/vampire)
	. = ..()
	if(!spell_type)
		return
	vampire_ref = WEAKREF(vampire)
	var/datum/action/cooldown/spell/spell = vampire.force_add_ability(spell_type)
	granted_spell_ref = WEAKREF(spell)

/datum/vampire_passive/grant_spell/proc/get_granted_spell() as /datum/action/cooldown/spell
	return granted_spell_ref?.resolve()

/datum/vampire_passive/grant_spell/Destroy(force, ...)
	var/datum/antagonist/vampire/vampire = vampire_ref?.resolve()
	var/datum/action/cooldown/spell/spell = granted_spell_ref?.resolve()
	if(vampire && spell && !QDELETED(spell))
		vampire.remove_ability(spell)
	vampire_ref = null
	granted_spell_ref = null
	return ..()

/datum/vampire_passive/grant_spell/rejuvenate
	spell_type = /datum/action/cooldown/spell/vampire_rejuvenate
	gain_desc = "You can now use Rejuvenate."

/datum/vampire_passive/grant_spell/glare
	spell_type = /datum/action/cooldown/spell/aoe/vampire_glare
	gain_desc = "You can now use Glare."


/datum/vampire_passive/unlock_specialization
	gain_desc = "You can now choose a vampiric specialization to evolve into."

/datum/vampire_passive/grant_spell/lair
	spell_type = /datum/action/cooldown/spell/pointed/vampire_lair
	gain_desc = "You can now create a lair."

/datum/vampire_passive/grant_spell/vamp_claws
	spell_type = /datum/action/cooldown/spell/vampire_vamp_claws
	gain_desc = "You have gained the ability to turn your hands into vampiric claws."

/datum/vampire_passive/grant_spell/blood_tendrils
	spell_type = /datum/action/cooldown/spell/pointed/vampire_blood_tendrils
	gain_desc = "You have gained the ability to summon blood tendrils that slow people in a targeted area."

/datum/vampire_passive/grant_spell/blood_barrier
	spell_type = /datum/action/cooldown/spell/pointed/vampire_blood_barrier
	gain_desc = "You have gained the ability to summon a crystalline wall of blood between two points. The barrier is easily destroyed, but you can walk through it freely."

/datum/vampire_passive/grant_spell/blood_pool
	spell_type = /datum/action/cooldown/spell/jaunt/ethereal_jaunt/vampire_blood_pool
	gain_desc = "You have gained the ability to turn into a pool of blood, letting you evade pursuers with great mobility."

/datum/vampire_passive/grant_spell/predator_senses
	spell_type = /datum/action/cooldown/spell/vampire_predator_senses
	gain_desc = "Your senses are heightened, nobody can hide from you now."

/datum/vampire_passive/grant_spell/blood_eruption
	spell_type = /datum/action/cooldown/spell/aoe/vampire_blood_eruption
	gain_desc = "You have gained the ability to weaponise pools of blood to damage those who stand on them."

/datum/vampire_passive/grant_spell/blood_spill
	spell_type = /datum/action/cooldown/spell/vampire_blood_spill
	gain_desc = "You have gained the ability to rip the very life force out of people and absorb it, healing you."

/datum/vampire_passive/grant_spell/cloak
	spell_type = /datum/action/cooldown/spell/vampire_cloak
	gain_desc = "You have gained the Cloak of Darkness ability, which makes you nearly invisible and very agile in the dark."

/datum/vampire_passive/grant_spell/shadow_snare
	spell_type = /datum/action/cooldown/spell/pointed/vampire_shadow_snare
	gain_desc = "You have gained the ability to summon a trap that blinds and ensnares whoever crosses it, and puts out their lights."

/datum/vampire_passive/grant_spell/soul_anchor
	spell_type = /datum/action/cooldown/spell/vampire_soul_anchor
	gain_desc = "You have gained the ability to save a point in space and teleport back to it at will. If you do not return willingly within two minutes, you will be forced back."

/datum/vampire_passive/grant_spell/dark_passage
	spell_type = /datum/action/cooldown/spell/pointed/vampire_dark_passage
	gain_desc = "You have gained the ability to move a short distance to a chosen turf."

/datum/vampire_passive/grant_spell/extinguish
	spell_type = /datum/action/cooldown/spell/aoe/vampire_extinguish
	gain_desc = "You have gained the ability to snuff out nearby light sources."

/datum/vampire_passive/grant_spell/shadow_boxing
	spell_type = /datum/action/cooldown/spell/pointed/vampire_shadow_boxing
	gain_desc = "You have gained the ability to make your shadow fight for you."

/datum/vampire_passive/grant_spell/eternal_darkness
	spell_type = /datum/action/cooldown/spell/vampire_eternal_darkness
	gain_desc = "You have gained the ability to shroud the area around you in darkness. Only the strongest of lights can pierce your unholy powers."

/datum/vampire_passive/grant_spell/blood_swell
	spell_type = /datum/action/cooldown/spell/vampire_blood_swell
	gain_desc = "You have gained the ability to temporarily resist stuns and physical damage."

/datum/vampire_passive/grant_spell/stomp
	spell_type = /datum/action/cooldown/spell/vampire_stomp
	gain_desc = "You have gained the ability to knock people back with a powerful stomp."

/datum/vampire_passive/grant_spell/overwhelming_force
	spell_type = /datum/action/cooldown/spell/vampire_overwhelming_force
	gain_desc = "You have gained the ability to force doors open at a small blood cost."

/datum/vampire_passive/grant_spell/blood_rush
	spell_type = /datum/action/cooldown/spell/vampire_blood_rush
	gain_desc = "You have gained the ability to temporarily move at high speeds."

/datum/vampire_passive/grant_spell/demonic_grasp
	spell_type = /datum/action/cooldown/spell/pointed/projectile/vampire_demonic_grasp
	gain_desc = "You have gained the ability to snare and disrupt people with demonic appendages."

/datum/vampire_passive/grant_spell/charge
	spell_type = /datum/action/cooldown/spell/pointed/vampire_charge
	gain_desc = "You can now charge at a target on screen, dealing massive damage and destroying structures."

/datum/vampire_passive/grant_spell/arena
	spell_type = /datum/action/cooldown/spell/pointed/vampire_arena
	gain_desc = "You can now leap to a target and trap them in a conjured arena."

/datum/vampire_passive/grant_spell/enthrall
	spell_type = /datum/action/cooldown/spell/pointed/vampire_enthrall
	gain_desc = "You have gained the ability to thrall people to your will."

/datum/vampire_passive/grant_spell/commune
	spell_type = /datum/action/cooldown/spell/vampire_commune
	gain_desc = "You have gained the ability to commune with your thralls telepathically."

/datum/vampire_passive/grant_spell/pacify
	spell_type = /datum/action/cooldown/spell/pointed/vampire_pacify
	gain_desc = "You have gained the ability to pacify someone's harmful tendencies, preventing them from doing any physical harm."

/datum/vampire_passive/grant_spell/switch_places
	spell_type = /datum/action/cooldown/spell/pointed/vampire_switch_places
	gain_desc = "You have gained the ability to switch places with a targeted mob."

/datum/vampire_passive/grant_spell/decoy
	spell_type = /datum/action/cooldown/spell/vampire_decoy
	gain_desc = "You have gained the ability to turn invisible and create decoy illusions."

/datum/vampire_passive/grant_spell/rally_thralls
	spell_type = /datum/action/cooldown/spell/aoe/vampire_rally_thralls
	gain_desc = "You have gained the ability to remove all incapacitating effects from nearby thralls."

/datum/vampire_passive/grant_spell/blood_bond
	spell_type = /datum/action/cooldown/spell/vampire_blood_bond
	gain_desc = "You have gained the ability to share damage between you and your thralls."

/datum/vampire_passive/grant_spell/hysteria
	spell_type = /datum/action/cooldown/spell/aoe/vampire_hysteria
	gain_desc = "You have gained the ability to briefly blind everyone nearby, then make them see each other as random animals."

/datum/vampire_passive/grant_spell/raise_vampires
	spell_type = /datum/action/cooldown/spell/aoe/vampire_raise_vampires
	gain_desc = "You have gained the ability to Raise Vampires. This extremely powerful area of effect ability affects all humans near you. Vampires and thralls are healed. Corpses become vampires. Others are stunned, then brain damaged, then killed."
