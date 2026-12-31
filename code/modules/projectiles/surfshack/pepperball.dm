/obj/projectile/paintball/pepper
	name = "pepperball"
	icon = 'icons/psychonaut/obj/weapons/guns/surfshack/projectiles.dmi'
	icon_state = "paintball"
	color = "#B31008"
	damage = 0
	hitsound = 'sound/items/weapons/throwtap.ogg'

/obj/projectile/paintball/pepper/Initialize(mapload)
	. = ..()
	create_reagents(10, NO_REACT)
	reagents.add_reagent(/datum/reagent/consumable/condensedcapsaicin, 10)

/obj/projectile/paintball/pepper/on_hit(atom/target, blocked = 0, pierce_hit)
	if(blocked != 100)
		. = ..()
		reagents.expose(target, methods = VAPOR|TOUCH)
		return BULLET_ACT_HIT

	. = ..()
	reagents.flags &= ~(NO_REACT)
	reagents.handle_reactions()
	return BULLET_ACT_HIT

/obj/item/ammo_casing/paintball/pepper
	name = "pepperball"
	desc = "A ball filled with condensed capsaicin. Used by Security forces for riot control and non-lethal takedowns."
	caliber = CALIBER_PAINTBALL
	projectile_type = /obj/projectile/paintball/pepper
	icon = 'icons/psychonaut/obj/weapons/guns/surfshack/ammo.dmi'
	icon_state = "ball"
	color = "#B31008"
	custom_materials = list(/datum/material/plastic = SMALL_MATERIAL_AMOUNT * 5)
	harmful = FALSE

/obj/item/ammo_casing/paintball/pepper/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/caseless)

/obj/item/ammo_box/magazine/paintball/pepper
	name = "pepperball magazine"
	desc = "A magazine for pepperball guns. Filled with pepperballs used for riot control and non-lethal takedowns."
	icon = 'icons/psychonaut/obj/weapons/guns/surfshack/ammo.dmi'
	icon_state = "pepperball"
	base_icon_state = "pepperball"
	ammo_type = /obj/item/ammo_casing/paintball/pepper
	caliber = CALIBER_PAINTBALL
	max_ammo = 20
	multiple_sprites = AMMO_BOX_ONE_SPRITE

/obj/item/gun/ballistic/automatic/paintball/pepper
	name = "\improper Pepperball Gun"
	desc = "A non-lethal pepperball gun engineered to fire capsules of condensed capsaicin that disorient and incapacitate unprotected targets. Essentially a repurposed paintball marker with an obstructive magazine."
	icon = 'icons/psychonaut/obj/weapons/guns/surfshack/ballistic.dmi'
	icon_state = "pepperball"
	accepted_magazine_type = /obj/item/ammo_box/magazine/paintball/pepper
	spawn_magazine_type = /obj/item/ammo_box/magazine/paintball/pepper
	actions_types = list()
	burst_size = 1
	fire_delay = 0
	can_suppress = FALSE
	mag_display = TRUE
	empty_indicator = TRUE
	special_mags = TRUE
	fire_sound = 'sound/items/weapons/gun/pistol/shot_suppressed.ogg'
	fire_sound_volume = 50
