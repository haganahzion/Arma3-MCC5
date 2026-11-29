/*
	MCC_fnc_supportStatusSet  (server)
	Keeps the list of support calls in progress (fire support, CAS, medevac, air evac) so players can follow them
	until they finish. Each side's list is public in missionNamespace "MCC_supportActive_<side suffix>" as
	[[id, type, position, status text, time of the last change], ...]. An empty status removes the entry.
	Params:
		0: STRING - unique id of the call (e.g. "medevac_12")
		1: SIDE   - side that called it
		2: STRING - type: "CAS", "ARTY", "MEDEVAC" or "AIREVAC"
		3: ARRAY  - position (the target, the pickup point)
		4: STRING - status shown to players, e.g. "En route", "Landing", "On station"; "" when it is over
	Returns: nothing
	Example:
		["medevac_3", west, "MEDEVAC", _pos, "En route"] call MCC_fnc_supportStatusSet;
		["medevac_3", west, "MEDEVAC", _pos, ""] call MCC_fnc_supportStatusSet;
*/
#define MCC_SUPPORT_VAR "MCC_supportActive_"

params [["_id", "", [""]], ["_side", sideUnknown, [west]], ["_type", "", [""]], ["_pos", [], [[]]], ["_status", "", [""]]];

if (!isServer || {_id == ""} || {_side == sideUnknown}) exitWith {};
if (count _pos < 2) then {_pos = [0, 0, 0]};

private _all = localNamespace getVariable ["MCC_supportStatus", createHashMap];
private _key = [_id, str _side];
if (_status == "") then {
	_all deleteAt _key;
} else {
	_all set [_key, [_id, _type, [_pos select 0, _pos select 1, 0], _status, time, _side]];
};
localNamespace setVariable ["MCC_supportStatus", _all];

private _list = (values _all select {(_x select 5) == _side}) apply {_x select [0, 5]};
missionNamespace setVariable [MCC_SUPPORT_VAR + ([_side] call GAIA_fnc_sideSuffix), _list, true];
