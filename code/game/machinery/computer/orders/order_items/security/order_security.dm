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

/datum/orderable_item/security_nonlethal/stingbang
	purchase_path = /obj/item/grenade/stingbang
	desc = "A stingbang grenade that blinds and pelts nearby targets with rubber stingballs."
	cost_per_order = 15

/datum/orderable_item/security_nonlethal/pepperball_mag
	purchase_path = /obj/item/ammo_box/magazine/paintball/pepper
	desc = "A spare 20-round magazine of condensed capsaicin pepperballs."
	cost_per_order = 15

/datum/orderable_item/security_nonlethal/beanbags
	purchase_path = /obj/item/storage/box/beanbag
	desc = "A box of less-lethal beanbag shotgun shells."
	cost_per_order = 20

/datum/orderable_item/security_nonlethal/rubbershot
	purchase_path = /obj/item/storage/box/rubbershot
	desc = "A box of less-lethal rubbershot shotgun shells."
	cost_per_order = 20

/datum/orderable_item/security_nonlethal/disabler
	purchase_path = /obj/item/gun/energy/disabler
	desc = "A non-lethal energy pistol that tires out its targets."
	cost_per_order = 20

/datum/orderable_item/security_nonlethal/smoothbore_disabler
	purchase_path = /obj/item/gun/energy/disabler/smoothbore
	desc = "A hand-cranked disabler pistol. Poor accuracy, heavy stamina punch."
	cost_per_order = 25

/datum/orderable_item/security_nonlethal/disabler_smg
	purchase_path = /obj/item/gun/energy/disabler/smg
	desc = "An automatic disabler with higher capacity and slightly weaker beams."
	cost_per_order = 30

/datum/orderable_item/security_nonlethal/stun_baton
	purchase_path = /obj/item/melee/baton/security/loaded
	desc = "A stun baton with a power cell already installed."
	cost_per_order = 35

/datum/orderable_item/security_nonlethal/teargas
	purchase_path = /obj/item/storage/box/teargas
	desc = "A box of tear gas grenades for riot control."
	cost_per_order = 40

/datum/orderable_item/security_nonlethal/cryo_tempgun
	purchase_path = /obj/item/gun/energy/temperature/freeze
	desc = "A cryogenic temperature gun that slows suspects by cooling them down."
	cost_per_order = 50

/datum/orderable_item/security_nonlethal/boomerang
	purchase_path = /obj/item/melee/baton/security/boomerang/loaded
	desc = "An electrified boomerang that stuns on impact and returns to the thrower. Mind the catch."
	cost_per_order = 65

/datum/orderable_item/security_nonlethal/pepperball_gun
	purchase_path = /obj/item/gun/ballistic/automatic/paintball/pepper
	desc = "A marker that fires capsules of condensed capsaicin to disorient unprotected suspects."
	cost_per_order = 70

/datum/orderable_item/security_nonlethal/hybrid_taser
	purchase_path = /obj/item/gun/energy/e_gun/advtaser
	desc = "A dual-mode taser firing short-range wired electrodes and long-range disabler beams."
	cost_per_order = 100

/datum/orderable_item/security_nonlethal/energy_shotgun
	purchase_path = /obj/item/gun/energy/laser/scatter/shotty
	desc = "An energy shotgun with scattered disabler and electrode modes. Requires a mindshield implant."
	cost_per_order = 100

/datum/orderable_item/security_nonlethal/grenade_launcher
	purchase_path = /obj/item/gun/grenadelauncher
	desc = "A pneumatic launcher that holds up to three grenades for crowd control."
	cost_per_order = 110

/datum/orderable_item/security_nonlethal/electrostaff
	purchase_path = /obj/item/melee/baton/security/electrostaff/loaded
	desc = "A two-handed shock staff that can block incoming attacks while powered and wielded."
	cost_per_order = 120

/datum/orderable_item/security_nonlethal/dragnet
	purchase_path = /obj/item/gun/energy/e_gun/dragnet
	desc = "A translocation shotgun that scatters or snares suspects and warps them to a linked beacon."
	cost_per_order = 130

/datum/orderable_item/security_nonlethal/bounty_hook
	purchase_path = /obj/item/gun/magic/hook/bounty
	desc = "A non-lethal chain hook that reels fleeing suspects in and drains stamina."
	cost_per_order = 150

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

/datum/orderable_item/security_armor/tele_shield
	purchase_path = /obj/item/shield/riot/tele
	desc = "A collapsible riot shield that folds down for easier storage."
	cost_per_order = 45

/datum/orderable_item/security_armor/strobe_shield
	purchase_path = /obj/item/shield/riot/flash
	desc = "A riot shield with a mounted flash that blinds attackers on block or activation."
	cost_per_order = 60

/datum/orderable_item/security_armor/ablative_vest
	purchase_path = /obj/item/clothing/suit/armor/laserproof
	desc = "A vest that reflects and absorbs laser fire."
	cost_per_order = 80

/datum/orderable_item/security_armor/nvg_helmet
	purchase_path = /obj/item/clothing/head/helmet/toggleable/nvg
	desc = "A tactical helmet with flip-down night vision goggles. Makes you flash-sensitive while lowered."
	cost_per_order = 100

/datum/orderable_item/security_armor/kite_shield
	purchase_path = /obj/item/shield/kite
	desc = "A sturdy medieval kite shield for stylish crowd control."
	cost_per_order = 35

/datum/orderable_item/security_armor/sec_poncho
	purchase_path = /obj/item/clothing/neck/cloak/sec_poncho
	desc = "A stylish black-and-red reinforced security poncho."
	cost_per_order = 35

/datum/orderable_item/security_armor/roman_shield
	purchase_path = /obj/item/shield/roman
	desc = "A Roman scutum shield bearing the mark of the legion."
	cost_per_order = 40

/datum/orderable_item/security_armor/roman_legionnaire_helmet
	purchase_path = /obj/item/clothing/head/helmet/roman/legionnaire
	desc = "A bronze legionnaire helmet topped with a bold red crest."
	cost_per_order = 40

/datum/orderable_item/security_armor/fancy_cloak
	purchase_path = /obj/item/clothing/neck/cloak/fancy_cloak
	desc = "An ornate antique silk cloak with gold embroidery."
	cost_per_order = 40

/datum/orderable_item/security_armor/knight_helmet_greyscale
	purchase_path = /obj/item/clothing/head/helmet/knight/greyscale
	desc = "A classic medieval knight helmet."
	cost_per_order = 45

/datum/orderable_item/security_armor/sec_bomber
	purchase_path = /obj/item/clothing/suit/armor/vest/bomber
	desc = "A toggleable black armored bomber jacket with a red security stripe."
	cost_per_order = 45

/datum/orderable_item/security_armor/knight_helmet_red
	purchase_path = /obj/item/clothing/head/helmet/knight/red
	desc = "A crimson medieval helmet matching security colors."
	cost_per_order = 50

/datum/orderable_item/security_armor/knight_helmet_blue
	purchase_path = /obj/item/clothing/head/helmet/knight/blue
	desc = "A cobalt medieval helmet for noble enforcers."
	cost_per_order = 50

/datum/orderable_item/security_armor/sec_coat
	purchase_path = /obj/item/clothing/suit/armor/vest/coat
	desc = "A reinforced security greatcoat combining protection and style."
	cost_per_order = 50

/datum/orderable_item/security_armor/sec_caftan
	purchase_path = /obj/item/clothing/suit/armor/vest/caftan
	desc = "A long, fitted armored security caftan."
	cost_per_order = 50

/datum/orderable_item/security_armor/knight_armor_greyscale
	purchase_path = /obj/item/clothing/suit/armor/riot/knight/greyscale
	desc = "A classic suit of medieval plate armour."
	cost_per_order = 55

/datum/orderable_item/security_armor/omon_helmet
	purchase_path = /obj/item/clothing/head/helmet/toggleable/riot/ussp_riot
	desc = "A heavy visored anti-riot helmet made of layered aramid and plasteel."
	cost_per_order = 55

/datum/orderable_item/security_armor/armored_shield
	purchase_path = /obj/item/shield/riot/ussp
	desc = "A reinforced riot shield variant for heavy crowd control."
	cost_per_order = 60

/datum/orderable_item/security_armor/knight_armor_red
	purchase_path = /obj/item/clothing/suit/armor/riot/knight/red
	desc = "Red medieval plate armour offering riot-grade melee protection."
	cost_per_order = 65

/datum/orderable_item/security_armor/knight_armor_blue
	purchase_path = /obj/item/clothing/suit/armor/riot/knight/blue
	desc = "Blue medieval plate armour offering riot-grade melee protection."
	cost_per_order = 65

/datum/orderable_item/security_armor/omon_armor
	purchase_path = /obj/item/clothing/suit/armor/riot/ussp_riot
	desc = "Heavy tactical anti-riot armor designed for close-quarters disturbances."
	cost_per_order = 65

/datum/orderable_item/security_armor/tactical_helmet
	purchase_path = /obj/item/clothing/head/helmet/specops
	desc = "A lightweight tactical helmet built to deflect shrapnel and small-arms fire."
	cost_per_order = 65

/datum/orderable_item/security_armor/tactical_chestplate
	purchase_path = /obj/item/clothing/suit/armor/vest/specops
	desc = "A modular tactical chestplate with heavy torso protection."
	cost_per_order = 75

/datum/orderable_item/security_armor/armored_parka
	purchase_path = /obj/item/clothing/suit/armor/vest/specops/parka
	desc = "A warm silver-accented parka worn over a modular armored vest."
	cost_per_order = 75

/datum/orderable_item/security_armor/omon_shield
	purchase_path = /obj/item/shield/riot/flash/ussp
	desc = "An armored strobe shield with a built-in flash for disorienting attackers."
	cost_per_order = 75

/datum/orderable_item/security_armor/brown_longcoat
	purchase_path = /obj/item/clothing/suit/armor/vest/parka_long_brown
	desc = "A warm brown armored longcoat covering torso, arms, and legs."
	cost_per_order = 80

/datum/orderable_item/security_armor/justice_helmet
	purchase_path = /obj/item/clothing/head/helmet/toggleable/justice
	desc = "The legendary flashing siren helmet. WEEEEOOO!"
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

/datum/orderable_item/security_utility/c38_trac
	purchase_path = /obj/item/ammo_box/speedloader/c38/trac
	desc = "A .38 speedloader of tracking rounds that embed a locator implant on hit."
	cost_per_order = 20

/datum/orderable_item/security_utility/c38_iceblox
	purchase_path = /obj/item/ammo_box/speedloader/c38/iceblox
	desc = "A .38 speedloader of cryogenic rounds that chill struck targets."
	cost_per_order = 20

/datum/orderable_item/security_utility/hud_sunglasses
	purchase_path = /obj/item/clothing/glasses/hud/security/sunglasses
	desc = "Sunglasses with a security HUD built in."
	cost_per_order = 30

/datum/orderable_item/security_utility/tackler_gloves
	purchase_path = /obj/item/clothing/gloves/tackler
	desc = "Gloves that let you tackle suspects to the ground."
	cost_per_order = 30

/datum/orderable_item/security_utility/forensics_gloves
	purchase_path = /obj/item/clothing/gloves/color/black/forensics
	desc = "Detective gloves engineered to leave no fabric fibers behind at crime scenes."
	cost_per_order = 40

/datum/orderable_item/security_utility/dragnet_beacon
	purchase_path = /obj/item/dragnet_beacon
	desc = "A translocation beacon that sets the destination for linked DRAGnet snare rounds."
	cost_per_order = 40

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

/datum/orderable_item/security_utility/rocket_gloves
	purchase_path = /obj/item/clothing/gloves/tackler/rocket
	desc = "High-risk, high-reward gloves that launch you across hallways into a tackle."
	cost_per_order = 45

/datum/orderable_item/security_utility/gorilla_gloves
	purchase_path = /obj/item/clothing/gloves/tackler/combat
	desc = "Reinforced fireproof combat gloves that improve tackle takedowns."
	cost_per_order = 55

/datum/orderable_item/security_utility/security_belt
	purchase_path = /obj/item/storage/belt/security/full
	desc = "A security belt filled with standard officer gear."
	cost_per_order = 60

/datum/orderable_item/security_utility/forcefield_projector
	purchase_path = /obj/item/forcefield_projector
	desc = "An experimental projector capable of deploying up to three remote energy barriers."
	cost_per_order = 65

/datum/orderable_item/security_utility/race_gloves
	purchase_path = /obj/item/clothing/gloves/race
	desc = "Finely tuned competition gloves that enable rapid double-tap shooting."
	cost_per_order = 90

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

/datum/orderable_item/security_lethal/eg_14
	purchase_path = /obj/item/gun/energy/eg_14
	desc = "A prestigious energy revolver with disable and kill modes and improved balance."
	cost_per_order = 180
