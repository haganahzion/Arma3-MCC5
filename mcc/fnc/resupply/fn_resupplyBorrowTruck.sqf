/*
	MCC_fnc_resupplyBorrowTruck
	Server: takes a base truck for the mission. An empty truck gets a new driver of the side in a new group
	(both deleted at the end). A truck with an AI driver keeps him:
		alone in his group: his own group does the job. Its waypoints, behaviour, combat mode, speed mode and
		GAIA state are saved and it leaves GAIA for the job (MCC_fnc_resupplyRestoreGroup puts it all back);
		with other members: he is moved into a group of his own for the job and given back at the end
		(leader again when he was the leader).
	Fills the mission's truck, driver, group, spawn (where the truck stood) and what has to be given back.
	Params:
		0: HASHMAP - mission
		1: OBJECT  - truck from MCC_fnc_resupplyFindTruck
	Returns: OBJECT - truck, objNull on failure (the truck and driver are left as they were)
	Example: private _truck = [_m, _baseTruck] call MCC_fnc_resupplyBorrowTruck;
*/
#include "resupplyDefines.hpp"

params [["_mission", createHashMap, [createHashMap]], ["_truck", objNull, [objNull]]];

if (!isServer || {count _mission == 0} || {!alive _truck}) exitWith {objNull};

private _side = _mission get RV_SIDE;
private _sideIndex = (RESUPPLY_SIDES find _side) max 0;
private _driver = driver _truck;
private _created = !alive _driver;

_mission set [RV_BORROWED, true];
_mission set [RV_LOCKED_DRIVER, lockedDriver _truck];
_mission set [RV_SPAWN, getPosATL _truck];
_mission set [RV_DRIVER_CREATED, _created];
_mission set [RV_DRIVER_GROUP, grpNull];
_mission set [RV_GROUP_SAVE, createHashMap];
_mission set [RV_WAS_LEADER, false];

private _grp = grpNull;
switch (true) do {
	case _created: {
		_grp = createGroup [_side, true];
		private _driverClass = getText (configOf _truck >> "crew");
		if !(_driverClass isKindOf RESUPPLY_MAN_KIND) then {_driverClass = RESUPPLY_DEF_DRIVER select _sideIndex};
		_driver = _grp createUnit [_driverClass, getPosATL _truck, [], 0, "NONE"];
		if (!isNull _driver) then {_driver moveInDriver _truck};
	};
	case (((units group _driver) select {alive _x}) isEqualTo [_driver]): {
		_grp = group _driver;
		private _save = createHashMapFromArray [
			["waypoints", (waypoints _grp) apply {[
				waypointPosition _x, waypointType _x, waypointBehaviour _x, waypointSpeed _x, waypointCombatMode _x,
				waypointStatements _x, waypointCompletionRadius _x, waypointTimeout _x
			]}],
			["current", currentWaypoint _grp],
			["behaviour", behaviour _driver],
			["combatMode", combatMode _grp],
			["speedMode", speedMode _grp],
			["noGaia", _grp getVariable [RESUPPLY_VAR_NO_GAIA, false]],
			["intend", _grp getVariable [RESUPPLY_GAIA_INTEND_VAR, []]]
		];
		_mission set [RV_GROUP_SAVE, _save];
		//Out of GAIA for the job: without its zone intent the registry sweep does not take it back
		if (!isNil "GAIA_fnc_unregisterGroup") then {[_grp] call GAIA_fnc_unregisterGroup};
		_grp setVariable [RESUPPLY_GAIA_INTEND_VAR, nil, true];
		for "_i" from (count waypoints _grp - 1) to 0 step -1 do {deleteWaypoint [_grp, _i]};
	};
	default {
		_mission set [RV_DRIVER_GROUP, group _driver];
		_mission set [RV_WAS_LEADER, (leader group _driver) isEqualTo _driver];
		_grp = createGroup [_side, true];
		[_driver] joinSilent _grp;
	};
};
_mission set [RV_GROUP, _grp];
_mission set [RV_DRIVER, _driver];

if (isNull _driver || {!((driver _truck) isEqualTo _driver)}) exitWith {
	if (_created) then {
		if (!isNull _driver) then {deleteVehicle _driver};
		if ((units _grp) isEqualTo []) then {deleteGroup _grp};
	} else {
		[_mission] call MCC_fnc_resupplyRestoreGroup;
	};
	_mission set [RV_DRIVER, objNull];
	_mission set [RV_TRUCK, objNull];
	objNull
};

_mission set [RV_TRUCK, _truck];
_truck setVariable [RESUPPLY_VAR_BUSY, true, true];
[_grp, _driver, _truck] call MCC_fnc_resupplyPrepDriver;
_truck
