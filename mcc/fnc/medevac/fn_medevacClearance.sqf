/*
	MCC_fnc_medevacClearance
	Clear radius a helicopter needs to land: half its size plus a margin, never less than the minimum.
	The size is, in order: the measured size of a helicopter of that class spawned earlier (cached by
	MCC_fnc_medevacSpawnHeli), the helicopter itself when one is given, sizeOf (only known once an object of
	the class exists), the config mapSize.
	Params:
		0: STRING or OBJECT - helicopter class or helicopter
	Returns: NUMBER - radius (m)
	Example: private _clear = ["B_Heli_Transport_01_F"] call MCC_fnc_medevacClearance;
*/
#include "medevacDefines.hpp"

params [["_heli", "", ["", objNull]]];

private _class = if (_heli isEqualType objNull) then {typeOf _heli} else {_heli};
if (_class == "") exitWith {MEDEVAC_LZ_CLEAR};

private _cache = missionNamespace getVariable [MEDEVAC_SIZE_CACHE_VAR, createHashMap];
private _half = _cache getOrDefault [_class, 0];
if (_half <= 0 && {_heli isEqualType objNull} && {!isNull _heli}) then {
	(boundingBoxReal _heli) params ["_p1", "_p2"];
	_half = ((abs ((_p2 select 0) - (_p1 select 0))) max (abs ((_p2 select 1) - (_p1 select 1)))) / 2;
};
if (_half <= 0) then {_half = (sizeOf _class) / 2};
if (_half <= 0) then {_half = (getNumber (configFile >> "CfgVehicles" >> _class >> "mapSize")) / 2};

(_half + MEDEVAC_LZ_MARGIN) max MEDEVAC_LZ_CLEAR
