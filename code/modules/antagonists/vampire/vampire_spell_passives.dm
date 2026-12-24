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
	gain_desc = "You can now choose a vampire specialization to evolve into."

/datum/vampire_passive/grant_spell/lair
	spell_type = /datum/action/cooldown/spell/pointed/vampire_lair
	gain_desc = "You can now create a lair."

/datum/vampire_passive/grant_spell/vamp_claws
	spell_type = /datum/action/cooldown/spell/vampire_vamp_claws
	gain_desc = "You have gained the ability to turn your hands into vampiric claws."

/datum/vampire_passive/grant_spell/blood_tendrils
	spell_type = /datum/action/cooldown/spell/pointed/vampire_blood_tendrils
	gain_desc = "You have gained the ability to summon blood tendrils that slow people in an area of your choice."

/datum/vampire_passive/grant_spell/blood_barrier
	spell_type = /datum/action/cooldown/spell/pointed/vampire_blood_barrier
	gain_desc = "You have gained the ability to raise a crystalline wall of blood between two points. It is easy to destroy, but you can walk through it freely."

/datum/vampire_passive/grant_spell/blood_pool
	spell_type = /datum/action/cooldown/spell/jaunt/ethereal_jaunt/vampire_blood_pool
	gain_desc = "You have gained the ability to turn into a pool of blood, letting you escape your pursuers with great mobility."

/datum/vampire_passive/grant_spell/predator_senses
	spell_type = /datum/action/cooldown/spell/vampire_predator_senses
	gain_desc = "Your senses have sharpened, nobody can hide from you now."

/datum/vampire_passive/grant_spell/blood_eruption
	spell_type = /datum/action/cooldown/spell/aoe/vampire_blood_eruption
	gain_desc = "You have gained the ability to turn pools of blood into weapons against those who stand in them."

/datum/vampire_passive/grant_spell/blood_spill
	spell_type = /datum/action/cooldown/spell/vampire_blood_spill
	gain_desc = "You have gained the ability to tear the very life force out of people and absorb it to heal yourself."

/datum/vampire_passive/grant_spell/cloak
	spell_type = /datum/action/cooldown/spell/vampire_cloak
	gain_desc = "You have gained the Cloak of Darkness ability, which makes you nearly invisible and very agile in the dark."

/datum/vampire_passive/grant_spell/shadow_snare
	spell_type = /datum/action/cooldown/spell/pointed/vampire_shadow_snare
	gain_desc = "You have gained the ability to summon a trap that blinds and ensnares anyone who crosses it, and puts out their lights."

/datum/vampire_passive/grant_spell/soul_anchor
	spell_type = /datum/action/cooldown/spell/vampire_soul_anchor
	gain_desc = "You have gained the ability to remember a point in space and return to it at will. If you do not return on your own within two minutes, you will be forced back."

/datum/vampire_passive/grant_spell/dark_passage
	spell_type = /datum/action/cooldown/spell/pointed/vampire_dark_passage
	gain_desc = "You have gained the ability to teleport a short distance to a tile of your choice."

/datum/vampire_passive/grant_spell/extinguish
	spell_type = /datum/action/cooldown/spell/aoe/vampire_extinguish
	gain_desc = "You have gained the ability to put out nearby light sources."

/datum/vampire_passive/grant_spell/shadow_boxing
	spell_type = /datum/action/cooldown/spell/pointed/vampire_shadow_boxing
	gain_desc = "You have gained the ability to make your shadow fight for you."

/datum/vampire_passive/grant_spell/eternal_darkness
	spell_type = /datum/action/cooldown/spell/vampire_eternal_darkness
	gain_desc = "You have gained the ability to shroud the area around you in darkness. Only the strongest light can pierce your unholy powers."

/datum/vampire_passive/grant_spell/blood_swell
	spell_type = /datum/action/cooldown/spell/vampire_blood_swell
	gain_desc = "You have gained the ability to temporarily increase your resistance to stuns and physical damage."

/datum/vampire_passive/grant_spell/stomp
	spell_type = /datum/action/cooldown/spell/vampire_stomp
	gain_desc = "You have gained the ability to knock people back with a mighty stomp."

/datum/vampire_passive/grant_spell/overwhelming_force
	spell_type = /datum/action/cooldown/spell/vampire_overwhelming_force
	gain_desc = "You have gained the ability to force doors open at the cost of a little blood."

/datum/vampire_passive/grant_spell/blood_rush
	spell_type = /datum/action/cooldown/spell/vampire_blood_rush
	gain_desc = "You have gained the ability to temporarily move at high speed."

/datum/vampire_passive/grant_spell/demonic_grasp
	spell_type = /datum/action/cooldown/spell/pointed/projectile/vampire_demonic_grasp
	gain_desc = "You have gained the ability to ensnare and throw people around with demonic appendages."

/datum/vampire_passive/grant_spell/charge
	spell_type = /datum/action/cooldown/spell/pointed/vampire_charge
	gain_desc = "You can now charge at a target on your screen, dealing massive damage and destroying structures."

/datum/vampire_passive/grant_spell/arena
	spell_type = /datum/action/cooldown/spell/pointed/vampire_arena
	gain_desc = "You can now leap to a target and lock them inside a summoned arena."

/datum/vampire_passive/grant_spell/enthrall
	spell_type = /datum/action/cooldown/spell/pointed/vampire_enthrall
	gain_desc = "You have gained the ability to bend people to your will."

/datum/vampire_passive/grant_spell/commune
	spell_type = /datum/action/cooldown/spell/vampire_commune
	gain_desc = "You have gained the ability to speak with your thralls telepathically."

/datum/vampire_passive/grant_spell/pacify
	spell_type = /datum/action/cooldown/spell/pointed/vampire_pacify
	gain_desc = "You have gained the ability to pacify someone's aggressive tendencies, preventing them from causing physical harm."

/datum/vampire_passive/grant_spell/switch_places
	spell_type = /datum/action/cooldown/spell/pointed/vampire_switch_places
	gain_desc = "You have gained the ability to switch places with a creature of your choice."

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
	gain_desc = "You have gained the ability to raise vampires. This extremely powerful area ability affects all humans near you: vampires and thralls are healed, corpses become vampires, and everyone else is stunned, then brain damaged, then killed."
