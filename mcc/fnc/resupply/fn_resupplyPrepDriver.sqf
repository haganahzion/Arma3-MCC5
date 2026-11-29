/*
	MCC_fnc_resupplyPrepDriver
	Server: sets up the supply truck's job group: never adopted by GAIA, careless, normal speed, holds fire,
	does not flee, and the driver ignores enemies. Players may ride along but not take the wheel.
	Params:
		0: GROUP  - job group
		1: OBJECT - driver
		2: OBJECT - truck
	Returns: nothing
	Example: [_grp, _driver, _truck] call MCC_fnc_resupplyPrepDriver;
*/
#include "resupplyDefines.hpp"

params [["_grp", grpNull, [grpNull]], ["_driver", objNull, [objNull]], ["_truck", objNull, [objNull]]];

if (isNull _grp || {isNull _driver}) exitWith {};

_grp setVariable [RESUPPLY_VAR_NO_GAIA, true, true];
_grp selectLeader _driver;
_grp setBehaviour RESUPPLY_BEHAVIOUR;
_grp setSpeedMode RESUPPLY_SPEED;
_grp setCombatMode RESUPPLY_COMBAT_MODE;
_grp allowFleeing 0;
{_driver disableAI _x} forEach RESUPPLY_DRIVER_AI_OFF;
_driver allowFleeing 0;
if (!isNull _truck) then {_truck lockDriver true};
