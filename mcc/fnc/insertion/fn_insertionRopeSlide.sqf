/*==================================================================MCC_fnc_insertionRopeSlide======================================================================
	One unit slides down a fast rope from a hovering helicopter. Works for any unit and any helicopter: the unit is
	held under the rope origin and lowered at a steady speed, so it follows the helicopter if it drifts.
	No damage during the slide; a unit still high when the rope runs out is put on the ground under it.
	Runs where the unit is local (moveOut and allowDamage need that): the server sends it with remoteExec to the unit.
	Params:
		0: OBJECT - the unit, inside the helicopter
		1: OBJECT - the helicopter
		2: ARRAY - rope origin in the helicopter's model space
	Returns: nothing
	Example: [_unit, _heli, [1.2,1,-0.5]] remoteExec ["MCC_fnc_insertionRopeSlide", _unit];
//==================================================================================================================================================================*/
#include "insertionDefines.hpp"

params [
	["_unit", objNull, [objNull]],
	["_heli", objNull, [objNull]],
	["_origin", [0, 0, 0], [[]], [3]]
];

if !(["MCC_fnc_insertionRopeSlide"] call MCC_fnc_remoteTrusted) exitWith {};
if (isNull _unit || {isNull _heli} || {!local _unit} || {!alive _unit}) exitWith {};
if (_unit getVariable [INSERT_VAR_BUSY, false]) exitWith {};
if (!canSuspend) exitWith {_this spawn MCC_fnc_insertionRopeSlide};
_unit setVariable [INSERT_VAR_BUSY, true];

_unit allowDamage false;
unassignVehicle _unit;
moveOut _unit;
private _timeout = time + INSERT_EXIT_TIMEOUT;
waitUntil {sleep 0.05; isNull objectParent _unit || {time > _timeout}};
if (!isNull objectParent _unit) exitWith {
	_unit allowDamage true;
	_unit setVariable [INSERT_VAR_BUSY, false];
};

//Hang under the rope origin and slide down
private _offset = _origin vectorAdd [0, 0, -INSERT_ROPE_START_BELOW];
private _lowest = (_origin select 2) - INSERT_ROPE_LENGTH;
_unit attachTo [_heli, _offset];
[_unit, INSERT_ROPE_ANIM] remoteExec ["switchMove", 0];

private _last = time;
while {
	alive _unit && {alive _heli}
	&& {((_heli modelToWorld _offset) select 2) > INSERT_ROPE_GROUND_GAP}
	&& {(_offset select 2) > _lowest}
} do {
	sleep INSERT_ROPE_TICK;
	private _step = INSERT_ROPE_SLIDE_SPEED * (time - _last);
	_last = time;
	_offset = _offset vectorAdd [0, 0, -_step];
	_unit attachTo [_heli, _offset];
};

detach _unit;
_unit setVelocity [0, 0, 0];

//Rope too short or the helicopter climbed: no fall, put the unit on the ground
private _posATL = getPosATL _unit;
if (alive _unit && {(_posATL select 2) > INSERT_ROPE_DROP_MAX}) then {
	_unit setPosATL [_posATL select 0, _posATL select 1, 0];
};
[_unit, ""] remoteExec ["switchMove", 0];

sleep INSERT_LAND_SAFE;
_unit allowDamage true;
_unit setVariable [INSERT_VAR_BUSY, false];
