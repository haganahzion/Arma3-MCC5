/*
	MCC_fnc_medevacSeatLocal
	Runs where the unit is local: puts it in, orders it into, or takes it out of the medevac helicopter.
	Only accepts calls from the server or from this machine.
	Params:
		0: OBJECT - unit
		1: OBJECT - helicopter
		2: STRING - "order" (AI walks to the cargo seat), "board" (put in a cargo seat now), "out" (get out now, or stop walking to it)
	Returns: nothing
	Example: [_unit, _heli, "board"] remoteExec ["MCC_fnc_medevacSeatLocal", _unit];
*/
#include "medevacDefines.hpp"

params [["_unit", objNull, [objNull]], ["_heli", objNull, [objNull]], ["_mode", "", [""]]];

if !(MEDEVAC_FROM_SERVER) exitWith {};
if (isNull _unit || {!local _unit} || {isNull _heli}) exitWith {};

switch (_mode) do {
	case MEDEVAC_SEAT_ORDER: {
		if (isPlayer _unit || {!alive _unit} || {vehicle _unit == _heli}) exitWith {};
		[_unit] allowGetIn true;
		_unit assignAsCargo _heli;
		[_unit] orderGetIn true;
	};
	case MEDEVAC_SEAT_BOARD: {
		if (!alive _unit || {vehicle _unit == _heli}) exitWith {};
		if (!isNull attachedTo _unit) then {detach _unit};
		if (!isNull objectParent _unit) then {moveOut _unit};
		_unit assignAsCargo _heli;
		_unit moveInCargo _heli;
	};
	case MEDEVAC_SEAT_OUT: {
		unassignVehicle _unit;
		if (!isPlayer _unit) then {[_unit] orderGetIn false};
		if (vehicle _unit == _heli) then {moveOut _unit};
	};
};
