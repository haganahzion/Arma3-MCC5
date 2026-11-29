/*
	MCC_fnc_resupplyInit
	Server: sets up the resupply state once and starts the GAIA leader request loop.
	Called by the "Resupply Trucks" CBA setting and by MCC_fnc_resupplyRequest. Does nothing on clients.
	Params: none
	Returns: nothing
	Example: [] call MCC_fnc_resupplyInit;
*/
#include "resupplyDefines.hpp"

if (!isServer) exitWith {};

if (isNil {missionNamespace getVariable RESUPPLY_ACTIVE_VAR}) then {missionNamespace setVariable [RESUPPLY_ACTIVE_VAR, []]};
if (isNil {missionNamespace getVariable RESUPPLY_COOLDOWN_VAR}) then {missionNamespace setVariable [RESUPPLY_COOLDOWN_VAR, createHashMap]};
if (isNil {missionNamespace getVariable RESUPPLY_SIDE_NEXT_VAR}) then {missionNamespace setVariable [RESUPPLY_SIDE_NEXT_VAR, createHashMap]};
if (isNil {missionNamespace getVariable RESUPPLY_LOOP_VAR}) then {
	missionNamespace setVariable [RESUPPLY_LOOP_VAR, true];
	[] spawn MCC_fnc_resupplyGaiaLoop;
};
