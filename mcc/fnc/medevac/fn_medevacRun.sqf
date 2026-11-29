/*
	MCC_fnc_medevacRun
	Server: runs one medevac from start to end. Finds a landing zone near the wounded, picks the destination,
	sends an armed transport helicopter with door gunners and 2 medics, the medics carry the wounded in
	(unconscious first, then badly hurt, then bodies of the fallen while seats allow), the wounded are
	treated in flight and at the destination they are healed, rearmed and let out, then the helicopter leaves
	and is removed. The pickup ends when nothing changes for 60 seconds; the helicopter then leaves with
	whoever is aboard. Every wait has a timeout; when the helicopter is lost or cannot land the requester is
	told and everything is cleaned up. Run with spawn (MCC_fnc_medevacRequest does).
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
	[[_requester] + ((_mission get MV_PATIENTS) select {!isNull _x && {isPlayer _x}}), _text] call MCC_fnc_medevacTell;
};
private _fnc_status = {
	params ["_text"];
	[_mission, _text] call MCC_fnc_medevacStatus;
};

try {
	//Helicopter: one of the side's own (default), or a new one when the setting allows and none is free.
	//Then a landing zone its whole rotor disc fits in, then the destination.
	private _seatsNeeded = MEDEVAC_MEDIC_COUNT + _maxWounded;
	private _existing = [_side, _pos, _seatsNeeded] call MCC_fnc_medevacFindHeli;
	private _class = typeOf _existing;
	if (isNull _existing) then {
		if !(missionNamespace getVariable [MEDEVAC_SET_SPAWN, false]) then {throw MEDEVAC_MSG_NO_HELI};
		_class = [_side, MEDEVAC_TYPE_MEDEVAC, _seatsNeeded] call MCC_fnc_medevacHeliClass;
		if (_class == "") then {throw MEDEVAC_MSG_NO_HELI};
	};
	private _clear = [[_class, _existing] select !isNull _existing] call MCC_fnc_medevacClearance;

	private _lz = [_pos, MEDEVAC_LZ_MAX_SEARCH, _clear] call MCC_fnc_medevacFindLZ;
	if (_lz isEqualTo []) then {throw MEDEVAC_MSG_NO_LZ};
	([_lz, _side, _clear, _existing] call MCC_fnc_medevacDestination) params ["_destPos", "_destHasPad"];

	private _heli = if (isNull _existing) then {
		private _spawn = [_lz, _destPos, _side] call MCC_fnc_medevacSpawnPos;
		_mission set [MV_SPAWN, _spawn];
		[_mission, _class, _spawn, _lz, true, MEDEVAC_MEDIC_COUNT] call MCC_fnc_medevacSpawnHeli
	} else {
		[_mission, _existing, true, MEDEVAC_MEDIC_COUNT] call MCC_fnc_medevacTakeHeli
	};
	if (isNull _heli) then {throw MEDEVAC_MSG_NO_HELI};

	//Patients known now are kept for this medevac
	private _patients = [[_pos, _lz], _side, _radius, _maxWounded] call MCC_fnc_medevacFindWounded;
	{_x setVariable [MEDEVAC_VAR_ASSIGNED, true, true]} forEach _patients;
	_mission set [MV_PATIENTS, _patients];
	[format [MEDEVAC_MSG_ON_WAY, mapGridPosition _lz]] call _fnc_tellAll;
	[MEDEVAC_STEP_EN_ROUTE] call _fnc_status;

	if !([_mission, _lz] call MCC_fnc_medevacFlyTo) then {
		throw ([MEDEVAC_MSG_NOT_REACHED, MEDEVAC_MSG_LOST] select (!MEDEVAC_HELI_OK(_heli)))
	};
	[MEDEVAC_STEP_LOADING] call _fnc_status;

	//Look again on touchdown: some may have died, others may need help now. Bodies only fill free seats.
	{_x setVariable [MEDEVAC_VAR_ASSIGNED, false, true]} forEach _patients;
	private _freeSeats = (count (fullCrew [_heli, "cargo", true])) - MEDEVAC_MEDIC_COUNT;
	_patients = [[_lz, _pos], _side, _radius, _maxWounded min _freeSeats] call MCC_fnc_medevacFindWounded;
	private _bodySeats = ((_freeSeats - (count _patients)) min MEDEVAC_MAX_BODIES) max 0;
	if (_bodySeats > 0) then {
		_patients append (([[_lz, _pos], _side, _radius, 0, _bodySeats] call MCC_fnc_medevacFindWounded) - _patients);
	};
	{_x setVariable [MEDEVAC_VAR_ASSIGNED, true, true]} forEach _patients;
	_mission set [MV_PATIENTS, _patients];

	if (_patients isEqualTo []) then {
		[MEDEVAC_MSG_NO_WOUNDED] call _fnc_tellAll;
	} else {
		[MEDEVAC_MSG_LANDED] call _fnc_tellAll;

		//Medics get out and carry everyone in, one patient per medic at a time
		private _medics = (_mission get MV_MEDICS) select {alive _x};
		{
			[_x] orderGetIn false;
			unassignVehicle _x;
			moveOut _x;
		} forEach _medics;

		_mission set [MV_PROGRESS, time];
		private _fnc_idle = {time > ((_mission getOrDefault [MV_PROGRESS, time]) + MEDEVAC_IDLE_TIMEOUT)};
		private _queue = +_patients;
		while {_queue isNotEqualTo [] && {!(call _fnc_idle)} && {MEDEVAC_HELI_OK(_heli)}} do {
			_medics = _medics select {alive _x};
			if (_medics isEqualTo []) exitWith {};
			private _jobs = [];
			{
				if (_queue isEqualTo []) exitWith {};
				private _patient = _queue deleteAt 0;
				if (!isNull _patient && {isNull objectParent _patient}) then {
					_jobs pushBack [[_mission, _x, _patient] spawn MCC_fnc_medevacCarry, _x, _patient];
				};
			} forEach _medics;
			private _tRound = time + MEDEVAC_CARRY_TOTAL_TIMEOUT;
			waitUntil {
				sleep MEDEVAC_POLL;
				(_jobs findIf {!scriptDone (_x select 0)}) < 0 || {call _fnc_idle} || {time > _tRound} || {!MEDEVAC_HELI_OK(_heli)}
			};
			{
				_x params ["_handle", "_medic", "_patient"];
				if (!scriptDone _handle) then {
					terminate _handle;
					if (!isNull _patient && {attachedTo _patient == _medic}) then {detach _patient};
				};
			} forEach _jobs;
		};
		if (!MEDEVAC_HELI_OK(_heli)) then {throw MEDEVAC_MSG_LOST};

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

	//Loaded patients who got out again are put straight back
	private _hopped = (_mission getOrDefault [MV_LOADED, []]) select {!isNull _x && {alive _x} && {vehicle _x != _heli} && {(_x distance _heli) < MEDEVAC_BOARD_DIST}};
	if (_hopped isNotEqualTo []) then {
		{[_x, _heli, MEDEVAC_SEAT_BOARD] remoteExec ["MCC_fnc_medevacSeatLocal", _x]} forEach _hopped;
		private _tHop = time + MEDEVAC_LOAD_TIMEOUT;
		waitUntil {sleep 0.5; (_hopped findIf {alive _x && {vehicle _x != _heli}}) < 0 || {time > _tHop} || {!MEDEVAC_HELI_OK(_heli)}};
	};

	//Who made it on board; the others are free again (and keep their group)
	private _aboard = _patients select {!isNull _x && {alive _x} && {vehicle _x == _heli}};
	{
		_x setVariable [MEDEVAC_VAR_ASSIGNED, false, true];
		if (alive _x && {!isPlayer _x}) then {[_x, _heli, MEDEVAC_SEAT_OUT] remoteExec ["MCC_fnc_medevacSeatLocal", _x]};
	} forEach ((_patients - _aboard) select {!isNull _x});
	_mission set [MV_PATIENTS, _aboard];
	private _bodies = _mission getOrDefault [MV_BODIES, 0];

	_mission set [MV_PICKED, _aboard isNotEqualTo [] || {_bodies > 0}];
	if (_aboard isEqualTo []) then {
		[MEDEVAC_STEP_LEAVING] call _fnc_status;
		[_mission] call MCC_fnc_medevacDepart;
	} else {
		[format [MEDEVAC_MSG_LEAVING, count _aboard]] call _fnc_tellAll;
		[MEDEVAC_STEP_LEAVING] call _fnc_status;
		[_mission] call MCC_fnc_medevacStoreLoadouts;
		[_mission, _destPos] call MCC_fnc_medevacTakeOff;

		//In the air: patients aboard leave their group so nobody waits for them (a player leader stays)
		private _tLift = time + MEDEVAC_LAND_TIMEOUT;
		waitUntil {sleep MEDEVAC_POLL; ((getPosATL _heli) select 2) > MEDEVAC_LOW_HEIGHT || {time > _tLift} || {!MEDEVAC_HELI_OK(_heli)}};
		[_aboard select {alive _x && {vehicle _x == _heli}}] call MCC_fnc_medevacLeaveGroup;

		//Treatment in flight
		private _tTreat = time + MEDEVAC_TREAT_DELAY;
		waitUntil {sleep MEDEVAC_POLL; time > _tTreat || {!MEDEVAC_HELI_OK(_heli)}};
		if (!MEDEVAC_HELI_OK(_heli)) then {throw MEDEVAC_MSG_LOST};
		{
			if (alive _x && {vehicle _x == _heli}) then {[_x] remoteExec ["MCC_fnc_medevacHealLocal", _x]};
		} forEach _aboard;
		[_aboard select {isPlayer _x}, MEDEVAC_MSG_TREATED] call MCC_fnc_medevacTell;
		[MEDEVAC_STEP_TO_BASE] call _fnc_status;

		//Drop off at the destination
		private _landed = [_mission, _destPos, _destHasPad] call MCC_fnc_medevacFlyTo;
		if (!MEDEVAC_HELI_OK(_heli)) then {throw MEDEVAC_MSG_LOST};
		if (!_landed) then {
			//Could not land there: go back to the pickup landing zone
			_landed = [_mission, _lz, true] call MCC_fnc_medevacFlyTo;
			_destPos = _lz;
		};
		if (!_landed) then {throw MEDEVAC_MSG_NOT_REACHED};

		[_mission] call MCC_fnc_medevacArrive;
		[format [MEDEVAC_MSG_DONE, mapGridPosition _destPos]] call _fnc_tellAll;
		[MEDEVAC_STEP_LEAVING] call _fnc_status;
		[_mission] call MCC_fnc_medevacDepart;
	};
} catch {
	if (_exception isEqualType "") then {[_exception] call _fnc_tellAll};
	diag_log format ["MCC medevac %1 ended: %2", _mission get MV_ID, _exception];
	//A helicopter that can still fly goes home (or away) first
	private _heliLeft = _mission getOrDefault [MV_HELI, objNull];
	if (MEDEVAC_HELI_OK(_heliLeft)) then {[_mission] call MCC_fnc_medevacDepart} else {[_mission] call MCC_fnc_medevacCleanup};
};
