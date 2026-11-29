/*
	MCC_fnc_medevacFlyTo
	Server: flies the mission's helicopter to a landing position and lands it there (an invisible helipad is
	placed unless one is already there). Gives up when the helicopter is lost or runs out of time.
	Call from scheduled code.
	Params:
		0: HASHMAP - mission
		1: ARRAY   - landing position
		2: BOOL    - (optional) a helipad is already there
	Returns: BOOL - landed
	Example: if !([_m, _lz] call MCC_fnc_medevacFlyTo) then {...};
*/
#include "medevacDefines.hpp"

params [["_mission", createHashMap, [createHashMap]], ["_pos", [], [[]]], ["_hasPad", false, [false]]];

private _heli = _mission getOrDefault [MV_HELI, objNull];
private _grp = _mission getOrDefault [MV_GROUP, grpNull];
if (!MEDEVAC_HELI_OK(_heli) || {_pos isEqualTo []}) exitWith {false};

if (!_hasPad) then {
	private _pad = createVehicle [MEDEVAC_PAD_CLASS, _pos, [], 0, "CAN_COLLIDE"];
	_pad setVariable [MEDEVAC_VAR_PAD, true];
	(_mission get MV_PADS) pushBack _pad;
};

(_mission getOrDefault [MV_LZS, []]) pushBack _pos;
_heli land "NONE";
_heli flyInHeight MEDEVAC_FLY_HEIGHT;
_grp move _pos;

//Fly in
private _t = time + ((_heli distance2D _pos) / MEDEVAC_SPEED_EST) + MEDEVAC_FLY_MARGIN;
waitUntil {sleep MEDEVAC_POLL; !MEDEVAC_HELI_OK(_heli) || {(_heli distance2D _pos) < MEDEVAC_ARRIVE_DIST} || {time > _t}};
if (!MEDEVAC_HELI_OK(_heli) || {(_heli distance2D _pos) >= MEDEVAC_ARRIVE_DIST}) exitWith {false};

[_mission, MEDEVAC_STEP_LANDING] call MCC_fnc_medevacStatus;

//Land, one retry
private _landed = false;
for "_try" from 1 to 2 do {
	_heli land "LAND";
	_t = time + MEDEVAC_LAND_TIMEOUT;
	waitUntil {sleep MEDEVAC_POLL; !MEDEVAC_HELI_OK(_heli) || {isTouchingGround _heli && {(speed _heli) < 3}} || {time > _t}};
	_landed = MEDEVAC_HELI_OK(_heli) && {isTouchingGround _heli};
	if (_landed || {!MEDEVAC_HELI_OK(_heli)}) exitWith {};
	_heli land "NONE";
	_grp move _pos;
	sleep 5;
};

//Other mods may lock new vehicles: keep it open for players while on the ground
if (_landed) then {_heli lock 0};

//Show the gunners the enemies the side knows about near the landing zone
private _gunnerUnits = (_mission getOrDefault [MV_GUNNERS, []]) select {alive _x};
if (_landed && {_gunnerUnits isNotEqualTo []}) then {
	private _side = _mission get MV_SIDE;
	{
		private _enemy = _x;
		{_x reveal [_enemy, MEDEVAC_REVEAL_LEVEL]} forEach _gunnerUnits;
	} forEach ((_heli nearEntities [MEDEVAC_ENEMY_TYPES, MEDEVAC_REVEAL_RADIUS]) select {
		alive _x && {(_side getFriend (side _x)) < MEDEVAC_ENEMY_FRIENDSHIP} && {(_side knowsAbout _x) > 0}
	});
};

_landed
