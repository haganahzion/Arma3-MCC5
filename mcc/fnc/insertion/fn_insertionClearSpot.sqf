/*==================================================================MCC_fnc_insertionClearSpot=======================================================================
	Nearest spot to a position with open sky above it (no trees, buildings or other objects in a column around it),
	for a fast rope hover or a helicopter landing. Searches rings around the position, the position itself first.
	Params:
		0: ARRAY - position
		1: NUMBER (optional) - search radius in metres
		2: NUMBER (optional) - open space needed around the spot in metres
		3: BOOL (optional) - true when the spot must also be flat enough to land on
	Returns: ARRAY - position ATL [x, y, 0], the given position when nothing better is found
	Example: _spot = [_pos, 50, 9] call MCC_fnc_insertionClearSpot;
//==================================================================================================================================================================*/
#include "insertionDefines.hpp"

params [
	["_pos", [], [[]], [2, 3]],
	["_radius", INSERT_CLEAR_ROPE_RADIUS, [0]],
	["_clearance", INSERT_CLEAR_ROTOR, [0]],
	["_needFlat", false, [false]]
];

if (_pos isEqualTo []) exitWith {[]};
private _center = [_pos select 0, _pos select 1, 0];

//True when nothing but the ground is under the probe lines at the spot and around it
private _fnc_isClear = {
	params ["_spot"];
	if (surfaceIsWater _spot) exitWith {false};
	if (_needFlat && {(_spot isFlatEmpty [-1, -1, INSERT_LAND_GRADIENT, _clearance, 0, false, objNull]) isEqualTo []}) exitWith {false};
	private _probes = [_spot] + ([0, 90, 180, 270] apply {_spot getPos [_clearance, _x]});
	(_probes findIf {
		private _low = AGLToASL [_x select 0, _x select 1, INSERT_CLEAR_PROBE_LOW];
		private _hits = lineIntersectsSurfaces [_low vectorAdd [0, 0, INSERT_CLEAR_PROBE_HIGH], _low, objNull, objNull, true, INSERT_CLEAR_PROBE_HITS];
		(_hits findIf {!isNull (_x select 2) || {!isNull (_x select 3)}}) >= 0
	}) < 0
};

if ([_center] call _fnc_isClear) exitWith {_center};

private _found = [];
for "_r" from INSERT_CLEAR_STEP to _radius step INSERT_CLEAR_STEP do {
	private _count = (ceil ((2 * pi * _r) / INSERT_CLEAR_STEP)) max 6;
	for "_i" from 0 to (_count - 1) do {
		private _spot = _center getPos [_r, _i * 360 / _count];
		if ([_spot] call _fnc_isClear) exitWith {_found = _spot};
	};
	if (_found isNotEqualTo []) exitWith {};
};

if (_found isEqualTo []) then {_center} else {[_found select 0, _found select 1, 0]}
