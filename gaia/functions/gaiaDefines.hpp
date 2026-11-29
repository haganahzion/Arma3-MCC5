// GAIA constants for vehicles and contact recovery. Mission makers tune the CBA settings in
// mcc/settings/gaiaSettings.sqf (MCC_GAIA_rideDistance, MCC_GAIA_dismountDistance, MCC_GAIA_rideSearchRadius);
// the *_DEFAULT values here are the fallbacks when a setting is missing and must match the setting defaults.
// Include from a function folder with: #include "..\gaiaDefines.hpp"

//------------------------------ Vehicles ------------------------------
// Seconds between two vehicle ticks of the same group
#define GAIA_VEH_TICK_INTERVAL		5

// Setting fallbacks (meters)
#define GAIA_RIDE_DIST_DEFAULT		500
#define GAIA_DISMOUNT_DIST_DEFAULT	400
#define GAIA_RIDE_SEARCH_DEFAULT	300

// A ride is only taken when it saves at least this much walking past the dismount point (meters)
#define GAIA_RIDE_MIN_DRIVE			200
// Share of the group's AI a vehicle must carry; the AI that don't fit walk on as their own GAIA group
#define GAIA_RIDE_MIN_FILL			0.6
// Kinds searched for a ride; static weapons are filtered out
#define GAIA_RIDE_KINDS				["LandVehicle"]
// locked value that keeps the AI out (0 unlocked, 1 default, 2 locked, 3 locked for players only)
#define GAIA_RIDE_LOCKED			2
#define GAIA_RIDE_MIN_FUEL			0.1
#define GAIA_REMOUNT_MIN_FUEL		0.05
// Seconds the AI wait for everyone to get in; then stragglers are left behind (players) or walk as their own group (AI)
#define GAIA_RIDE_BOARD_TIMEOUT		90
// Seat roles in the order passengers fill them (the driver is picked first)
#define GAIA_RIDE_SEAT_ORDER		["cargo", "turret", "gunner", "commander"]

// Vehicle ticks without contact before a group gets back in after a fight
#define GAIA_CALM_TICKS				3
// Re-mount only when the objective is further than max(dismount distance x 2, this) (meters)
#define GAIA_REMOUNT_MIN_DIST		800

// Stuck vehicle: must get this much closer (meters) within this time (seconds), at most this many re-paths
#define GAIA_STUCK_PROGRESS			100
#define GAIA_STUCK_TIME				90
#define GAIA_STUCK_TRIES			3
// After giving up on a stuck vehicle, no new ride for this long (seconds)
#define GAIA_NO_RIDE_COOLDOWN		300

// Group variables copied to the walking group when a group splits
#define GAIA_SPLIT_VARS				["GAIA_ZONE_INTEND", "GAIA_followTasks", "GAIA_followTask", "GAIA_taskMarch", "GAIA_noVehicles", "mcc_gaia_cache"]

//------------------------------ Contact ------------------------------
// Contact: an enemy known within this radius (meters) with information younger than this (seconds)
#define GAIA_CONTACT_RADIUS			500
#define GAIA_CONTACT_MAX_AGE		60
// Seconds between two contact checks of the same group
#define GAIA_CONTACT_TICK_INTERVAL	5
// Seconds without contact before a group counts as out of the fight and goes back to its own job
#define GAIA_CONTACT_CLEAR_TIME		30
// Seconds after GAIA calmed a group down in which COMBAT behaviour alone is not counted as contact
#define GAIA_CONTACT_CALM_COOLDOWN	90
// Behaviour a group gets back after the fight when it is still in COMBAT
#define GAIA_CONTACT_CALM_BEHAVIOUR	"AWARE"
// Orders that come from contact (attack, flank, support by fire and hold all use "DoAttack")
#define GAIA_CONTACT_ORDERS			["DoAttack", "DoClear"]
// Task-following groups only take on fights this close to them (meters) unless the fight is in their task zone
#define GAIA_CHASE_LIMIT			250

//------------------------------ Task march ------------------------------
// A task-following group "marches" until it reaches its task. While marching GAIA gives it no other orders
// (no attacks on other fights, no clear spots, no transport, no order timeouts) and it keeps its formation.
// Arrived: leader this close to the task (meters) or inside the task zone
#define GAIA_TASK_ARRIVE_RADIUS		150
// An arrived group that ends up this far from the task (meters) and outside the task zone marches back
#define GAIA_TASK_LEAVE_RADIUS		400
// Task zone size made around a task when no zone covers it (meters)
#define GAIA_TASK_ZONE_SIZE			[200, 200]
// An existing zone within this distance of the task is used for it (meters)
#define GAIA_TASK_ZONE_SEARCH		400
// The march waypoint must end this close to the task, else it is set again (meters)
#define GAIA_MARCH_WP_TOLERANCE		100
#define GAIA_MARCH_WP_RADIUS		30
// Marching: return fire, keep formation (RED would let every soldier run off after targets)
#define GAIA_MARCH_COMBAT_MODE		"YELLOW"
#define GAIA_MARCH_SPEED			"NORMAL"
#define GAIA_MARCH_BEHAVIOUR		"AWARE"
// Enemies known this close (meters) make a marching group fight properly (engine combat mode on)
#define GAIA_MARCH_ENGAGE_RADIUS	150
// Seconds without close enemies before a marching group goes back to marching mode
#define GAIA_MARCH_CALM_TIME		20
// Not this much closer (meters) in this time (seconds) on foot: set the march again (new path)
#define GAIA_MARCH_PROGRESS			50
#define GAIA_MARCH_STUCK_TIME		120

//------------------------------ Targets ------------------------------
// Machine id of the server (remoteExecutedOwner / setVariable target)
#define GAIA_SERVER_OWNER			2
// Only targets known with a position accuracy below this count
#define GAIA_TARGET_MAX_ACCURACY	18
// A side counts as enemy below this friendship value
#define GAIA_ENEMY_FRIENDSHIP		0.6
// Headless client: seconds between two target reports of the same group to the server
#define GAIA_HC_TARGET_INTERVAL		15
// Group variable that holds the last target report of a headless client group
#define GAIA_HC_TARGETS_VAR			"GAIA_HC_TARGETS"
// Per side object variable with the target info [time, position, accuracy] (+ GAIA_fnc_sideSuffix)
#define GAIA_TARGET_INFO_VAR		"GAIA_TargetInfo_"
// Per side object flag and missionNamespace list of objects that hold target info (+ GAIA_fnc_sideSuffix)
#define GAIA_KNOWN_TARGET_FLAG		"GAIA_isKnownTarget_"
#define GAIA_KNOWN_TARGETS_VAR		"GAIA_KNOWN_TARGETS_"

//------------------------------ Fight priority (GAIA_fnc_prioritizeCAs) ------------------------------
// Threat weight per CA class; a class not listed counts 1
#define GAIA_THREAT_WEIGHTS			[["Tank",3],["MechanizedInfantry",2.5],["AA",2.2],["Artillery",2],["Helicopter",1.8],["Static",1.6],["MotorizedInfantry",1.5],["Car",1.5],["MotorizedRecon",1.4],["Ship",1.3],["ReconInfantry",1.2]]
// Classes that count as heavy: one more ground group and a second aircraft may respond
#define GAIA_HEAVY_CLASSES			["Tank","MechanizedInfantry","AA"]
// Our groups already fighting there: base bonus, plus enemy / own points up to this cap
#define GAIA_PRIORITY_CONTACT_BONUS	1.5
#define GAIA_PRIORITY_OUTNUMBER_CAP	4
// A fight this many meters from our closest zone scores half (the distance is capped)
#define GAIA_PRIORITY_DISTANCE_SCALE	1000
#define GAIA_PRIORITY_DISTANCE_CAP	5000
// Enemy points above this many times ours in contact means badly outnumbered (enemy points carry the x2/x3 zone multiplier)
#define GAIA_PRIORITY_OUTNUMBERED	4
// Most ground groups GAIA sends to one fight
#define GAIA_PRIORITY_MAX_RESPONSE	4

//------------------------------ Air support (GAIA_fnc_airSupport) ------------------------------
// Aircraft below this fuel are left to the normal orders
#define GAIA_AIR_MIN_FUEL			0.15
// Planes reach this many times the helicopter range
#define GAIA_AIR_PLANE_RANGE_FACTOR	2.5
// Aircraft score: fight score / (1 + distance / this)
#define GAIA_AIR_DISTANCE_SCALE		2000
// Keep the current fight unless another one scores this many times higher
#define GAIA_AIR_STICKY				1.5
// Aircraft per fight: normal and heavy (see GAIA_HEAVY_CLASSES / outnumbered)
#define GAIA_AIR_PER_FIGHT			1
#define GAIA_AIR_PER_HEAVY_FIGHT	2
// reveal knowledge given to the crew, and how many known enemies are revealed per fight
#define GAIA_AIR_REVEAL_LEVEL		4
#define GAIA_AIR_REVEAL_MAX			12
#define GAIA_AIR_ORDER				"DoAirSupport"

//------------------------------ Air support: weapons, height, return to base ------------------------------
// Fight score multipliers for heavy fights (armor, AA): aircraft with guided missiles, and gun or rocket only aircraft
#define GAIA_AIR_AT_BONUS			1.5
#define GAIA_AIR_NO_AT_PENALTY		0.5
// Attack orbits (GAIA_fnc_airAttackRun): every aircraft circles the fight in its own slot, one step wider and
// higher per slot, so aircraft on one fight never share an orbit. Heights in meters above the ground.
#define GAIA_AIR_SLOTS				4
#define GAIA_AIR_HELI_HEIGHT		90
#define GAIA_AIR_HELI_SLOT_HEIGHT	40
#define GAIA_AIR_HELI_LOITER_RADIUS	450
#define GAIA_AIR_HELI_SLOT_RADIUS	200
#define GAIA_AIR_PLANE_HEIGHT		400
#define GAIA_AIR_PLANE_SLOT_HEIGHT	150
#define GAIA_AIR_PLANE_LOITER_RADIUS	1200
#define GAIA_AIR_PLANE_SLOT_RADIUS	400
// Minimum height over the highest ground under the orbit, sampled at this many directions
#define GAIA_AIR_TERRAIN_SAMPLES	12
#define GAIA_AIR_HELI_TERRAIN_CLEARANCE		60
#define GAIA_AIR_PLANE_TERRAIN_CLEARANCE	250
// Other aircraft attacking within this distance of the same spot take the next slot
#define GAIA_AIR_SLOT_SHARE_RADIUS	400
// No minimum height above sea level (flyInHeightASL), set again before landing and on release
#define GAIA_AIR_NO_FLOOR			[0, 0, 0]
// Normal plane flying height, set again when GAIA hands a plane back to its normal orders
#define GAIA_AIR_PLANE_DEFAULT_HEIGHT	300
// Back to base when damage is above this (also out of ammo or below GAIA_AIR_MIN_FUEL)
#define GAIA_AIR_RTB_DAMAGE			0.5
// Serviced within this map distance of home (height doesn't count): helicopters after landing, planes flying over
#define GAIA_AIR_SERVICE_RANGE_HELI	150
#define GAIA_AIR_SERVICE_RANGE_PLANE	2000
// Home landing spot search: radius and flat area size around where the aircraft was first seen
#define GAIA_AIR_HOME_SEARCH		500
#define GAIA_AIR_HOME_CLEARANCE		12
#define GAIA_AIR_RTB_ORDER			"DoAirRTB"
// Normal helicopter flying height, set again when GAIA hands an aircraft back to its normal orders
#define GAIA_AIR_HELI_DEFAULT_HEIGHT	100
// Landing at home: order it again after this many seconds, service in the air after this long
#define GAIA_AIR_LAND_RETRY			30
#define GAIA_AIR_LAND_TIMEOUT		90
// Magazine names that are not weapons (lower case parts)
#define GAIA_AIR_NON_WEAPON_MAGS	["flare","chaff","smoke","laser","horn"]
// aiAmmoUsageFlags bit for armored targets
#define GAIA_AIR_ARMOR_FLAG			128

//------------------------------ Finishing a task (MCC_fnc_gaiaTaskTick) ------------------------------
// Seconds at the task before the group starts hunting what is left
#define GAIA_TASK_HUNT_DELAY		20
// Enemies this close (m) to the task count as still holding it (covers the 100 / 200 m objective areas)
#define GAIA_TASK_HUNT_RADIUS		220
// Most enemies revealed to the group at once
#define GAIA_TASK_HUNT_REVEAL		10
// A new order when the target moved this far (m) from the current waypoint
#define GAIA_TASK_HUNT_RETARGET		40
// With the area empty, the group stands within this distance (m) of the objective
#define GAIA_TASK_HOLD_RADIUS		25

//------------------------------ Aircraft join GAIA on their own (GAIA_fnc_autoAir) ------------------------------
// Seconds between two checks, and how long a new air group is left alone first (time for Zeus or a script to give it orders)
#define GAIA_AUTO_AIR_INTERVAL		20
#define GAIA_AUTO_AIR_GRACE			20
// Sides whose AI aircraft join GAIA
#define GAIA_AUTO_AIR_SIDES			[west, east, independent]
// Group or vehicle flag that keeps an aircraft out of GAIA (set it true in any script or in the init field)
#define GAIA_AUTO_AIR_OPTOUT		"MCC_noAutoGAIA"
// Group variable: mission time the group was first seen without orders
#define GAIA_AUTO_AIR_SEEN			"GAIA_autoAirSeen"
// A zone used by the side's GAIA groups within this distance (m) is joined, else a new zone of this size is made
#define GAIA_AUTO_AIR_ZONE_SEARCH	5000
#define GAIA_AUTO_AIR_ZONE_SIZE		[1000, 1000]
// Combat mode of a group told to never fire (MCC CAS runs, transports): left alone
#define GAIA_AUTO_AIR_HOLD_MODE		"BLUE"
// Planning mode of a leader that was given a direct move order
#define GAIA_AUTO_AIR_DIRECT_MOVE	"LEADER DIRECT"
// Group flag of an aircraft that joined by itself, and its orders as GAIA left them at the end of the last
// cycle: [waypoint count, last waypoint position, direct move]
#define GAIA_AUTO_AIR_FLAG			"GAIA_autoAir"
#define GAIA_AUTO_AIR_SIG			"GAIA_autoAirSig"
// Seconds between two checks whether someone else gave orders to an aircraft that joined by itself
#define GAIA_AUTO_AIR_WATCH_INTERVAL	5
// missionNamespace flag (+ GAIA_fnc_sideSuffix): a GAIA cycle of that side is running and may change waypoints
#define GAIA_CYCLE_RUNNING_VAR		"GAIA_cycleRunning_"

//------------------------------ Fire support requests from players (MCC_fnc_fireSupportRequest) ------------------------------
// Group variable of an aircraft sent to a player's request: [position, until mission time]
#define GAIA_AIR_FORCED_VAR			"GAIA_airForced"
// Seconds an aircraft stays on a player's request
#define GAIA_AIR_FORCED_TIME		240
// Group variable of a mortar or artillery group firing for a player: mission time until GAIA keeps that fire mission going
#define GAIA_FIRE_REQUEST_VAR		"GAIA_fireRequestUntil"
#define GAIA_FIRE_REQUEST_TIME		180
// Enemies revealed to an aircraft within this distance (m) of a player's request
#define GAIA_AIR_FORCED_REVEAL_RADIUS	300
// Area empty and the task still open after this many seconds of holding: skip the task and move on
#define GAIA_TASK_HOLD_MAX			300
// A skipped task may be tried again by the same group after this many seconds
#define GAIA_TASK_SKIP_TIME			600
// Task type that is completed when a GAIA group holds its area clear of able enemies for GAIA_TASK_HOLD_MAX
#define GAIA_TASK_AUTO_TYPE			"attack"
// MCC objective module behind mission wizard and Zeus tasks
#define GAIA_TASK_MODULE			"MCC_ModuleObjective_FCurator"

//------------------------------ Water on the way to a task (MCC_fnc_gaiaTaskTick) ------------------------------
// Steps (m) along the straight line to the task when looking for water
#define GAIA_WATER_STEP				20
// Water deeper than this (m below sea level of the terrain) can't be waded
#define GAIA_WATER_WADE_DEPTH		1.2
// How far (m) from the crossing point to look for a bridge
#define GAIA_WATER_BRIDGE_SEARCH	2000
// At most this many samples along the line when looking for water (longer steps on long trips)
#define GAIA_WATER_MAX_SAMPLES		200
// Swim only across this much deep water (m); more is a bay or the sea
#define GAIA_WATER_SWIM_MAX			300
// Enemies the leader knows of within this distance (m) count as contact for a task group
#define GAIA_TASK_CONTACT_RANGE		600

//------------------------------ Support requests: CAS with the side's own aircraft (GAIA_fnc_requestSupport) ------------------------------
// Seconds between two CAS calls of a side answered by its own aircraft; no budget for those (nothing is created).
// A mission can override them with missionNamespace MCC_GAIA_SUPPORT_OWNAIR_COOLDOWN / _BUDGET.
#define GAIA_SUPPORT_OWNAIR_COOLDOWN	120
#define GAIA_SUPPORT_OWNAIR_BUDGET		1e9

//------------------------------ Air danger close (GAIA_fnc_friendlyNear, GAIA_fnc_airHold) ------------------------------
// Setting fallback: no air attack with friendlies this close to the target (m)
#define GAIA_AIR_DANGERCLOSE_DEFAULT	150
// Setting fallback for a spot a player asked air support on (MCC_GAIA_AIR_DANGERCLOSE_PLAYER, m); 0 = never refused
#define GAIA_AIR_DANGERCLOSE_PLAYER_DEFAULT	100
// Known enemies of a fight looked at by GAIA_fnc_airFightSafe (closest to the fight's position first)
#define GAIA_AIR_SAFE_ENEMIES		6
// Friendly if the side's friendship is at least this (own side always)
#define GAIA_FRIENDLY_FRIENDSHIP	0.6
// Objects looked at around a target
#define GAIA_FRIENDLY_KINDS			["CAManBase", "LandVehicle", "Air", "Ship", "StaticWeapon"]
// A crewed aircraft counts when it is landed, or lower than this (m above ground) and slower than
// GAIA_FRIENDLY_AIR_SLOW (km/h): landing or hovering. Aircraft flying by or making an attack run don't count.
#define GAIA_FRIENDLY_AIR_LOW		30
#define GAIA_FRIENDLY_AIR_SLOW		40
// Holding aircraft: wait this far (m) from the target, holding fire unless fired upon
#define GAIA_AIR_HOLD_OFFSET		800
#define GAIA_AIR_HOLD_COMBAT		"GREEN"
// Group variable: target position an aircraft is holding off from
#define GAIA_AIR_HOLD_VAR			"GAIA_airHolding"
// Seconds between two checks of aircraft on a fight for friendlies coming close (GAIA_fnc_airSafetyTick)
#define GAIA_AIR_SAFETY_INTERVAL	5
// Helicopters with at least this many passenger seats are transports: never auto-adopted, kept for medevac/air evac
#define GAIA_AUTO_AIR_TRANSPORT_SEATS	4
// A transport helicopter further than this (m) from where it was placed flies back there when it has no job
#define GAIA_TRANSPORT_HOME_RADIUS	150
