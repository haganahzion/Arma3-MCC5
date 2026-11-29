/*
	MCC_fnc_medevacCarry
	Server: a medic walks to a patient (unconscious or badly hurt, players too) or to the body of a fallen
	soldier and carries them to the helicopter on the shoulder. Patients are loaded into a cargo seat (they
	leave their group after takeoff, see MCC_fnc_medevacRun). Bodies are removed at the helicopter (recovered).
	The medic walks normally (doMove, no carrier animation, so AI movement is not blocked); only the carried
	one gets the carried pose. When the medic cannot reach the patient or the helicopter in time, or stops
	making progress, a living patient is put in the helicopter directly while the medic is alive.
	Reaching a patient and loading one count as progress for the mission's 60 second rule.
	Run with spawn.
	Params:
		0: HASHMAP - mission
		1: OBJECT  - medic
		2: OBJECT  - patient or body
	Returns: BOOL - patient is in the helicopter or the body was recovered
	Example: [_mission, _medic, _patient] spawn MCC_fnc_medevacCarry;
*/
#include "medevacDefines.hpp"

params [["_mission", createHashMap, [createHashMap]], ["_medic", objNull, [objNull]], ["_patient", objNull, [objNull]]];

private _heli = _mission getOrDefault [MV_HELI, objNull];
if (isNull _medic || {isNull _patient} || {isNull _heli}) exitWith {false};

private _isBody = !alive _patient;

//Walks the medic toward a target; true when within the distance, false on timeout or when stuck
private _fnc_walkTo = {
	params ["_target", "_dist", "_timeout"];
	_medic doMove (getPosATL _target);
	private _tEnd = time + _timeout;
	private _tCheck = time + MEDEVAC_STUCK_TIME;
	private _lastDist = _medic distance _target;
	private _stuck = false;
	waitUntil {
		sleep MEDEVAC_POLL;
		if ((_medic distance _target) > _dist && {unitReady _medic}) then {_medic doMove (getPosATL _target)};
		if (time > _tCheck) then {
			private _now = _medic distance _target;
			_stuck = (_lastDist - _now) < MEDEVAC_STUCK_GAIN;
			_lastDist = _now;
			_tCheck = time + MEDEVAC_STUCK_TIME;
		};
		!alive _medic || {isNull _patient} || {!_isBody && {!alive _patient}} || {(_medic distance _target) <= _dist} || {_stuck} || {!MEDEVAC_HELI_OK(_heli)} || {time > _tEnd}
	};
	alive _medic && {(_medic distance _target) <= _dist}
};

private _fnc_canGo = {!isNull _patient && {alive _medic} && {MEDEVAC_HELI_OK(_heli)} && {_isBody || {alive _patient}}};

//Loaded: progress, and remembered so the patient is put back if he gets out before takeoff
private _fnc_loaded = {
	_mission set [MV_PROGRESS, time];
	(_mission getOrDefault [MV_LOADED, []]) pushBackUnique _patient;
	true
};

private _fnc_load = {
	if ([_patient, _heli, _medic] call MCC_fnc_medevacLoad) then {call _fnc_loaded} else {false}
};

//Walk to the patient
private _reached = [_patient, MEDEVAC_REACH_DIST, MEDEVAC_CARRY_REACH_TIMEOUT] call _fnc_walkTo;
if (!isNull _patient && {vehicle _patient == _heli}) exitWith {call _fnc_loaded};
if !(call _fnc_canGo) exitWith {false};
if (!isNull objectParent _patient) exitWith {false};
if (!_reached) exitWith {
	//Could not reach in time: a living patient is put in directly, a body is left
	if (_isBody) then {false} else {call _fnc_load}
};
_mission set [MV_PROGRESS, time];

//Pick up: carried on the shoulder, the medic keeps walking normally
_patient attachTo [_medic, MEDEVAC_CARRY_OFFSET, MEDEVAC_CARRY_BONE];
if (_isBody) then {
	_patient setDir MEDEVAC_CARRY_DIR;
} else {
	[_patient, MEDEVAC_CARRY_DIR] remoteExec ["setDir", _patient];
	[_patient, MEDEVAC_ANIM_CARRIED] remoteExec ["switchMove", 0];
};

//Carry to the helicopter
private _atHeli = [_heli, MEDEVAC_LOAD_DIST, MEDEVAC_CARRY_BACK_TIMEOUT] call _fnc_walkTo;
detach _patient;

if (_isBody) exitWith {
	if (_atHeli && {MEDEVAC_HELI_OK(_heli)}) then {
		//Recovered: the body goes with the helicopter
		deleteVehicle _patient;
		_mission set [MV_PROGRESS, time];
		_mission set [MV_BODIES, (_mission getOrDefault [MV_BODIES, 0]) + 1];
		true
	} else {
		false
	};
};

if (alive _patient && {isNull objectParent _patient} && {!(call _fnc_canGo)}) then {
	[_patient, MEDEVAC_ANIM_DOWN] remoteExec ["switchMove", 0];
};
if !(call _fnc_canGo) exitWith {false};
call _fnc_load
