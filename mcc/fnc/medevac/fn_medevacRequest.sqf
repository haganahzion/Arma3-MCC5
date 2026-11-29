/*
	MCC_fnc_medevacRequest
	Server: starts a medevac for the wounded near a position. May be remoteExec'd to the server (target 2);
	a client may only request for its own side, and the sender's own unit becomes the requester.
	Params:
		0: ARRAY  - position of the wounded
		1: SIDE   - side of the wounded
		2: OBJECT - requester (player or AI leader), told what happens
	Returns: BOOL - true when a helicopter was sent
	Example: [getPosATL player, west, player] remoteExec ["MCC_fnc_medevacRequest", 2];
*/
#include "medevacDefines.hpp"

params [["_pos", [], [[]]], ["_side", sideUnknown, [west]], ["_requester", objNull, [objNull]]];

if (!isServer) exitWith {false};

private _mission = [_pos, _side, _requester, MEDEVAC_TYPE_MEDEVAC] call MCC_fnc_medevacValidate;
if (count _mission == 0) exitWith {false};

[_mission] spawn MCC_fnc_medevacRun;
true
