/*
	MCC_fnc_medevacHealLocal
	Runs where the patient is local: fully heals and wakes up the unit (ACE3 medical, MCC medic system, vanilla).
	Only accepts calls from the server or from this machine.
	Params:
		0: OBJECT - patient
	Returns: nothing
	Example: [_unit] remoteExec ["MCC_fnc_medevacHealLocal", _unit];
*/
#include "medevacDefines.hpp"

params [["_unit", objNull, [objNull]]];

if !(MEDEVAC_FROM_SERVER) exitWith {};
if (isNull _unit || {!local _unit} || {!alive _unit}) exitWith {};

if (MEDEVAC_ACE_MEDICAL) then {
	if (!isNil "ace_medical_fnc_fullHeal") then {
		[_unit] call ace_medical_fnc_fullHeal;
	} else {
		//Older ACE3: the local full heal event of medical_treatment
		["ace_medical_treatment_fullHealLocal", [_unit]] call CBA_fnc_localEvent;
	};
};

if (_unit getVariable ["MCC_medicUnconscious", false]) then {[_unit] call MCC_fnc_wakeUp};
if (!isNil {_unit getVariable "MCC_medicBleeding"}) then {_unit setVariable ["MCC_medicBleeding", 0, true]};

if (!MEDEVAC_ACE_MEDICAL && {lifeState _unit == "INCAPACITATED"}) then {_unit setUnconscious false};
_unit setDamage 0;

// ROS AI Revive made the man captive while he was down (enemies ignore captives). Hand him back to ROS's own
// reset so its state, markers and leader are tidied, and make sure he isn't left captive either way.
if (_unit getVariable ["ROS_incapacitated", false]) then {
	if (lifeState _unit == "INCAPACITATED") then {_unit setUnconscious false};
	_unit setVariable ["ROS_incapacitated", false, true];
	if (MEDEVAC_ROS_LOADED) then {[_unit] call ROS_fnc_ResetPostRev};
	_unit setCaptive false;
};
