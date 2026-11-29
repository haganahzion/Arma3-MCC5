/*
	MCC_fnc_resupplyTell
	Server: sends a message to the players of the mission: the requester and the players of his group.
	Params:
		0: HASHMAP - mission
		1: STRING  - message
	Returns: nothing
	Example: [_m, "Supply truck is leaving."] call MCC_fnc_resupplyTell;
*/
#include "resupplyDefines.hpp"

params [["_mission", createHashMap, [createHashMap]], ["_text", "", [""]]];

if (count _mission == 0 || {_text == ""}) exitWith {};

private _units = [_mission getOrDefault [RV_REQ, objNull]];
private _grp = _mission getOrDefault [RV_REQ_GROUP, grpNull];
if (!isNull _grp) then {_units append (units _grp)};
[_units, _text] call MCC_fnc_medevacTell;
