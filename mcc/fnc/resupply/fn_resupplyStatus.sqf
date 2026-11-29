/*
	MCC_fnc_resupplyStatus
	Server: shows the truck's current step to the players of its side (MCC_fnc_supportStatusSet).
	An empty text removes the entry.
	Params:
		0: HASHMAP - mission
		1: STRING  - status text
	Returns: nothing
	Example: [_m, "En route"] call MCC_fnc_resupplyStatus;
*/
#include "resupplyDefines.hpp"

params [["_mission", createHashMap, [createHashMap]], ["_text", "", [""]]];

if (count _mission == 0 || {isNil "MCC_fnc_supportStatusSet"}) exitWith {};

[
	format [RESUPPLY_STATUS_ID, _mission get RV_ID],
	_mission get RV_SIDE,
	RESUPPLY_STATUS_TYPE,
	_mission get RV_POS,
	_text
] call MCC_fnc_supportStatusSet;
