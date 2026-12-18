// Equipment sold for security coins at the contraband intake console.

/datum/orderable_item/security_nonlethal
	category_index = CATEGORY_SECURITY_NONLETHAL

/datum/orderable_item/security_nonlethal/handcuffs
	purchase_path = /obj/item/restraints/handcuffs
	desc = "A pair of standard-issue handcuffs."
	cost_per_order = 5

/datum/orderable_item/security_nonlethal/zipties
	purchase_path = /obj/item/storage/box/zipties
	desc = "A box of disposable zipties for when you run out of cuffs."
	cost_per_order = 10

/datum/orderable_item/security_nonlethal/flash
	purchase_path = /obj/item/assembly/flash/handheld
	desc = "A handheld flash that blinds and disorients suspects."
	cost_per_order = 10

/datum/orderable_item/security_nonlethal/pepper_spray
	purchase_path = /obj/item/reagent_containers/spray/pepper
	desc = "A can of pepper spray for crowd control."
	cost_per_order = 10

/datum/orderable_item/security_nonlethal/energy_bola
	purchase_path = /obj/item/restraints/legcuffs/bola/energy
	desc = "A hardlight bola that entangles the legs of a fleeing suspect."
	cost_per_order = 15

/datum/orderable_item/security_nonlethal/flashbang
	purchase_path = /obj/item/grenade/flashbang
	desc = "A flashbang grenade that stuns everyone nearby who is not protected."
	cost_per_order = 15

/datum/orderable_item/security_nonlethal/power_cell
	purchase_path = /obj/item/stock_parts/power_store/cell/high
	desc = "A high capacity power cell for batons and energy weapons."
	cost_per_order = 15

/datum/orderable_item/security_nonlethal/beanbags
	purchase_path = /obj/item/storage/box/beanbag
	desc = "A box of less-lethal beanbag shotgun shells."
	cost_per_order = 20

/datum/orderable_item/security_nonlethal/rubbershot
	purchase_path = /obj/item/storage/box/rubbershot
	desc = "A box of less-lethal rubbershot shotgun shells."
	cost_per_order = 20

/datum/orderable_item/security_nonlethal/teargas
	purchase_path = /obj/item/storage/box/teargas
	desc = "A box of tear gas grenades for riot control."
	cost_per_order = 40

/datum/orderable_item/security_nonlethal/stun_baton
	purchase_path = /obj/item/melee/baton/security/loaded
	desc = "A stun baton with a power cell already installed."
	cost_per_order = 60

/datum/orderable_item/security_nonlethal/disabler
	purchase_path = /obj/item/gun/energy/disabler
	desc = "A non-lethal energy pistol that tires out its targets."
	cost_per_order = 60

/datum/orderable_item/security_armor
	category_index = CATEGORY_SECURITY_ARMOR

/datum/orderable_item/security_armor/gas_mask
	purchase_path = /obj/item/clothing/mask/gas/sechailer
	desc = "A security gas mask with a built-in sechailer."
	cost_per_order = 10

/datum/orderable_item/security_armor/helmet
	purchase_path = /obj/item/clothing/head/helmet/sec
	desc = "A standard-issue security helmet."
	cost_per_order = 15

/datum/orderable_item/security_armor/vest
	purchase_path = /obj/item/clothing/suit/armor/vest
	desc = "A standard-issue armor vest."
	cost_per_order = 20

/datum/orderable_item/security_armor/bulletproof_helmet
	purchase_path = /obj/item/clothing/head/helmet/alt
	desc = "A helmet that protects well against bullets."
	cost_per_order = 40

/datum/orderable_item/security_armor/riot_helmet
	purchase_path = /obj/item/clothing/head/helmet/toggleable/riot
	desc = "A helmet that protects well against melee attacks."
	cost_per_order = 40

/datum/orderable_item/security_armor/bulletproof_vest
	purchase_path = /obj/item/clothing/suit/armor/bulletproof
	desc = "A vest that protects well against bullets."
	cost_per_order = 50

/datum/orderable_item/security_armor/riot_suit
	purchase_path = /obj/item/clothing/suit/armor/riot
	desc = "A suit of armor that protects well against melee attacks."
	cost_per_order = 50

/datum/orderable_item/security_armor/riot_shield
	purchase_path = /obj/item/shield/riot
	desc = "A shield that blocks melee attacks and thrown objects."
	cost_per_order = 50

/datum/orderable_item/security_armor/ablative_vest
	purchase_path = /obj/item/clothing/suit/armor/laserproof
	desc = "A vest that reflects and absorbs laser fire."
	cost_per_order = 80

/datum/orderable_item/security_utility
	category_index = CATEGORY_SECURITY_UTILITY

/datum/orderable_item/security_utility/evidence_bags
	purchase_path = /obj/item/storage/box/evidence
	desc = "A box of evidence bags."
	cost_per_order = 5

/datum/orderable_item/security_utility/seclite
	purchase_path = /obj/item/flashlight/seclite
	desc = "A sturdy flashlight that can be mounted on some weapons."
	cost_per_order = 5

/datum/orderable_item/security_utility/medkit
	purchase_path = /obj/item/storage/medkit/regular
	desc = "A first aid kit for patching up officers and suspects alike."
	cost_per_order = 20

/datum/orderable_item/security_utility/hud_sunglasses
	purchase_path = /obj/item/clothing/glasses/hud/security/sunglasses
	desc = "Sunglasses with a security HUD built in."
	cost_per_order = 30

/datum/orderable_item/security_utility/tackler_gloves
	purchase_path = /obj/item/clothing/gloves/tackler
	desc = "Gloves that let you tackle suspects to the ground."
	cost_per_order = 30

/datum/orderable_item/security_utility/holobarrier
	purchase_path = /obj/item/holosign_creator/security
	desc = "A projector for holographic barriers that keep crowds out of crime scenes."
	cost_per_order = 40

/datum/orderable_item/security_utility/forensic_scanner
	purchase_path = /obj/item/detective_scanner
	desc = "A scanner that finds fingerprints, fibers and blood on objects."
	cost_per_order = 40

/datum/orderable_item/security_utility/tracking_implants
	purchase_path = /obj/item/storage/box/trackimp
	desc = "A box of tracking implants for keeping tabs on released prisoners."
	cost_per_order = 40

/datum/orderable_item/security_utility/chemical_implants
	purchase_path = /obj/item/storage/box/chemimp
	desc = "A box of remotely triggered chemical implants."
	cost_per_order = 40

/datum/orderable_item/security_utility/security_belt
	purchase_path = /obj/item/storage/belt/security/full
	desc = "A security belt filled with standard officer gear."
	cost_per_order = 60

/datum/orderable_item/security_utility/mindshield_implants
	purchase_path = /obj/item/storage/lockbox/loyalty
	desc = "A lockbox of mindshield implants that protect against brainwashing."
	cost_per_order = 150

/// Only sold at red alert or higher, see [/obj/machinery/computer/order_console/security/proc/lethals_available].
/datum/orderable_item/security_lethal
	category_index = CATEGORY_SECURITY_LETHAL

/datum/orderable_item/security_lethal/New()
	. = ..()
	desc = "Red alert or higher only. [desc]"

/datum/orderable_item/security_lethal/buckshot
	purchase_path = /obj/item/storage/box/lethalshot
	desc = "A box of lethal buckshot shotgun shells."
	cost_per_order = 30

/datum/orderable_item/security_lethal/wt550_magazine
	purchase_path = /obj/item/ammo_box/magazine/wt550m9
	desc = "A spare magazine for the WT-550 autorifle."
	cost_per_order = 30

/datum/orderable_item/security_lethal/laser_gun
	purchase_path = /obj/item/gun/energy/laser
	desc = "A lethal energy rifle."
	cost_per_order = 80

/datum/orderable_item/security_lethal/riot_shotgun
	purchase_path = /obj/item/gun/ballistic/shotgun/riot
	desc = "A pump-action shotgun for the armory."
	cost_per_order = 100

/datum/orderable_item/security_lethal/energy_gun
	purchase_path = /obj/item/gun/energy/e_gun
	desc = "An energy gun that switches between disable and kill modes."
	cost_per_order = 120

/datum/orderable_item/security_lethal/wt550
	purchase_path = /obj/item/gun/ballistic/automatic/wt550
	desc = "A compact autorifle firing 4.6x30mm rounds."
	cost_per_order = 150
