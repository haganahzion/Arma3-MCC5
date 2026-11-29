/*
	MCC_fnc_medevacLoad
	Server: puts a patient in a cargo seat of the helicopter. ACE3 unconscious patients are loaded with
	ace_common_fnc_loadPerson (runs on the patient's machine); everything else, and an ACE load that did not
	work, with MCC_fnc_medevacSeatLocal on the patient's machine. Call from scheduled code.
	Params:
		0: OBJECT - patient
		1: OBJECT - helicopter
		2: OBJECT - medic doing the loading (objNull: none)
	Returns: BOOL - patient is in the helicopter
	Example: [_patient, _heli, _medic] call MCC_fnc_medevacLoad;
*/
#include "medevacDefines.hpp"

params [["_patient", objNull, [objNull]], ["_heli", objNull, [objNull]], ["_medic", objNull, [objNull]]];

if (isNull _patient || {!alive _patient} || {!alive _heli}) exitWith {false};
if (vehicle _patient == _heli) exitWith {true};
if (!isNull attachedTo _patient) then {detach _patient};

private _fnc_wait = {
	private _t = time + MEDEVAC_LOAD_TIMEOUT;
	waitUntil {sleep 0.5; vehicle _patient == _heli || {!alive _patient} || {!alive _heli} || {time > _t}};
	vehicle _patient == _heli
};

private _done = false;
if (
	MEDEVAC_ACE_MEDICAL
	&& {!isNull _medic}
	&& {alive _medic}
	&& {_patient getVariable ["ACE_isUnconscious", false]}
	&& {!isNil "ace_common_fnc_loadPerson"}
) then {
	[_medic, _patient, _heli] call ace_common_fnc_loadPerson;
	_done = call _fnc_wait;
};

if (!_done) then {
	[_patient, _heli, MEDEVAC_SEAT_BOARD] remoteExec ["MCC_fnc_medevacSeatLocal", _patient];
	_done = call _fnc_wait;
};

_done
