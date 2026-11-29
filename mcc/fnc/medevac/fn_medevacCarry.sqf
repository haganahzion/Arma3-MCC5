/*
	MCC_fnc_medevacCarry
	Server: a medic walks to an unconscious patient and carries them to the helicopter on the shoulder, then
	loads them. The medic walks normally (doMove, no carrier animation, so AI movement is not blocked); only
	the patient gets the carried pose. When the medic cannot reach the patient or the helicopter in time, or
	stops making progress, the patient is put in the helicopter directly while the medic is alive.
	Run with spawn.
	Params:
		0: OBJECT - helicopter
		1: OBJECT - medic
		2: OBJECT - patient
	Returns: BOOL - patient is in the helicopter
	Example: [_heli, _medic, _patient] spawn MCC_fnc_medevacCarry;
*/
#include "medevacDefines.hpp"

params [["_heli", objNull, [objNull]], ["_medic", objNull, [objNull]], ["_patient", objNull, [objNull]]];

if (isNull _medic || {isNull _patient} || {isNull _heli}) exitWith {false};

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
		!alive _medic || {!alive _patient} || {(_medic distance _target) <= _dist} || {_stuck} || {!MEDEVAC_HELI_OK(_heli)} || {time > _tEnd}
	};
	alive _medic && {(_medic distance _target) <= _dist}
};

private _fnc_drop = {
	detach _patient;
	if (alive _patient && {isNull objectParent _patient}) then {[_patient, MEDEVAC_ANIM_DOWN] remoteExec ["switchMove", 0]};
};

private _fnc_canLoad = {alive _patient && {alive _medic} && {MEDEVAC_HELI_OK(_heli)}};

//Walk to the patient
private _reached = [_patient, MEDEVAC_REACH_DIST, MEDEVAC_CARRY_REACH_TIMEOUT] call _fnc_walkTo;
if (vehicle _patient == _heli) exitWith {true};
if !(call _fnc_canLoad) exitWith {false};
if (!isNull objectParent _patient) exitWith {false};
//Could not reach the patient in time: put them in directly
if (!_reached) exitWith {[_patient, _heli, objNull] call MCC_fnc_medevacLoad};

//Pick up: the patient rides on the shoulder, the medic keeps walking normally
_patient attachTo [_medic, MEDEVAC_CARRY_OFFSET, MEDEVAC_CARRY_BONE];
[_patient, MEDEVAC_CARRY_DIR] remoteExec ["setDir", _patient];
[_patient, MEDEVAC_ANIM_CARRIED] remoteExec ["switchMove", 0];

//Carry to the helicopter
[_heli, MEDEVAC_LOAD_DIST, MEDEVAC_CARRY_BACK_TIMEOUT] call _fnc_walkTo;
call _fnc_drop;

if !(call _fnc_canLoad) exitWith {false};
[_patient, _heli, _medic] call MCC_fnc_medevacLoad
