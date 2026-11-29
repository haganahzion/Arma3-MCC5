/*
	MCC_fnc_medevacPrepareHeli
	Server: marks a crewed helicopter as on a medevac / air evac job and sets it up: real size remembered
	for landing zones, cargo open for players but crew seats locked, enemies who get in put out again,
	and while on the job a watcher keeps the cargo unlocked and stops collision damage close to and low
	over a landing zone while moving (approach, touchdown, take-off).
	Params:
		0: HASHMAP - mission
		1: OBJECT  - helicopter
	Returns: nothing
	Example: [_m, _heli] call MCC_fnc_medevacPrepareHeli;
*/
#include "medevacDefines.hpp"

params [["_mission", createHashMap, [createHashMap]], ["_heli", objNull, [objNull]]];

if (isNull _heli) exitWith {};
private _side = _mission get MV_SIDE;

_heli setVariable [MEDEVAC_VAR_CREW, true, true];
_mission set [MV_HELI, _heli];
_mission set [MV_LZS, []];

//Remember the real size of this class for later landing zones (MCC_fnc_medevacClearance)
private _sizeCache = missionNamespace getVariable [MEDEVAC_SIZE_CACHE_VAR, createHashMap];
missionNamespace setVariable [MEDEVAC_SIZE_CACHE_VAR, _sizeCache];
(boundingBoxReal _heli) params ["_bb1", "_bb2"];
_sizeCache set [typeOf _heli, ((abs ((_bb2 select 0) - (_bb1 select 0))) max (abs ((_bb2 select 1) - (_bb1 select 1)))) / 2];

//Cargo open for players, crew seats closed (a player pilot would take the helicopter over)
_mission set [MV_OLD_LOCK, [locked _heli, lockedDriver _heli]];
_mission set [MV_OLD_TURRET_LOCKS, (_mission getOrDefault [MV_CREW_TURRETS, []]) apply {[_x, _heli lockedTurret _x]}];
_heli lock 0;
_heli lockDriver true;
{_heli lockTurret [_x, true]} forEach (_mission getOrDefault [MV_CREW_TURRETS, []]);

//Enemies who get in anyway are put out again
_heli setVariable [MEDEVAC_VAR_HELI_SIDE, _side];
_mission set [MV_EH, _heli addEventHandler ["GetIn", {
	params ["_veh", "", "_unit"];
	if (((_veh getVariable [MEDEVAC_VAR_HELI_SIDE, sideUnknown]) getFriend (side group _unit)) < MEDEVAC_ENEMY_FRIENDSHIP) then {moveOut _unit};
}]];
_heli flyInHeight MEDEVAC_FLY_HEIGHT;

//Watcher, only while on the job and while the server owns it (lock, land and damage need it local)
[_heli, _mission] spawn {
	params ["_heli", "_mission"];
	private _protected = false;
	while {!isNull _heli && {alive _heli} && {local _heli} && {_heli getVariable [MEDEVAC_VAR_CREW, false]}} do {
		if ((locked _heli) != 0) then {_heli lock 0};
		private _heliPos = getPosATL _heli;
		private _near = ((_heliPos select 2) < MEDEVAC_PROTECT_HEIGHT)
			&& {!(isTouchingGround _heli && {(speed _heli) < 1})}
			&& {((_mission getOrDefault [MV_LZS, []]) findIf {(_x distance2D _heliPos) < MEDEVAC_PROTECT_DIST}) >= 0};
		if (_near isNotEqualTo _protected) then {
			_protected = _near;
			_heli allowDamage !_protected;
		};
		sleep MEDEVAC_PROTECT_POLL;
	};
	//A spawned helicopter gets damage back here; a borrowed one when it is released
	if (!isNull _heli && {local _heli} && {_mission getOrDefault [MV_OWNED, true]}) then {_heli allowDamage true};
};
