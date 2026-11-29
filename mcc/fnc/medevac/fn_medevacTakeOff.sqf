/*
	MCC_fnc_medevacTakeOff
	Server: the mission's helicopter lifts off and heads for a position.
	Params:
		0: HASHMAP - mission
		1: ARRAY   - position to fly to
	Returns: nothing
	Example: [_m, _destPos] call MCC_fnc_medevacTakeOff;
*/
#include "medevacDefines.hpp"

params [["_mission", createHashMap, [createHashMap]], ["_pos", [], [[]]]];

private _heli = _mission getOrDefault [MV_HELI, objNull];
if (!MEDEVAC_HELI_OK(_heli) || {_pos isEqualTo []}) exitWith {};

_heli land "NONE";
_heli engineOn true;
_heli flyInHeight MEDEVAC_FLY_HEIGHT;
(_mission get MV_GROUP) move _pos;
