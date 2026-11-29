/*
	MCC_fnc_resupplyRun
	Server: runs one supply truck from start to end: take the base truck (or spawn one), drive to the requester,
	stay, drive back to where it started, clean up. Every way out ends in MCC_fnc_resupplyCleanup. Run with spawn.
	Params:
		0: HASHMAP - mission (from MCC_fnc_resupplyRequest)
		1: STRING  - truck class (used when no base truck is given)
		2: OBJECT  - base truck to borrow (objNull: spawn a new one)
	Returns: nothing
	Example: [_m, "B_Truck_01_ammo_F", objNull] spawn MCC_fnc_resupplyRun;
*/
#include "resupplyDefines.hpp"

params [["_mission", createHashMap, [createHashMap]], ["_class", "", [""]], ["_baseTruck", objNull, [objNull]]];

if (!isServer || {count _mission == 0}) exitWith {};

private _truck = if (isNull _baseTruck) then {
	[_mission, _class] call MCC_fnc_resupplySpawnTruck
} else {
	[_mission, _baseTruck] call MCC_fnc_resupplyBorrowTruck
};
if (isNull _truck) exitWith {
	if (!isNull _baseTruck) then {_baseTruck setVariable [RESUPPLY_VAR_BUSY, false, true]};
	[_mission, RESUPPLY_MSG_NO_TRUCK] call MCC_fnc_resupplyTell;
	[_mission, false] call MCC_fnc_resupplyCleanup;
};

[_mission, format [RESUPPLY_MSG_ON_WAY, mapGridPosition (_mission get RV_DEST)]] call MCC_fnc_resupplyTell;
[_mission, RESUPPLY_STEP_EN_ROUTE] call MCC_fnc_resupplyStatus;

private _result = [_mission, _mission get RV_DEST, RESUPPLY_DRIVE_TIMEOUT, _mission getOrDefault [RV_FOLLOW, false]] call MCC_fnc_resupplyDriveTo;

if (_result == RESUPPLY_DRIVE_LOST) exitWith {
	[_mission, RESUPPLY_MSG_LOST] call MCC_fnc_resupplyTell;
	[_mission, false] call MCC_fnc_resupplyCleanup;
};

private _arrived = _result == RESUPPLY_DRIVE_REACHED;
if (_arrived) then {
	if ([_mission] call MCC_fnc_resupplyStation) then {
		[_mission, RESUPPLY_MSG_LEAVING] call MCC_fnc_resupplyTell;
	} else {
		[_mission, RESUPPLY_MSG_LOST] call MCC_fnc_resupplyTell;
	};
} else {
	[_mission, RESUPPLY_MSG_NOT_REACHED] call MCC_fnc_resupplyTell;
};

//Back to where it started; a spawned truck is removed there, a base truck is left there
private _driver = _mission getOrDefault [RV_DRIVER, objNull];
if (RESUPPLY_TRUCK_OK(_truck,_driver)) then {
	[_mission, RESUPPLY_STEP_LEAVING] call MCC_fnc_resupplyStatus;
	[_mission, _mission get RV_SPAWN, RESUPPLY_RETURN_TIMEOUT, false] call MCC_fnc_resupplyDriveTo;
};
[_mission, _arrived] call MCC_fnc_resupplyCleanup;
