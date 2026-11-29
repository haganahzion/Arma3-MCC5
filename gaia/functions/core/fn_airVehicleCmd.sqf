/* ----------------------------------------------------------------------------
Function: GAIA_fnc_airVehicleCmd

Description:
	Runs an aircraft command that only works where the vehicle is local. On the
	server, a vehicle that lives on a headless client gets the command sent there.
	Only the server may remote execute it.
		"flyInHeight" - value: height in meters
		"flyInHeightASL" - value: [standard, combat, stealth] minimum heights above sea level
		"land"        - value: land mode ("LAND", "GET IN", ...)
		"service"     - rearm, refuel and repair (value unused)

Parameters:
	0: OBJECT - aircraft
	1: STRING - command
	2: ANY    - value

Returns:
	nothing

Example:
	[_heli, "flyInHeight", 60] call GAIA_fnc_airVehicleCmd;
---------------------------------------------------------------------------- */
#include "..\gaiaDefines.hpp"

params [["_veh", objNull, [objNull]], ["_cmd", "", [""]], ["_value", 0, [0, "", []]]];

if (isRemoteExecuted && {remoteExecutedOwner != GAIA_SERVER_OWNER}) exitWith {};
if (isNull _veh || {!(_cmd in ["flyInHeight", "flyInHeightASL", "land", "service"])}) exitWith {};

if (!local _veh) exitWith {
	if (isServer && {!isRemoteExecuted}) then {
		[_veh, _cmd, _value] remoteExecCall ["GAIA_fnc_airVehicleCmd", owner _veh];
	};
};

switch (_cmd) do {
	case "flyInHeight": {if (_value isEqualType 0) then {_veh flyInHeight _value}};
	case "flyInHeightASL": {if (_value isEqualTypeArray [0, 0, 0]) then {_veh flyInHeightASL _value}};
	case "land": {if (_value isEqualType "") then {_veh land _value}};
	case "service": {
		_veh setVehicleAmmo 1;
		_veh setFuel 1;
		_veh setDamage 0;
	};
};
