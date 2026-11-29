/*
	MCC_fnc_medevacDepart
	Server: the job is over. A spawned helicopter flies back where it came from and is removed once no player
	is near it (or after a timeout). A helicopter that was already in the mission flies back to the spot it
	started from and lands there (when it started in the air: lands at the side's nearest friendly base, or
	just flies back there when there is none) and is left there. Then the mission is cleaned up.
	Call from scheduled code.
	Params:
		0: HASHMAP - mission
	Returns: nothing
	Example: [_m] call MCC_fnc_medevacDepart;
*/
#include "medevacDefines.hpp"

params [["_mission", createHashMap, [createHashMap]]];

private _heli = _mission getOrDefault [MV_HELI, objNull];
[_mission, MEDEVAC_STEP_LEAVING] call MCC_fnc_medevacStatus;

if (MEDEVAC_HELI_OK(_heli)) then {
	if (_mission getOrDefault [MV_OWNED, true]) then {
		[_mission, _mission get MV_SPAWN] call MCC_fnc_medevacTakeOff;
		private _t = time + MEDEVAC_DESPAWN_TIMEOUT;
		sleep 10;
		waitUntil {
			sleep MEDEVAC_POLL;
			!MEDEVAC_HELI_OK(_heli)
			|| {time > _t}
			|| {(allPlayers findIf {alive _x && {(_x distance2D _heli) < MEDEVAC_DESPAWN_PLAYER_DIST}}) < 0}
		};
	} else {
		(_mission getOrDefault [MV_HOME, []]) params [["_homePos", getPosATL _heli], ["_homeDir", 0], ["_inAir", false]];
		private _target = [_homePos select 0, _homePos select 1, 0];
		private _land = !_inAir;
		if (_inAir) then {
			private _side = _mission get MV_SIDE;
			private _bases = ((missionNamespace getVariable [MEDEVAC_BASES_VAR, []]) select {(_x select 2) == _side}) apply {[(_x select 0) distance2D _heli, _x]};
			if (_bases isNotEqualTo []) then {
				_bases sort true;
				(_bases select 0 select 1) params ["_basePos", "_baseRadius"];
				// A free helipad in the base first, else a clear spot in it
				private _lz = [_basePos, _baseRadius, _heli] call MCC_fnc_medevacBasePad;
				if (_lz isEqualTo []) then {_lz = [_basePos, _baseRadius max MEDEVAC_LZ_STEP, [_heli] call MCC_fnc_medevacClearance] call MCC_fnc_medevacFindLZ};
				_target = if (_lz isEqualTo []) then {[_basePos select 0, _basePos select 1, 0]} else {_lz};
				_land = true;
			};
		};
		if (_land) then {
			[_mission, _target] call MCC_fnc_medevacFlyTo;
		} else {
			[_mission, _target] call MCC_fnc_medevacTakeOff;
			private _t = time + ((_heli distance2D _target) / MEDEVAC_SPEED_EST) + MEDEVAC_FLY_MARGIN;
			waitUntil {sleep MEDEVAC_POLL; !MEDEVAC_HELI_OK(_heli) || {(_heli distance2D _target) < MEDEVAC_ARRIVE_DIST} || {time > _t}};
		};
	};
};

[_mission] call MCC_fnc_medevacCleanup;
