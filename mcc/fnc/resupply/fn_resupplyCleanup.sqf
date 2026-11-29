/*
	MCC_fnc_resupplyCleanup
	Server: ends a mission. The status entry and the active list entry are removed at once. A base truck is left
	where it is and gets its own driver back (a driver made for the job is deleted). A spawned truck and
	its driver are deleted once no player is near them (or after RESUPPLY_DESPAWN_TIMEOUT); a truck with a
	player inside is never deleted (only the AI driver is, and the truck is left). A destroyed truck is left
	to the mission's garbage collector. When the truck never arrived, the requester's cooldown is shortened.
	Params:
		0: HASHMAP - mission
		1: BOOL    - the truck reached the requester
	Returns: nothing
	Example: [_m, true] call MCC_fnc_resupplyCleanup;
*/
#include "resupplyDefines.hpp"

params [["_mission", createHashMap, [createHashMap]], ["_arrived", true, [true]]];

if (!isServer || {count _mission == 0}) exitWith {};

[_mission, RESUPPLY_STEP_OVER] call MCC_fnc_resupplyStatus;

private _id = _mission get RV_ID;
private _active = missionNamespace getVariable [RESUPPLY_ACTIVE_VAR, []];
missionNamespace setVariable [RESUPPLY_ACTIVE_VAR, _active select {(_x get RV_ID) != _id}];

//Never arrived: shorten the cooldown so the requester can call again soon
if (!_arrived) then {
	private _next = time + RESUPPLY_REFUND_COOLDOWN;
	private _key = _mission getOrDefault [RV_COOLDOWN_KEY, ""];
	if (_key != "") then {
		private _cooldowns = missionNamespace getVariable [RESUPPLY_COOLDOWN_VAR, createHashMap];
		_cooldowns set [_key, (_cooldowns getOrDefault [_key, 0]) min _next];
	} else {
		private _grp = _mission getOrDefault [RV_REQ_GROUP, grpNull];
		if (!isNull _grp) then {_grp setVariable [RESUPPLY_VAR_GROUP_NEXT, (_grp getVariable [RESUPPLY_VAR_GROUP_NEXT, 0]) min _next]};
	};
};

private _truck = _mission getOrDefault [RV_TRUCK, objNull];
private _driver = _mission getOrDefault [RV_DRIVER, objNull];
private _grp = _mission getOrDefault [RV_GROUP, grpNull];

//Base truck: left where it is; a driver made for the job is deleted, the truck's own driver is given back
if (_mission getOrDefault [RV_BORROWED, false]) exitWith {
	if (!isNull _truck) then {
		_truck setVariable [RESUPPLY_VAR_BUSY, false, true];
		if (alive _truck) then {_truck lockDriver (_mission getOrDefault [RV_LOCKED_DRIVER, false])};
	};
	if (_mission getOrDefault [RV_DRIVER_CREATED, false]) then {
		if (!isNull _driver) then {
			if (!isNull _truck && {vehicle _driver isEqualTo _truck}) then {_truck deleteVehicleCrew _driver} else {deleteVehicle _driver};
		};
		if (!isNull _grp && {(units _grp) isEqualTo []}) then {deleteGroup _grp};
	} else {
		[_mission] call MCC_fnc_resupplyRestoreGroup;
	};
};

[_truck, _driver, _grp] spawn {
	params ["_truck", "_driver", "_grp"];
	private _fnc_seen = {
		params ["_obj"];
		!isNull _obj && {(allPlayers findIf {alive _x && {(_x distance2D _obj) < RESUPPLY_DESPAWN_PLAYER_DIST}}) >= 0}
	};
	private _fnc_playerInside = {!isNull _truck && {((crew _truck) findIf {isPlayer _x}) >= 0}};

	private _tEnd = time + RESUPPLY_DESPAWN_TIMEOUT;
	waitUntil {
		sleep RESUPPLY_POLL;
		time > _tEnd || {!([_truck] call _fnc_seen) && {!([_driver] call _fnc_seen)}}
	};

	//A truck left to players can be driven by them
	if (call _fnc_playerInside) then {_truck lockDriver false};
	if (!isNull _driver) then {
		if (!isNull _truck && {vehicle _driver isEqualTo _truck}) then {_truck deleteVehicleCrew _driver} else {deleteVehicle _driver};
	};
	if (!isNull _truck && {alive _truck} && {!(call _fnc_playerInside)}) then {
		deleteVehicle _truck;
	};
	if (!isNull _grp && {(units _grp) isEqualTo []}) then {deleteGroup _grp};
};
