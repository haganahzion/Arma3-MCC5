/*
	MCC_fnc_medevacStatus
	Server: shows the mission's current step to the players of its side (MCC_fnc_supportStatusSet).
	An empty text removes the entry.
	Params:
		0: HASHMAP - mission
		1: STRING  - status text
	Returns: nothing
	Example: [_m, "En route"] call MCC_fnc_medevacStatus;
*/
#include "medevacDefines.hpp"

params [["_mission", createHashMap, [createHashMap]], ["_text", "", [""]]];

if (count _mission == 0 || {isNil "MCC_fnc_supportStatusSet"}) exitWith {};

private _type = _mission get MV_TYPE;
[
	format ["%1_%2", _type, _mission get MV_ID],
	_mission get MV_SIDE,
	[MEDEVAC_STATUS_TYPE_MEDEVAC, MEDEVAC_STATUS_TYPE_AIREVAC] select (_type == MEDEVAC_TYPE_AIREVAC),
	_mission get MV_POS,
	_text
] call MCC_fnc_supportStatusSet;
