/* ----------------------------------------------------------------------------
Function: GAIA_fnc_airHasAmmo

Description:
	True when an aircraft still has real ammo on any seat. Flares, chaff, smoke,
	laser batteries and horns don't count (GAIA_AIR_NON_WEAPON_MAGS).

Parameters:
	0: OBJECT - aircraft

Returns:
	BOOL

Example:
	if ([vehicle leader _grp] call GAIA_fnc_airHasAmmo) then {...};
---------------------------------------------------------------------------- */
#include "..\gaiaDefines.hpp"

params [["_veh", objNull, [objNull]]];

if (isNull _veh) exitWith {false};

((magazinesAllTurrets _veh) findIf {
	private _name = toLower (_x select 0);
	(_x select 2) > 0 && {(GAIA_AIR_NON_WEAPON_MAGS findIf {(_name find _x) > -1}) < 0}
}) > -1
