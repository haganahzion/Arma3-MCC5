/*
	MCC_fnc_resupplyVehicleLocal
	Runs where the vehicle or some of its turrets are local. Without turret paths (on the vehicle's machine):
	full ammo, full fuel and repaired. With turret paths (on the machine of a turret's gunner or commander,
	whose turret magazines are local there): the magazines of those turrets are replaced by the turret's full
	default magazines. Only accepts calls from the server or from this machine.
	Params:
		0: OBJECT - vehicle
		1: ARRAY  - turret paths to refill on this machine ([] = the whole vehicle)
	Returns: nothing
	Example:
		[_veh] remoteExec ["MCC_fnc_resupplyVehicleLocal", _veh];
		[_veh, [[0]]] remoteExec ["MCC_fnc_resupplyVehicleLocal", _gunner];
*/
#include "resupplyDefines.hpp"

params [["_veh", objNull, [objNull]], ["_turrets", [], [[]]]];

if !(RESUPPLY_FROM_SERVER) exitWith {};
if (isNull _veh || {!alive _veh}) exitWith {};

if (_turrets isEqualTo []) exitWith {
	if (!local _veh) exitWith {};
	_veh setVehicleAmmo 1;
	_veh setFuel 1;
	_veh setDamage 0;
};

{
	private _path = _x;
	private _unit = _veh turretUnit _path;
	if (_path isEqualType [] && {!isNull _unit} && {local _unit}) then {
		private _full = getArray (([_veh, _path] call BIS_fnc_turretConfig) >> "magazines");
		if (_full isNotEqualTo []) then {
			private _current = _veh magazinesTurret _path;
			{_veh removeMagazinesTurret [_x, _path]} forEach (_current arrayIntersect _current);
			{_veh addMagazineTurret [_x, _path]} forEach _full;
		};
	};
} forEach _turrets;
