/*
	MCC_fnc_medevacDestination
	Server: where a medevac or air evac takes its passengers. In order:
	1. the nearest friendly base of the side (MCC 5 BLUFOR / OPFOR / Independent Base modules or MCC_fnc_medevacAddBase): a free helipad in it first,
	2. the nearest helipad with no enemy within 800 m and at least 1 km from the pickup,
	3. a safe spot about 2.5 km from the pickup, away from the enemies and toward friendly forces.
	Call from scheduled code.
	Params:
		0: ARRAY - pickup position
		1: SIDE  - side
		2: NUMBER - (optional) clear radius the helicopter needs (MCC_fnc_medevacClearance)
		3: OBJECT - (optional) the helicopter, so a base helipad is kept for it
	Returns: ARRAY - [landing position, BOOL a helipad is already there]
	Example: ([_lz, west] call MCC_fnc_medevacDestination) params ["_destPos", "_hasPad"];
*/
#include "medevacDefines.hpp"

params [["_pickup", [], [[]]], ["_side", sideUnknown, [west]], ["_clear", MEDEVAC_LZ_CLEAR, [0]], ["_heli", objNull, [objNull]]];

//1. Friendly bases: a free helipad inside the base first, else a clear spot in it
private _bases = (missionNamespace getVariable [MEDEVAC_BASES_VAR, []]) select {(_x select 2) == _side};
if (_bases isNotEqualTo []) exitWith {
	private _sorted = _bases apply {[(_x select 0) distance2D _pickup, _x]};
	_sorted sort true;
	(_sorted select 0 select 1) params ["_basePos", "_baseRadius"];
	private _pad = [_basePos, _baseRadius, _heli] call MCC_fnc_medevacBasePad;
	if (_pad isNotEqualTo []) exitWith {[_pad, true]};
	private _lz = [_basePos, _baseRadius max MEDEVAC_LZ_STEP, _clear] call MCC_fnc_medevacFindLZ;
	if (_lz isEqualTo []) then {[[_basePos select 0, _basePos select 1, 0], false]} else {[_lz, false]}
};

//2. Helipads in friendly territory
private _pads = nearestObjects [_pickup, MEDEVAC_HELIPAD_TYPES, MEDEVAC_DEST_SEARCH, true];
private _padIndex = _pads findIf {
	!(_x getVariable [MEDEVAC_VAR_PAD, false])
	&& {(_x distance2D _pickup) >= MEDEVAC_DEST_MIN_DIST}
	&& {!surfaceIsWater (getPosATL _x)}
	&& {!([getPosATL _x, _side, MEDEVAC_DEST_ENEMY_RADIUS] call MCC_fnc_medevacEnemyNear)}
};
if (_padIndex >= 0) exitWith {
	private _padPos = getPosATL (_pads select _padIndex);
	[[_padPos select 0, _padPos select 1, 0], true]
};

//3. Safe spot away from the enemy and toward friendly forces
private _fnc_center = {
	params ["_units"];
	private _sum = [0, 0, 0];
	{_sum = _sum vectorAdd (getPosATL _x)} forEach _units;
	_sum vectorMultiply (1 / (count _units))
};

private _enemies = (_pickup nearEntities [MEDEVAC_ENEMY_TYPES, MEDEVAC_ENEMY_SCAN]) select {
	alive _x && {(_side getFriend (side _x)) < MEDEVAC_ENEMY_FRIENDSHIP}
};
private _friends = allUnits select {
	alive _x && {side group _x == _side} && {(_x distance2D _pickup) > MEDEVAC_FRIENDLY_MIN} && {(_x distance2D _pickup) < MEDEVAC_FRIENDLY_MAX}
};

private _vec = [0, 0, 0];
if (_enemies isNotEqualTo []) then {
	private _dir = ([_enemies] call _fnc_center) getDir _pickup;
	_vec = _vec vectorAdd [sin _dir, cos _dir, 0];
};
if (_friends isNotEqualTo []) then {
	private _dir = _pickup getDir ([_friends] call _fnc_center);
	_vec = _vec vectorAdd [sin _dir, cos _dir, 0];
};
private _baseDir = if ((vectorMagnitude _vec) > 0.01) then {(_vec select 0) atan2 (_vec select 1)} else {random 360};

private _result = [];
{
	private _spot = _pickup getPos [MEDEVAC_SAFE_DIST, _baseDir + _x];
	if (!surfaceIsWater _spot && {!([_spot, _side, MEDEVAC_DEST_ENEMY_RADIUS] call MCC_fnc_medevacEnemyNear)}) then {
		private _lz = [_spot, MEDEVAC_LZ_MAX_SEARCH, _clear] call MCC_fnc_medevacFindLZ;
		if (_lz isNotEqualTo []) exitWith {_result = [_lz, false]};
	};
	if (_result isNotEqualTo []) exitWith {};
} forEach [0, 30, -30, 60, -60, 90, -90];

if (_result isEqualTo []) then {
	//Nothing safe found: land at the pickup's first open spot away from the enemy
	private _lz = [_pickup getPos [MEDEVAC_SAFE_DIST, _baseDir], MEDEVAC_LZ_MAX_SEARCH, _clear] call MCC_fnc_medevacFindLZ;
	_result = if (_lz isEqualTo []) then {[[_pickup select 0, _pickup select 1, 0], false]} else {[_lz, false]};
};

_result
