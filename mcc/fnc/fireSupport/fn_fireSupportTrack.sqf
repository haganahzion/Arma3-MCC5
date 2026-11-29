/*
	MCC_fnc_fireSupportTrack  (server)
	Starts the live status of an accepted fire support request (MCC_fnc_supportStatusSet) and makes sure the
	check loop runs (MCC_fnc_fireSupportTick every MCC_FS_TICK_INTERVAL seconds until no request is left).
	Params:
		0: SIDE
		1: STRING - MCC_FS_KIND_ARTY, MCC_FS_KIND_AIR or MCC_FS_KIND_PILOT
		2: ARRAY  - target position
		3: GROUP  - firing group or aircraft group, grpNull for a pilot callout
		4: NUMBER - mission time the request ends at the latest
		5: OBJECT - (optional) requester, told when the aircraft has to hold off
	Returns: STRING - request id
*/
#include "fireSupportDefines.hpp"

params [
	["_side", sideUnknown, [west]],
	["_kind", "", [""]],
	["_pos", [], [[]]],
	["_grp", grpNull, [grpNull]],
	["_until", 0, [0]],
	["_requester", objNull, [objNull]]
];

if (!isServer) exitWith {""};

private _n = (localNamespace getVariable [MCC_FS_COUNTER_VAR, 0]) + 1;
localNamespace setVariable [MCC_FS_COUNTER_VAR, _n];
private _id = MCC_FS_ID_PREFIX + str _n;

private _active = localNamespace getVariable [MCC_FS_ACTIVE_VAR, createHashMap];
localNamespace setVariable [MCC_FS_ACTIVE_VAR, _active];
// [side, kind, position, group, until, status, requester, told about holding]
_active set [_id, [_side, _kind, _pos, _grp, _until, "", _requester, false]];

// First status right away
[_id] call MCC_fnc_fireSupportTick;

if !(localNamespace getVariable [MCC_FS_LOOP_VAR, false]) then {
	localNamespace setVariable [MCC_FS_LOOP_VAR, true];
	[] spawn {
		private _run = true;
		while {_run} do {
			sleep MCC_FS_TICK_INTERVAL;
			[] call MCC_fnc_fireSupportTick;
			// Stopping and clearing the flag in one go, so a request arriving now starts a new loop
			isNil {
				if ((count (localNamespace getVariable [MCC_FS_ACTIVE_VAR, createHashMap])) == 0) then {
					_run = false;
					localNamespace setVariable [MCC_FS_LOOP_VAR, false];
				};
			};
		};
	};
};

_id
