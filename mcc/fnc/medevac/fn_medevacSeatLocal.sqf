/*
	MCC_fnc_medevacSeatLocal
	Runs where the unit is local: puts it in, orders it into, or takes it out of the medevac helicopter.
	Only accepts calls from the server or from this machine.
	Params:
		0: OBJECT - unit
		1: OBJECT - helicopter
		2: STRING - "order" (AI walks to the cargo seat, its group owns the helicopter), "board" (put in a cargo
		            seat now), "boardSquad" (same, and the group owns the helicopter), "out" (get out now, or
		            stop walking to it)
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
		//The group must own the helicopter, or AI keep getting out to follow the leader
		(group _unit) addVehicle _heli;
		[_unit] allowGetIn true;
		_unit assignAsCargo _heli;
		[_unit] orderGetIn true;
	};
	case MEDEVAC_SEAT_BOARD;
	case MEDEVAC_SEAT_BOARD_SQUAD: {
		if (!alive _unit || {vehicle _unit == _heli}) exitWith {};
		if (!isNull attachedTo _unit) then {detach _unit};
		if (!isNull objectParent _unit) then {moveOut _unit};
		//Squad boarding: the group owns the helicopter, so AI do not get out to follow the leader
		if (!isPlayer _unit && {_mode == MEDEVAC_SEAT_BOARD_SQUAD}) then {
			(group _unit) addVehicle _heli;
			[_unit] allowGetIn true;
		};
		_unit assignAsCargo _heli;
		_unit moveInCargo _heli;
		if (!isPlayer _unit) then {[_unit] orderGetIn true};
	};
	case MEDEVAC_SEAT_OUT: {
		unassignVehicle _unit;
		if (!isPlayer _unit) then {[_unit] orderGetIn false};
		if (vehicle _unit == _heli) then {moveOut _unit};
		if (!isPlayer _unit && {_heli in (assignedVehicles (group _unit))}) then {(group _unit) leaveVehicle _heli};
	};
};
