/* ----------------------------------------------------------------------------
Function: GAIA_fnc_autoAir

Description:
	Puts AI aircraft that nobody gives orders to under GAIA (server, called by
	GAIA_fnc_perFrame every GAIA_AUTO_AIR_INTERVAL seconds while the setting
	MCC_GAIA_AUTO_AIR is on).

	A group joins when it crews a live aircraft (armed or not, in the air or parked
	on the ground; its pilot or the aircraft's commander is in the group) of west,
	east or independent and it stays like this for GAIA_AUTO_AIR_GRACE seconds, so a
	mission maker, Zeus or a script has time to give it orders first. Passengers
	and UAVs never join; an aircraft held for a trigger or a support module needs
	GAIA_AUTO_AIR_OPTOUT on its group (or waypoints of its own).
	Left alone:
		- groups with a player in them, or a unit a player remote controls in Zeus,
		- groups already under GAIA (GAIA_ZONE_INTEND) or that GAIA let go of,
		- groups or aircraft flagged GAIA_AUTO_AIR_OPTOUT ("MCC_noAutoGAIA") true,
		- groups with waypoints of their own (more than the start waypoint) or a LAMBS task,
		- a leader with a direct move order, a pilot that is still busy with an order,
		  and groups set to never fire (MCC CAS runs, held transports),
		- MCC evac helicopters.
	The group gets the "MOVE" intend in the nearest zone used by its side's GAIA
	groups (within GAIA_AUTO_AIR_ZONE_SEARCH), else the nearest zone in that
	range, else a new zone around the aircraft. It is flagged GAIA_AUTO_AIR_FLAG
	and listed in GAIA_AUTO_AIR_GROUPS, so GAIA_fnc_autoAirWatch lets it go again
	when someone else gives it orders later.

Parameters:
	none

Returns:
	NUMBER - groups that joined GAIA this call

Example:
	[] call GAIA_fnc_autoAir;
---------------------------------------------------------------------------- */
#include "..\gaiaDefines.hpp"

if (!isServer) exitWith {0};
if !(missionNamespace getVariable ["MCC_GAIA_AUTO_AIR", true]) exitWith {0};
if (isNil "MCC_fnc_MWnextZoneNumber" || {isNil "MCC_fnc_MWUpdateZone"}) exitWith {0};

// True when someone else is already running this group
private _fnc_hasOrders = {
	params ["_grp", "_leader", "_veh"];
	private _driver = driver _veh;
	((_grp getVariable ["GAIA_ZONE_INTEND", []]) isNotEqualTo [])
	|| {_grp getVariable [GAIA_AUTO_AIR_OPTOUT, false]}
	|| {_veh getVariable [GAIA_AUTO_AIR_OPTOUT, false]}
	|| {((units _grp) findIf {isPlayer _x || {!isNull (_x getVariable ["bis_fnc_moduleRemoteControl_owner", objNull])}}) > -1}
	|| {(count waypoints _grp) > 1}
	|| {[_grp] call GAIA_fnc_hasLambsWaypoint}
	|| {combatMode _grp == GAIA_AUTO_AIR_HOLD_MODE}
	|| {((expectedDestination _leader) param [1, ""]) == GAIA_AUTO_AIR_DIRECT_MOVE}
	|| {!isNull _driver && {!(unitReady _driver)}}
	|| {!isNil {_veh getVariable "MCC_evacStartPos"}}
};

// Zone for a new air group of a side at a position
private _fnc_zoneFor = {
	params ["_side", "_pos"];
	private _zonePos = missionNamespace getVariable ["mcc_zone_pos", []];
	private _best = 0;
	private _bestDist = GAIA_AUTO_AIR_ZONE_SEARCH;
	{
		private _zone = parseNumber ((_x getVariable ["GAIA_ZONE_INTEND", []]) param [0, ""]);
		private _p = _zonePos param [_zone, []];
		if (_zone > 0 && {_p isEqualType []} && {count _p >= 2}) then {
			private _d = _pos distance2D _p;
			if (_d < _bestDist) then {_best = _zone; _bestDist = _d};
		};
	} forEach ([_side] call GAIA_fnc_getGroups);
	if (_best < 1 && {!isNil "MCC_fnc_gaiaNearestZone"}) then {
		_best = [_pos, GAIA_AUTO_AIR_ZONE_SEARCH] call MCC_fnc_gaiaNearestZone;
	};
	if (_best < 1) then {
		_best = [] call MCC_fnc_MWnextZoneNumber;
		[_best, [_pos select 0, _pos select 1, 0], GAIA_AUTO_AIR_ZONE_SIZE] call MCC_fnc_MWUpdateZone;
	};
	_best
};

private _debug = missionNamespace getVariable ["MCC_GAIA_debug", false];
private _added = 0;

// Transport helicopters (GAIA_AUTO_AIR_TRANSPORT_SEATS or more passenger seats) are not GAIA's: they stay where they
// were placed and wait in the pool for medevac and air evac calls. Flagged MCC_transportPool for those systems.
private _fnc_isTransport = {
	params ["_veh"];
	private _flag = _veh getVariable "MCC_transportPool";
	if (!isNil "_flag") exitWith {_flag};
	private _transport = (_veh isKindOf "Helicopter") && {(count (fullCrew [_veh, "cargo", true])) >= GAIA_AUTO_AIR_TRANSPORT_SEATS};
	_veh setVariable ["MCC_transportPool", _transport, true];
	_transport
};

{
	private _grp = _x;
	private _leader = leader _grp;
	private _veh = vehicle _leader;
	if (
		alive _leader
		&& {_veh != _leader}
		&& {_veh isKindOf "Air"}
		&& {alive _veh}
		&& {!unitIsUAV _veh}
		&& {!([_veh] call _fnc_isTransport)}
		&& {(driver _veh) in (units _grp) || {(effectiveCommander _veh) in (units _grp)}}
		&& {(side _grp) in GAIA_AUTO_AIR_SIDES}
	) then {
		if ([_grp, _leader, _veh] call _fnc_hasOrders) then {
			_grp setVariable [GAIA_AUTO_AIR_SEEN, nil];
		} else {
			private _seen = _grp getVariable GAIA_AUTO_AIR_SEEN;
			if (isNil "_seen") then {
				_grp setVariable [GAIA_AUTO_AIR_SEEN, time];
			} else {
				if ((time - _seen) >= GAIA_AUTO_AIR_GRACE) then {
					private _zone = [side _grp, getPosATL _veh] call _fnc_zoneFor;
					_grp setVariable [GAIA_AUTO_AIR_SEEN, nil];
					_grp setVariable ["GAIA_ZONE_INTEND", [str _zone, "MOVE"], true];
					[_grp] call GAIA_fnc_registerGroup;
					_grp setVariable [GAIA_AUTO_AIR_FLAG, true];
					_grp setVariable [GAIA_AUTO_AIR_SIG, [_grp] call GAIA_fnc_autoAirSig];
					if (isNil "GAIA_AUTO_AIR_GROUPS") then {GAIA_AUTO_AIR_GROUPS = []};
					GAIA_AUTO_AIR_GROUPS pushBackUnique _grp;
					_added = _added + 1;
					if (_debug) then {diag_log format ["GAIA auto air: %1 (%2, %3) joins GAIA in zone %4", _grp, typeOf _veh, side _grp, _zone]};
				};
			};
		};
	};
} forEach allGroups;

_added
