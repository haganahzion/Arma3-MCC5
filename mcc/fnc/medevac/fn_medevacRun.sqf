/*
	MCC_fnc_medevacRun
	Server: runs one medevac from start to end. Finds a landing zone near the wounded, picks the destination,
	sends the helicopter, medics carry unconscious wounded and lead the walking wounded in, the wounded are
	treated in flight and dropped off healed at the destination, then the helicopter leaves and is removed.
	Every wait has a timeout; when the helicopter is lost or cannot land the requester is told and
	everything is cleaned up. Run with spawn (MCC_fnc_medevacRequest does).
	Params:
		0: HASHMAP - mission from MCC_fnc_medevacValidate
	Returns: nothing
	Example: [_mission] spawn MCC_fnc_medevacRun;
*/
#include "medevacDefines.hpp"

params [["_mission", createHashMap, [createHashMap]]];

if (!isServer || {count _mission == 0}) exitWith {};

private _side = _mission get MV_SIDE;
private _pos = _mission get MV_POS;
private _requester = _mission get MV_REQ;
private _maxWounded = round (missionNamespace getVariable [MEDEVAC_SET_MAX_WOUNDED, MEDEVAC_DEF_MAX_WOUNDED]);
private _radius = missionNamespace getVariable [MEDEVAC_SET_RADIUS, MEDEVAC_DEF_RADIUS];

private _fnc_tellAll = {
	params ["_text"];
	[[_requester] + ((_mission get MV_PATIENTS) select {isPlayer _x}), _text] call MCC_fnc_medevacTell;
};

try {
	//Landing zone
	private _lz = [_pos, MEDEVAC_LZ_MAX_SEARCH, MEDEVAC_LZ_CLEAR] call MCC_fnc_medevacFindLZ;
	if (_lz isEqualTo []) then {throw MEDEVAC_MSG_NO_LZ};
	_mission set [MV_POS, _lz];

	//Destination and helicopter
	([_lz, _side] call MCC_fnc_medevacDestination) params ["_destPos", "_destHasPad"];
	private _class = [_side, MEDEVAC_TYPE_MEDEVAC, MEDEVAC_MEDIC_COUNT + _maxWounded] call MCC_fnc_medevacHeliClass;
	if (_class == "") then {throw MEDEVAC_MSG_NO_HELI};

	private _spawn = [_lz, _destPos, _side] call MCC_fnc_medevacSpawnPos;
	_mission set [MV_SPAWN, _spawn];
	private _heli = [_mission, _class, _spawn, _lz, false, MEDEVAC_MEDIC_COUNT] call MCC_fnc_medevacSpawnHeli;
	if (isNull _heli) then {throw MEDEVAC_MSG_NO_HELI};

	//Patients known now are kept for this medevac
	private _patients = [[_pos, _lz], _side, _radius, _maxWounded] call MCC_fnc_medevacFindWounded;
	{_x setVariable [MEDEVAC_VAR_ASSIGNED, true, true]} forEach _patients;
	_mission set [MV_PATIENTS, _patients];
	[format [MEDEVAC_MSG_ON_WAY, mapGridPosition _lz]] call _fnc_tellAll;

	if !([_mission, _lz] call MCC_fnc_medevacFlyTo) then {
		throw ([MEDEVAC_MSG_NOT_REACHED, MEDEVAC_MSG_LOST] select (!MEDEVAC_HELI_OK(_heli)))
	};

	//Look again on touchdown: some may have died, others may need help now
	{_x setVariable [MEDEVAC_VAR_ASSIGNED, false, true]} forEach _patients;
	_patients = [[_lz, _pos], _side, _radius, _maxWounded] call MCC_fnc_medevacFindWounded;
	{_x setVariable [MEDEVAC_VAR_ASSIGNED, true, true]} forEach _patients;
	_mission set [MV_PATIENTS, _patients];

	if (_patients isEqualTo []) then {
		[MEDEVAC_MSG_NO_WOUNDED] call _fnc_tellAll;
	} else {
		[MEDEVAC_MSG_LANDED] call _fnc_tellAll;

		//Walking wounded: AI are ordered in, players are told to get in
		private _walkers = _patients select {([_x] call MCC_fnc_medevacWoundState) == MEDEVAC_STATE_SEVERE};
		private _carried = _patients - _walkers;
		{[_x, _heli, MEDEVAC_SEAT_ORDER] remoteExec ["MCC_fnc_medevacSeatLocal", _x]} forEach (_walkers select {!isPlayer _x});
		[_walkers select {isPlayer _x}, MEDEVAC_MSG_BOARD] call MCC_fnc_medevacTell;

		//Medics get out and carry the unconscious, one patient per medic at a time
		private _medics = (_mission get MV_MEDICS) select {alive _x};
		{
			[_x] orderGetIn false;
			unassignVehicle _x;
			moveOut _x;
		} forEach _medics;

		private _queue = +_carried;
		private _rounds = (ceil ((count _carried) / ((count _medics) max 1))) max 1;
		private _tAll = time + (MEDEVAC_CARRY_TOTAL_TIMEOUT * _rounds);
		while {_queue isNotEqualTo [] && {time < _tAll} && {MEDEVAC_HELI_OK(_heli)}} do {
			_medics = _medics select {alive _x};
			if (_medics isEqualTo []) exitWith {};
			private _jobs = [];
			{
				if (_queue isEqualTo []) exitWith {};
				private _patient = _queue deleteAt 0;
				if (alive _patient && {isNull objectParent _patient}) then {
					_jobs pushBack [[_heli, _x, _patient] spawn MCC_fnc_medevacCarry, _x, _patient];
				};
			} forEach _medics;
			private _tRound = time + MEDEVAC_CARRY_TOTAL_TIMEOUT;
			waitUntil {sleep MEDEVAC_POLL; (_jobs findIf {!scriptDone (_x select 0)}) < 0 || {time > _tRound} || {!MEDEVAC_HELI_OK(_heli)}};
			{
				_x params ["_handle", "_medic", "_patient"];
				if (!scriptDone _handle) then {
					terminate _handle;
					if (attachedTo _patient == _medic) then {detach _patient};
				};
			} forEach _jobs;
		};
		if (!MEDEVAC_HELI_OK(_heli)) then {throw MEDEVAC_MSG_LOST};

		//Walking wounded: wait, then put in those close enough
		private _tWalk = time + MEDEVAC_WALK_TIMEOUT;
		waitUntil {
			sleep MEDEVAC_POLL;
			{
				if (!isPlayer _x && {alive _x} && {vehicle _x != _heli} && {(_x distance _heli) < MEDEVAC_BOARD_DIST}) then {
					[_x, _heli, MEDEVAC_SEAT_BOARD] remoteExec ["MCC_fnc_medevacSeatLocal", _x];
				};
			} forEach _walkers;
			(_walkers findIf {alive _x && {vehicle _x != _heli}}) < 0 || {time > _tWalk} || {!MEDEVAC_HELI_OK(_heli)}
		};
		{
			if (!isPlayer _x && {alive _x} && {vehicle _x != _heli} && {(_x distance _heli) < MEDEVAC_FORCE_BOARD_DIST}) then {
				[_x, _heli, objNull] call MCC_fnc_medevacLoad;
			};
		} forEach _walkers;

		//Medics back in
		_medics = (_mission get MV_MEDICS) select {alive _x && {vehicle _x != _heli}};
		{
			[_x] allowGetIn true;
			_x assignAsCargo _heli;
		} forEach _medics;
		_medics orderGetIn true;
		private _tMedics = time + MEDEVAC_MEDICS_BACK_TIMEOUT;
		waitUntil {sleep MEDEVAC_POLL; (_medics findIf {alive _x && {vehicle _x != _heli}}) < 0 || {time > _tMedics} || {!MEDEVAC_HELI_OK(_heli)}};
		{if (alive _x && {vehicle _x != _heli}) then {_x moveInCargo _heli}} forEach _medics;
	};
	if (!MEDEVAC_HELI_OK(_heli)) then {throw MEDEVAC_MSG_LOST};

	//Who made it on board
	private _aboard = _patients select {alive _x && {vehicle _x == _heli}};
	{
		_x setVariable [MEDEVAC_VAR_ASSIGNED, false, true];
		if (alive _x && {!isPlayer _x}) then {[_x, _heli, MEDEVAC_SEAT_OUT] remoteExec ["MCC_fnc_medevacSeatLocal", _x]};
	} forEach (_patients - _aboard);
	_mission set [MV_PATIENTS, _aboard];

	_mission set [MV_PICKED, _aboard isNotEqualTo []];
	if (_aboard isEqualTo []) then {
		[_mission] call MCC_fnc_medevacDepart;
	} else {
		[format [MEDEVAC_MSG_LEAVING, count _aboard]] call _fnc_tellAll;
		[_mission, _destPos] call MCC_fnc_medevacTakeOff;

		//Treatment in flight
		private _tTreat = time + MEDEVAC_TREAT_DELAY;
		waitUntil {sleep MEDEVAC_POLL; time > _tTreat || {!MEDEVAC_HELI_OK(_heli)}};
		if (!MEDEVAC_HELI_OK(_heli)) then {throw MEDEVAC_MSG_LOST};
		{
			if (alive _x && {vehicle _x == _heli}) then {[_x] remoteExec ["MCC_fnc_medevacHealLocal", _x]};
		} forEach _aboard;
		[_aboard select {isPlayer _x}, MEDEVAC_MSG_TREATED] call MCC_fnc_medevacTell;

		//Drop off at the destination
		private _landed = [_mission, _destPos, _destHasPad] call MCC_fnc_medevacFlyTo;
		if (!MEDEVAC_HELI_OK(_heli)) then {throw MEDEVAC_MSG_LOST};
		if (!_landed) then {
			//Could not land there: go back to the pickup landing zone
			_landed = [_mission, _lz, true] call MCC_fnc_medevacFlyTo;
			_destPos = _lz;
		};
		if (!_landed) then {throw MEDEVAC_MSG_NOT_REACHED};

		{
			if (alive _x) then {
				[_x] remoteExec ["MCC_fnc_medevacHealLocal", _x];
				[_x, _heli, MEDEVAC_SEAT_OUT] remoteExec ["MCC_fnc_medevacSeatLocal", _x];
			};
		} forEach _aboard;
		sleep MEDEVAC_DROP_WAIT;
		{if (alive _x && {vehicle _x == _heli}) then {moveOut _x}} forEach _aboard;

		[format [MEDEVAC_MSG_DONE, mapGridPosition _destPos]] call _fnc_tellAll;
		[_mission] call MCC_fnc_medevacDepart;
	};
} catch {
	if (_exception isEqualType "") then {[_exception] call _fnc_tellAll};
	diag_log format ["MCC medevac %1 ended: %2", _mission get MV_ID, _exception];
	[_mission] call MCC_fnc_medevacCleanup;
};
