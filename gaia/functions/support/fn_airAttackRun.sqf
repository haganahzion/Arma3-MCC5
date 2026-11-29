/* ----------------------------------------------------------------------------
Function: GAIA_fnc_airAttackRun

Description:
	Sends a GAIA aircraft to attack around a position without flying into the
	ground or into the other aircraft on the same fight (server).

	The aircraft circles the position (LOITER waypoint) instead of hovering or
	diving straight onto it, so its crew keeps firing at what the side has
	revealed while it stays on the move. Each aircraft on a fight gets its own
	slot: a wider circle and a higher altitude per slot, so two helicopters or two
	jets on one fight never share the same orbit.
	A minimum height above sea level is set from the highest ground under the
	circle (GAIA_AIR_TERRAIN_SAMPLES points), so hills and ridges around the
	fight can't catch a low-flying helicopter or a jet pulling out of a run.

Parameters:
	0: GROUP
	1: ARRAY  - position to attack
	2: NUMBER - (optional) slot, 0 for the first aircraft on this fight

Returns:
	BOOL - true when the attack order was given

Example:
	[_grp, _caPos, 1] call GAIA_fnc_airAttackRun;
---------------------------------------------------------------------------- */
#include "..\gaiaDefines.hpp"

params [["_grp", grpNull, [grpNull]], ["_pos", [], [[]]], ["_slot", 0, [0]]];

if (!isServer || {isNull _grp} || {!([_pos] call GAIA_fnc_isValidPos)}) exitWith {false};

private _veh = vehicle leader _grp;
if (!alive _veh || {!(_veh isKindOf "Air")}) exitWith {false};

private _isHeli = _veh isKindOf "Helicopter";
_slot = ((floor _slot) max 0) min (GAIA_AIR_SLOTS - 1);
private _center = [_pos select 0, _pos select 1, 0];

private _radius = [
	GAIA_AIR_PLANE_LOITER_RADIUS + _slot * GAIA_AIR_PLANE_SLOT_RADIUS,
	GAIA_AIR_HELI_LOITER_RADIUS + _slot * GAIA_AIR_HELI_SLOT_RADIUS
] select _isHeli;
private _height = [
	GAIA_AIR_PLANE_HEIGHT + _slot * GAIA_AIR_PLANE_SLOT_HEIGHT,
	GAIA_AIR_HELI_HEIGHT + _slot * GAIA_AIR_HELI_SLOT_HEIGHT
] select _isHeli;

// Highest ground under the circle and at the centre
private _top = getTerrainHeightASL _center;
for "_i" from 0 to (GAIA_AIR_TERRAIN_SAMPLES - 1) do {
	private _dir = _i * 360 / GAIA_AIR_TERRAIN_SAMPLES;
	_top = _top max (getTerrainHeightASL (_center getPos [_radius, _dir]));
	_top = _top max (getTerrainHeightASL (_center getPos [_radius / 2, _dir]));
};
private _floor = _top + ([GAIA_AIR_PLANE_TERRAIN_CLEARANCE, GAIA_AIR_HELI_TERRAIN_CLEARANCE] select _isHeli);

[_grp] call GAIA_fnc_removeWaypoints;
private _wp = _grp addWaypoint [_center, 0];
_wp setWaypointType "LOITER";
_wp setWaypointLoiterType "CIRCLE_L";
_wp setWaypointLoiterRadius _radius;
_wp setWaypointBehaviour "AWARE";
_wp setWaypointCombatMode "RED";
_wp setWaypointSpeed "NORMAL";

[_veh, "flyInHeight", _height] call GAIA_fnc_airVehicleCmd;
[_veh, "flyInHeightASL", [_floor, _floor, _floor]] call GAIA_fnc_airVehicleCmd;

// GAIA's own new waypoints: an aircraft that joined by itself must not count them as someone else's (GAIA_fnc_autoAirWatch)
if (_grp getVariable [GAIA_AUTO_AIR_FLAG, false]) then {_grp setVariable [GAIA_AUTO_AIR_SIG, [_grp] call GAIA_fnc_autoAirSig]};

if (missionNamespace getVariable ["MCC_GAIA_debug", false]) then {
	diag_log format ["GAIA air attack: %1 (%2) circles %3, slot %4, radius %5, height %6, floor ASL %7", _grp, typeOf _veh, _center, _slot, _radius, _height, round _floor];
};
true
