/*
	MCC_fnc_resupplyRestoreGroup
	Server: gives a borrowed base truck's own AI driver back. When his own group did the job, its waypoints,
	current waypoint, behaviour, combat mode, speed mode, MCC_noAutoGAIA flag and GAIA zone intent are put
	back and it is registered with GAIA again. When he was moved into a job group, he joins his old group again
	(leader again when he was the leader); if that group is gone he stays in the job group, which is handed
	back to GAIA's normal rules. His disabled AI features are switched on again.
	Params:
		0: HASHMAP - mission
	Returns: nothing
	Example: [_m] call MCC_fnc_resupplyRestoreGroup;
*/
#include "resupplyDefines.hpp"

params [["_mission", createHashMap, [createHashMap]]];

if (!isServer || {count _mission == 0}) exitWith {};

private _driver = _mission getOrDefault [RV_DRIVER, objNull];
private _grp = _mission getOrDefault [RV_GROUP, grpNull];
private _save = _mission getOrDefault [RV_GROUP_SAVE, createHashMap];
private _home = _mission getOrDefault [RV_DRIVER_GROUP, grpNull];

if (alive _driver) then {{_driver enableAI _x} forEach RESUPPLY_DRIVER_AI_OFF};

//His own group did the job
if (count _save > 0) exitWith {
	if (isNull _grp) exitWith {};
	for "_i" from (count waypoints _grp - 1) to 0 step -1 do {deleteWaypoint [_grp, _i]};
	{
		_x params ["_pos", "_type", "_behaviour", "_speed", "_combat", "_statements", "_radius", "_timeout"];
		private _wp = _grp addWaypoint [_pos, 0];
		_wp setWaypointPosition [_pos, 0];
		_wp setWaypointType _type;
		_wp setWaypointBehaviour _behaviour;
		_wp setWaypointSpeed _speed;
		_wp setWaypointCombatMode _combat;
		_wp setWaypointStatements _statements;
		_wp setWaypointCompletionRadius _radius;
		_wp setWaypointTimeout _timeout;
	} forEach (_save getOrDefault ["waypoints", []]);
	private _current = _save getOrDefault ["current", 0];
	if (_current < count waypoints _grp) then {_grp setCurrentWaypoint [_grp, _current]};

	_grp setBehaviour (_save getOrDefault ["behaviour", "AWARE"]);
	_grp setCombatMode (_save getOrDefault ["combatMode", "YELLOW"]);
	_grp setSpeedMode (_save getOrDefault ["speedMode", "NORMAL"]);
	_grp setVariable [RESUPPLY_VAR_NO_GAIA, _save getOrDefault ["noGaia", false], true];

	private _intend = _save getOrDefault ["intend", []];
	if (_intend isNotEqualTo []) then {
		_grp setVariable [RESUPPLY_GAIA_INTEND_VAR, _intend, true];
		if (!isNil "GAIA_fnc_registerGroup") then {[_grp] call GAIA_fnc_registerGroup};
	};
};

//He was moved into a job group
if (alive _driver && {!isNull _home} && {(side _home) isEqualTo (side group _driver)}) then {
	[_driver] joinSilent _home;
	if (_mission getOrDefault [RV_WAS_LEADER, false]) then {_home selectLeader _driver};
} else {
	if (!isNull _grp) then {_grp setVariable [RESUPPLY_VAR_NO_GAIA, nil, true]};
};
if (!isNull _grp && {(units _grp) isEqualTo []}) then {deleteGroup _grp};
