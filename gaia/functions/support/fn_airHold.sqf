/* ----------------------------------------------------------------------------
Function: GAIA_fnc_airHold

Description:
	Makes a GAIA aircraft hold off from a target with friendlies too close
	(server): it flies to a spot GAIA_AIR_HOLD_OFFSET meters from the target on
	its own side and holds fire unless fired upon (GAIA_AIR_HOLD_COMBAT). The
	group is marked as flying air support, so GAIA_fnc_airSupport decides next
	cycle: another safe fight, back to the target once it is clear (a player's
	request), or back to normal orders. Does nothing when it already holds off
	from that target.

Parameters:
	0: GROUP
	1: ARRAY - target position

Returns:
	BOOL - true when a new hold order was given

Example:
	[_grp, _caPos] call GAIA_fnc_airHold;
---------------------------------------------------------------------------- */
#include "..\gaiaDefines.hpp"

params [["_grp", grpNull, [grpNull]], ["_pos", [], [[]]]];

if (!isServer || {isNull _grp} || {count _pos < 2}) exitWith {false};
if ((_grp getVariable [GAIA_AIR_HOLD_VAR, []]) isEqualTo _pos) exitWith {false};

private _veh = vehicle leader _grp;
if ((_grp getVariable ["GAIA_airPrevCombat", ""]) == "") then {_grp setVariable ["GAIA_airPrevCombat", combatMode _grp, false]};
[_grp] call GAIA_fnc_removeWaypoints;
[_grp, "setCombatMode", GAIA_AIR_HOLD_COMBAT] call GAIA_fnc_groupSet;
[_grp, "setBehaviour", "AWARE"] call GAIA_fnc_groupSet;

private _spot = _pos getPos [GAIA_AIR_HOLD_OFFSET, _pos getDir _veh];
private _wp = _grp addWaypoint [_spot, 0];
_wp setWaypointType "MOVE";

_grp setVariable ["GAIA_Order", GAIA_AIR_ORDER, false];
_grp setVariable ["GAIA_OrderTime", time, false];
_grp setVariable ["GAIA_airTarget", nil, false];
_grp setVariable [GAIA_AIR_HOLD_VAR, _pos, false];
// GAIA's own new waypoints: an aircraft that joined by itself must not count them as someone else's (GAIA_fnc_autoAirWatch)
if (_grp getVariable [GAIA_AUTO_AIR_FLAG, false]) then {_grp setVariable [GAIA_AUTO_AIR_SIG, [_grp] call GAIA_fnc_autoAirSig]};

if (missionNamespace getVariable ["MCC_GAIA_debug", false]) then {
	diag_log format ["GAIA air support %1: %2 (%3) holds off from %4, friendlies too close", side _grp, _grp, typeOf _veh, _pos];
};
true
