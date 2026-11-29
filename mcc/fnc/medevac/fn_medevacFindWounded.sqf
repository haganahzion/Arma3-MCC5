/*
	MCC_fnc_medevacFindWounded
	Server: finds wounded soldiers of a side near one or more positions, unconscious first, then nearest.
	Skips units in vehicles, units being carried, medevac crews and units another medevac already takes.
	Params:
		0: ARRAY  - list of center positions
		1: SIDE   - side
		2: NUMBER - search radius (m)
		3: NUMBER - most units to return
	Returns: ARRAY of OBJECT
	Example: private _wounded = [[_lz, _pos], west, 150, 2] call MCC_fnc_medevacFindWounded;
*/
#include "medevacDefines.hpp"

params [["_centers", [], [[]]], ["_side", sideUnknown, [west]], ["_radius", MEDEVAC_DEF_RADIUS, [0]], ["_max", MEDEVAC_DEF_MAX_WOUNDED, [0]]];

if (_centers isEqualTo []) exitWith {[]};

private _found = [];
{_found append (_x nearEntities [["CAManBase"], _radius])} forEach _centers;
_found = _found arrayIntersect _found;

private _first = _centers select 0;
private _list = [];
{
	private _state = [_x] call MCC_fnc_medevacWoundState;
	if (
		_state > MEDEVAC_STATE_OK
		&& {side group _x == _side}
		&& {isNull objectParent _x}
		&& {isNull attachedTo _x}
		&& {!(_x getVariable [MEDEVAC_VAR_CREW, false])}
		&& {!(_x getVariable [MEDEVAC_VAR_ASSIGNED, false])}
		&& {!(MEDEVAC_ROS_ACTIVE(_x))}
	) then {
		_list pushBack [((MEDEVAC_STATE_UNCONSCIOUS - _state) * 100000) + (_x distance2D _first), _x];
	};
} forEach _found;

_list sort true;
(_list select [0, _max max 0]) apply {_x select 1}
