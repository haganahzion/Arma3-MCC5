/*
	MCC_fnc_medevacCleanup
	Server: ends a mission. When the helicopter is still flying with passengers aboard, it first lands at the
	nearest landing zone and lets them out (crew and helicopter are never deleted while passengers are in the
	air). Then the crew, medics, helicopter and helipads are deleted and the mission is removed from the active
	list. When nobody was picked up, the requester's cooldown is shortened so they can call again soon.
	A destroyed helicopter wreck is left to the mission's garbage collector.
	Call from scheduled code (the emergency landing waits).
	Params:
		0: HASHMAP - mission
	Returns: nothing
	Example: [_m] call MCC_fnc_medevacCleanup;
*/
#include "medevacDefines.hpp"

params [["_mission", createHashMap, [createHashMap]]];

if (count _mission == 0) exitWith {};

private _heli = _mission getOrDefault [MV_HELI, objNull];
private _crew = _mission getOrDefault [MV_CREW, []];

private _fnc_passengers = {(crew _heli) select {alive _x && {!(_x in _crew)}}};
private _fnc_inAir = {alive _heli && {((getPosATL _heli) select 2) >= MEDEVAC_LOW_HEIGHT}};

//Passengers in the air: land first, the crew stays until they are out
if (!isNull _heli && {canSuspend} && {call _fnc_inAir} && {(call _fnc_passengers) isNotEqualTo []}) then {
	private _tEnd = time + MEDEVAC_EMERGENCY_TIMEOUT;
	while {MEDEVAC_HELI_OK(_heli) && {call _fnc_inAir} && {(call _fnc_passengers) isNotEqualTo []} && {time < _tEnd}} do {
		private _lz = [getPosATL _heli, MEDEVAC_LZ_MAX_SEARCH, [_heli] call MCC_fnc_medevacClearance] call MCC_fnc_medevacFindLZ;
		if (_lz isEqualTo []) then {_lz = _heli getPos [MEDEVAC_LZ_MAX_SEARCH, random 360]; _lz set [2, 0]};
		[_mission, _lz] call MCC_fnc_medevacFlyTo;
	};
};

//Passengers out on their own machines once the helicopter is down
private _passengers = [];
if (!isNull _heli) then {
	_passengers = call _fnc_passengers;
	if (_passengers isNotEqualTo [] && {!(call _fnc_inAir)}) then {
		{[_x, _heli, MEDEVAC_SEAT_OUT] remoteExec ["MCC_fnc_medevacSeatLocal", _x]} forEach _passengers;
		for "_try" from 1 to 2 do {
			if (canSuspend) then {sleep MEDEVAC_DROP_WAIT};
			_passengers = call _fnc_passengers;
			{[_x, _heli, MEDEVAC_SEAT_OUT] remoteExec ["MCC_fnc_medevacSeatLocal", _x]} forEach _passengers;
		};
		if (canSuspend) then {sleep MEDEVAC_DROP_WAIT};
		_passengers = call _fnc_passengers;
	};
};
private _keepHeli = _passengers isNotEqualTo [] && {call _fnc_inAir};
if (_keepHeli) then {
	diag_log format ["MCC medevac %1: could not land with passengers aboard, the helicopter and crew are kept", _mission get MV_ID];
};

{
	_x setVariable [MEDEVAC_VAR_ASSIGNED, false, true];
	_x setVariable [MEDEVAC_VAR_LOADOUT, nil];
} forEach (((_mission getOrDefault [MV_PATIENTS, []]) + (_mission getOrDefault [MV_LOADED, []]) + _passengers) select {!isNull _x});

//Nobody picked up: shorten the cooldown
if !(_mission getOrDefault [MV_PICKED, false]) then {
	private _next = time + MEDEVAC_REFUND_COOLDOWN;
	private _key = _mission getOrDefault [MV_COOLDOWN_KEY, ""];
	if (_key != "") then {
		private _cooldowns = missionNamespace getVariable [MEDEVAC_COOLDOWN_VAR, createHashMap];
		_cooldowns set [_key, (_cooldowns getOrDefault [_key, 0]) min _next];
	} else {
		private _grp = _mission getOrDefault [MV_COOLDOWN_GROUP, grpNull];
		if (!isNull _grp) then {_grp setVariable [MEDEVAC_VAR_GROUP_NEXT, (_grp getVariable [MEDEVAC_VAR_GROUP_NEXT, 0]) min _next]};
	};
};

if (!_keepHeli) then {
	//Crew and medics, alive or dead
	{
		if (!isNull _x) then {
			if (!isNull _heli && {vehicle _x == _heli}) then {_heli deleteVehicleCrew _x} else {deleteVehicle _x};
		};
	} forEach _crew;

	if (!isNull _heli && {alive _heli}) then {deleteVehicle _heli};

	private _grp = _mission getOrDefault [MV_GROUP, grpNull];
	if (!isNull _grp && {(units _grp) isEqualTo []}) then {deleteGroup _grp};
};

{if (!isNull _x) then {deleteVehicle _x}} forEach (_mission getOrDefault [MV_PADS, []]);

[_mission, MEDEVAC_STEP_OVER] call MCC_fnc_medevacStatus;

private _active = missionNamespace getVariable [MEDEVAC_ACTIVE_VAR, []];
private _id = _mission get MV_ID;
missionNamespace setVariable [MEDEVAC_ACTIVE_VAR, _active select {(_x get MV_ID) != _id}];
