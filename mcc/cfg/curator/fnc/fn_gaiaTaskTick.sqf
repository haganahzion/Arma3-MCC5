/*
	MCC_fnc_gaiaTaskTick  (server, every 5 s from the task loop and when a fight ends)
	For a group with GAIA_followTasks: picks the nearest unfinished task of the group's side that has a destination,
	makes sure an MCC zone covers it (creating one if needed) and points GAIA at that zone.
	The task comes first. Until the group is at the task (GAIA_TASK_ARRIVE_RADIUS m or inside the task zone) it
	"marches" (GAIA_taskMarch):
		- GAIA gives it no other orders (GAIA_fnc_issueOrders leaves marching groups alone), so it is never sent
		  off to another fight, a clear spot or a transport job, and its march order never times out.
		- march mode (GAIA_fnc_marchAI, switched by GAIA_fnc_contactTick): return fire and keep walking; only
		  enemies within GAIA_MARCH_ENGAGE_RADIUS m make it stop and fight.
		- watchdog: the march waypoint is put back when it is gone or points elsewhere, and set again when the
		  group gets no closer on foot for GAIA_MARCH_STUCK_TIME s. Rides: GAIA_fnc_vehicleTick.
	At the task the march ends and GAIA runs the group in the task zone (attack what is there, patrol).
	An arrived group that gets more than GAIA_TASK_LEAVE_RADIUS m away and leaves the zone marches back.
	When the task is done, the next call moves the group on to the next task. With no tasks left, the group
	patrols its last zone (or the nearest one).
	Params:
		0: GROUP
*/
#include "..\..\..\..\gaia\functions\gaiaDefines.hpp"
params [["_group", grpNull, [grpNull]]];
if (!isServer || {isNull _group}) exitWith {};
private _leader = leader _group;
if (!alive _leader || {isPlayer _leader}) exitWith {};

// Task destination as a position: BIS_fnc_taskDestination returns a position, an object, [object, precision]
// or objNull (no destination / unknown task). Returns [] when there is no usable destination.
private _fnc_taskPos = {
	private _d = [_this] call BIS_fnc_taskDestination;
	if (_d isEqualType [] && {_d isNotEqualTo []} && {(_d select 0) isEqualType objNull}) then {_d = _d select 0};
	if (_d isEqualType objNull) then {_d = if (isNull _d) then {[]} else {getPosATL _d}};
	if (!(_d isEqualType []) || {count _d < 2} || {(_d select 0) isEqualTo 0 && {(_d select 1) isEqualTo 0}}) then {_d = []};
	_d
};

private _current = _group getVariable ["GAIA_followTask", ""];
// Tasks of the leader; AI units may not hold task data, so also use the server's list of MCC tasks for this side
private _all = [_leader] call BIS_fnc_tasksUnit;
{
	_x params ["_id", "_owner"];
	if ((_owner isEqualType west && {_owner == side _group}) || {_owner isEqualType [] && {side _group in _owner}}) then {_all pushBackUnique _id};
} forEach (missionNamespace getVariable ["MCC_taskRegistry", []]);
// Tasks this group held for GAIA_TASK_HOLD_MAX without them completing are skipped (see _fnc_finish)
private _skipped = ((_group getVariable ["GAIA_taskSkipped", []]) select {
	_x isEqualType [] && {(time - (_x param [1, 0])) < GAIA_TASK_SKIP_TIME}
});
_group setVariable ["GAIA_taskSkipped", _skipped];
_skipped = _skipped apply {_x select 0};
private _tasks = _all select {
	!([_x] call BIS_fnc_taskCompleted) && {!(_x in _skipped)} && {(_x call _fnc_taskPos) isNotEqualTo []}
};
// No open tasks: patrol. Keep the current zone, or take the nearest one (or make one around the group).
if (_tasks isEqualTo []) exitWith {
	if ((_group getVariable ["GAIA_ZONE_INTEND", []]) isEqualTo []) then {
		private _zone = [getPosATL _leader] call MCC_fnc_gaiaNearestZone;
		if (_zone < 1) then {
			_zone = [] call MCC_fnc_MWnextZoneNumber;
			[_zone, getPosATL _leader, [300, 300]] call MCC_fnc_MWUpdateZone;
		};
		_group setVariable ["GAIA_ZONE_INTEND", [str _zone, "MOVE"], true];
		[_group] call GAIA_fnc_registerGroup;
	};
	_group setVariable ["GAIA_followTask", "", true];
	if (_group getVariable ["GAIA_taskHunt", false]) then {
		_group setVariable ["GAIA_taskHunt", nil, true];
		[_group] call GAIA_fnc_removeWaypoints;
	};
	_group setVariable ["GAIA_taskArrived", nil];
	// Was on its way to a task that is now done: stop and let GAIA run it in the zone
	if (_group getVariable ["GAIA_taskMarch", false]) then {
		_group setVariable ["GAIA_taskMarch", nil, true];
		[_group] call GAIA_fnc_removeWaypoints;
	};
};

// Keep the current task while it's open, else the nearest open one
private _task = if (_current in _tasks) then {_current} else {
	private _withDist = _tasks apply {
		[_leader distance2D (_x call _fnc_taskPos), _x]
	};
	_withDist sort true;
	(_withDist select 0) select 1
};
private _intend = _group getVariable ["GAIA_ZONE_INTEND", []];
if (_group getVariable ["GAIA_contactEnded", false]) then {_group setVariable ["GAIA_contactEnded", nil, true]};
private _dest = _task call _fnc_taskPos;
private _debug = missionNamespace getVariable ["MCC_GAIA_debug", false];

// An able enemy close to the leader (true positions, used only to decide the group can stop fighting)
private _fnc_enemyClose = {
	params ["_group"];
	private _side = side _group;
	((leader _group) nearEntities [["CAManBase", "LandVehicle", "StaticWeapon"], GAIA_MARCH_ENGAGE_RADIUS]) findIf {
		private _crew = if (_x isKindOf "CAManBase") then {[_x]} else {crew _x};
		alive _x && {(_crew findIf {
			alive _x
			&& {((side group _x) getFriend _side) < GAIA_ENEMY_FRIENDSHIP}
			&& {side group _x != civilian}
			&& {!captive _x}
			&& {lifeState _x != "INCAPACITATED"}
			&& {!(_x getVariable ["ACE_isUnconscious", false])}
		}) > -1}
	} > -1
};

// In contact: an able enemy close by, or any enemy the leader knows of within GAIA_TASK_CONTACT_RANGE
// (an MG or sniper firing from a few hundred meters counts too)
private _fnc_inContact = {
	params ["_group"];
	([_group] call _fnc_enemyClose) || {((leader _group) targets [true, GAIA_TASK_CONTACT_RANGE]) isNotEqualTo []}
};

// Send the group to the task: one MOVE waypoint, march order. The order is a patrol with the task as its
// position, so GAIA's vehicle logic sees the destination and the group isn't counted as busy with a fight.
// Deep water between a group on foot and its task (a river): AI can't plan a walk across it and just stand there.
// Returns the position of the nearest bridge to cross first, or [] when there is no water in the way or no bridge.
// A bridge is a road piece the map marks as a bridge (getRoadInfo). The answer is kept per task position so the
// scan runs once, not on every new march order.
private _fnc_waterRoute = {
	params ["_group", "_dest"];
	if (vehicle leader _group != leader _group) exitWith {[]};
	private _cache = _group getVariable ["GAIA_marchBridgeCache", []];
	if ((_cache param [0, []]) isEqualTo _dest) exitWith {_cache param [1, []]};
	private _from = getPosATL leader _group;
	private _dist = _from distance2D _dest;
	private _dir = _from getDir _dest;
	private _step = GAIA_WATER_STEP max (_dist / GAIA_WATER_MAX_SAMPLES);
	private _crossing = [];
	for "_d" from _step to _dist step _step do {
		private _p = _from getPos [_d, _dir];
		if (surfaceIsWater _p && {(getTerrainHeightASL _p) < -GAIA_WATER_WADE_DEPTH}) exitWith {_crossing = _p};
	};
	private _result = [];
	if (_crossing isNotEqualTo []) then {
		private _bridges = (_crossing nearRoads GAIA_WATER_BRIDGE_SEARCH) select {(getRoadInfo _x) param [8, false]};
		if (_bridges isNotEqualTo []) then {
			// BIS_fnc_sortBy hands its input list to the code as _input0, _input1, ...
			private _best = [_bridges, [_from, _dest], {(_input0 distance2D _x) + (_input1 distance2D _x)}, "ASCEND"] call BIS_fnc_sortBy;
			_result = getPosATL (_best select 0);
		};
	};
	_group setVariable ["GAIA_marchBridgeCache", [_dest, _result]];
	_result
};

private _fnc_march = {
	params ["_group", "_dest"];
	[_group] call GAIA_fnc_removeWaypoints;
	// Over the bridge first when a river is in the way
	private _bridge = [_group, _dest] call _fnc_waterRoute;
	_group setVariable ["GAIA_marchBridge", _bridge];
	if (_bridge isNotEqualTo []) then {
		private _wpB = _group addWaypoint [_bridge, 0];
		_wpB setWaypointType "MOVE";
		_wpB setWaypointCompletionRadius GAIA_MARCH_WP_RADIUS;
		if (missionNamespace getVariable ["MCC_GAIA_debug", false]) then {diag_log format ["GAIA tasks: %1 crosses the water at the bridge %2", _group, _bridge]};
	};
	private _wp = _group addWaypoint [_dest, 0];
	_wp setWaypointType "MOVE";
	_wp setWaypointBehaviour (["UNCHANGED", GAIA_MARCH_BEHAVIOUR] select (behaviour leader _group != "COMBAT"));
	_wp setWaypointCombatMode GAIA_MARCH_COMBAT_MODE;
	_wp setWaypointSpeed GAIA_MARCH_SPEED;
	_wp setWaypointCompletionRadius GAIA_MARCH_WP_RADIUS;
	// Start with the bridge when there is one, else with the task
	_group setCurrentWaypoint ([_wp, (waypoints _group) select ((count waypoints _group) - 2)] select (_bridge isNotEqualTo []));
	_group setVariable ["GAIA_Order", "DoPatrol", false];
	_group setVariable ["GAIA_OrderTime", time, false];
	_group setVariable ["GAIA_OrderPosition", _dest, false];
	// Progress is measured toward the bridge first when there is one
	_group setVariable ["GAIA_marchProgress", [time, (leader _group) distance2D ([_dest, _bridge] select (_bridge isNotEqualTo []))]];
	_group setVariable ["GAIA_taskMarch", true, true];
};

// At the task: close enough. Arriving needs the leader near the task itself (an existing zone can be big);
// staying also counts the whole task zone, so GAIA can patrol it without the group marching back.
private _fnc_arrived = {
	params ["_group", "_dest", "_radius", ["_zoneCounts", false]];
	private _zone = (_group getVariable ["GAIA_ZONE_INTEND", []]) param [0, ""];
	((leader _group) distance2D _dest) < _radius
	|| {_zoneCounts && {_zone != ""} && {[getPosATL leader _group, _zone] call GAIA_fnc_inZone}}
};

// New task (or no zone yet): zone at the task, march there
if (_task != _current || {_intend isEqualTo []}) exitWith {
	private _zone = [_dest, GAIA_TASK_ZONE_SEARCH] call MCC_fnc_gaiaNearestZone;
	if (_zone < 1) then {
		_zone = [] call MCC_fnc_MWnextZoneNumber;
		[_zone, _dest, GAIA_TASK_ZONE_SIZE] call MCC_fnc_MWUpdateZone;
	};
	_group setVariable ["GAIA_followTask", _task, true];
	_group setVariable ["GAIA_ZONE_INTEND", [str _zone, "MOVE"], true];
	_group setVariable ["GAIA_taskHunt", nil, true];
	_group setVariable ["GAIA_taskArrived", nil];
	_group setVariable ["GAIA_taskHeldSince", nil];
	[_group] call GAIA_fnc_registerGroup;

	if ([_group, _dest, GAIA_TASK_ARRIVE_RADIUS] call _fnc_arrived) then {
		_group setVariable ["GAIA_taskMarch", nil, true];
		[_group] call GAIA_fnc_removeWaypoints;
	} else {
		[_group, _dest] call _fnc_march;
	};
	if (_debug) then {diag_log format ["GAIA tasks: %1 -> task %2, zone %3 at %4", _group, _task, _zone, _dest]};
};

// Flying air support or back to base to rearm (GAIA_fnc_airSupport): leave the waypoints alone, the march picks up again once it's released
if ((_group getVariable ["GAIA_Order", ""]) in [GAIA_AIR_ORDER, GAIA_AIR_RTB_ORDER]) exitWith {};

private _marching = _group getVariable ["GAIA_taskMarch", false];

// AI stay in COMBAT for minutes after a fight even with nobody around, and crawl while they do. A marching group on
// foot with no contact for GAIA_MARCH_CALM_TIME goes back to AWARE and gets on with its task.
if (_marching && {vehicle _leader == _leader} && {behaviour _leader == "COMBAT"}) then {
	if ([_group] call _fnc_inContact) then {
		_group setVariable ["GAIA_calmSince", nil];
	} else {
		private _calm = _group getVariable ["GAIA_calmSince", -1];
		if (_calm < 0) then {
			_group setVariable ["GAIA_calmSince", time];
		} else {
			if ((time - _calm) > GAIA_MARCH_CALM_TIME) then {
				[_group, "setBehaviour", GAIA_MARCH_BEHAVIOUR] call GAIA_fnc_groupSet;
				_group setVariable ["GAIA_calmSince", nil];
			};
		};
	};
};

// At the task and the task is still open after a while: finish it. Tasks complete only when the objective area
// is empty of enemies (a capture sector, or an "enemy not present" trigger), and GAIA only attacks enemies it has
// spotted, so a few men left in the buildings kept the group waiting there for good. Every enemy still inside the
// area is revealed to the group and it searches and destroys the nearest one. With none left it moves into the
// objective and holds it so the capture finishes. GAIA leaves a group alone while it does this (GAIA_taskHunt).
private _fnc_finish = {
	params ["_group", "_dest"];
	// From the moment it arrives the group stays on its task: GAIA would otherwise send it on patrol loops around
	// the zone, hundreds of meters away and back, while the task is still open. Its own AI still fights back.
	_group setVariable ["GAIA_taskHunt", true, true];
	private _since = _group getVariable ["GAIA_taskArrived", -1];
	if (_since < 0) exitWith {_group setVariable ["GAIA_taskArrived", time]};
	if ((time - _since) < GAIA_TASK_HUNT_DELAY) exitWith {};

	private _side = side _group;
	private _enemies = (_dest nearEntities [["CAManBase", "LandVehicle", "StaticWeapon"], GAIA_TASK_HUNT_RADIUS]) select {
		private _crew = if (_x isKindOf "CAManBase") then {[_x]} else {crew _x};
		alive _x
		&& {(_crew findIf {
			alive _x
			&& {((side group _x) getFriend _side) < GAIA_ENEMY_FRIENDSHIP}
			&& {side group _x != civilian}
			&& {!captive _x}
			&& {lifeState _x != "INCAPACITATED"}
			&& {!(_x getVariable ["ACE_isUnconscious", false])}
		}) > -1}
	};

	private _target = [];
	private _type = "MOVE";
	// Area empty for GAIA_TASK_HOLD_MAX and the task still open: it waits on something this group can't do.
	// Skip it so the group moves on to its next task (or GAIA's normal orders) instead of sitting there.
	if (_enemies isEqualTo []) then {
		// Only count the time the group really holds the objective, not the walk in
		if (((leader _group) distance2D _dest) <= GAIA_TASK_HOLD_RADIUS * 2) then {
			private _held = _group getVariable ["GAIA_taskHeldSince", -1];
			if (_held < 0) then {_group setVariable ["GAIA_taskHeldSince", time]};
		};
	} else {
		_group setVariable ["GAIA_taskHeldSince", nil];
	};
	if (_enemies isEqualTo [] && {(time - (_group getVariable ["GAIA_taskHeldSince", time])) > GAIA_TASK_HOLD_MAX}) exitWith {
		// An attack task (clear or capture an area) the group has held empty of able enemies all that time is done,
		// whatever kept its own trigger from firing. Tasks tied to an object (destroy, kill, rescue) are never
		// completed this way; those are skipped below instead.
		if (([_task] call BIS_fnc_taskType) == GAIA_TASK_AUTO_TYPE && {!([_task] call BIS_fnc_taskCompleted)}) exitWith {
			// An MCC objective (mission wizard or Zeus) is finished through its module: the area goes to this side and
			// the module ends, so MCC marks the task done for good instead of setting it back on its next update
			private _module = (allMissionObjects GAIA_TASK_MODULE) findIf {
				private _name = _x getVariable ["taskName", ""];
				(if (_name isEqualType []) then {_name param [0, ""]} else {_name}) isEqualTo _task
			};
			if (_module > -1) then {
				_module = (allMissionObjects GAIA_TASK_MODULE) select _module;
				private _old = _module getVariable ["owner", sideUnknown];
				_module setVariable ["owner", side _group, true];
				[_module, "ownerChanged", [_module, side _group, _old]] call BIS_fnc_callScriptedEventHandler;
				_module enableSimulationGlobal false;
			} else {
				[_task, "SUCCEEDED"] call BIS_fnc_taskSetState;
			};
			_group setVariable ["GAIA_taskHunt", nil, true];
			_group setVariable ["GAIA_taskHeldSince", nil];
			_group setVariable ["GAIA_followTask", "", true];
			[_group] call GAIA_fnc_removeWaypoints;
			if (_debug) then {diag_log format ["GAIA tasks: %1 held the cleared area of task %2, task completed", _group, _task]};
		};
		private _skip = _group getVariable ["GAIA_taskSkipped", []];
		_skip pushBack [_task, time];
		_group setVariable ["GAIA_taskSkipped", _skip];
		_group setVariable ["GAIA_taskHunt", nil, true];
		_group setVariable ["GAIA_taskHeldSince", nil];
		_group setVariable ["GAIA_followTask", "", true];
		[_group] call GAIA_fnc_removeWaypoints;
		if (_debug) then {diag_log format ["GAIA tasks: %1 held task %2 for %3 s without it completing, moving on", _group, _task, GAIA_TASK_HOLD_MAX]};
	};
	if (_enemies isNotEqualTo []) then {
		[_group, _enemies select [0, GAIA_TASK_HUNT_REVEAL]] call GAIA_fnc_groupReveal;
		private _near = [_enemies, [], {(leader _group) distance2D _x}, "ASCEND"] call BIS_fnc_sortBy;
		_target = getPosATL (_near select 0);
		_type = "SAD";
	} else {
		// Area empty: stand in the objective until the task completes
		if (((leader _group) distance2D _dest) > GAIA_TASK_HOLD_RADIUS) then {_target = _dest};
	};

	_group setVariable ["GAIA_taskHunt", true, true];
	if (_target isEqualTo []) exitWith {};
	// New order only when there is none left or it points somewhere else
	private _wps = waypoints _group;
	private _wpOk = count _wps > 0
		&& {currentWaypoint _group < count _wps}
		&& {waypointType (_wps select (currentWaypoint _group)) == _type}
		&& {((waypointPosition (_wps select (currentWaypoint _group))) distance2D _target) < GAIA_TASK_HUNT_RETARGET};
	if (_wpOk) exitWith {};
	[_group] call GAIA_fnc_removeWaypoints;
	private _wp = _group addWaypoint [_target, 0];
	_wp setWaypointType _type;
	_wp setWaypointCompletionRadius GAIA_TASK_HOLD_RADIUS;
	_group setCurrentWaypoint _wp;
	_group setVariable ["GAIA_Order", "DoPatrol", false];
	_group setVariable ["GAIA_OrderTime", time, false];
	if (_debug) then {diag_log format ["GAIA tasks: %1 finishing task %2: %3 enemies left, %4 to %5", _group, _task, count _enemies, _type, _target]};
};

// Not marching: at the task. March back when it got pulled far away, else make sure the task gets finished.
if (!_marching) exitWith {
	if !([_group, _dest, GAIA_TASK_LEAVE_RADIUS, true] call _fnc_arrived) then {
		_group setVariable ["GAIA_taskHunt", nil, true];
		_group setVariable ["GAIA_taskArrived", nil];
		[_group, _dest] call _fnc_march;
		if (_debug) then {diag_log format ["GAIA tasks: %1 too far from task %2, marching back", _group, _task]};
	} else {
		[_group, _dest] call _fnc_finish;
	};
};

// Marching and there: hand over to GAIA in the task zone
if ([_group, _dest, GAIA_TASK_ARRIVE_RADIUS] call _fnc_arrived) exitWith {
	_group setVariable ["GAIA_taskMarch", nil, true];
	_group setVariable ["GAIA_marchProgress", nil];
	_group setVariable ["GAIA_taskArrived", time];
	[_group] call GAIA_fnc_removeWaypoints;
	if (_debug) then {diag_log format ["GAIA tasks: %1 reached task %2", _group, _task]};
};

// Marching: the waypoint must still lead to the task (it can be gone after a fight, or the task moved)
private _wps = waypoints _group;
private _wpOk = (
	count _wps > 0
	&& {currentWaypoint _group < count _wps}
	&& {((waypointPosition (_wps select (count _wps - 1))) distance2D _dest) < GAIA_MARCH_WP_TOLERANCE}
);
if (!_wpOk) exitWith {
	[_group, _dest] call _fnc_march;
	if (_debug) then {diag_log format ["GAIA tasks: %1 march waypoint to task %2 set again", _group, _task]};
};

// Marching on foot but getting no closer: new path. Not while getting into a ride, driving (GAIA_fnc_vehicleTick
// handles stuck vehicles) or fighting close enemies.
// Heading for a bridge first: measure progress toward the bridge until the group is on it, then toward the task
private _bridgeGoal = _group getVariable ["GAIA_marchBridge", []];
if (_bridgeGoal isNotEqualTo [] && {(_leader distance2D _bridgeGoal) <= GAIA_MARCH_WP_RADIUS}) then {
	_bridgeGoal = [];
	_group setVariable ["GAIA_marchBridge", [], false];
	// Across now: a new march order to this task goes straight there
	_group setVariable ["GAIA_marchBridgeCache", [_dest, []]];
	_group setVariable ["GAIA_marchProgress", [time, _leader distance2D _dest]];
};
private _dist = _leader distance2D ([_dest, _bridgeGoal] select (_bridgeGoal isNotEqualTo []));
(_group getVariable ["GAIA_marchProgress", [time, _dist]]) params ["_since", "_lastDist"];
if (_dist < _lastDist - GAIA_MARCH_PROGRESS) exitWith {
	_group setVariable ["GAIA_marchProgress", [time, _dist]];
};
private _busy = (
	vehicle _leader != _leader
	|| {(_group getVariable ["GAIA_boardUntil", -1]) > 0}
	|| {_group getVariable ["GAIA_marchFighting", false]}
);
if (_busy) exitWith {_group setVariable ["GAIA_marchProgress", [time, _dist]]};
if (time - _since > GAIA_MARCH_STUCK_TIME) then {
	[_group, _dest] call _fnc_march;
	{if (!isPlayer _x && {local _x}) then {_x doFollow leader _group}} forEach (units _group);
	// Still no bridge to use and a short stretch of deep water in the way (a river, not a bay or the sea): order
	// every man straight at the task, AI swim across like that
	if ((_group getVariable ["GAIA_marchBridge", []]) isEqualTo [] && {vehicle _leader == _leader}) then {
		private _from = getPosATL _leader;
		private _total = _from distance2D _dest;
		private _step = GAIA_WATER_STEP max (_total / GAIA_WATER_MAX_SAMPLES);
		private _deep = 0;
		for "_d" from _step to _total step _step do {
			private _p = _from getPos [_d, _from getDir _dest];
			if (surfaceIsWater _p && {(getTerrainHeightASL _p) < -GAIA_WATER_WADE_DEPTH}) then {_deep = _deep + _step};
		};
		private _wet = _deep > 0 && {_deep <= GAIA_WATER_SWIM_MAX};
		if (_wet) then {
			{if (!isPlayer _x && {local _x}) then {_x doMove _dest}} forEach (units _group);
			if (_debug) then {diag_log format ["GAIA tasks: %1 has water in the way and no bridge, swimming across", _group]};
		};
	};
	if (_debug) then {diag_log format ["GAIA tasks: %1 stuck on the way to task %2, new path", _group, _task]};
};
