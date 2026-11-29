/*
	MCC_fnc_airEvacRequest
	Server: sends a transport helicopter that picks up the requesting player and their squad and flies them
	to the nearest friendly base, helipad or safe spot. May be remoteExec'd to the server (target 2);
	the sender's own unit becomes the requester and must be a player of that side.
	Params:
		0: ARRAY  - pickup position
		1: SIDE   - side of the squad
		2: OBJECT - requesting player
	Returns: BOOL - true when a helicopter was sent
	Example: [getPosATL player, west, player] remoteExec ["MCC_fnc_airEvacRequest", 2];
*/
#include "medevacDefines.hpp"

params [["_pos", [], [[]]], ["_side", sideUnknown, [west]], ["_requester", objNull, [objNull]]];

if (!isServer) exitWith {false};

private _mission = [_pos, _side, _requester, MEDEVAC_TYPE_AIREVAC] call MCC_fnc_medevacValidate;
if (count _mission == 0) exitWith {false};

[_mission] spawn MCC_fnc_airEvacRun;
true
