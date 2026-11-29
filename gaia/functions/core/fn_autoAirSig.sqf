/* ----------------------------------------------------------------------------
Function: GAIA_fnc_autoAirSig

Description:
	Short picture of a group's orders, used to see when someone other than
	GAIA gives orders to an aircraft that joined GAIA by itself:
	[waypoint count, position of the last waypoint, leader has a direct move order].
	Waypoints being completed do not change it.

Parameters:
	0: GROUP

Returns:
	ARRAY - [NUMBER, ARRAY, BOOL]

Example:
	_grp setVariable [GAIA_AUTO_AIR_SIG, [_grp] call GAIA_fnc_autoAirSig];
---------------------------------------------------------------------------- */
#include "..\gaiaDefines.hpp"

params [["_grp", grpNull, [grpNull]]];

if (isNull _grp) exitWith {[0, [], false]};

private _wps = waypoints _grp;
[
	count _wps,
	if (_wps isEqualTo []) then {[]} else {waypointPosition (_wps select ((count _wps) - 1))},
	((expectedDestination leader _grp) param [1, ""]) == GAIA_AUTO_AIR_DIRECT_MOVE
]
