/* ----------------------------------------------------------------------------
Function: GAIA_fnc_friendlyNear

Description:
	Air danger close check (server): is any living friendly of a side near a
	position? Friendly means the own side, or a side whose friendship is at least
	GAIA_FRIENDLY_FRIENDSHIP; civilians don't count. Men count by their group's
	side. Vehicles of every kind (cars, tanks, boats, static weapons and aircraft)
	count when a living friendly is in the crew; aircraft only when landed, or
	lower than GAIA_FRIENDLY_AIR_LOW and slower than GAIA_FRIENDLY_AIR_SLOW, so a
	landing medevac counts but a gunship flying over or making a run does not.
	A radius of 0 means no check (always false).

Parameters:
	0: ARRAY  - position
	1: SIDE   - side that wants to attack
	2: NUMBER - (optional) radius in meters, default setting MCC_GAIA_AIR_DANGERCLOSE
	3: OBJECT - (optional) vehicle to leave out (the attacking aircraft)

Returns:
	BOOL - true when friendlies are close (do NOT attack)

Example:
	if ([_caPos, east] call GAIA_fnc_friendlyNear) then {...};
---------------------------------------------------------------------------- */
#include "..\gaiaDefines.hpp"

params [["_pos", [], [[]]], ["_side", sideUnknown, [west]], ["_radius", -1, [0]], ["_ignore", objNull, [objNull]]];

if (count _pos < 2) exitWith {true};
if (_radius < 0) then {_radius = missionNamespace getVariable ["MCC_GAIA_AIR_DANGERCLOSE", GAIA_AIR_DANGERCLOSE_DEFAULT]};
if (_radius <= 0) exitWith {false};

private _fnc_friend = {
	alive _x
	&& {
		private _s = side group _x;
		_s isEqualTo _side || {_s isNotEqualTo civilian && {(_s getFriend _side) >= GAIA_FRIENDLY_FRIENDSHIP}}
	}
};

(([_pos select 0, _pos select 1, 0] nearEntities [GAIA_FRIENDLY_KINDS, _radius]) findIf {
	if (_x isKindOf "CAManBase") then {call _fnc_friend} else {
		_x != _ignore
		&& {alive _x}
		&& {!(_x isKindOf "Air") || {isTouchingGround _x} || {((getPosATL _x) select 2) < GAIA_FRIENDLY_AIR_LOW && {(speed _x) < GAIA_FRIENDLY_AIR_SLOW}}}
		&& {((crew _x) findIf _fnc_friend) > -1}
	}
}) > -1
