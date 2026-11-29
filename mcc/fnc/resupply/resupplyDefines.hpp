// Resupply trucks: shared numbers, names and texts

// CBA setting variables (same names as in mcc\settings\resupplySettings.sqf)
#define RESUPPLY_SET_ENABLED		"MCC_resupply_enabled"
#define RESUPPLY_SET_GAIA			"MCC_resupply_gaiaAuto"
#define RESUPPLY_SET_STAY			"MCC_resupply_stayTime"
#define RESUPPLY_SET_MAX_ACTIVE		"MCC_resupply_maxActive"
#define RESUPPLY_SET_COOLDOWN		"MCC_resupply_cooldown"
#define RESUPPLY_SET_SPAWN			"MCC_resupply_spawnTrucks"
#define RESUPPLY_SET_BASE_SERVICE	"MCC_resupply_baseService"
// Per side truck class settings: prefix + "West" / "East" / "Indep"
#define RESUPPLY_SET_TRUCK			"MCC_resupply_truck"

// Defaults when a setting is missing
#define RESUPPLY_DEF_STAY			300
#define RESUPPLY_DEF_MAX_ACTIVE		2
#define RESUPPLY_DEF_COOLDOWN		600

// Sides and per side defaults (order: west, east, independent)
#define RESUPPLY_SIDES				[west, east, independent]
#define RESUPPLY_SIDE_SUFFIX		["West", "East", "Indep"]
// CfgVehicles side numbers in the same order
#define RESUPPLY_SIDE_NUMBERS		[1, 0, 2]
#define RESUPPLY_DEF_TRUCK			["B_Truck_01_ammo_F", "O_Truck_03_ammo_F", "I_Truck_02_ammo_F"]
// Vanilla trucks tried next, in order, when the class from the setting does not exist
#define RESUPPLY_FALLBACK_TRUCK		[["B_Truck_01_Repair_F", "B_Truck_01_transport_F"], ["O_Truck_02_Ammo_F", "O_Truck_03_repair_F", "O_Truck_03_transport_F"], ["I_Truck_02_box_F", "I_Truck_02_transport_F"]]
#define RESUPPLY_TRUCK_KIND			"Truck_F"
// Driver when the truck's own crew class is not a soldier
#define RESUPPLY_DEF_DRIVER			["B_Soldier_F", "O_Soldier_F", "I_soldier_F"]
// Vanilla addons start with this (configSourceAddonList)
#define RESUPPLY_VANILLA_PREFIX		"a3_"

// Server state (missionNamespace, server only)
#define RESUPPLY_ACTIVE_VAR			"MCC_resupply_active"
#define RESUPPLY_COOLDOWN_VAR		"MCC_resupply_cooldowns"
#define RESUPPLY_SIDE_NEXT_VAR		"MCC_resupply_sideNext"
#define RESUPPLY_NEXT_ID_VAR		"MCC_resupply_nextId"
#define RESUPPLY_LOOP_VAR			"MCC_resupply_gaiaLoopRunning"
#define RESUPPLY_CLASS_CACHE_VAR	"MCC_resupply_classCache"
#define RESUPPLY_MAG_CACHE_VAR		"MCC_resupply_magCache"
#define RESUPPLY_BASES_VAR			"MCC_medevac_bases"

// Object and group variables
#define RESUPPLY_VAR_GROUP_NEXT		"MCC_resupplyNextRequest"
#define RESUPPLY_VAR_NO_GAIA		"MCC_noAutoGAIA"
#define RESUPPLY_VAR_TRUCK			"MCC_resupplyTruck"
#define RESUPPLY_VAR_UNIT_NEXT		"MCC_resupplyUnitNext"
#define RESUPPLY_VAR_VEH_NEXT		"MCC_resupplyVehicleNext"
#define RESUPPLY_VAR_CALLED_IN		"MCC_resupplyCalledIn"
// A truck on a resupply job (spawned or borrowed from a base)
#define RESUPPLY_VAR_BUSY			"MCC_resupplyBusy"

// Mission hash map keys
#define RV_ID						"id"
#define RV_SIDE						"side"
#define RV_POS						"pos"
#define RV_DEST						"dest"
#define RV_REQ						"requester"
#define RV_REQ_GROUP				"requesterGroup"
#define RV_BASE						"base"
#define RV_SPAWN					"spawn"
#define RV_TRUCK					"truck"
#define RV_DRIVER					"driver"
#define RV_GROUP					"group"
#define RV_STARTED					"started"
#define RV_COOLDOWN_KEY				"cooldownKey"
#define RV_FOLLOW					"follow"
// Borrowed base truck: what to give back at the end
#define RV_BORROWED					"borrowed"
#define RV_DRIVER_CREATED			"driverCreated"
#define RV_DRIVER_GROUP				"driverGroup"
#define RV_LOCKED_DRIVER			"lockedDriver"
// The driver was alone: his own group did the job and is put back as it was (MCC_fnc_resupplyRestoreGroup)
#define RV_GROUP_SAVE				"groupSave"
#define RV_WAS_LEADER				"wasLeader"
// GAIA group variables
#define RESUPPLY_GAIA_INTEND_VAR	"GAIA_ZONE_INTEND"
#define RESUPPLY_GAIA_ORDER_VAR		"GAIA_Order"

// Status shown by MCC_fnc_supportStatusSet
#define RESUPPLY_STATUS_TYPE		"RESUPPLY"
#define RESUPPLY_STATUS_ID			"resupply_%1"
#define RESUPPLY_STEP_REQUESTED		"Requested"
#define RESUPPLY_STEP_EN_ROUTE		"En route"
#define RESUPPLY_STEP_ON_STATION	"On station"
#define RESUPPLY_STEP_LEAVING		"Leaving"
#define RESUPPLY_STEP_OVER			""

// Results of MCC_fnc_resupplyDriveTo
#define RESUPPLY_DRIVE_REACHED		0
#define RESUPPLY_DRIVE_FAILED		1
#define RESUPPLY_DRIVE_LOST			2

// Distances (m)
#define RESUPPLY_MAX_REQUEST_DIST	3000
#define RESUPPLY_AREA_RADIUS		300
#define RESUPPLY_DEST_RADIUS		50
#define RESUPPLY_DEST_ROAD_CLEAR	10
#define RESUPPLY_SPAWN_ROAD_CLEAR	15
#define RESUPPLY_SPAWN_MIN_RADIUS	5
#define RESUPPLY_ARRIVE_DIST		20
// Stopped this close to the spot also counts as arrived
#define RESUPPLY_ARRIVE_STOPPED		60
#define RESUPPLY_WP_RADIUS			15
#define RESUPPLY_UNIT_RADIUS		30
#define RESUPPLY_VEHICLE_RADIUS		40
// AI of the calling group this far away are sent to the truck
#define RESUPPLY_CALL_IN_RADIUS		300
#define RESUPPLY_CALL_IN_OFFSET		8
// An AI caller who moved this far from the spot gets the truck sent to his new position
#define RESUPPLY_RETARGET_DIST		150
#define RESUPPLY_STUCK_GAIN			5
// The truck is deleted when no player is this close
#define RESUPPLY_DESPAWN_PLAYER_DIST	400
#define RESUPPLY_ENEMY_CLOSE		400
// Upright check: below this the truck counts as flipped
#define RESUPPLY_UPRIGHT_MIN		0.5
#define RESUPPLY_UNFLIP_LIFT		1
// Base trucks are looked for this far outside the base radius
#define RESUPPLY_BASE_TRUCK_MARGIN	300
#define RESUPPLY_PARKED_SPEED		1
// Base service (MCC_fnc_baseServiceLoop): check interval, seconds standing still before the service, vehicle kinds
#define RESUPPLY_BASE_SERVICE_INTERVAL	5
#define RESUPPLY_BASE_SERVICE_DELAY	10
#define RESUPPLY_SERVICE_KINDS		["Air", "LandVehicle"]
#define RESUPPLY_BASE_SERVICE_LOOP_VAR	"MCC_resupply_baseServiceRunning"

// Times (s)
#define RESUPPLY_DRIVE_TIMEOUT		900
#define RESUPPLY_RETURN_TIMEOUT		900
#define RESUPPLY_DESPAWN_TIMEOUT	300
#define RESUPPLY_STUCK_TIME			30
#define RESUPPLY_STUCK_TRIES		3
#define RESUPPLY_RETARGET_TIME		30
#define RESUPPLY_POLL				2
#define RESUPPLY_STATION_POLL		5
#define RESUPPLY_UNIT_INTERVAL		30
#define RESUPPLY_VEHICLE_INTERVAL	30
#define RESUPPLY_WARN_BEFORE		60
#define RESUPPLY_GAIA_INTERVAL		30
// Gap between two automatic GAIA requests of the same side
#define RESUPPLY_GAIA_SIDE_GAP		60
// Missions older than this are dropped from the active list (left over after an error)
#define RESUPPLY_MISSION_MAX		3600
// Cooldown left after a truck that never arrived
#define RESUPPLY_REFUND_COOLDOWN	60

// Driving
#define RESUPPLY_BEHAVIOUR			"CARELESS"
#define RESUPPLY_SPEED				"NORMAL"
#define RESUPPLY_COMBAT_MODE		"BLUE"
#define RESUPPLY_WP_TYPE			"MOVE"
#define RESUPPLY_DRIVER_AI_OFF		["AUTOCOMBAT", "TARGET", "AUTOTARGET", "SUPPRESSION", "COVER"]

// Ammo: a soldier is low with fewer spare magazines than this for his primary weapon
#define RESUPPLY_LOW_MAGS			2
// Refill tops the primary weapon up to this many spare magazines, the handgun to this many
#define RESUPPLY_PRIMARY_TARGET		6
#define RESUPPLY_HANDGUN_TARGET		2
// A vehicle is low with this little fuel, or with this share of empty turret magazines
#define RESUPPLY_LOW_FUEL			0.25
#define RESUPPLY_LOW_VEH_AMMO		0.5
#define RESUPPLY_FRIENDSHIP			0.6
#define RESUPPLY_MAN_KIND			"CAManBase"
#define RESUPPLY_LAND_KIND			"LandVehicle"
#define RESUPPLY_ACE_BLOOD_FULL		6
#define RESUPPLY_ACE_MEDICAL		(isClass (configFile >> "CfgPatches" >> "ace_medical"))

// A call came from the server or from this machine
#define RESUPPLY_FROM_SERVER		(!isRemoteExecuted || {remoteExecutedOwner == 2} || {remoteExecutedOwner == clientOwner})
// The truck can still do its job
#define RESUPPLY_TRUCK_OK(T,D)		(alive T && {canMove T} && {alive D} && {driver T isEqualTo D})

// Player messages
#define RESUPPLY_MSG_DISABLED		"Resupply is not available."
#define RESUPPLY_MSG_BASE_SERVICE	"Your vehicle was refueled, rearmed and repaired at the base."
#define RESUPPLY_MSG_NO_BASE		"No friendly base to send a supply truck from."
#define RESUPPLY_MSG_TOO_FAR		"That position is too far away."
#define RESUPPLY_MSG_WATER			"A supply truck can't drive there."
#define RESUPPLY_MSG_COOLDOWN		"You have to wait before you can call another supply truck."
#define RESUPPLY_MSG_BUSY_AREA		"A supply truck is already on its way to this area."
#define RESUPPLY_MSG_MAX_ACTIVE		"All supply trucks are busy. Try again later."
#define RESUPPLY_MSG_NO_TRUCK		"No supply truck available."
#define RESUPPLY_MSG_NO_BASE_TRUCK	"No supply truck available at the base."
#define RESUPPLY_MSG_ON_WAY			"Supply truck on the way to grid %1."
#define RESUPPLY_MSG_ARRIVED		"Supply truck arrived, it stays %1 minutes."
#define RESUPPLY_MSG_LEAVING_SOON	"Supply truck leaving in 1 minute."
#define RESUPPLY_MSG_LEAVING		"Supply truck is leaving."
#define RESUPPLY_MSG_NOT_REACHED	"The supply truck could not reach you and is going back."
#define RESUPPLY_MSG_LOST			"Supply truck lost."
