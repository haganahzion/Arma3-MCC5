/*
	MCC_fnc_resupplyGroupNeeds
	True when a group is low on supplies: half or more of its living soldiers with a primary weapon have fewer
	than RESUPPLY_LOW_MAGS spare magazines for it, or one of its land vehicles is low on fuel or has half or
	more of its turret magazines empty.
	Params:
		0: GROUP - group
	Returns: BOOL
	Example: if ([_grp] call MCC_fnc_resupplyGroupNeeds) then {...};
*/
#include "resupplyDefines.hpp"

params [["_grp", grpNull, [grpNull]]];

if (isNull _grp) exitWith {false};
private _units = (units _grp) select {alive _x};
if (_units isEqualTo []) exitWith {false};

//Soldiers
private _armed = 0;
private _low = 0;
{
	private _compatible = [primaryWeapon _x] call MCC_fnc_resupplyWeaponMags;
	if (_compatible isNotEqualTo []) then {
		_armed = _armed + 1;
		if (({(toLower _x) in _compatible} count (magazines _x)) < RESUPPLY_LOW_MAGS) then {_low = _low + 1};
	};
} forEach _units;
if (_armed > 0 && {(_low * 2) >= _armed}) exitWith {true};

//Vehicles the group rides in
private _vehicles = [];
{
	private _veh = objectParent _x;
	if (!isNull _veh && {_veh isKindOf RESUPPLY_LAND_KIND} && {alive _veh}) then {_vehicles pushBackUnique _veh};
} forEach _units;

(_vehicles findIf {
	private _mags = magazinesAllTurrets _x;
	fuel _x < RESUPPLY_LOW_FUEL
	|| {_mags isNotEqualTo [] && {({(_x select 2) <= 0} count _mags) >= (count _mags) * RESUPPLY_LOW_VEH_AMMO}}
}) >= 0
