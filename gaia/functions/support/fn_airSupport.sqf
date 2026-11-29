/* ----------------------------------------------------------------------------
Function: GAIA_fnc_airSupport

Description:
	Turns GAIA's own armed helicopters and planes into air support for their side
	(server, once per side per cycle, called by GAIA_fnc_issueOrders).

	Each aircraft that can still fight takes the best fight in range: the CA score
	from GAIA_fnc_prioritizeCAs, lowered with distance. It flies a search and destroy
	there, and every enemy the side has spotted around that CA is revealed to its crew
	so it actually engages (AI pilots ignore what they haven't seen themselves).
	A fight gets one aircraft, two when it is heavy (GAIA_HEAVY_CLASSES) or our troops
	there are badly outnumbered. Helicopters stay away from AA fights and from air CAs.
	An aircraft keeps its fight unless another scores GAIA_AIR_STICKY times higher.
	An aircraft a player asked for (MCC_fnc_fireSupportRequest sets GAIA_AIR_FORCED_VAR
	on its group) flies to that position first, until the request runs out, and gets
	every enemy its side knows around it revealed.
	Danger close: a fight where every known enemy has friendlies within
	MCC_GAIA_AIR_DANGERCLOSE (GAIA_fnc_airFightSafe: troops, vehicles, landed or
	hovering helicopters) is never picked, so an aircraft on it drops it the next
	cycle (GAIA_fnc_airSafetyTick makes it hold off within seconds). Only enemies with
	no friendlies that close are revealed to the crew. A player's request position with
	friendlies within MCC_GAIA_AIR_DANGERCLOSE_PLAYER makes the aircraft hold off nearby
	(GAIA_fnc_airHold) until it is clear.

	Aircraft with no ammo, low fuel, a player aboard, transport orders or LAMBS task
	waypoints are left to the normal GAIA orders, and so is everything when the
	MCC_GAIA_AIR_SUPPORT setting is off.

Parameters:
	0: SIDE
	1: ARRAY   - CA positions, best first (GAIA_fnc_prioritizeCAs)
	2: HASHMAP - caPos -> [score, class, enemy points, own points] (GAIA_fnc_prioritizeCAs)
	3: ARRAY   - GAIA groups of the side

Returns:
	ARRAY - groups flying air support this cycle (issueOrders gives them no other orders)
---------------------------------------------------------------------------- */
#include "..\gaiaDefines.hpp"

params [
	["_side", sideUnknown, [sideUnknown]],
	["_caList", [], [[]]],
	["_prio", createHashMap, [createHashMap]],
	["_groups", [], [[]]]
];

if (!isServer) exitWith {[]};

// Back to normal GAIA orders: combat mode and helicopter flying height go back to what they were.
// Keep the waypoints when someone else (LAMBS, a player aboard) just took the group over.
private _fnc_release = {
	params ["_grp", ["_keepWaypoints", false]];
	if (!_keepWaypoints) then {[_grp] call GAIA_fnc_removeWaypoints};
	private _mode = _grp getVariable ["GAIA_airPrevCombat", ""];
	if (_mode != "") then {
		[_grp, "setCombatMode", _mode] call GAIA_fnc_groupSet;
		[_grp, "setBehaviour", "AWARE"] call GAIA_fnc_groupSet;
		_grp setVariable ["GAIA_airPrevCombat", nil, false];
	};
	private _veh = vehicle leader _grp;
	if (alive _veh && {_veh isKindOf "Air"}) then {
		[_veh, "flyInHeightASL", GAIA_AIR_NO_FLOOR] call GAIA_fnc_airVehicleCmd;
		[_veh, "flyInHeight", [GAIA_AIR_PLANE_DEFAULT_HEIGHT, GAIA_AIR_HELI_DEFAULT_HEIGHT] select (_veh isKindOf "Helicopter")] call GAIA_fnc_airVehicleCmd;
	};
	_grp setVariable ["GAIA_Order", "", false];
	_grp setVariable ["GAIA_airTarget", nil, false];
	_grp setVariable ["GAIA_airLanding", nil, false];
	_grp setVariable [GAIA_AIR_HOLD_VAR, nil, false];
};

private _fnc_ours = {(_this getVariable ["GAIA_Order", ""]) in [GAIA_AIR_ORDER, GAIA_AIR_RTB_ORDER]};

if !(missionNamespace getVariable ["MCC_GAIA_AIR_SUPPORT", true]) exitWith {
	{if (_x call _fnc_ours) then {[_x] call _fnc_release}} forEach (groups _side);
	[]
};

private _heliRange	= missionNamespace getVariable ["MCC_GAIA_AIR_RANGE", 4000];
private _caSize		= missionNamespace getVariable ["MCC_GAIA_CA_SIZE", 200];
private _suffix		= [_side] call GAIA_fnc_sideSuffix;
private _infoVar	= GAIA_TARGET_INFO_VAR + _suffix;
private _known		= missionNamespace getVariable [GAIA_KNOWN_TARGETS_VAR + _suffix, []];

// = = = Return to base = = =
// Each aircraft remembers where GAIA first saw it. Out of ammo, low on fuel or badly damaged, it flies
// back there; helicopters land on an invisible helipad first. Then it is rearmed, refuelled and repaired
// and flies support again.
private _fnc_home = {
	params ["_veh"];
	private _spot = getPosATL _veh;
	private _canLand = isTouchingGround _veh;
	if (!_canLand) then {
		private _safe = [_spot, 0, GAIA_AIR_HOME_SEARCH, GAIA_AIR_HOME_CLEARANCE, 0, 0.25, 0] call BIS_fnc_findSafePos;
		if ([_safe] call GAIA_fnc_isValidPos) then {_spot = _safe; _canLand = true};
	};
	// land picks the nearest helipad, so give it one right at home
	if (_canLand && {_veh isKindOf "Helicopter"}) then {
		private _pad = createVehicle ["Land_HelipadEmpty_F", [_spot select 0, _spot select 1, 0], [], 0, "CAN_COLLIDE"];
		_spot = getPosATL _pad;
	};
	[_spot, _canLand]
};

private _fnc_service = {
	params ["_grp", "_veh"];
	[_veh, "service", 0] call GAIA_fnc_airVehicleCmd;
	_veh setVariable ["GAIA_airAT", nil];
	[_grp] call _fnc_release;
	if (missionNamespace getVariable ["MCC_GAIA_debug", false]) then {
		diag_log format ["GAIA air support %1: %2 (%3) rearmed at base", _side, _grp, typeOf _veh];
	};
};

private _fnc_rtb = {
	params ["_grp", "_veh"];
	(_grp getVariable ["GAIA_airHome", [getPosATL _veh, false]]) params ["_home", "_canLand"];
	if ((_grp getVariable ["GAIA_Order", ""]) != GAIA_AIR_RTB_ORDER) then {
		if ((_grp getVariable ["GAIA_airPrevCombat", ""]) == "") then {_grp setVariable ["GAIA_airPrevCombat", combatMode _grp, false]};
		[_grp] call GAIA_fnc_removeWaypoints;
		private _wp = _grp addWaypoint [_home, 0];
		_wp setWaypointType "MOVE";
		// Hold fire and fly straight home without stopping for fights
		[_grp, "setCombatMode", "GREEN"] call GAIA_fnc_groupSet;
		[_grp, "setBehaviour", "CARELESS"] call GAIA_fnc_groupSet;
		[_veh, "flyInHeightASL", GAIA_AIR_NO_FLOOR] call GAIA_fnc_airVehicleCmd;
		_grp setVariable ["GAIA_Order", GAIA_AIR_RTB_ORDER, false];
		_grp setVariable ["GAIA_airTarget", nil, false];
	};
	_grp setVariable ["GAIA_OrderTime", time, false];

	private _isHeli = _veh isKindOf "Helicopter";
	// Landed, wherever that is: service it
	if (_isHeli && {isTouchingGround _veh} && {speed _veh < 2}) exitWith {[_grp, _veh] call _fnc_service};
	if ((_veh distance2D _home) > ([GAIA_AIR_SERVICE_RANGE_PLANE, GAIA_AIR_SERVICE_RANGE_HELI] select _isHeli)) exitWith {};
	if (!_isHeli || {!_canLand}) exitWith {[_grp, _veh] call _fnc_service};
	// Over the pad: order the landing, again every GAIA_AIR_LAND_RETRY seconds, and after
	// GAIA_AIR_LAND_TIMEOUT service it in the air so it never hovers there for good
	private _landing = _grp getVariable ["GAIA_airLanding", []];
	if !(_landing isEqualType []) then {_landing = []};
	if (_landing isEqualTo []) then {_landing = [time, -1e6]};
	_landing params ["_since", "_last"];
	if ((time - _since) > GAIA_AIR_LAND_TIMEOUT) exitWith {[_grp, _veh] call _fnc_service};
	if ((time - _last) > GAIA_AIR_LAND_RETRY) then {
		[_veh, "land", "LAND"] call GAIA_fnc_airVehicleCmd;
		_last = time;
	};
	_grp setVariable ["GAIA_airLanding", [_since, _last], false];
};

private _rearm = missionNamespace getVariable ["MCC_GAIA_AIR_REARM", true];
private _rtb = [];
{
	private _grp = _x;
	private _veh = vehicle leader _grp;
	if (alive leader _grp && {_veh isKindOf "Air"} && {alive _veh}) then {
		if (isNil {_grp getVariable "GAIA_airHome"}) then {_grp setVariable ["GAIA_airHome", [_veh] call _fnc_home, false]};
		private _free = ((units _grp) findIf {isPlayer _x}) < 0 && {!([_grp] call GAIA_fnc_hasLambsWaypoint)};
		private _onRtb = (_grp getVariable ["GAIA_Order", ""]) == GAIA_AIR_RTB_ORDER;
		// Armed by its weapon config, not GAIA's portfolio: once the ammo is gone GAIA may stop listing it as able to
		// attack, and then it would never fly home to rearm
		private _needs = !([_veh] call GAIA_fnc_airHasAmmo) || {fuel _veh <= GAIA_AIR_MIN_FUEL} || {damage _veh > GAIA_AIR_RTB_DAMAGE};
		if (_rearm && {_free} && {canMove _veh} && {_onRtb || {_needs && {[_veh] call MCC_fnc_isArmedAircraft}}}) then {
			[_grp, _veh] call _fnc_rtb;
			if ((_grp getVariable ["GAIA_Order", ""]) == GAIA_AIR_RTB_ORDER) then {_rtb pushBack _grp};
		};
	};
} forEach _groups;

private _air = _groups select {!(_x in _rtb) && {[_x] call GAIA_fnc_airCanSupport}};

// Every group of the side still flagged as ours but no longer flying support or heading home (crew out,
// aircraft lost, taken over, left GAIA) goes back to the normal orders, so no group keeps a flag that
// makes the other GAIA phases skip it.
{
	if ((_x call _fnc_ours) && {!(_x in _air)} && {!(_x in _rtb)}) then {
		private _takenOver = ([_x] call GAIA_fnc_hasLambsWaypoint) || {((units _x) findIf {isPlayer _x}) >= 0};
		[_x, _takenOver] call _fnc_release;
	};
} forEach (groups _side);

if (_air isEqualTo []) exitWith {_rtb};

// Air CAs are out: GAIA helicopters can't do much against jets or enemy helicopters
private _fights = _caList select {!(((_prio getOrDefault [_x, [0, "Infantry"]]) select 1) in ["Helicopter", "Autonomous"])};

// aiAmmoUsageFlags has the armored target bit (128); the value is a number or text like "128 + 512"
private _fnc_antiArmor = {
	params ["_ammo"];
	private _entry = _ammo >> "aiAmmoUsageFlags";
	private _flags = if (isText _entry) then {
		private _sum = 0;
		{_sum = _sum + parseNumber _x} forEach ((getText _entry) splitString "+ ");
		_sum
	} else {getNumber _entry};
	((floor (_flags / GAIA_AIR_ARMOR_FLAG)) mod 2) == 1
};

private _fnc_reveal = {
	params ["_grp", "_caPos", ["_radius", _caSize]];
	private _seen = _known select {
		private _p = (_x getVariable [_infoVar, []]) param [1, [0,0,0]];
		alive _x && {(_p distance2D _caPos) < _radius} && {!([_p, _side, -1, vehicle leader _grp] call GAIA_fnc_friendlyNear)}
	};
	if (_seen isNotEqualTo []) then {[_grp, _seen select [0, GAIA_AIR_REVEAL_MAX]] call GAIA_fnc_groupReveal};
};

// Friendlies too close to every enemy of a fight, looked up once per fight per cycle (GAIA_fnc_airFightSafe)
private _dangerCache = createHashMap;
private _fnc_unsafe = {
	params ["_p"];
	private _near = _dangerCache get _p;
	if (isNil "_near") then {
		_near = !([_p, _side] call GAIA_fnc_airFightSafe);
		_dangerCache set [_p, _near];
	};
	_near
};
// A player's request spot: the player distance (MCC_GAIA_AIR_DANGERCLOSE_PLAYER), the aircraft itself left out
private _playerDanger = missionNamespace getVariable ["MCC_GAIA_AIR_DANGERCLOSE_PLAYER", GAIA_AIR_DANGERCLOSE_PLAYER_DEFAULT];

private _fnc_task = {
	params ["_grp", "_caPos", ["_slot", 0]];
	_grp setVariable [GAIA_AIR_HOLD_VAR, nil, false];
	if ((_grp getVariable ["GAIA_airPrevCombat", ""]) == "") then {_grp setVariable ["GAIA_airPrevCombat", combatMode _grp, false]};
	[_grp, "setCombatMode", "RED"] call GAIA_fnc_groupSet;
	[_grp, "setBehaviour", "AWARE"] call GAIA_fnc_groupSet;
	// Circle the fight in its own orbit, high enough over the ground around it
	[_grp, _caPos, _slot] call GAIA_fnc_airAttackRun;
	_grp setVariable ["GAIA_Order", GAIA_AIR_ORDER, false];
	_grp setVariable ["GAIA_OrderPosition", _caPos, false];
	_grp setVariable ["GAIA_airTarget", _caPos, false];
	if (missionNamespace getVariable ["MCC_GAIA_debug", false]) then {
		diag_log format ["GAIA air support %1: %2 (%3) -> %4 %5", _side, _grp, typeOf vehicle leader _grp, _caPos, _prio getOrDefault [_caPos, []]];
	};
};

private _taken = createHashMap;
private _tasked = [];

// Aircraft sent to a player's request go first, then aircraft already on a fight, so they keep it while it is still worth it
private _order = [_air, [], {
	if ((_x getVariable [GAIA_AIR_FORCED_VAR, []]) isNotEqualTo []) then {0} else {[2, 1] select ((_x getVariable ["GAIA_airTarget", []]) isNotEqualTo [])}
}, "ASCEND"] call BIS_fnc_sortBy;

{
	private _grp = _x;
	private _veh = vehicle leader _grp;
	private _isHeli = _veh isKindOf "Helicopter";
	private _range = [_heliRange * GAIA_AIR_PLANE_RANGE_FACTOR, _heliRange] select _isHeli;
	private _current = _grp getVariable ["GAIA_airTarget", []];

	// A player asked for this aircraft (MCC_fnc_fireSupportRequest): it flies there until the time runs out
	private _forced = _grp getVariable [GAIA_AIR_FORCED_VAR, []];
	if (_forced isNotEqualTo [] && {time > (_forced param [1, 0])}) then {
		_grp setVariable [GAIA_AIR_FORCED_VAR, nil, false];
		_forced = [];
	};
	// Friendlies at the requested spot: wait nearby until it is clear
	if (_forced isNotEqualTo [] && {[_forced select 0, _side, _playerDanger, _veh] call GAIA_fnc_friendlyNear}) then {
		[_grp, _forced select 0] call GAIA_fnc_airHold;
		_grp setVariable ["GAIA_OrderTime", time, false];
		_tasked pushBack _grp;
		continue;
	};

	// Guided missiles (cached until the next rearm): good against armor. Guns and rockets: soft targets.
	private _hasAT = _veh getVariable "GAIA_airAT";
	if (isNil "_hasAT") then {
		_hasAT = ((magazinesAllTurrets _veh) findIf {
			private _ammo = configFile >> "CfgAmmo" >> getText (configFile >> "CfgMagazines" >> (_x select 0) >> "ammo");
			(_x select 2) > 0
			&& {getText (_ammo >> "simulation") == "shotMissile"}
			&& {[_ammo] call _fnc_antiArmor}
		}) > -1;
		_veh setVariable ["GAIA_airAT", _hasAT];
	};

	private _best = [];
	private _bestScore = -1;
	if (_forced isNotEqualTo []) then {_best = _forced select 0};
	if (_best isEqualTo []) then {
		{
			private _caPos = _x;
			(_prio getOrDefault [_caPos, [1, "Infantry", 0, 0]]) params ["_score", "_class", "_enemy", "_own"];
			private _heavy = (_class in GAIA_HEAVY_CLASSES) || {_own > 0 && {_enemy > GAIA_PRIORITY_OUTNUMBERED * _own}};
			private _max = [GAIA_AIR_PER_FIGHT, GAIA_AIR_PER_HEAVY_FIGHT] select _heavy;
			private _dist = _veh distance2D _caPos;
			if (
				_dist < _range
				&& {(_taken getOrDefault [_caPos, 0]) < _max}
				&& {!(_isHeli && {_class == "AA"})}
				&& {!([_caPos] call _fnc_unsafe)}
			) then {
				private _s = _score / (1 + _dist / GAIA_AIR_DISTANCE_SCALE);
				if (_class in GAIA_HEAVY_CLASSES) then {_s = _s * ([GAIA_AIR_NO_AT_PENALTY, GAIA_AIR_AT_BONUS] select _hasAT)};
				if (_caPos isEqualTo _current) then {_s = _s * GAIA_AIR_STICKY};
				if (_s > _bestScore) then {_bestScore = _s; _best = _caPos};
			};
		} forEach _fights;
	};

	if (_best isEqualTo []) then {
		if ((_grp getVariable ["GAIA_Order", ""]) == GAIA_AIR_ORDER) then {[_grp] call _fnc_release};
	} else {
		// Slot on this fight: helicopters and planes fly at very different heights, so each kind counts its own
		private _slotKey = [_best, _isHeli];
		private _slot = _taken getOrDefault [_slotKey, 0];
		_taken set [_slotKey, _slot + 1];
		_taken set [_best, (_taken getOrDefault [_best, 0]) + 1];
		_tasked pushBack _grp;
		private _onIt = _best isEqualTo _current
			&& {(_grp getVariable ["GAIA_Order", ""]) == GAIA_AIR_ORDER}
			&& {(count waypoints _grp) > currentWaypoint _grp};
		if (!_onIt) then {[_grp, _best, _slot] call _fnc_task};
		_grp setVariable ["GAIA_OrderTime", time, false];
		// Every cycle: the side keeps spotting new enemies there
		[_grp, _best, [_caSize, GAIA_AIR_FORCED_REVEAL_RADIUS] select (_forced isNotEqualTo [])] call _fnc_reveal;
	};
} forEach _order;

_tasked + _rtb
