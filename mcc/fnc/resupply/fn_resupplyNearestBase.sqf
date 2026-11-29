/*
	MCC_fnc_resupplyNearestBase
	The friendly base of a side nearest to a position (bases registered by the MCC 5 BLUFOR / OPFOR / Independent Base modules,
	MCC_fnc_medevacAddBase).
	Params:
		0: ARRAY - position
		1: SIDE  - side
	Returns: ARRAY - [base position, radius], or [] when the side has no base
	Example: private _base = [_pos, west] call MCC_fnc_resupplyNearestBase;
*/
#include "resupplyDefines.hpp"

params [["_pos", [], [[]]], ["_side", sideUnknown, [west]]];

if (count _pos < 2) exitWith {[]};

private _best = [];
private _bestDist = 1e10;
{
	_x params [["_basePos", [], [[], objNull]], ["_radius", 0, [0]], ["_baseSide", sideUnknown, [west]]];
	if (_basePos isEqualType objNull) then {_basePos = if (isNull _basePos) then {[]} else {getPosATL _basePos}};
	if (_baseSide isEqualTo _side && {count _basePos >= 2}) then {
		private _dist = _basePos distance2D _pos;
		if (_dist < _bestDist) then {
			_bestDist = _dist;
			_best = [[_basePos select 0, _basePos select 1, 0], _radius max RESUPPLY_SPAWN_MIN_RADIUS];
		};
	};
} forEach (missionNamespace getVariable [RESUPPLY_BASES_VAR, []]);
_best
