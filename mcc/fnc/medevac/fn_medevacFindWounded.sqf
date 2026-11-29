/*
	MCC_fnc_medevacFindWounded
	Server: finds wounded soldiers of a side near one or more positions: unconscious first, then badly hurt,
	each nearest first, then (optionally) bodies of the side's fallen soldiers. Skips units in vehicles, units
	being carried, medevac crews, units another medevac already takes, and bodies of players.
	Params:
		0: ARRAY  - list of center positions
		1: SIDE   - side
		2: NUMBER - search radius (m)
		3: NUMBER - most living wounded to return
		4: NUMBER - (optional) most bodies to add after them
	Returns: ARRAY of OBJECT - living wounded first, then bodies
	Example: private _wounded = [[_lz, _pos], west, 150, 2] call MCC_fnc_medevacFindWounded;
*/
#include "medevacDefines.hpp"

params [["_centers", [], [[]]], ["_side", sideUnknown, [west]], ["_radius", MEDEVAC_DEF_RADIUS, [0]], ["_max", MEDEVAC_DEF_MAX_WOUNDED, [0]], ["_maxBodies", 0, [0]]];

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
private _result = (_list select [0, _max max 0]) apply {_x select 1};

if (_maxBodies > 0) then {
	private _bodies = [];
	{
		private _body = _x;
		if (
			(_centers findIf {(_body distance2D _x) < _radius}) >= 0
			&& {(MEDEVAC_CONFIG_SIDES param [getNumber (configOf _body >> "side"), civilian]) == _side}
			&& {isNull objectParent _body}
			&& {isNull attachedTo _body}
			&& {!(_body in allPlayers)}
			&& {!(_body getVariable [MEDEVAC_VAR_CREW, false])}
			&& {!(_body getVariable [MEDEVAC_VAR_ASSIGNED, false])}
		) then {
			_bodies pushBack [_body distance2D _first, _body];
		};
	} forEach allDeadMen;
	_bodies sort true;
	_result append ((_bodies select [0, _maxBodies]) apply {_x select 1});
};

_result
