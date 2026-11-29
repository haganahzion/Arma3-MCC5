/*
	MCC_fnc_squadTerminalUnitType  (players)
	Map icon type of a vehicle, unit or class name. For enemies this gets the perceived class from
	nearTargets, so a vague contact such as "LandVehicle" stays vague.
	Params:
		0: OBJECT or STRING - vehicle / unit, or a CfgVehicles class name
	Returns: STRING - MCC_ST_TYPE_*
*/
#include "squadTerminalDefines.hpp"

params [["_thing", "", ["", objNull]]];

private _class = if (_thing isEqualType objNull) then {typeOf _thing} else {_thing};
switch (true) do {
	case (_class == ""): {MCC_ST_TYPE_UNKNOWN};
	case (_class isKindOf "Plane"): {MCC_ST_TYPE_PLANE};
	case (_class isKindOf "Air"): {MCC_ST_TYPE_AIR};
	case (_class isKindOf "Ship"): {MCC_ST_TYPE_NAVAL};
	case (_class isKindOf "Tank"): {MCC_ST_TYPE_ARMOR};
	case (_class isKindOf "Wheeled_APC_F"): {MCC_ST_TYPE_MECH};
	case (_class isKindOf "StaticWeapon"): {MCC_ST_TYPE_STATIC};
	case (_class isKindOf "LandVehicle"): {MCC_ST_TYPE_MOTOR};
	case (_class isKindOf "Man"): {MCC_ST_TYPE_INF};
	default {MCC_ST_TYPE_UNKNOWN};
}
