/*
	MCC_fnc_medevacStoreLoadouts
	Server: remembers the loadout of everyone in the back of the helicopter at pickup, so they get it back
	with full magazines at the destination (MCC_fnc_medevacArrive).
	Params:
		0: HASHMAP - mission
	Returns: ARRAY of OBJECT - the units aboard
	Example: [_m] call MCC_fnc_medevacStoreLoadouts;
*/
#include "medevacDefines.hpp"

params [["_mission", createHashMap, [createHashMap]]];

private _heli = _mission getOrDefault [MV_HELI, objNull];
if (isNull _heli) exitWith {[]};
private _crew = _mission getOrDefault [MV_CREW, []];
private _aboard = (crew _heli) select {alive _x && {!(_x in _crew)}};
{_x setVariable [MEDEVAC_VAR_LOADOUT, getUnitLoadout _x]} forEach _aboard;
_aboard
