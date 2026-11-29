/*
	MCC_fnc_fireSupportRequest  (server, may be remote executed to target 2)
	A player (or a script) asks for fire support on a position for a side.
		ARTY - an idle GAIA mortar or artillery group of the side that is in range and may fire there
		       (GAIA_fnc_artyMayFire) starts a fire mission at once; GAIA keeps it going until it is done.
		       Not when friendly troops are close (GAIA_fnc_dangerClose).
		AIR  - the closest GAIA armed aircraft of the side that can fly support is sent there for
		       GAIA_AIR_FORCED_TIME seconds (GAIA_fnc_airSupport flies it, with the side's known enemies
		       there revealed). With no AI aircraft but a player in an armed aircraft of the side, the
		       position becomes an urgent pilot callout (MCC_fnc_airCalloutsBuild).
		AUTO - ARTY when it can be done, else AIR.
	A player may only ask for his own side, as himself, once every MCC_FS_COOLDOWN seconds. The server, a
	headless client and a Zeus who may use MCC can ask for any side. The requester gets a short reply
	(MCC_fnc_fireSupportNotify): what is coming, or that no fire support is available.
	Params:
		0: ARRAY  - target position
		1: SIDE   - side that asks
		2: OBJECT - requester (gets the reply when a player), objNull for none
		3: STRING - "ARTY", "AIR" or "AUTO" (default)
	Returns: STRING - reply code (MCC_FS_REPLY_*), "" when the request was refused
	Example:
		[getPosATL _target, side group player, player, "AUTO"] remoteExecCall ["MCC_fnc_fireSupportRequest", 2];
*/
#include "..\..\..\gaia\functions\gaiaDefines.hpp"
#include "fireSupportDefines.hpp"

params [
	["_pos", [], [[]]],
	["_side", sideUnknown, [west]],
	["_requester", objNull, [objNull]],
	["_type", MCC_FS_TYPE_AUTO, [""]]
];

if (!isServer) exitWith {""};

// Who sent it: a player only for his own side and as himself
private _allowed = true;
if (isRemoteExecuted) then {
	private _sender = [] call MCC_fnc_remoteSenderUnit;
	private _trusted = [remoteExecutedOwner] call MCC_fnc_isTrustedSender;
	if (!_trusted) then {
		if (isNull _sender) exitWith {_allowed = false};
		if (isNull _requester) then {_requester = _sender};
		if (_requester != _sender || {(side group _sender) isNotEqualTo _side}) then {_allowed = false};
	};
};
if (!_allowed) exitWith {
	diag_log format ["MCC fire support: refused a request from owner %1 for %2", remoteExecutedOwner, _side];
	""
};

if !(_side in GAIA_AUTO_AIR_SIDES) exitWith {""};
if (count _pos < 2 || {!((_pos select 0) isEqualType 0)} || {!((_pos select 1) isEqualType 0)}) exitWith {""};
_pos = [_pos select 0, _pos select 1, 0];
if ((_pos select 0) < 0 || {(_pos select 1) < 0} || {(_pos select 0) > worldSize} || {(_pos select 1) > worldSize}) exitWith {""};
_type = toUpper _type;
if !(_type in MCC_FS_TYPES) then {_type = MCC_FS_TYPE_AUTO};

private _fnc_reply = {
	params ["_code", ["_name", ""]];
	if (!isNull _requester && {isPlayer _requester}) then {
		[_code, mapGridPosition _pos, _name] remoteExecCall ["MCC_fnc_fireSupportNotify", owner _requester];
	};
	_code
};

if (!isNull _requester && {time < (_requester getVariable [MCC_FS_NEXT_VAR, -1])}) exitWith {[MCC_FS_REPLY_WAIT] call _fnc_reply};

private _suffix = [_side] call GAIA_fnc_sideSuffix;
private _gaiaGroups = [_side] call GAIA_fnc_getGroups;
private _dangerClose = [_pos, _side] call GAIA_fnc_dangerClose;

//--------------------------------------------- ARTY ---------------------------------------------
// Any gun of the group reaches the position
private _fnc_inRange = {
	params ["_grp"];
	private _guns = [];
	{
		private _veh = vehicle _x;
		if (alive _x && {_veh != _x} && {alive _veh} && {(getArtilleryAmmo [_veh]) isNotEqualTo []}) then {_guns pushBackUnique _veh};
	} forEach (units _grp);
	(_guns findIf {_pos inRangeOfArtillery [[_x], (getArtilleryAmmo [_x]) select 0]}) > -1
};

private _artyGroup = grpNull;
private _fnc_arty = {
	private _done = "";
	{
		private _grp = _x;
		private _portfolio = _grp getVariable ["GAIA_Portfolio", []];
		private _isArty = "DoArtillery" in _portfolio;
		if (
			(_isArty || {"DoMortar" in _portfolio})
			&& {alive leader _grp}
			&& {((units _grp) findIf {isPlayer _x}) < 0}
			&& {(_grp getVariable ["GAIA_MortarRound", 0]) == 0}
			&& {!([_grp] call GAIA_fnc_hasLambsWaypoint)}
			&& {[_grp, _pos] call GAIA_fnc_artyMayFire}
			&& {[_grp] call _fnc_inRange}
		) then {
			// A running mission: GAIA's mortar phase finishes it on this target, the cancel phase leaves it alone
			_grp setVariable ["GAIA_MortarTarget", _pos, false];
			_grp setVariable ["GAIA_MortarRound", 1, false];
			_grp setVariable [GAIA_FIRE_REQUEST_VAR, time + GAIA_FIRE_REQUEST_TIME, false];
			private _fired = if (_isArty) then {[_grp, _pos] call GAIA_fnc_doArtillery} else {[_grp, _pos] call GAIA_fnc_doMortar};
			if (isNil "_fired" || {!(_fired isEqualTo true)}) then {
				_grp setVariable ["GAIA_MortarTarget", [0,0,0], false];
				_grp setVariable ["GAIA_MortarRound", 0, false];
				_grp setVariable [GAIA_FIRE_REQUEST_VAR, nil, false];
			} else {
				_done = [MCC_FS_REPLY_MORTAR, MCC_FS_REPLY_ARTY] select _isArty;
				_artyGroup = _grp;
			};
		};
		if (_done != "") exitWith {};
	} forEach _gaiaGroups;
	_done
};

//--------------------------------------------- AIR ---------------------------------------------
// Closest GAIA aircraft in range; one already on another player's request only when nothing else is free
private _fnc_air = {
	if !(missionNamespace getVariable ["MCC_GAIA_AIR_SUPPORT", true]) exitWith {grpNull};
	private _heliRange = missionNamespace getVariable ["MCC_GAIA_AIR_RANGE", 4000];
	private _best = grpNull;
	private _bestScore = 1e12;
	{
		private _veh = vehicle leader _x;
		if ([_x] call GAIA_fnc_airCanSupport) then {
			private _range = [_heliRange * GAIA_AIR_PLANE_RANGE_FACTOR, _heliRange] select (_veh isKindOf "Helicopter");
			private _dist = _veh distance2D _pos;
			private _forced = _x getVariable [GAIA_AIR_FORCED_VAR, []];
			private _busy = _forced isNotEqualTo [] && {time < (_forced param [1, 0])};
			private _score = _dist + ([0, 1e9] select _busy);
			if (_dist < _range && {_score < _bestScore}) then {_best = _x; _bestScore = _score};
		};
	} forEach _gaiaGroups;
	if (!isNull _best) then {
		_best setVariable [GAIA_AIR_FORCED_VAR, [_pos, time + GAIA_AIR_FORCED_TIME], false];
	};
	_best
};

// No AI aircraft: an urgent callout for the side's players in armed aircraft
private _fnc_pilots = {
	if !(missionNamespace getVariable ["MCC_airCallouts", true]) exitWith {false};
	if (isNil "MCC_fnc_isArmedAircraft") exitWith {false};
	if ((allPlayers findIf {
		alive _x
		&& {(side group _x) isEqualTo _side}
		&& {(vehicle _x) isKindOf "Air"}
		&& {[vehicle _x] call MCC_fnc_isArmedAircraft}
	}) < 0) exitWith {false};

	// What is there, from the side's nearest fight
	private _class = "";
	private _caList = missionNamespace getVariable ["MCC_GAIA_CA_" + _suffix, []];
	if (_caList isNotEqualTo []) then {
		private _ca = [_caList, _pos] call BIS_fnc_nearestPosition;
		if ((_ca distance2D _pos) < MCC_FS_CLASS_RADIUS) then {
			private _cost = [_side, _ca] call GAIA_fnc_getConflictAreaCost;
			if (!isNil "_cost" && {_cost isEqualType []} && {_cost isNotEqualTo []}) then {_class = _cost select 0};
		};
	};

	private _var = MCC_FS_CALLOUT_VAR + _suffix;
	private _list = (missionNamespace getVariable [_var, []]) select {
		time < (_x select 1) && {((_x select 0) distance2D _pos) >= MCC_FS_CLASS_RADIUS}
	};
	_list pushBack [_pos, time + MCC_FS_CALLOUT_TIME, _class];
	missionNamespace setVariable [_var, _list];
	true
};

//--------------------------------------------- Pick ---------------------------------------------
private _reply = MCC_FS_REPLY_NONE;
private _name = "";
private _tryAir = _type in [MCC_FS_TYPE_AIR, MCC_FS_TYPE_AUTO];
private _airGroup = grpNull;

if (_type in [MCC_FS_TYPE_ARTY, MCC_FS_TYPE_AUTO]) then {
	if (_dangerClose) then {
		if (_type == MCC_FS_TYPE_ARTY) then {_reply = MCC_FS_REPLY_DANGER};
	} else {
		private _arty = call _fnc_arty;
		if (_arty != "") then {_reply = _arty; _tryAir = false};
	};
};

if (_tryAir) then {
	_airGroup = call _fnc_air;
	if (!isNull _airGroup) then {
		_reply = MCC_FS_REPLY_AIR;
		_name = getText (configOf (vehicle leader _airGroup) >> "displayName");
		if (_name == "") then {_name = MCC_FS_AIR_NAME_DEFAULT};
	} else {
		if (call _fnc_pilots) then {_reply = MCC_FS_REPLY_PILOT} else {
			// AUTO that only failed because of friendlies close by: tell them why
			if (_dangerClose && {_type == MCC_FS_TYPE_AUTO}) then {_reply = MCC_FS_REPLY_DANGER};
		};
	};
};

// Live status for the players until the request is over (MCC_fnc_fireSupportTick ends every one of them)
if (_reply in [MCC_FS_REPLY_ARTY, MCC_FS_REPLY_MORTAR]) then {
	[_side, MCC_FS_KIND_ARTY, _pos, _artyGroup, time + GAIA_FIRE_REQUEST_TIME] call MCC_fnc_fireSupportTrack;
};
if (_reply == MCC_FS_REPLY_AIR) then {
	[_side, MCC_FS_KIND_AIR, _pos, _airGroup, time + GAIA_AIR_FORCED_TIME] call MCC_fnc_fireSupportTrack;
};
if (_reply == MCC_FS_REPLY_PILOT) then {
	[_side, MCC_FS_KIND_PILOT, _pos, grpNull, time + MCC_FS_CALLOUT_TIME] call MCC_fnc_fireSupportTrack;
};

// The wait only starts when something was sent
if (!isNull _requester && {_reply in [MCC_FS_REPLY_ARTY, MCC_FS_REPLY_MORTAR, MCC_FS_REPLY_AIR, MCC_FS_REPLY_PILOT]}) then {
	_requester setVariable [MCC_FS_NEXT_VAR, time + MCC_FS_COOLDOWN];
};

if (missionNamespace getVariable ["MCC_GAIA_debug", false]) then {
	diag_log format ["MCC fire support %1: %2 asked %3 at %4, danger close %5 -> %6 %7", _side, _requester, _type, _pos, _dangerClose, _reply, _name];
};

[_reply, _name] call _fnc_reply
