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

_heli land "NONE";
_heli flyInHeight MEDEVAC_FLY_HEIGHT;
_grp move _pos;

//Fly in
private _t = time + ((_heli distance2D _pos) / MEDEVAC_SPEED_EST) + MEDEVAC_FLY_MARGIN;
waitUntil {sleep MEDEVAC_POLL; !MEDEVAC_HELI_OK(_heli) || {(_heli distance2D _pos) < MEDEVAC_ARRIVE_DIST} || {time > _t}};
if (!MEDEVAC_HELI_OK(_heli) || {(_heli distance2D _pos) >= MEDEVAC_ARRIVE_DIST}) exitWith {false};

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

_landed
