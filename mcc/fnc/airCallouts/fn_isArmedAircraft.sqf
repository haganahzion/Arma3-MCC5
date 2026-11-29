/*
	MCC_fnc_isArmedAircraft
	True when an aircraft has a real weapon on any seat (flares, lasers, horns and smoke don't count).
	The answer is kept on the vehicle, so the config is only read once per aircraft.
	Params:
		0: OBJECT - vehicle
	Returns: BOOL
	Example:
		if ([vehicle player] call MCC_fnc_isArmedAircraft) then {...};
*/
#include "airCalloutsDefines.hpp"

params [["_veh", objNull, [objNull]]];
if (isNull _veh || {!(_veh isKindOf "Air")}) exitWith {false};

private _cached = _veh getVariable "MCC_isArmedAircraft";
if (!isNil "_cached") exitWith {_cached};

private _weapons = [];
{_weapons append (_veh weaponsTurret _x)} forEach ([[-1]] + allTurrets [_veh, false]);

private _armed = (_weapons findIf {
	private _name = toLower _x;
	(MCC_CALLOUT_UNARMED_WEAPONS findIf {(_name find _x) > -1}) < 0
}) > -1;

_veh setVariable ["MCC_isArmedAircraft", _armed];
_armed
