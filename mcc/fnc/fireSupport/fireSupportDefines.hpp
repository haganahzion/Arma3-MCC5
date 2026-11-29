// Fire support requests from players (MCC_fnc_fireSupportRequest, server) and the replies (MCC_fnc_fireSupportNotify, client)

// Request types
#define MCC_FS_TYPE_ARTY			"ARTY"
#define MCC_FS_TYPE_AIR				"AIR"
#define MCC_FS_TYPE_AUTO			"AUTO"
#define MCC_FS_TYPES				[MCC_FS_TYPE_ARTY, MCC_FS_TYPE_AIR, MCC_FS_TYPE_AUTO]

// Seconds a player must wait between two requests
#define MCC_FS_COOLDOWN				30
// Object variable (server only) with the mission time of the player's next allowed request
#define MCC_FS_NEXT_VAR				"MCC_fireSupportNext"

// Server list of requests for player pilots (+ GAIA_fnc_sideSuffix): [[position, until mission time, CA class], ...]
// MCC_fnc_airCalloutsBuild shows them as urgent callouts until they run out
#define MCC_FS_CALLOUT_VAR			"MCC_fireSupportCallouts_"
#define MCC_FS_CALLOUT_TIME			300
// A fight this close (m) to a request gives the request its class (what the pilot is told is there)
#define MCC_FS_CLASS_RADIUS			250

// Reply codes sent to the requester
#define MCC_FS_REPLY_ARTY			"ARTY"
#define MCC_FS_REPLY_MORTAR			"MORTAR"
#define MCC_FS_REPLY_AIR			"AIR"
#define MCC_FS_REPLY_PILOT			"PILOT"
#define MCC_FS_REPLY_NONE			"NONE"
#define MCC_FS_REPLY_DANGER			"DANGER"
#define MCC_FS_REPLY_WAIT			"WAIT"
#define MCC_FS_REPLY_AIR_DANGER		"AIRDANGER"
#define MCC_FS_REPLY_HOLD			"HOLD"

// Reply texts: [code, text], %1 is the grid, %2 the aircraft name
#define MCC_FS_REPLY_TEXTS			[["ARTY","Artillery is firing on grid %1."],["MORTAR","Mortars are firing on grid %1."],["AIR","%2 is on the way to grid %1."],["PILOT","Your request went to our pilots: grid %1."],["NONE","No fire support available."],["DANGER","Too close to friendly troops. Pick a spot further away."],["WAIT","Wait a little before you call fire support again."],["AIRDANGER","Too close to friendlies for air support."],["HOLD","CAS holding, friendlies too close to grid %1."]]

// CBA local event raised on the requester's machine with [code, text], for the Squad Terminal
#define MCC_FS_REPLY_EVENT			"MCC_fireSupportReply"

// Machine id of the server; replies are only taken from it (0 in single player)
#define MCC_FS_SERVER_OWNERS		[0, 2]
// Name used for an aircraft whose config has no display name
#define MCC_FS_AIR_NAME_DEFAULT		"Air support"

// Live status of accepted requests (MCC_fnc_supportStatusSet): kinds tracked by MCC_fnc_fireSupportTick
#define MCC_FS_KIND_ARTY			"ARTY"
#define MCC_FS_KIND_AIR				"AIR"
#define MCC_FS_KIND_PILOT			"PILOT"
// Status types and texts shown to players ("" ends the entry)
#define MCC_FS_STATUS_TYPE_ARTY		"ARTY"
#define MCC_FS_STATUS_TYPE_CAS		"CAS"
#define MCC_FS_STATUS_FIRING		"Firing"
#define MCC_FS_STATUS_EN_ROUTE		"En route"
#define MCC_FS_STATUS_ON_STATION	"On station"
#define MCC_FS_STATUS_WAITING		"Waiting for a pilot"
#define MCC_FS_STATUS_HOLDING		"Holding, friendlies too close"
// An aircraft this close (m, 2D) to the target is on station
#define MCC_FS_ON_STATION_RANGE		1000
// Seconds between two checks of the active requests
#define MCC_FS_TICK_INTERVAL		5
// Prefix of request ids
#define MCC_FS_ID_PREFIX			"fs_"
// localNamespace: active requests (id -> [side, kind, position, group, until, status]) and the id counter
#define MCC_FS_ACTIVE_VAR			"MCC_fireSupportActive"
#define MCC_FS_COUNTER_VAR			"MCC_fireSupportCounter"
#define MCC_FS_LOOP_VAR				"MCC_fireSupportLoop"
// An area counts as clear when no able enemy is this close (m); the same size as a GAIA fight area
#define MCC_FS_CLEAR_RADIUS_DEFAULT	200
// Hostile below this friendship value
#define MCC_FS_ENEMY_FRIENDSHIP		0.6
// Kinds of objects looked at around a target
#define MCC_FS_CLEAR_KINDS			["CAManBase", "LandVehicle", "Air", "Ship", "StaticWeapon"]
// MCC_fnc_fireSupportAreaClear: an enemy counts only when the side's knowledge of him is at least this
#define MCC_FS_CLEAR_KNOWS			1.5
