/* ----------------------------------------------------------------------------
Function: GAIA_fnc_doAttackHelicopter

Description:
	Normal GAIA attack order for a helicopter, plane or drone: circles the
	target in its own orbit (GAIA_fnc_airAttackRun). Aircraft of the side already
	attacking within GAIA_AIR_SLOT_SHARE_RADIUS of the target push it to the next
	slot, so they don't fly into each other.

Parameters:
	0: GROUP
	1: ARRAY - target position

Returns:
	NUMBER - waypoints left
---------------------------------------------------------------------------- */
#include "..\..\gaiaDefines.hpp"

params [["_group", grpNull, [grpNull]], ["_targetPos", [], [[]]]];

if (isNull _group) exitWith {0};

private _isHeli = (vehicle leader _group) isKindOf "Helicopter";
private _slot = {
	_x != _group
	&& {alive leader _x}
	&& {(vehicle leader _x) isKindOf "Air"}
	&& {((vehicle leader _x) isKindOf "Helicopter") isEqualTo _isHeli}
	&& {(_x getVariable ["GAIA_Order", ""]) in ["DoAttack", GAIA_AIR_ORDER]}
	&& {
		private _p = _x getVariable ["GAIA_OrderPosition", []];
		_p isEqualType [] && {count _p >= 2} && {(_p distance2D _targetPos) < GAIA_AIR_SLOT_SHARE_RADIUS}
	}
} count ([side _group] call GAIA_fnc_getGroups);

if !([_group, _targetPos, _slot] call GAIA_fnc_airAttackRun) then {
	[_group] call GAIA_fnc_removeWaypoints;
	[_group, _targetPos, "SAD"] call GAIA_fnc_addAttackWaypoint;
};

((count (waypoints _group)) - currentWaypoint _group)
