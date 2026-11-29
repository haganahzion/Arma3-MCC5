/*
	MCC_fnc_fireSupportCall  (client)
	Sends the player's fire support request to the server for the player's side
	(MCC_fnc_fireSupportRequest). The reply comes back through MCC_fnc_fireSupportNotify.
	Params:
		0: ARRAY  - target position
		1: STRING - "ARTY", "AIR" or "AUTO" (default)
	Returns: BOOL - true when the request was sent
	Example:
		[screenToWorld [0.5, 0.5], "AUTO"] call MCC_fnc_fireSupportCall;
*/
#include "fireSupportDefines.hpp"

params [["_pos", [], [[]]], ["_type", MCC_FS_TYPE_AUTO, [""]]];

if (!hasInterface || {isNull player} || {count _pos < 2}) exitWith {false};

_type = toUpper _type;
if !(_type in MCC_FS_TYPES) then {_type = MCC_FS_TYPE_AUTO};

[[_pos select 0, _pos select 1, 0], side group player, player, _type] remoteExecCall ["MCC_fnc_fireSupportRequest", 2];
true
