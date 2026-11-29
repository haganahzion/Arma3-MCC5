/*
	MCC_fnc_medevacDepart
	Server: the helicopter flies back where it came from and is removed once no player is near it
	(or after a timeout), then the mission is cleaned up. Call from scheduled code.
	Params:
		0: HASHMAP - mission
	Returns: nothing
	Example: [_m] call MCC_fnc_medevacDepart;
*/
#include "medevacDefines.hpp"

params [["_mission", createHashMap, [createHashMap]]];

private _heli = _mission getOrDefault [MV_HELI, objNull];
if (MEDEVAC_HELI_OK(_heli)) then {
	[_mission, _mission get MV_SPAWN] call MCC_fnc_medevacTakeOff;
	private _t = time + MEDEVAC_DESPAWN_TIMEOUT;
	sleep 10;
	waitUntil {
		sleep MEDEVAC_POLL;
		!MEDEVAC_HELI_OK(_heli)
		|| {time > _t}
		|| {(allPlayers findIf {alive _x && {(_x distance2D _heli) < MEDEVAC_DESPAWN_PLAYER_DIST}}) < 0}
	};
};

[_mission] call MCC_fnc_medevacCleanup;
