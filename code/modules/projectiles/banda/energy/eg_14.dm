/obj/item/gun/energy/eg_14
	name = "EG-14 advanced energy revolver"
	desc = "An advanced energy pistol. It looks stylish, and its design makes it a little better as a melee weapon. \
		The mode switch has two positions: \"disable\" and \"kill\"."
	cell_type = /obj/item/stock_parts/power_store/cell/hos_gun
	icon = 'icons/psychonaut/obj/weapons/guns/banda/ranged/energy.dmi'
	icon_state = "bsgun"
	lefthand_file = 'icons/psychonaut/obj/weapons/guns/banda/ranged/inhands/energy/lefthand.dmi'
	righthand_file = 'icons/psychonaut/obj/weapons/guns/banda/ranged/inhands/energy/righthand.dmi'
	inhand_icon_state = null
	force = 7
	ammo_type = list(/obj/item/ammo_casing/energy/disabler/hos, /obj/item/ammo_casing/energy/laser/hos)
	ammo_x_offset = 2
	modifystate = TRUE

/obj/item/gun/energy/eg_14/examine_more(mob/user)
	. = ..()
	. += {"
		The EG-14 is Shellguard Munitions' premium offering on the energy weapons market.
		It matches or exceeds the EG-7 in every respect, keeping the same rate of fire, stopping power and battery capacity.
		In addition, thanks to improved ergonomics and weight distribution, the EG-14 is better suited for use as an improvised
		melee weapon, all in a compact pistol format.

		The revolver cylinder really does rotate with every shot, and it can be spun just like the cylinder of a ballistic revolver.
		However, this has no effect on the weapon's function and was added purely for decoration.

		The EG-14's price puts it out of reach for a large part of the market, but it is in high demand among bodyguards and bounty hunters.
	"}

/obj/item/gun/energy/eg_14/add_seclight_point()
	AddComponent( \
		/datum/component/seclite_attachable, \
		light_overlay_icon = 'icons/obj/weapons/guns/flashlights.dmi', \
		light_overlay = "flight", \
		overlay_x = 19, \
		overlay_y = 10, \
	)
