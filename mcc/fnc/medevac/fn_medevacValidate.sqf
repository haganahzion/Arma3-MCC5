/*
	MCC_fnc_medevacValidate
	Server: checks a medevac or air evac request and registers it as a new mission.
	A call that came over the network from a client uses the sender's own unit as requester, and the side
	must be the sender's side. Tells the requester why a request was refused.
	Params:
		0: ARRAY  - position
		1: SIDE   - side
		2: OBJECT - requester (player or AI leader)
		3: STRING - MEDEVAC_TYPE_MEDEVAC or MEDEVAC_TYPE_AIREVAC
	Returns: HASHMAP - the new mission, or an empty HASHMAP when refused
	Example: private _m = [_pos, west, player, "medevac"] call MCC_fnc_medevacValidate;
*/
#include "medevacDefines.hpp"

params [["_pos", [], [[]]], ["_side", sideUnknown, [west]], ["_requester", objNull, [objNull]], ["_type", MEDEVAC_TYPE_MEDEVAC, [""]]];

private _refused = createHashMap;
if (!isServer) exitWith {_refused};

//Sender check: a client may only request for itself and its own side
if (isRemoteExecuted && {remoteExecutedOwner != clientOwner} && {remoteExecutedOwner != 2}) then {
	private _sender = [] call MCC_fnc_remoteSenderUnit;
	if (isNull _sender || {!alive _sender} || {side group _sender != _side}) then {
		diag_log format ["MCC medevac: refused %1 request from owner %2 (side %3)", _type, remoteExecutedOwner, _side];
		_requester = objNull;
		_side = sideUnknown;
	} else {
		_requester = _sender;
	};
};
if (isNull _requester || {!(_side in MEDEVAC_SIDES)}) exitWith {_refused};

//Position: [x, y] or [x, y, z] on the map
if (!((count _pos) in [2, 3]) || {(_pos findIf {!(_x isEqualType 0)}) >= 0}) exitWith {_refused};
_pos = [(_pos select 0) max 0 min worldSize, (_pos select 1) max 0 min worldSize, 0];

if (isPlayer _requester && {(_requester distance2D _pos) > MEDEVAC_MAX_REQUEST_DIST}) exitWith {
	[_requester, MEDEVAC_MSG_TOO_FAR] call MCC_fnc_medevacTell;
	_refused
};

//Enabled
private _isAirEvac = _type == MEDEVAC_TYPE_AIREVAC;
if (!(missionNamespace getVariable [MEDEVAC_SET_ENABLED, true]) || {_isAirEvac && {!(missionNamespace getVariable [MEDEVAC_SET_AIREVAC, true])}}) exitWith {
	[_requester, [MEDEVAC_MSG_DISABLED, MEDEVAC_MSG_AIREVAC_DISABLED] select _isAirEvac] call MCC_fnc_medevacTell;
	_refused
};
if (_isAirEvac && {!isPlayer _requester}) exitWith {_refused};

[] call MCC_fnc_medevacInit;
private _active = missionNamespace getVariable [MEDEVAC_ACTIVE_VAR, []];
private _cooldowns = missionNamespace getVariable [MEDEVAC_COOLDOWN_VAR, createHashMap];

//Cooldown: per player UID, per AI group
private _cooldown = missionNamespace getVariable [MEDEVAC_SET_COOLDOWN, MEDEVAC_DEF_COOLDOWN];
private _key = if (isPlayer _requester) then {getPlayerUID _requester} else {""};
private _next = if (_key != "") then {_cooldowns getOrDefault [_key, 0]} else {(group _requester) getVariable [MEDEVAC_VAR_GROUP_NEXT, 0]};
if (time < _next) exitWith {
	[_requester, MEDEVAC_MSG_COOLDOWN] call MCC_fnc_medevacTell;
	_refused
};

//One helicopter per area, limited per side
private _sideActive = _active select {(_x get MV_SIDE) == _side};
if ((_sideActive findIf {((_x get MV_POS) distance2D _pos) < MEDEVAC_AREA_RADIUS}) >= 0) exitWith {
	[_requester, MEDEVAC_MSG_BUSY_AREA] call MCC_fnc_medevacTell;
	_refused
};
if ((count _sideActive) >= (missionNamespace getVariable [MEDEVAC_SET_MAX_ACTIVE, MEDEVAC_DEF_MAX_ACTIVE])) exitWith {
	[_requester, MEDEVAC_MSG_MAX_ACTIVE] call MCC_fnc_medevacTell;
	_refused
};

//Accepted: start the cooldown and register
if (_key != "") then {
	_cooldowns set [_key, time + _cooldown];
} else {
	(group _requester) setVariable [MEDEVAC_VAR_GROUP_NEXT, time + _cooldown];
};

private _id = (missionNamespace getVariable [MEDEVAC_NEXT_ID_VAR, 0]) + 1;
missionNamespace setVariable [MEDEVAC_NEXT_ID_VAR, _id];

private _mission = createHashMapFromArray [
	[MV_ID, _id],
	[MV_TYPE, _type],
	[MV_SIDE, _side],
	[MV_POS, _pos],
	[MV_REQ, _requester],
	[MV_HELI, objNull],
	[MV_GROUP, grpNull],
	[MV_CREW, []],
	[MV_MEDICS, []],
	[MV_PADS, []],
	[MV_PATIENTS, []],
	[MV_SPAWN, _pos],
	[MV_PICKED, false],
	[MV_LOADED, []],
	[MV_COOLDOWN_KEY, _key],
	[MV_COOLDOWN_GROUP, [group _requester, grpNull] select (_key != "")]
];
_active pushBack _mission;
missionNamespace setVariable [MEDEVAC_ACTIVE_VAR, _active];
[_mission, MEDEVAC_STEP_REQUESTED] call MCC_fnc_medevacStatus;
_mission
