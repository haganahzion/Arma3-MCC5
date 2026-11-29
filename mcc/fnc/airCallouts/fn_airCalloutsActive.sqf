/*
	MCC_fnc_airCalloutsActive
	The callouts to show right now: the side's list when that unit is pilot or gunner of an armed
	aircraft and the MCC_airCallouts setting is on, else an empty array.
	Returns: ARRAY - [[position, urgency, class, enemy points], ...]
*/
#include "airCalloutsDefines.hpp"

if !(missionNamespace getVariable ["MCC_airCallouts", true]) exitWith {[]};
private _unit = call MCC_fnc_airCalloutsUnit;
private _veh = vehicle _unit;
if (_veh == _unit || {!alive _veh}) exitWith {[]};
private _role = toLower ((assignedVehicleRole _unit) param [0, ""]);
if !(_role in ["driver", "turret"]) exitWith {[]};
if !([_veh] call MCC_fnc_isArmedAircraft) exitWith {[]};
missionNamespace getVariable [MCC_CALLOUT_VAR + ([side group _unit] call GAIA_fnc_sideSuffix), []]
