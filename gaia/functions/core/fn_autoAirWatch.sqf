/* ----------------------------------------------------------------------------
Function: GAIA_fnc_autoAirWatch

Description:
	Lets go of aircraft that joined GAIA by themselves (GAIA_fnc_autoAir) once
	someone else gives them orders (server, called by GAIA_fnc_perFrame every
	GAIA_AUTO_AIR_WATCH_INTERVAL seconds).

	At the end of every GAIA cycle the side's orders for these groups are noted
	(GAIA_AUTO_AIR_SIG, see GAIA_fnc_sideCycle). Between two cycles GAIA does not
	touch their waypoints, so new waypoints or a new direct move order seen while
	no cycle of that side runs came from Zeus, a player or a script. Such a group
	leaves GAIA (keeping those orders) and is flagged GAIA_AUTO_AIR_OPTOUT so it
	does not join again. Waypoints only being deleted do not count.

Parameters:
	none

Returns:
	NUMBER - groups let go this call

Example:
	[] call GAIA_fnc_autoAirWatch;
---------------------------------------------------------------------------- */
#include "..\gaiaDefines.hpp"

if (!isServer || {isNil "GAIA_AUTO_AIR_GROUPS"}) exitWith {0};

GAIA_AUTO_AIR_GROUPS = GAIA_AUTO_AIR_GROUPS select {
	!isNull _x && {(units _x) isNotEqualTo []} && {(_x getVariable ["GAIA_ZONE_INTEND", []]) isNotEqualTo []}
};

private _released = [];
{
	private _grp = _x;
	private _suffix = [side _grp] call GAIA_fnc_sideSuffix;
	if !(missionNamespace getVariable [GAIA_CYCLE_RUNNING_VAR + _suffix, false]) then {
		(_grp getVariable [GAIA_AUTO_AIR_SIG, [0, [], false]]) params ["_count", "_lastPos", "_direct"];
		([_grp] call GAIA_fnc_autoAirSig) params ["_nowCount", "_nowLastPos", "_nowDirect"];
		private _newWaypoints = _nowCount > 0 && {_nowCount != _count || {_nowLastPos isNotEqualTo _lastPos}};
		// A direct move order while GAIA's own landing at home runs is GAIA's
		private _newMove = _nowDirect && {!_direct} && {isNil {_grp getVariable "GAIA_airLanding"}};
		if (_newWaypoints || _newMove) then {_released pushBack _grp};
	};
} forEach GAIA_AUTO_AIR_GROUPS;

{
	private _grp = _x;
	_grp setVariable ["GAIA_ZONE_INTEND", nil, true];
	[_grp] call GAIA_fnc_unregisterGroup;
	_grp setVariable [GAIA_AUTO_AIR_OPTOUT, true];
	_grp setVariable [GAIA_AUTO_AIR_FLAG, nil];
	_grp setVariable [GAIA_AUTO_AIR_SIG, nil];
	// Undo air support settings without touching the new waypoints
	private _mode = _grp getVariable ["GAIA_airPrevCombat", ""];
	if (_mode != "") then {[_grp, "setCombatMode", _mode] call GAIA_fnc_groupSet};
	{_grp setVariable [_x, nil, false]} forEach ["GAIA_airPrevCombat", "GAIA_Order", "GAIA_airTarget", "GAIA_airLanding", GAIA_AIR_FORCED_VAR];
	if (missionNamespace getVariable ["MCC_GAIA_debug", false]) then {
		diag_log format ["GAIA auto air: %1 got orders from someone else and leaves GAIA", _grp];
	};
} forEach _released;

GAIA_AUTO_AIR_GROUPS = GAIA_AUTO_AIR_GROUPS - _released;
count _released
