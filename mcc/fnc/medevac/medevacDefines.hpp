// Medevac and air evac: shared numbers and names

// CBA setting variables (same names as in mcc\settings\medevacSettings.sqf)
#define MEDEVAC_SET_ENABLED			"MCC_medevac_enabled"
#define MEDEVAC_SET_AIREVAC			"MCC_airEvac_enabled"
#define MEDEVAC_SET_MAX_WOUNDED		"MCC_medevac_maxWounded"
#define MEDEVAC_SET_RADIUS			"MCC_medevac_searchRadius"
#define MEDEVAC_SET_GAIA			"MCC_medevac_gaiaAuto"
#define MEDEVAC_SET_ASK				"MCC_medevac_askPlayers"
#define MEDEVAC_SET_COOLDOWN		"MCC_medevac_cooldown"
#define MEDEVAC_SET_MAX_ACTIVE		"MCC_medevac_maxActive"
#define MEDEVAC_SET_SPAWN			"MCC_medevac_spawnHelis"
// Per side heli class settings: prefix + "West" / "East" / "Indep"
#define MEDEVAC_SET_HELI			"MCC_medevac_heli"
#define MEDEVAC_SET_AIREVAC_HELI	"MCC_airEvac_heli"

// Highest post process handle switched off when a healed player's screen is cleared
#define MEDEVAC_PP_LAST_HANDLE		5000
// Screen layers cleared then (blood, dirt and debris overlays), matched by name
#define MEDEVAC_SCREEN_LAYER_WORDS	["health", "blood", "dirt", "debris", "wound"]

// Base service loop started (same name as RESUPPLY_BASE_SERVICE_LOOP_VAR)
#define MEDEVAC_BASE_SERVICE_LOOP_VAR	"MCC_resupply_baseServiceRunning"

// Defaults when a setting is missing
#define MEDEVAC_DEF_MAX_WOUNDED		2
#define MEDEVAC_DEF_RADIUS			150
#define MEDEVAC_DEF_COOLDOWN		300
#define MEDEVAC_DEF_MAX_ACTIVE		2

// Server state (missionNamespace, server only)
#define MEDEVAC_ACTIVE_VAR			"MCC_medevac_active"
#define MEDEVAC_COOLDOWN_VAR		"MCC_medevac_cooldowns"
#define MEDEVAC_BASES_VAR			"MCC_medevac_bases"
#define MEDEVAC_HELI_CACHE_VAR		"MCC_medevac_heliCache"
#define MEDEVAC_MEDIC_CACHE_VAR		"MCC_medevac_medicCache"
#define MEDEVAC_SIZE_CACHE_VAR		"MCC_medevac_sizeCache"
#define MEDEVAC_NEXT_ID_VAR			"MCC_medevac_nextId"
#define MEDEVAC_GAIA_LOOP_VAR		"MCC_medevac_gaiaLoopRunning"
// Client state
#define MEDEVAC_ASK_LOOP_VAR		"MCC_medevac_askLoopRunning"
#define MEDEVAC_ASK_EH_VAR			"MCC_medevac_askEH"
#define MEDEVAC_ASK_UNTIL_VAR		"MCC_medevac_askUntil"
#define MEDEVAC_ASK_ACTIONS_VAR		"MCC_medevac_askActions"
#define MEDEVAC_ASK_GRACE_VAR		"MCC_medevac_askGraceUntil"

// Object variables
#define MEDEVAC_VAR_ASSIGNED		"MCC_medevacAssigned"
#define MEDEVAC_VAR_CREW			"MCC_medevacCrew"
#define MEDEVAC_VAR_PAD				"MCC_medevacPad"
#define MEDEVAC_VAR_GROUP_NEXT		"MCC_medevacNextRequest"
#define MEDEVAC_VAR_NO_GAIA			"MCC_noAutoGAIA"
#define MEDEVAC_VAR_LOADOUT			"MCC_medevacLoadout"
#define MEDEVAC_VAR_HELI_SIDE		"MCC_medevacSide"

// Mission hash map keys
#define MV_ID						"id"
#define MV_TYPE						"type"
#define MV_SIDE						"side"
#define MV_POS						"pos"
#define MV_REQ						"requester"
#define MV_HELI						"heli"
#define MV_GROUP					"group"
#define MV_CREW						"crew"
#define MV_MEDICS					"medics"
#define MV_PADS						"pads"
#define MV_PATIENTS					"patients"
#define MV_SPAWN					"spawn"
#define MV_PICKED					"picked"
#define MV_COOLDOWN_KEY				"cooldownKey"
#define MV_COOLDOWN_GROUP			"cooldownGroup"
#define MV_PROGRESS					"progress"
#define MV_BODIES					"bodies"
#define MV_LZS						"lzs"
#define MV_GUNNERS					"gunners"
#define MV_LOADED					"loaded"
#define MV_CREW_TURRETS				"crewTurrets"
#define MV_ADDED					"added"
#define MV_OWNED					"owned"
#define MV_HOME						"home"
#define MV_OLD_CREW					"oldCrew"
#define MV_OLD_GROUP				"oldGroup"
#define MV_OLD_LOCK					"oldLock"
#define MV_EH						"getInEH"
#define MV_OLD_TURRET_LOCKS			"oldTurretLocks"
#define MV_OLD_DAMAGE				"oldDamage"
#define MV_OLD_AI					"oldAI"

#define MEDEVAC_TYPE_MEDEVAC		"medevac"
#define MEDEVAC_TYPE_AIREVAC		"airevac"
// Types and steps shown by MCC_fnc_supportStatusSet
#define MEDEVAC_STATUS_TYPE_MEDEVAC	"MEDEVAC"
#define MEDEVAC_STATUS_TYPE_AIREVAC	"AIREVAC"
#define MEDEVAC_STEP_REQUESTED		"Requested"
#define MEDEVAC_STEP_EN_ROUTE		"En route"
#define MEDEVAC_STEP_LANDING		"Landing"
#define MEDEVAC_STEP_LOADING		"Loading"
#define MEDEVAC_STEP_LEAVING		"Leaving"
#define MEDEVAC_STEP_TO_BASE		"Flying to base"
#define MEDEVAC_STEP_OVER			""

// Wound states (MCC_fnc_medevacWoundState)
#define MEDEVAC_STATE_OK			0
#define MEDEVAC_STATE_SEVERE		1
#define MEDEVAC_STATE_UNCONSCIOUS	2
// ACE: severe below this blood volume (litres, ACE class II hemorrhage)
#define MEDEVAC_ACE_BLOOD_SEVERE	5.1
#define MEDEVAC_ACE_BLOOD_DEFAULT	6
// Vanilla: severe at this damage, or legs this badly hit
#define MEDEVAC_DAMAGE_SEVERE		0.5
#define MEDEVAC_LEGS_SEVERE			0.5
#define MEDEVAC_ACE_MEDICAL			(isClass (configFile >> "CfgPatches" >> "ace_medical"))

// Sides and per side defaults (order: west, east, independent)
#define MEDEVAC_SIDES				[west, east, independent]
// Sides by CfgVehicles side number 0..3, for bodies (dead units have no group side)
#define MEDEVAC_CONFIG_SIDES		[east, west, independent, civilian]
#define MEDEVAC_SIDE_SUFFIX			["West", "East", "Indep"]
// CfgVehicles side numbers in the same order
#define MEDEVAC_SIDE_NUMBERS		[1, 0, 2]
#define MEDEVAC_DEF_HELI			["B_Heli_Transport_01_F", "O_Heli_Light_02_dynamicLoadout_F", "I_Heli_light_03_dynamicLoadout_F"]
#define MEDEVAC_FALLBACK_HELI		[["B_Heli_Transport_03_F", "B_Heli_Transport_01_F"], ["O_Heli_Light_02_unarmed_F", "O_Heli_Transport_04_covered_F"], ["I_Heli_Transport_02_F", "I_Heli_light_03_unarmed_F"]]
#define MEDEVAC_DEF_PILOT			["B_Helipilot_F", "O_helipilot_F", "I_helipilot_F"]
#define MEDEVAC_DEF_MEDIC			["B_medic_F", "O_medic_F", "I_medic_F"]

// Crew: gunners fire on sight, pilots and medics ignore enemies
#define MEDEVAC_CREW_BEHAVIOUR		"AWARE"
#define MEDEVAC_CREW_COMBAT_MODE	"RED"
#define MEDEVAC_GUNNER_AI			["TARGET", "AUTOTARGET"]
#define MEDEVAC_NON_GUNNER_AI_OFF	["AUTOCOMBAT", "TARGET", "AUTOTARGET", "SUPPRESSION", "COVER"]
// Known enemies this close (m) are shown to the gunners on landing
#define MEDEVAC_REVEAL_RADIUS		500
#define MEDEVAC_REVEAL_LEVEL		2
#define MEDEVAC_MEDIC_COUNT			2
// Mission helicopters: at least this much fuel, armed ones count as this much closer (m)
#define MEDEVAC_MIN_FUEL			0.25
#define MEDEVAC_ARMED_BONUS			500
// Skipped: MCC Evac helicopters, helicopters the mission locked (lock 2 or 3)
#define MEDEVAC_VAR_EVAC_START		"MCC_evacStartPos"
#define MEDEVAC_MISSION_LOCKED		2
// Wait this long (s) for the server to own a borrowed helicopter
#define MEDEVAC_LOCAL_TIMEOUT		5
// GAIA group variables saved while a GAIA helicopter is borrowed
#define MEDEVAC_GAIA_ZONE_VAR		"GAIA_ZONE_INTEND"
#define MEDEVAC_GAIA_AUTO_AIR_VAR	"GAIA_autoAir"
// AI features saved and given back on a borrowed crew
#define MEDEVAC_SAVED_AI_FEATURES	["AUTOCOMBAT", "TARGET", "AUTOTARGET", "SUPPRESSION", "COVER"]
// GAIA group orders that mean the helicopter is busy
#define MEDEVAC_GAIA_BUSY_ORDERS	["DoAirSupport", "DoAirRTB", "DoTransport", "DoAttack"]
#define MEDEVAC_IGNORE_WEAPONS		["FakeWeapon", "FakeHorn", "CMFlareLauncher", "SmokeLauncher"]

// Distances (m)
#define MEDEVAC_SPAWN_DIST			2500
#define MEDEVAC_SPAWN_MIN_PLAYER	1200
#define MEDEVAC_FLY_HEIGHT			80
#define MEDEVAC_ARRIVE_DIST			250
#define MEDEVAC_LZ_MAX_SEARCH		300
#define MEDEVAC_LZ_STEP				20
// Clearance around the spot: half the helicopter size (sizeOf) plus a margin, at least the minimum
#define MEDEVAC_LZ_MARGIN			6
#define MEDEVAC_LZ_CLEAR			16
#define MEDEVAC_LZ_MAX_GRADIENT		0.25
#define MEDEVAC_LZ_PAD_GAP			30
#define MEDEVAC_LZ_HARD_TYPES		["HOUSE", "BUILDING", "CHURCH", "CHAPEL", "BUNKER", "FORTRESS", "FOUNTAIN", "LIGHTHOUSE", "POWER LINES", "POWERSOLAR", "POWERWAVE", "POWERWIND", "RUIN", "TOURISM", "TRANSMITTER", "VIEW-TOWER", "WALL", "FENCE", "TREE", "WATERTOWER", "ROCK", "ROCKS", "STACK", "FUELSTATION", "HOSPITAL", "CROSS", "BUSSTOP", "SHIPWRECK"]
#define MEDEVAC_LZ_OBJECT_TYPES		["House", "Building", "Wall", "Strategic"]
#define MEDEVAC_LZ_VEHICLE_TYPES	["LandVehicle", "Air", "Ship", "StaticWeapon"]
#define MEDEVAC_PAD_CLASS			"Land_HelipadEmpty_F"
#define MEDEVAC_HELIPAD_TYPES		["HeliH", "Land_HelipadEmpty_F", "Land_HelipadCircle_F", "Land_HelipadSquare_F", "Land_HelipadCivil_F", "Land_HelipadRescue_F"]
#define MEDEVAC_ENEMY_TYPES			["CAManBase", "LandVehicle", "Air", "Ship", "StaticWeapon"]
#define MEDEVAC_ENEMY_FRIENDSHIP	0.6
#define MEDEVAC_ENEMY_CLOSE			300
#define MEDEVAC_DEST_ENEMY_RADIUS	800
#define MEDEVAC_DEST_MIN_DIST		1000
#define MEDEVAC_DEST_SEARCH			8000
#define MEDEVAC_SAFE_DIST			2500
#define MEDEVAC_ENEMY_SCAN			3000
#define MEDEVAC_FRIENDLY_MIN		500
#define MEDEVAC_FRIENDLY_MAX		15000
#define MEDEVAC_AREA_RADIUS			500
#define MEDEVAC_MAX_REQUEST_DIST	3000
#define MEDEVAC_REACH_DIST			3
#define MEDEVAC_LOAD_DIST			8
#define MEDEVAC_BOARD_DIST			15
#define MEDEVAC_FORCE_BOARD_DIST	40
// Air evac: squad members further than this from the landing zone are left
#define AIREVAC_FAR_DIST			400
// Air evac: after this delay (s) AI this close (m) are put in a seat directly
#define AIREVAC_FORCE_DELAY			20
#define AIREVAC_FORCE_DIST			150
// Air evac: boarding orders are repeated this often (s)
#define AIREVAC_REORDER_TIME		10
#define MEDEVAC_DESPAWN_PLAYER_DIST	1500
#define MEDEVAC_BASE_DEFAULT_RADIUS	150

// Times (s)
#define MEDEVAC_SPEED_EST			30
#define MEDEVAC_FLY_MARGIN			120
#define MEDEVAC_LAND_TIMEOUT		90
#define MEDEVAC_CARRY_REACH_TIMEOUT	60
#define MEDEVAC_CARRY_BACK_TIMEOUT	60
#define MEDEVAC_CARRY_TOTAL_TIMEOUT	240
#define MEDEVAC_LOAD_TIMEOUT		10
#define MEDEVAC_MEDICS_BACK_TIMEOUT	60
#define MEDEVAC_TREAT_DELAY			20
#define MEDEVAC_DESPAWN_TIMEOUT		240
#define MEDEVAC_DROP_WAIT			4
// Medevaced AI guard the drop-off point within this radius (m)
#define MEDEVAC_GUARD_RADIUS		20
#define AIREVAC_BOARD_TIMEOUT		300
#define MEDEVAC_GAIA_INTERVAL		20
#define MEDEVAC_ASK_INTERVAL		5
#define MEDEVAC_ASK_TIMEOUT			20
#define MEDEVAC_ASK_REPEAT			180
#define MEDEVAC_POLL				1
// No collision damage this close to a landing zone (m, 2D) and this low (m)
#define MEDEVAC_PROTECT_DIST		60
#define MEDEVAC_PROTECT_HEIGHT		25
#define MEDEVAC_PROTECT_POLL		0.25
// Pickup ends when nothing changes for this long (nobody boards, no medic reaches a patient)
#define MEDEVAC_IDLE_TIMEOUT		60
// Most bodies of fallen soldiers recovered per trip (only while seats allow)
#define MEDEVAC_MAX_BODIES			4
// Priority of the yes/no answers in the action menu
#define MEDEVAC_ACTION_PRIORITY		10
// Zeus display, closed while the question is open
#define MEDEVAC_CURATOR_IDD			312
// After an answer, Zeus opened by the same key press is still closed for this long (s)
#define MEDEVAC_ASK_GRACE			1.5
// Flag other code can check: a medevac question is open
#define MEDEVAC_ASKING_VAR			"MCC_medevacAsking"
// Emergency landing with passengers aboard, before cleanup
#define MEDEVAC_EMERGENCY_TIMEOUT	600
// Below this height (m) the helicopter counts as down
#define MEDEVAC_LOW_HEIGHT			3
// Cooldown left after a request that picked nobody up
#define MEDEVAC_REFUND_COOLDOWN		30
// Carry: a medic who gains less than this (m) in the check time is stuck
#define MEDEVAC_STUCK_GAIN			2
#define MEDEVAC_STUCK_TIME			15

// Carry (same offset and carried pose ACE3 uses for a person)
#define MEDEVAC_CARRY_OFFSET		[0.4, -0.1, -1.25]
#define MEDEVAC_CARRY_DIR			195
#define MEDEVAC_CARRY_BONE			"LeftShoulder"
#define MEDEVAC_ANIM_CARRIED		"AinjPfalMstpSnonWnonDf_carried_dead"
#define MEDEVAC_ANIM_DOWN			"AinjPpneMstpSnonWrflDnon"

// Keys for the yes/no question (DIK codes)
#define MEDEVAC_KEY_YES				0x15
#define MEDEVAC_KEY_NO				0x31

// Seat modes for MCC_fnc_medevacSeatLocal
#define MEDEVAC_SEAT_ORDER			"order"
#define MEDEVAC_SEAT_BOARD			"board"
#define MEDEVAC_SEAT_BOARD_SQUAD	"boardSquad"
#define MEDEVAC_SEAT_OUT			"out"

// getUnitLoadout layout
#define MEDEVAC_LOADOUT_SIZE		10
#define MEDEVAC_LOADOUT_WEAPONS		[0, 1, 2, 8]
#define MEDEVAC_LOADOUT_CONTAINERS	[3, 4, 5]
#define MEDEVAC_LOADOUT_MAG1		4
#define MEDEVAC_LOADOUT_MAG2		5

// A call came from the server or from this machine
#define MEDEVAC_FROM_SERVER			(!isRemoteExecuted || {remoteExecutedOwner == 2} || {remoteExecutedOwner == clientOwner})
// Heli can still do the job
#define MEDEVAC_HELI_OK(H)			(alive H && {canMove H} && {alive driver H})

// Player messages
#define MEDEVAC_MSG_DISABLED		"Medevac is not available."
#define MEDEVAC_MSG_AIREVAC_DISABLED	"Air evac is not available."
#define MEDEVAC_MSG_BUSY_AREA		"A helicopter is already on its way to this area."
#define MEDEVAC_MSG_MAX_ACTIVE		"All helicopters are busy. Try again later."
#define MEDEVAC_MSG_COOLDOWN		"You have to wait before you can call another helicopter."
#define MEDEVAC_MSG_TOO_FAR			"That position is too far away."
#define MEDEVAC_MSG_NO_LZ			"Medevac not possible, no landing zone."
#define AIREVAC_MSG_NO_LZ			"Air evac not possible, no landing zone."
#define MEDEVAC_MSG_NO_HELI			"No helicopter available for medevac."
#define AIREVAC_MSG_NO_HELI			"No helicopter available for air evac."
#define MEDEVAC_MSG_ON_WAY			"Medevac on the way. Landing zone at grid %1."
#define AIREVAC_MSG_ON_WAY			"Air evac on the way. Landing zone at grid %1."
#define MEDEVAC_MSG_LOST			"Medevac helicopter lost."
#define AIREVAC_MSG_LOST			"Air evac helicopter lost."
#define MEDEVAC_MSG_NOT_REACHED		"The helicopter could not reach the landing zone. The request has ended."
#define MEDEVAC_MSG_LANDED			"Medevac has landed. Medics are coming to carry the wounded in."
#define MEDEVAC_MSG_NO_WOUNDED		"Medevac found no wounded near the landing zone and is leaving."
#define MEDEVAC_MSG_LEAVING			"Medevac is leaving with %1 wounded."
#define MEDEVAC_MSG_DONE			"Medevac complete. The wounded were treated, rearmed and dropped off at grid %1."
#define MEDEVAC_MSG_TREATED			"You were treated in the helicopter."
#define AIREVAC_MSG_LANDED			"Air evac has landed. Get in the helicopter."
#define AIREVAC_MSG_ROOM			"Not enough room for the whole squad. Only %1 can get in."
#define AIREVAC_MSG_LEAVING			"Air evac is leaving."
#define AIREVAC_MSG_TOO_FAR			"%1 squad members were too far to pick up."
#define AIREVAC_MSG_LEFT			"%1 squad members did not get in and stay behind."
#define AIREVAC_MSG_EMPTY			"Nobody got in. Air evac is leaving."
#define AIREVAC_MSG_DONE			"Air evac complete. You were treated, rearmed and dropped off at grid %1."
#define MEDEVAC_MSG_ASK				"Request medevac? Press Y for yes, N for no"
#define MEDEVAC_ACTION_YES			"Request medevac"
#define MEDEVAC_ACTION_NO			"No medevac"
#define MEDEVAC_MSG_REQUESTED		"Medevac requested."
#define MEDEVAC_MSG_NOT_REQUESTED	"Medevac not requested."

//------------------------------ ROS AI Revive compatibility ------------------------------
// ROS AI Revive downs AI with setUnconscious + setCaptive and its own medics drag and revive them.
#define MEDEVAC_ROS_LOADED			(!isNil "ROS_fnc_ResetPostRev")
// A ROS medic is dragging or reviving this unit right now: never take him from under it.
// (A medic only on the way doesn't count: after MEDEVAC_ROS_GRACE the medevac may take over.)
#define MEDEVAC_ROS_ACTIVE(UNIT)	((UNIT getVariable ["dragged", false]) || {private _rosMedic = UNIT getVariable ["assignedMedic", objNull]; alive _rosMedic && {_rosMedic getVariable ["ROS_reviving", false]} && {(_rosMedic getVariable ["ROS_medicTarget", objNull]) isEqualTo UNIT}})
// With ROS loaded, GAIA leaders only call a medevac for an unconscious man ROS hasn't revived after this many
// seconds. Badly wounded men who are awake are not ROS's job (it only treats downed men), so they don't wait.
#define MEDEVAC_ROS_GRACE			90
#define MEDEVAC_VAR_DOWN_SINCE		"MCC_medevacDownSince"
// A pool transport helicopter counts this many meters closer than other aircraft when picking one
#define MEDEVAC_POOL_BONUS			1000
// A base helipad is free when no aircraft or vehicle is within this many meters of it
#define MEDEVAC_PAD_FREE_RADIUS		8
// A reserved pad is given up when its helicopter is further away than this (it left again)
#define MEDEVAC_PAD_HOLD_DIST		3000
