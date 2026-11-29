/*
	MCC_fnc_airEvacRun
	Server: runs one air evac from start to end. An armed transport helicopter with only pilot, copilot and
	door gunners lands at the nearest landing zone, waits for the requester's squad (players get in
	themselves, AI are ordered in), flies them to the destination where everyone it brought is healed,
	rearmed and let out, then leaves. The pickup ends when nobody new gets in for 60 seconds; the helicopter
	then leaves with whoever is aboard. Every wait has a timeout; when the helicopter is lost or cannot land
	the squad is told and everything is cleaned up. The evacuated squad keeps its group; everyone who
	missed the helicopter leaves it.
	Run with spawn (MCC_fnc_airEvacRequest does).
	Params:
		0: HASHMAP - mission from MCC_fnc_medevacValidate
	Returns: nothing
	Example: [_mission] spawn MCC_fnc_airEvacRun;
*/
#include "medevacDefines.hpp"

params [["_mission", createHashMap, [createHashMap]]];

if (!isServer || {count _mission == 0}) exitWith {};

private _side = _mission get MV_SIDE;
private _pos = _mission get MV_POS;
private _requester = _mission get MV_REQ;

//The whole squad (wherever its members are), players first so they always get a seat
private _squad = (units group _requester) select {alive _x};
private _wholeSquad = +_squad;
private _aiSorted = (_squad select {!isPlayer _x}) apply {[_x distance2D _pos, _x]};
_aiSorted sort true;
_squad = (_squad select {isPlayer _x}) + (_aiSorted apply {_x select 1});
private _players = _squad select {isPlayer _x};
_mission set [MV_PATIENTS, _squad];

private _fnc_tell = {
	params ["_text"];
	[[_requester] + _players, _text] call MCC_fnc_medevacTell;
};
private _fnc_status = {
	params ["_text"];
	[_mission, _text] call MCC_fnc_medevacStatus;
};

try {
	//Helicopter: one of the side's own (default), or a new one when the setting allows and none is free.
	//Then a landing zone its whole rotor disc fits in, then the destination.
	private _existing = [_side, _pos, count _squad] call MCC_fnc_medevacFindHeli;
	private _class = typeOf _existing;
	if (isNull _existing) then {
		if !(missionNamespace getVariable [MEDEVAC_SET_SPAWN, false]) then {throw AIREVAC_MSG_NO_HELI};
		_class = [_side, MEDEVAC_TYPE_AIREVAC, count _squad] call MCC_fnc_medevacHeliClass;
		if (_class == "") then {throw AIREVAC_MSG_NO_HELI};
	};
	private _clear = [[_class, _existing] select !isNull _existing] call MCC_fnc_medevacClearance;

	private _lz = [_pos, MEDEVAC_LZ_MAX_SEARCH, _clear] call MCC_fnc_medevacFindLZ;
	if (_lz isEqualTo []) then {throw AIREVAC_MSG_NO_LZ};
	([_lz, _side, _clear, _existing] call MCC_fnc_medevacDestination) params ["_destPos", "_destHasPad"];

	private _heli = if (isNull _existing) then {
		private _spawn = [_lz, _destPos, _side] call MCC_fnc_medevacSpawnPos;
		_mission set [MV_SPAWN, _spawn];
		[_mission, _class, _spawn, _lz, true, 0] call MCC_fnc_medevacSpawnHeli
	} else {
		[_mission, _existing, true, 0] call MCC_fnc_medevacTakeHeli
	};
	if (isNull _heli) then {throw AIREVAC_MSG_NO_HELI};

	private _seats = count (fullCrew [_heli, "cargo", true]);
	if (_seats < count _squad) then {
		[format [AIREVAC_MSG_ROOM, _seats]] call _fnc_tell;
		_squad = _squad select [0, _seats];
		_mission set [MV_PATIENTS, _squad];
	};
	[format [AIREVAC_MSG_ON_WAY, mapGridPosition _lz]] call _fnc_tell;
	[MEDEVAC_STEP_EN_ROUTE] call _fnc_status;

	if !([_mission, _lz] call MCC_fnc_medevacFlyTo) then {
		throw ([MEDEVAC_MSG_NOT_REACHED, AIREVAC_MSG_LOST] select (!MEDEVAC_HELI_OK(_heli)))
	};
	[AIREVAC_MSG_LANDED] call _fnc_tell;
	[MEDEVAC_STEP_LOADING] call _fnc_status;

	//Squad members too far from the landing zone are left
	private _far = _squad select {(_x distance2D _lz) > AIREVAC_FAR_DIST};
	if (_far isNotEqualTo []) then {
		[format [AIREVAC_MSG_TOO_FAR, count _far]] call _fnc_tell;
		_squad = _squad - _far;
		_mission set [MV_PATIENTS, _squad];
	};

	//Boarding: every AI of the squad is ordered in at once (group owns the helicopter, cargo seat, get in).
	//After 20 s AI within 150 m are put in a seat directly, and anyone who got in and out again is put
	//straight back. Only a first boarding counts as progress: ends when everyone is in, or nobody new
	//got in for 60 seconds.
	private _ai = _squad select {!isPlayer _x};
	{[_x, _heli, MEDEVAC_SEAT_ORDER] remoteExec ["MCC_fnc_medevacSeatLocal", _x]} forEach _ai;
	private _crew = _mission get MV_CREW;
	private _boarded = [];
	private _tForce = time + AIREVAC_FORCE_DELAY;
	private _tReorder = time + AIREVAC_REORDER_TIME;
	_mission set [MV_PROGRESS, time];
	private _tBoard = time + AIREVAC_BOARD_TIMEOUT;
	waitUntil {
		sleep MEDEVAC_POLL;
		{
			if (alive _x && {vehicle _x == _heli} && {!(_x in _boarded)}) then {
				_boarded pushBack _x;
				_mission set [MV_PROGRESS, time];
			};
		} forEach ((crew _heli) select {!(_x in _crew)});
		private _waiting = _ai select {alive _x && {vehicle _x != _heli}};
		{
			private _dist = _x distance _heli;
			private _range = if (_x in _boarded || {([_x] call MCC_fnc_medevacWoundState) == MEDEVAC_STATE_UNCONSCIOUS}) then {MEDEVAC_FORCE_BOARD_DIST} else {MEDEVAC_BOARD_DIST};
			if (time > _tForce) then {_range = _range max AIREVAC_FORCE_DIST};
			if (_dist < _range) then {[_x, _heli, MEDEVAC_SEAT_BOARD_SQUAD] remoteExec ["MCC_fnc_medevacSeatLocal", _x]};
		} forEach _waiting;
		//Orders can be lost when the leader gives new ones: repeat them now and then
		if (time > _tReorder) then {
			_tReorder = time + AIREVAC_REORDER_TIME;
			{[_x, _heli, MEDEVAC_SEAT_ORDER] remoteExec ["MCC_fnc_medevacSeatLocal", _x]} forEach _waiting;
		};
		(_squad findIf {alive _x && {vehicle _x != _heli}}) < 0
		|| {(count ((crew _heli) select {!(_x in _crew)})) >= _seats}
		|| {time > ((_mission get MV_PROGRESS) + MEDEVAC_IDLE_TIMEOUT)}
		|| {time > _tBoard}
		|| {!MEDEVAC_HELI_OK(_heli)}
	};
	if (!MEDEVAC_HELI_OK(_heli)) then {throw AIREVAC_MSG_LOST};

	//AI who boarded but just hopped out come along
	private _hopped = _boarded select {alive _x && {!isPlayer _x} && {vehicle _x != _heli} && {(_x distance _heli) < MEDEVAC_BOARD_DIST}};
	if (_hopped isNotEqualTo []) then {
		{[_x, _heli, MEDEVAC_SEAT_BOARD_SQUAD] remoteExec ["MCC_fnc_medevacSeatLocal", _x]} forEach _hopped;
		private _tHop = time + MEDEVAC_LOAD_TIMEOUT;
		waitUntil {sleep 0.5; (_hopped findIf {alive _x && {vehicle _x != _heli}}) < 0 || {time > _tHop} || {!MEDEVAC_HELI_OK(_heli)}};
	};

	//Everyone in the back who is not crew flies (players of other squads too); AI left behind stop walking to it
	private _aboard = (crew _heli) select {alive _x && {!(_x in _crew)}};
	{
		if (alive _x && {vehicle _x != _heli}) then {[_x, _heli, MEDEVAC_SEAT_OUT] remoteExec ["MCC_fnc_medevacSeatLocal", _x]};
	} forEach _ai;
	_mission set [MV_PATIENTS, _aboard];

	_mission set [MV_PICKED, _aboard isNotEqualTo []];
	if (_aboard isEqualTo []) then {
		[AIREVAC_MSG_EMPTY] call _fnc_tell;
		[MEDEVAC_STEP_LEAVING] call _fnc_status;
		[_mission] call MCC_fnc_medevacDepart;
	} else {
		private _left = _squad select {alive _x && {vehicle _x != _heli}};
		if (_left isNotEqualTo []) then {[format [AIREVAC_MSG_LEFT, count _left]] call _fnc_tell};
		//Everyone who missed it (too far, no room, did not get in) leaves the evacuated group; AI left
		//behind may be adopted by GAIA again
		[_wholeSquad select {alive _x && {vehicle _x != _heli}}, false] call MCC_fnc_medevacLeaveGroup;
		[AIREVAC_MSG_LEAVING] call _fnc_tell;
		[MEDEVAC_STEP_LEAVING] call _fnc_status;
		[_mission] call MCC_fnc_medevacStoreLoadouts;
		[_mission, _destPos] call MCC_fnc_medevacTakeOff;
		sleep 5;
		[MEDEVAC_STEP_TO_BASE] call _fnc_status;

		private _landed = [_mission, _destPos, _destHasPad] call MCC_fnc_medevacFlyTo;
		if (!MEDEVAC_HELI_OK(_heli)) then {throw AIREVAC_MSG_LOST};
		if (!_landed) then {throw MEDEVAC_MSG_NOT_REACHED};

		_aboard = [_mission] call MCC_fnc_medevacArrive;
		[_aboard + [_requester], format [AIREVAC_MSG_DONE, mapGridPosition _destPos]] call MCC_fnc_medevacTell;
		[MEDEVAC_STEP_LEAVING] call _fnc_status;
		[_mission] call MCC_fnc_medevacDepart;
	};
} catch {
	if (_exception isEqualType "") then {[_exception] call _fnc_tell};
	diag_log format ["MCC air evac %1 ended: %2", _mission get MV_ID, _exception];
	//A helicopter that can still fly goes home (or away) first
	private _heliLeft = _mission getOrDefault [MV_HELI, objNull];
	if (MEDEVAC_HELI_OK(_heliLeft)) then {[_mission] call MCC_fnc_medevacDepart} else {[_mission] call MCC_fnc_medevacCleanup};
};
