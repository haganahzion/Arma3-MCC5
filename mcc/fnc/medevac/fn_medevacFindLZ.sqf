/*
	MCC_fnc_medevacFindLZ
	Finds a flat clear landing spot for the whole rotor disc, searching outward in rings from a center.
	Within the clear radius there may be no buildings, walls, fences, towers, power lines, trees, rocks,
	placed buildings, vehicles or other medevac pads, and the ground must be flat; bushes and small clutter
	are ignored. Use MCC_fnc_medevacClearance for the helicopter's clear radius.
	Call from scheduled code (it pauses briefly between rings).
	Params:
		0: ARRAY  - center position
		1: NUMBER - (optional) search radius (m)
		2: NUMBER - (optional) clear radius needed around the spot (m)
	Returns: ARRAY - landing position [x, y, 0], or [] when none was found
	Example: private _lz = [_pos, 300, 12] call MCC_fnc_medevacFindLZ;
*/
#include "medevacDefines.hpp"

params [["_center", [], [[]]], ["_maxDist", MEDEVAC_LZ_MAX_SEARCH, [0]], ["_clear", MEDEVAC_LZ_CLEAR, [0]]];

if (_center isEqualTo []) exitWith {[]};
_center = [_center select 0, _center select 1, 0];

//Pads of other running medevacs
private _otherPads = [];
{_otherPads append (_x getOrDefault [MV_PADS, []])} forEach (missionNamespace getVariable [MEDEVAC_ACTIVE_VAR, []]);

private _fnc_isClear = {
	params ["_pos"];
	if (surfaceIsWater _pos) exitWith {false};
	if ((_pos isFlatEmpty [-1, -1, MEDEVAC_LZ_MAX_GRADIENT, _clear, 0, false, objNull]) isEqualTo []) exitWith {false};
	if ((nearestTerrainObjects [_pos, MEDEVAC_LZ_HARD_TYPES, _clear, false, true]) isNotEqualTo []) exitWith {false};
	//Editor placed buildings and walls (terrain objects were checked above)
	if (((nearestObjects [_pos, MEDEVAC_LZ_OBJECT_TYPES, _clear, true]) select {!(_x isKindOf "HeliH") && {!(_x getVariable [MEDEVAC_VAR_CREW, false])}}) isNotEqualTo []) exitWith {false};
	if ((_pos nearEntities [MEDEVAC_LZ_VEHICLE_TYPES, _clear]) isNotEqualTo []) exitWith {false};
	if ((_otherPads findIf {!isNull _x && {(_x distance2D _pos) < MEDEVAC_LZ_PAD_GAP}}) >= 0) exitWith {false};
	true
};

private _result = [];
private _canSleep = canSuspend;
for "_r" from 0 to _maxDist step MEDEVAC_LZ_STEP do {
	private _count = (floor ((2 * pi * _r) / MEDEVAC_LZ_STEP)) max 1;
	private _start = random 360;
	for "_i" from 0 to (_count - 1) do {
		private _pos = _center getPos [_r, _start + (_i * 360 / _count)];
		_pos set [2, 0];
		if ([_pos] call _fnc_isClear) exitWith {_result = _pos};
	};
	if (_result isNotEqualTo []) exitWith {};
	if (_canSleep) then {sleep 0.01};
};

_result
