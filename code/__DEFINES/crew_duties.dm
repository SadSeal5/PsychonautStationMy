// Crew duties: small, job based, antagonist-style objectives for regular crew members.

/// Sent to a mob when it does something a crew duty might care about: (event_type, datum/subject)
#define COMSIG_MOB_CREW_DUTY_EVENT "mob_crew_duty_event"

/// Fires a crew duty event on the passed mob. Costs nothing when no duty listens for it.
#define CREW_DUTY_EVENT(user, event_type, subject) SEND_SIGNAL(user, COMSIG_MOB_CREW_DUTY_EVENT, event_type, subject)

// Crew duty event types, passed as the first argument of COMSIG_MOB_CREW_DUTY_EVENT
/// Someone enjoyed a meal the mob made. Subject: the mob who ate it
#define CREW_DUTY_EVENT_SERVED_FOOD "served_food"
/// The mob harvested a plant. Subject: the harvested product, sent once per product
#define CREW_DUTY_EVENT_HARVESTED "harvested"
/// A reaction the mob is responsible for took place. Subject: the /datum/chemical_reaction
#define CREW_DUTY_EVENT_REACTION "reaction"
/// The mob brought someone back from the dead. Subject: the revived mob
#define CREW_DUTY_EVENT_REVIVED "revived"
/// The mob finished an autopsy. Subject: the autopsied mob
#define CREW_DUTY_EVENT_AUTOPSY "autopsy"
/// The mob blessed someone with a holy book. Subject: the blessed mob
#define CREW_DUTY_EVENT_BLESSED "blessed"

/// Shift length counter duties are balanced around. Latejoiners get their counter targets scaled down by how much of it has passed.
#define CREW_DUTY_EXPECTED_ROUND_LENGTH (90 MINUTES)
/// Counter duty targets are never scaled below this fraction of their base value
#define CREW_DUTY_MIN_TARGET_SCALE 0.25
