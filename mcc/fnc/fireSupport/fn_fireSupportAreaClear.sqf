/*
	MCC_fnc_fireSupportAreaClear  (server)
	True when no enemy of a side that can still fight is near a position. Counts men of hostile sides
	(friendship below MCC_FS_ENEMY_FRIENDSHIP, never civilians) that are alive, not captive, not
	incapacitated and not ACE unconscious, and vehicles with such a crew. Uses true positions, so only
	use it to remove markers and end requests, never to show anything.
	Params:
		0: ARRAY  - position
		1: SIDE   - side that wants fire support
		2: NUMBER - (optional) radius in meters, default MCC_GAIA_CA_SIZE (200)
	Returns: BOOL
	Example:
		if ([_pos, west] call MCC_fnc_fireSupportAreaClear) then {...};
*/
#include "fireSupportDefines.hpp"

params [["_pos", [], [[]]], ["_side", sideUnknown, [west]], ["_radius", -1, [0]]];

if (count _pos < 2) exitWith {true};
if (_radius < 0) then {_radius = missionNamespace getVariable ["MCC_GAIA_CA_SIZE", MCC_FS_CLEAR_RADIUS_DEFAULT]};

private _fnc_able = {
	alive _x
	&& {!captive _x}
	&& {lifeState _x != "INCAPACITATED"}
	&& {!(_x getVariable ["ACE_isUnconscious", false])}
	&& {
		private _s = side group _x;
		_s != civilian && {(_s getFriend _side) < MCC_FS_ENEMY_FRIENDSHIP}
	}
};

// Only enemies the side knows about count: once the ones it was fighting are dead the area is clear, even if an
// enemy nobody has seen is still close
(([_pos select 0, _pos select 1, 0] nearEntities [MCC_FS_CLEAR_KINDS, _radius]) findIf {
	(_side knowsAbout _x) >= MCC_FS_CLEAR_KNOWS
	&& {if (_x isKindOf "CAManBase") then {call _fnc_able} else {((crew _x) findIf _fnc_able) > -1}}
}) < 0
