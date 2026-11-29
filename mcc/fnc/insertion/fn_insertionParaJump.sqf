/*==================================================================MCC_fnc_insertionParaJump=======================================================================
	One unit jumps from an aircraft with a parachute and lands on its spot near the drop point.
	Runs where the unit is local (moveOut, addBackpack, allowDamage, action and setVelocity need that):
	the server sends it with remoteExec to the unit.
	A unit without a parachute backpack gets one; its own backpack (with its contents) is given back after landing.
	The chute opens by itself (static line, or at a safe height on a HALO jump). AI chutes are steered to the spot,
	players steer their own. With the setting "safe descent" the unit takes no damage until it is on the ground.
	Params:
		0: OBJECT - the unit, inside the aircraft
		1: OBJECT - the aircraft
		2: ARRAY - drop point
		3: NUMBER (optional) - jumper number, spreads the landing spots
		4: BOOL (optional) - true for a HALO jump (free fall, late opening)
	Returns: nothing
	Example: [_unit, _plane, _pos, 3, false] remoteExec ["MCC_fnc_insertionParaJump", _unit];
//==================================================================================================================================================================*/
#include "insertionDefines.hpp"

params [
	["_unit", objNull, [objNull]],
	["_aircraft", objNull, [objNull]],
	["_target", [], [[]], [2, 3]],
	["_index", 0, [0]],
	["_halo", false, [false]]
];

if !(["MCC_fnc_insertionParaJump"] call MCC_fnc_remoteTrusted) exitWith {};
if (isNull _unit || {!local _unit} || {!alive _unit} || {_target isEqualTo []}) exitWith {};
if (_unit getVariable [INSERT_VAR_BUSY, false]) exitWith {};
if (!canSuspend) exitWith {_this spawn MCC_fnc_insertionParaJump};
_unit setVariable [INSERT_VAR_BUSY, true];

private _fnc_isChuteBag = {
	params ["_class"];
	_class != "" && {getText (configFile >> "CfgVehicles" >> _class >> "ParachuteClass") != ""}
};

private _chuteBag = missionNamespace getVariable [INSERT_SET_CHUTE, INSERT_PARA_BACKPACK];
if !([_chuteBag] call _fnc_isChuteBag) then {_chuteBag = INSERT_PARA_BACKPACK};
private _safe = missionNamespace getVariable [INSERT_SET_SAFE, true];
private _isAI = !isPlayer _unit;

//Each jumper has his own landing spot on a small spiral around the drop point
private _land = if (_index <= 0) then {
	[_target select 0, _target select 1, 0]
} else {
	_target getPos [INSERT_PARA_SPREAD * sqrt _index, _index * INSERT_PARA_SPREAD_ANGLE]
};

//Swap the backpack for a parachute
private _keepBag = [backpack _unit] call _fnc_isChuteBag;
private _savedBag = [];
if (!_keepBag) then {
	_savedBag = (getUnitLoadout _unit) param [5, []];
	removeBackpack _unit;
	_unit addBackpack _chuteBag;
};

//Give the backpack back and end the protection
private _fnc_finish = {
	if (alive _unit && {!_keepBag}) then {
		private _loadout = getUnitLoadout _unit;
		_loadout set [5, _savedBag];
		_unit setUnitLoadout _loadout;
	};
	_unit allowDamage true;
	_unit setVariable [INSERT_VAR_BUSY, false];
};

//Leave the aircraft and get clear of it: under and behind, with part of its speed
_unit allowDamage false;
private _vel = if (isNull _aircraft) then {[0, 0, 0]} else {velocity _aircraft};
private _exitPos = if (isNull _aircraft) then {getPosASL _unit} else {
	((getPosASL _aircraft) vectorAdd [0, 0, -INSERT_PARA_EXIT_BELOW]) vectorAdd ((vectorNormalized _vel) vectorMultiply -INSERT_PARA_EXIT_BEHIND)
};
unassignVehicle _unit;
moveOut _unit;
private _timeout = time + INSERT_EXIT_TIMEOUT;
waitUntil {sleep 0.05; isNull objectParent _unit || {time > _timeout}};
if (!isNull objectParent _unit) exitWith {call _fnc_finish};

_unit setPosASL _exitPos;
_unit setVelocity (_vel vectorMultiply INSERT_PARA_EXIT_VEL);

//Free fall until the chute opens
private _openAt = time + INSERT_PARA_STATIC_DELAY;
private _openATL = if (_isAI) then {INSERT_HALO_OPEN_ATL} else {INSERT_PARA_AUTO_OPEN_ATL};
while {alive _unit && {isNull objectParent _unit} && {!isTouchingGround _unit}} do {
	private _atl = (getPosATL _unit) select 2;
	private _openNow = (_atl < INSERT_PARA_AUTO_OPEN_ATL) || {if (_halo) then {_atl < _openATL} else {time > _openAt}};
	if (_openNow) exitWith {};

	//HALO: AI glide toward the spot during the free fall
	if (_halo && {_isAI}) then {
		private _pos = getPosASL _unit;
		private _v = velocity _unit;
		private _dx = (_land select 0) - (_pos select 0);
		private _dy = (_land select 1) - (_pos select 1);
		private _dist = sqrt (_dx * _dx + _dy * _dy);
		if (_dist > INSERT_PARA_ON_SPOT) then {
			private _speed = _dist min INSERT_PARA_FREEFALL_SPEED;
			_unit setVelocity [_dx / _dist * _speed, _dy / _dist * _speed, _v select 2];
		};
	};
	sleep INSERT_PARA_TICK;
};

//Open the chute, with a spare one if the engine does not open it
if (alive _unit && {isNull objectParent _unit} && {!isTouchingGround _unit}) then {
	_unit action ["OpenParachute", _unit];
	private _wait = time + INSERT_PARA_OPEN_WAIT;
	waitUntil {sleep 0.1; !isNull objectParent _unit || {time > _wait}};
	if (isNull objectParent _unit && {alive _unit}) then {
		private _chuteClass = getText (configFile >> "CfgVehicles" >> _chuteBag >> "ParachuteClass");
		if (_chuteClass == "") then {_chuteClass = INSERT_PARA_CHUTE_VEHICLE};
		private _chute = createVehicle [_chuteClass, getPosATL _unit, [], 0, "CAN_COLLIDE"];
		_chute setPosASL (getPosASL _unit);
		_chute setDir (getDir _unit);
		_unit moveInDriver _chute;
		if (backpack _unit == _chuteBag) then {removeBackpack _unit};
	};
};

if (!_safe) then {
	[_unit] spawn {
		params ["_unit"];
		sleep INSERT_PARA_SAFE_AFTER_OPEN;
		_unit allowDamage true;
	};
};

//Under the canopy: AI chutes are steered to the landing spot, slower near the ground
while {alive _unit && {(vehicle _unit) isKindOf "ParachuteBase"}} do {
	private _chute = vehicle _unit;
	if (_isAI && {local _chute}) then {
		private _pos = getPosASL _chute;
		private _atl = (getPosATL _chute) select 2;
		private _v = velocity _chute;
		private _dx = (_land select 0) - (_pos select 0);
		private _dy = (_land select 1) - (_pos select 1);
		private _dist = sqrt (_dx * _dx + _dy * _dy);
		if (_dist > INSERT_PARA_ON_SPOT) then {
			private _timeLeft = (_atl / ((-(_v select 2)) max INSERT_PARA_MIN_SINK)) max 1;
			private _limit = [INSERT_PARA_GUIDE_SPEED, INSERT_PARA_FLARE_SPEED] select (_atl < INSERT_PARA_FLARE_ATL);
			private _speed = (_dist / _timeLeft) min _limit;
			_chute setDir (_dx atan2 _dy);
			_chute setVelocity [_dx / _dist * _speed, _dy / _dist * _speed, _v select 2];
		} else {
			_chute setVelocity [0, 0, _v select 2];
		};
	};
	sleep INSERT_PARA_TICK;
};

//On the ground: keep the protection a moment, then give the backpack back
if (!_safe) then {_unit allowDamage false};
_timeout = time + INSERT_LAND_TIMEOUT;
waitUntil {
	sleep 0.5;
	!alive _unit
	|| {isNull objectParent _unit && {isTouchingGround _unit || {((getPosATL _unit) select 2) < INSERT_LANDED_ATL}}}
	|| {time > _timeout}
};
sleep INSERT_LAND_SAFE;
call _fnc_finish;
