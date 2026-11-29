/* ----------------------------------------------------------------------------
Function: GAIA_fnc_isTransportHeli

Description:
	Is this a transport helicopter (GAIA_AUTO_AIR_TRANSPORT_SEATS or more passenger
	seats, e.g. a Blackhawk or CH-53, door guns or not)? Transports are kept for
	medevac, air evac and troop transport: GAIA never sends them on attacks, air
	support or patrols, even when they are under GAIA control, so they stay where
	they were placed until they get a call. The answer is kept on the vehicle as
	MCC_transportPool (public, medevac reads it too).

Parameters:
	0: OBJECT - vehicle

Returns:
	BOOL

Example:
	if ([vehicle leader _grp] call GAIA_fnc_isTransportHeli) then {...};
---------------------------------------------------------------------------- */
#include "..\gaiaDefines.hpp"

params [["_veh", objNull, [objNull]]];
if (isNull _veh || {!(_veh isKindOf "Helicopter")}) exitWith {false};

private _flag = _veh getVariable "MCC_transportPool";
if (!isNil "_flag") exitWith {_flag};

private _transport = (count (fullCrew [_veh, "cargo", true])) >= GAIA_AUTO_AIR_TRANSPORT_SEATS;
_veh setVariable ["MCC_transportPool", _transport, true];
_transport
