/*
	MCC_fnc_resupplyRequest
	Server: sends a supply truck from the side's nearest friendly base to a position. A supply truck of the side
	parked at the base is used (and driven back to where it stood at the end); only when none is there and the
	"Spawn Trucks When None" setting is on, a new truck is created there (and removed at the end). It drives
	there and stays for the stay time while it rearms, heals, refuels and repairs friends near it.
	May be remoteExec'd to the server (target 2); the sender's own unit becomes the requester and must be of
	that side. Tells the requester why a request was refused.
	Params:
		0: ARRAY  - where the truck should go
		1: SIDE   - side of the requester
		2: OBJECT - requester (player or AI leader)
	Returns: BOOL - true when a truck was sent
	Example: [getPosATL player, west, player] remoteExec ["MCC_fnc_resupplyRequest", 2];
*/
#include "resupplyDefines.hpp"

params [["_pos", [], [[]]], ["_side", sideUnknown, [west]], ["_requester", objNull, [objNull]]];

if (!isServer) exitWith {false};

//Sender check: a client may only request for itself and its own side
if (isRemoteExecuted && {remoteExecutedOwner != clientOwner} && {remoteExecutedOwner != 2}) then {
	private _sender = [] call MCC_fnc_remoteSenderUnit;
	if (isNull _sender || {!alive _sender} || {side group _sender != _side}) then {
		diag_log format ["MCC resupply: refused request from owner %1 (side %2)", remoteExecutedOwner, _side];
		_requester = objNull;
	} else {
		_requester = _sender;
	};
};
if (isNull _requester || {!alive _requester} || {!(_side in RESUPPLY_SIDES)} || {side group _requester != _side}) exitWith {false};

//Position: [x, y] or [x, y, z] on the map
if (!((count _pos) in [2, 3]) || {(_pos findIf {!(_x isEqualType 0)}) >= 0}) exitWith {false};
_pos = [(_pos select 0) max 0 min worldSize, (_pos select 1) max 0 min worldSize, 0];

if (surfaceIsWater _pos) exitWith {
	[_requester, RESUPPLY_MSG_WATER] call MCC_fnc_medevacTell;
	false
};

if ((_requester distance2D _pos) > RESUPPLY_MAX_REQUEST_DIST) exitWith {
	[_requester, RESUPPLY_MSG_TOO_FAR] call MCC_fnc_medevacTell;
	false
};

if !(missionNamespace getVariable [RESUPPLY_SET_ENABLED, true]) exitWith {
	[_requester, RESUPPLY_MSG_DISABLED] call MCC_fnc_medevacTell;
	false
};

[] call MCC_fnc_resupplyInit;

private _base = [_pos, _side] call MCC_fnc_resupplyNearestBase;
if (_base isEqualTo []) exitWith {
	[_requester, RESUPPLY_MSG_NO_BASE] call MCC_fnc_medevacTell;
	false
};

//Missions left over after an error are dropped, and their truck is free again
private _active = [];
{
	if ((time - (_x getOrDefault [RV_STARTED, 0])) < RESUPPLY_MISSION_MAX) then {
		_active pushBack _x;
	} else {
		private _old = _x getOrDefault [RV_TRUCK, objNull];
		if (!isNull _old) then {_old setVariable [RESUPPLY_VAR_BUSY, false, true]};
	};
} forEach (missionNamespace getVariable [RESUPPLY_ACTIVE_VAR, []]);
missionNamespace setVariable [RESUPPLY_ACTIVE_VAR, _active];
private _cooldowns = missionNamespace getVariable [RESUPPLY_COOLDOWN_VAR, createHashMap];

//Cooldown: per player UID, per AI group
private _key = if (isPlayer _requester) then {getPlayerUID _requester} else {""};
private _next = if (_key != "") then {_cooldowns getOrDefault [_key, 0]} else {(group _requester) getVariable [RESUPPLY_VAR_GROUP_NEXT, 0]};
if (time < _next) exitWith {
	[_requester, RESUPPLY_MSG_COOLDOWN] call MCC_fnc_medevacTell;
	false
};

//One truck per area, limited per side
private _sideActive = _active select {(_x get RV_SIDE) == _side};
if ((_sideActive findIf {((_x get RV_POS) distance2D _pos) < RESUPPLY_AREA_RADIUS}) >= 0) exitWith {
	[_requester, RESUPPLY_MSG_BUSY_AREA] call MCC_fnc_medevacTell;
	false
};
if ((count _sideActive) >= (missionNamespace getVariable [RESUPPLY_SET_MAX_ACTIVE, RESUPPLY_DEF_MAX_ACTIVE])) exitWith {
	[_requester, RESUPPLY_MSG_MAX_ACTIVE] call MCC_fnc_medevacTell;
	false
};

//A truck parked at the base first; a new one only when the mission allows it
private _baseTruck = [_base, _side] call MCC_fnc_resupplyFindTruck;
private _class = "";
if (isNull _baseTruck) then {
	if (missionNamespace getVariable [RESUPPLY_SET_SPAWN, false]) then {_class = [_side] call MCC_fnc_resupplyTruckClass};
} else {
	_class = typeOf _baseTruck;
};
if (_class == "") exitWith {
	[_requester, [RESUPPLY_MSG_NO_TRUCK, RESUPPLY_MSG_NO_BASE_TRUCK] select (isNull _baseTruck && {!(missionNamespace getVariable [RESUPPLY_SET_SPAWN, false])})] call MCC_fnc_medevacTell;
	false
};

//Accepted: start the cooldown and register
private _cooldown = missionNamespace getVariable [RESUPPLY_SET_COOLDOWN, RESUPPLY_DEF_COOLDOWN];
if (_key != "") then {
	_cooldowns set [_key, time + _cooldown];
} else {
	(group _requester) setVariable [RESUPPLY_VAR_GROUP_NEXT, time + _cooldown];
};

private _id = (missionNamespace getVariable [RESUPPLY_NEXT_ID_VAR, 0]) + 1;
missionNamespace setVariable [RESUPPLY_NEXT_ID_VAR, _id];

private _dest = [_pos, RESUPPLY_DEST_RADIUS, _class, RESUPPLY_DEST_ROAD_CLEAR] call MCC_fnc_resupplyFindSpot;
private _mission = createHashMapFromArray [
	[RV_ID, _id],
	[RV_SIDE, _side],
	[RV_POS, _dest],
	[RV_DEST, _dest],
	[RV_REQ, _requester],
	[RV_REQ_GROUP, group _requester],
	[RV_BASE, _base],
	[RV_SPAWN, _base select 0],
	[RV_TRUCK, objNull],
	[RV_DRIVER, objNull],
	[RV_GROUP, grpNull],
	[RV_STARTED, time],
	[RV_COOLDOWN_KEY, _key],
	[RV_FOLLOW, !isPlayer _requester],
	[RV_BORROWED, false]
];
//Reserved so no other request takes it
if (!isNull _baseTruck) then {_baseTruck setVariable [RESUPPLY_VAR_BUSY, true, true]};
_active pushBack _mission;
missionNamespace setVariable [RESUPPLY_ACTIVE_VAR, _active];
[_mission, RESUPPLY_STEP_REQUESTED] call MCC_fnc_resupplyStatus;

[_mission, _class, _baseTruck] spawn MCC_fnc_resupplyRun;
true
