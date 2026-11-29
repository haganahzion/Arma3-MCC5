/*
	MCC_fnc_resupplyServiceVehicle
	Server: full ammo, full fuel and repaired for one vehicle, wherever it and its turrets are local. The vehicle
	itself is serviced on its owner's machine; turret magazines that are local to a gunner or commander on
	another machine are refilled there (MCC_fnc_resupplyVehicleLocal).
	Params:
		0: OBJECT - vehicle
	Returns: nothing
	Example: [_veh] call MCC_fnc_resupplyServiceVehicle;
*/
#include "resupplyDefines.hpp"

params [["_veh", objNull, [objNull]]];

if (!isServer || {!alive _veh}) exitWith {};

if (local _veh) then {[_veh] call MCC_fnc_resupplyVehicleLocal} else {[_veh] remoteExec ["MCC_fnc_resupplyVehicleLocal", _veh]};

//Turret magazines are local to the turret's gunner or commander: refill those on his machine
private _vehOwner = owner _veh;
private _byOwner = createHashMap;
{
	private _unit = _veh turretUnit _x;
	if (alive _unit && {(owner _unit) != _vehOwner}) then {
		private _entry = _byOwner getOrDefault [owner _unit, [_unit, []]];
		(_entry select 1) pushBack _x;
		_byOwner set [owner _unit, _entry];
	};
} forEach (allTurrets [_veh, false]);
{
	_y params ["_unit", "_paths"];
	[_veh, _paths] remoteExec ["MCC_fnc_resupplyVehicleLocal", _unit];
} forEach _byOwner;
