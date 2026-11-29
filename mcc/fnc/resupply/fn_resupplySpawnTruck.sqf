/*
	MCC_fnc_resupplySpawnTruck
	Server: creates the supply truck at a clear spot (a road first) inside the mission's base, with only a driver
	of the side. The group is never adopted by GAIA, drives careless at normal speed and ignores enemies.
	The truck carries ammo (and fuel and repairs when its class can) so players can use the normal actions.
	Fills the mission's truck, driver, group and spawn.
	Params:
		0: HASHMAP - mission
		1: STRING  - truck class
	Returns: OBJECT - truck, objNull on failure (nothing is left behind)
	Example: private _truck = [_m, "B_Truck_01_ammo_F"] call MCC_fnc_resupplySpawnTruck;
*/
#include "resupplyDefines.hpp"

params [["_mission", createHashMap, [createHashMap]], ["_class", "", [""]]];

if (!isServer || {_class == ""} || {count _mission == 0}) exitWith {objNull};

private _side = _mission get RV_SIDE;
private _sideIndex = (RESUPPLY_SIDES find _side) max 0;
(_mission get RV_BASE) params ["_basePos", "_baseRadius"];

private _spawn = [_basePos, _baseRadius, _class, RESUPPLY_SPAWN_ROAD_CLEAR] call MCC_fnc_resupplyFindSpot;
private _truck = createVehicle [_class, _spawn, [], 0, "NONE"];
if (isNull _truck) exitWith {objNull};
_truck setDir (_spawn getDir (_mission get RV_DEST));
_truck setVariable [RESUPPLY_VAR_TRUCK, true, true];
_truck setFuel 1;
_truck lock 0;
_mission set [RV_TRUCK, _truck];
_mission set [RV_SPAWN, getPosATL _truck];

//Cargo for the normal rearm, refuel and repair actions
private _cfg = configOf _truck;
_truck setAmmoCargo 1;
if (getNumber (_cfg >> "transportFuel") > 0) then {_truck setFuelCargo 1};
if (getNumber (_cfg >> "transportRepair") > 0) then {_truck setRepairCargo 1};

private _grp = createGroup [_side, true];
//GAIA must never adopt this group
_grp setVariable [RESUPPLY_VAR_NO_GAIA, true, true];
_mission set [RV_GROUP, _grp];

private _driverClass = getText (_cfg >> "crew");
if !(_driverClass isKindOf RESUPPLY_MAN_KIND) then {_driverClass = RESUPPLY_DEF_DRIVER select _sideIndex};
private _driver = _grp createUnit [_driverClass, _spawn, [], 0, "NONE"];
if (isNull _driver) exitWith {
	deleteVehicle _truck;
	deleteGroup _grp;
	_mission set [RV_TRUCK, objNull];
	objNull
};
_driver moveInDriver _truck;
if !((driver _truck) isEqualTo _driver) exitWith {
	deleteVehicle _driver;
	deleteVehicle _truck;
	deleteGroup _grp;
	_mission set [RV_TRUCK, objNull];
	objNull
};
_mission set [RV_DRIVER, _driver];

_grp selectLeader _driver;
_grp setBehaviour RESUPPLY_BEHAVIOUR;
_grp setSpeedMode RESUPPLY_SPEED;
_grp setCombatMode RESUPPLY_COMBAT_MODE;
_grp allowFleeing 0;
{_driver disableAI _x} forEach RESUPPLY_DRIVER_AI_OFF;
_driver allowFleeing 0;
//Players may ride along but not take the wheel
_truck lockDriver true;
_truck
