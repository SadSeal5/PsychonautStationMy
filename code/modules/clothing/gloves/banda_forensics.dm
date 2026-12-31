/obj/item/clothing/gloves/color/black/forensics
	name = "forensics gloves"
	desc = "High-tech detective gloves engineered to leave no fabric fibers behind on anything you touch. Ideal for keeping a crime scene uncontaminated."
	icon = 'icons/psychonaut/obj/clothing/banda/gloves.dmi'
	worn_icon = 'icons/psychonaut/mob/clothing/banda/gloves.dmi'
	lefthand_file = 'icons/psychonaut/mob/inhands/banda/gloves_lefthand.dmi'
	righthand_file = 'icons/psychonaut/mob/inhands/banda/gloves_righthand.dmi'
	icon_state = "forensics"
	greyscale_config = null
	greyscale_config_worn = null
	greyscale_colors = null
	clothing_traits = list(TRAIT_FIBERLESS_GLOVES)

/obj/item/clothing/gloves/color/black/forensics/examine(mob/user)
	. = ..()
	. += span_notice("Leaves no fabric fibers behind on handled objects.")
