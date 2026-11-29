/*
	MCC_fnc_medevacTakeHeli
	Server: puts a helicopter already in the mission (MCC_fnc_medevacFindHeli) on a medevac / air evac job.
	Remembers where it stood (position, direction, in the air or not) so it flies back there at the end.
	An AI crew keeps flying it. Saved and given back at the end (MCC_fnc_medevacReleaseHeli): the group's
	waypoints (with statements, radius, timeout, formation, combat mode, speed), behaviour, combat mode,
	GAIA flag and GAIA zone (a GAIA group is taken out of GAIA while on the job), and each crewman's AI
	features. Empty seats (pilot, copilot, gunners, medics) are filled with new units that are deleted at
	the end. Waits until the server owns the helicopter; gives up when it does not. Call from scheduled code.
	Params:
		0: HASHMAP - mission
		1: OBJECT  - helicopter
		2: BOOL    - fill door gunner seats
		3: NUMBER  - medics to put in the back
	Returns: OBJECT - the helicopter, objNull when it could not be taken
	Example: [_m, _heli, true, 2] call MCC_fnc_medevacTakeHeli;
*/
#include "medevacDefines.hpp"

params [
	["_mission", createHashMap, [createHashMap]],
	["_heli", objNull, [objNull]],
	["_gunners", false, [false]],
	["_medicCount", 0, [0]]
];

if (isNull _heli) exitWith {objNull};

_heli setVariable [MEDEVAC_VAR_CREW, true, true];
_mission set [MV_OWNED, false];
_mission set [MV_HELI, _heli];
private _inAir = !isTouchingGround _heli && {((getPosATL _heli) select 2) > MEDEVAC_LOW_HEIGHT};
_mission set [MV_HOME, [getPosATL _heli, getDir _heli, _inAir]];
_mission set [MV_SPAWN, getPosATL _heli];
_mission set [MV_OLD_DAMAGE, isDamageAllowed _heli];

//Own crew and the AI features they had
private _oldCrew = (crew _heli) select {alive _x};
_mission set [MV_OLD_CREW, _oldCrew];
_mission set [MV_OLD_AI, _oldCrew apply {
	private _unit = _x;
	[_unit, MEDEVAC_SAVED_AI_FEATURES apply {[_x, _unit checkAIFeature _x]}]
}];

private _grp = grpNull;
if (_oldCrew isNotEqualTo [] && {alive (driver _heli)}) then {
	_grp = group (driver _heli);
	private _waypoints = (waypoints _grp) apply {[
		waypointPosition _x,
		waypointType _x,
		waypointBehaviour _x,
		waypointSpeed _x,
		waypointCombatMode _x,
		waypointFormation _x,
		waypointStatements _x,
		waypointCompletionRadius _x,
		waypointTimeout _x
	]};
	_mission set [MV_OLD_GROUP, [
		_grp,
		_waypoints,
		currentWaypoint _grp,
		behaviour (leader _grp),
		combatMode _grp,
		_grp getVariable MEDEVAC_VAR_NO_GAIA,
		_grp getVariable [MEDEVAC_GAIA_ZONE_VAR, []],
		_grp getVariable MEDEVAC_GAIA_AUTO_AIR_VAR
	]];
	//A GAIA group leaves GAIA while on the job
	if ((_grp getVariable [MEDEVAC_GAIA_ZONE_VAR, []]) isNotEqualTo []) then {
		_grp setVariable [MEDEVAC_GAIA_ZONE_VAR, nil, true];
		if (!isNil "GAIA_fnc_unregisterGroup") then {[_grp] call GAIA_fnc_unregisterGroup};
	};
	for "_i" from (count (waypoints _grp)) - 1 to 0 step -1 do {deleteWaypoint [_grp, _i]};
} else {
	_grp = createGroup [_mission get MV_SIDE, true];
	_mission set [MV_OLD_GROUP, []];
};
//GAIA must not give it orders while it is on the job
_grp setVariable [MEDEVAC_VAR_NO_GAIA, true, true];

[_mission, _heli, _grp, _gunners, _medicCount] call MCC_fnc_medevacCrewHeli;

//The server must own it (an empty helicopter a player parked can still be his)
private _tLocal = time + MEDEVAC_LOCAL_TIMEOUT;
waitUntil {sleep 0.25; local _heli || {time > _tLocal} || {!alive _heli}};
if (!local _heli || {!alive _heli}) exitWith {
	[_mission] call MCC_fnc_medevacReleaseHeli;
	_mission set [MV_HELI, objNull];
	objNull
};

[_mission, _heli] call MCC_fnc_medevacPrepareHeli;
_heli engineOn true;
_heli
