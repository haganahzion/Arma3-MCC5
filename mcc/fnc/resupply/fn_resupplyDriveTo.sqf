/*
	MCC_fnc_resupplyDriveTo
	Server: drives the mission's truck to a position (move waypoint, careless, normal speed) and waits until it
	is there. A truck that gains less than RESUPPLY_STUCK_GAIN metres in RESUPPLY_STUCK_TIME seconds is given
	the order again (and put back on its wheels when flipped); after RESUPPLY_STUCK_TRIES of those, or after the
	time limit, it gives up. With follow on, the spot moves with the AI requester when he walks away from it
	(the mission's dest and status position are updated). Call from scheduled code.
	Params:
		0: HASHMAP - mission
		1: ARRAY   - position
		2: NUMBER  - time limit (s)
		3: BOOL    - follow the requester
	Returns: NUMBER - RESUPPLY_DRIVE_REACHED, RESUPPLY_DRIVE_FAILED (stuck or too slow) or RESUPPLY_DRIVE_LOST
	Example: private _result = [_m, _dest, 900, false] call MCC_fnc_resupplyDriveTo;
*/
#include "resupplyDefines.hpp"

params [["_mission", createHashMap, [createHashMap]], ["_dest", [], [[]]], ["_timeout", RESUPPLY_DRIVE_TIMEOUT, [0]], ["_follow", false, [false]]];

private _truck = _mission getOrDefault [RV_TRUCK, objNull];
private _driver = _mission getOrDefault [RV_DRIVER, objNull];
private _grp = _mission getOrDefault [RV_GROUP, grpNull];
if (!RESUPPLY_TRUCK_OK(_truck,_driver) || {isNull _grp} || {count _dest < 2}) exitWith {RESUPPLY_DRIVE_LOST};

private _fnc_order = {
	for "_i" from (count waypoints _grp - 1) to 0 step -1 do {deleteWaypoint [_grp, _i]};
	private _wp = _grp addWaypoint [_dest, 0];
	_wp setWaypointType RESUPPLY_WP_TYPE;
	_wp setWaypointBehaviour RESUPPLY_BEHAVIOUR;
	_wp setWaypointSpeed RESUPPLY_SPEED;
	_wp setWaypointCombatMode RESUPPLY_COMBAT_MODE;
	_wp setWaypointCompletionRadius RESUPPLY_WP_RADIUS;
	_grp setCurrentWaypoint _wp;
	_driver doMove _dest;
};

private _result = RESUPPLY_DRIVE_FAILED;
private _tEnd = time + _timeout;
private _checkAt = time + RESUPPLY_STUCK_TIME;
private _retargetAt = time + RESUPPLY_RETARGET_TIME;
private _lastDist = _truck distance2D _dest;
private _tries = 0;
_truck engineOn true;
call _fnc_order;

while {time < _tEnd} do {
	sleep RESUPPLY_POLL;
	if !(RESUPPLY_TRUCK_OK(_truck,_driver)) exitWith {_result = RESUPPLY_DRIVE_LOST};

	private _dist = _truck distance2D _dest;
	if (_dist < RESUPPLY_ARRIVE_DIST || {_dist < RESUPPLY_ARRIVE_STOPPED && {(speed _truck) < 1} && {unitReady _driver}}) exitWith {
		_result = RESUPPLY_DRIVE_REACHED;
	};

	//The AI requester walked away: send the truck to his new position
	if (_follow && {time >= _retargetAt}) then {
		_retargetAt = time + RESUPPLY_RETARGET_TIME;
		private _req = _mission getOrDefault [RV_REQ, objNull];
		if (alive _req && {(_req distance2D _dest) > RESUPPLY_RETARGET_DIST}) then {
			_dest = [getPosATL _req, RESUPPLY_DEST_RADIUS, typeOf _truck, RESUPPLY_DEST_ROAD_CLEAR] call MCC_fnc_resupplyFindSpot;
			_mission set [RV_DEST, _dest];
			_mission set [RV_POS, _dest];
			[_mission, RESUPPLY_STEP_EN_ROUTE] call MCC_fnc_resupplyStatus;
			_lastDist = _truck distance2D _dest;
			_checkAt = time + RESUPPLY_STUCK_TIME;
			call _fnc_order;
		};
	};

	if (time >= _checkAt) then {
		_checkAt = time + RESUPPLY_STUCK_TIME;
		_dist = _truck distance2D _dest;
		if ((_lastDist - _dist) < RESUPPLY_STUCK_GAIN) then {
			_tries = _tries + 1;
			if ((vectorUp _truck) select 2 < RESUPPLY_UPRIGHT_MIN && {local _truck}) then {
				private _p = getPosATL _truck;
				_truck setVectorUp (surfaceNormal _p);
				_truck setPosATL [_p select 0, _p select 1, (_p select 2) + RESUPPLY_UNFLIP_LIFT];
			};
			call _fnc_order;
		} else {
			_tries = 0;
		};
		_lastDist = _dist;
	};
	if (_tries >= RESUPPLY_STUCK_TRIES) exitWith {_result = RESUPPLY_DRIVE_FAILED};
};

if (_result != RESUPPLY_DRIVE_LOST) then {
	for "_i" from (count waypoints _grp - 1) to 0 step -1 do {deleteWaypoint [_grp, _i]};
	doStop _driver;
};
_result
