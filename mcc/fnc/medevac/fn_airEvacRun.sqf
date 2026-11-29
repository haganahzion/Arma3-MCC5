/*
	MCC_fnc_airEvacRun
	Server: runs one air evac from start to end. A transport helicopter with only pilot, copilot and door
	gunners lands at the nearest landing zone, waits for the requester's squad (players get in themselves,
	AI are ordered in), flies them to the destination, lets them out and leaves. Every wait has a timeout;
	when the helicopter is lost or cannot land the squad is told and everything is cleaned up.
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

//Squad near the pickup, players first so they always get a seat
private _squad = (units group _requester) select {alive _x && {(_x distance2D _pos) < AIREVAC_SQUAD_RADIUS}};
_squad = (_squad select {isPlayer _x}) + (_squad select {!isPlayer _x});
private _players = _squad select {isPlayer _x};
_mission set [MV_PATIENTS, _squad];

private _fnc_tell = {
	params ["_text"];
	[[_requester] + _players, _text] call MCC_fnc_medevacTell;
};

try {
	private _lz = [_pos, MEDEVAC_LZ_MAX_SEARCH, AIREVAC_LZ_CLEAR] call MCC_fnc_medevacFindLZ;
	if (_lz isEqualTo []) then {throw AIREVAC_MSG_NO_LZ};
	_mission set [MV_POS, _lz];

	([_lz, _side] call MCC_fnc_medevacDestination) params ["_destPos", "_destHasPad"];
	private _class = [_side, MEDEVAC_TYPE_AIREVAC, count _squad] call MCC_fnc_medevacHeliClass;
	if (_class == "") then {throw MEDEVAC_MSG_NO_HELI};

	private _spawn = [_lz, _destPos, _side] call MCC_fnc_medevacSpawnPos;
	_mission set [MV_SPAWN, _spawn];
	private _heli = [_mission, _class, _spawn, _lz, true, 0] call MCC_fnc_medevacSpawnHeli;
	if (isNull _heli) then {throw MEDEVAC_MSG_NO_HELI};

	private _seats = count (fullCrew [_heli, "cargo", true]);
	if (_seats < count _squad) then {
		[format [AIREVAC_MSG_ROOM, _seats]] call _fnc_tell;
		_squad = _squad select [0, _seats];
		_mission set [MV_PATIENTS, _squad];
	};
	[format [AIREVAC_MSG_ON_WAY, mapGridPosition _lz]] call _fnc_tell;

	if !([_mission, _lz] call MCC_fnc_medevacFlyTo) then {
		throw ([MEDEVAC_MSG_NOT_REACHED, MEDEVAC_MSG_LOST] select (!MEDEVAC_HELI_OK(_heli)))
	};
	[AIREVAC_MSG_LANDED] call _fnc_tell;

	//Boarding: AI are ordered in and put in a seat once close; unconscious AI close by are put in
	private _ai = _squad select {!isPlayer _x};
	{[_x, _heli, MEDEVAC_SEAT_ORDER] remoteExec ["MCC_fnc_medevacSeatLocal", _x]} forEach _ai;
	private _tBoard = time + AIREVAC_BOARD_TIMEOUT;
	waitUntil {
		sleep MEDEVAC_POLL;
		{
			if (alive _x && {vehicle _x != _heli}) then {
				private _range = [MEDEVAC_BOARD_DIST, MEDEVAC_FORCE_BOARD_DIST] select (([_x] call MCC_fnc_medevacWoundState) == MEDEVAC_STATE_UNCONSCIOUS);
				if ((_x distance _heli) < _range) then {[_x, _heli, MEDEVAC_SEAT_BOARD] remoteExec ["MCC_fnc_medevacSeatLocal", _x]};
			};
		} forEach _ai;
		(_squad findIf {alive _x && {vehicle _x != _heli}}) < 0 || {time > _tBoard} || {!MEDEVAC_HELI_OK(_heli)}
	};
	if (!MEDEVAC_HELI_OK(_heli)) then {throw MEDEVAC_MSG_LOST};

	//Everyone in the back who is not crew flies (players of other squads too); AI left behind stop walking to it
	private _aboard = (crew _heli) select {alive _x && {!(_x in (_mission get MV_CREW))}};
	{
		if (alive _x && {vehicle _x != _heli}) then {[_x, _heli, MEDEVAC_SEAT_OUT] remoteExec ["MCC_fnc_medevacSeatLocal", _x]};
	} forEach _ai;
	_mission set [MV_PATIENTS, _aboard];

	_mission set [MV_PICKED, _aboard isNotEqualTo []];
	if (_aboard isEqualTo []) then {
		[AIREVAC_MSG_EMPTY] call _fnc_tell;
		[_mission] call MCC_fnc_medevacDepart;
	} else {
		[AIREVAC_MSG_LEAVING] call _fnc_tell;
		[_mission, _destPos] call MCC_fnc_medevacTakeOff;
		sleep 5;

		private _landed = [_mission, _destPos, _destHasPad] call MCC_fnc_medevacFlyTo;
		if (!MEDEVAC_HELI_OK(_heli)) then {throw MEDEVAC_MSG_LOST};
		if (!_landed) then {throw MEDEVAC_MSG_NOT_REACHED};

		_aboard = (crew _heli) select {alive _x && {!(_x in (_mission get MV_CREW))}};
		{[_x, _heli, MEDEVAC_SEAT_OUT] remoteExec ["MCC_fnc_medevacSeatLocal", _x]} forEach _aboard;
		sleep MEDEVAC_DROP_WAIT;
		{if (alive _x && {vehicle _x == _heli}) then {moveOut _x}} forEach _aboard;

		[_aboard + [_requester], format [AIREVAC_MSG_DONE, mapGridPosition _destPos]] call MCC_fnc_medevacTell;
		[_mission] call MCC_fnc_medevacDepart;
	};
} catch {
	if (_exception isEqualType "") then {[_exception] call _fnc_tell};
	diag_log format ["MCC air evac %1 ended: %2", _mission get MV_ID, _exception];
	[_mission] call MCC_fnc_medevacCleanup;
};
