/*
	MCC_fnc_medevacAddBase
	Server: registers a friendly base where medevac and air evac helicopters take their passengers
	(nearest base of the side wins). Used by the MCC 5 BLUFOR / OPFOR / Independent Base modules; can be called from scripts.
	Params:
		0: ARRAY  - base position
		1: NUMBER - radius (m), the landing zone is searched inside it
		2: SIDE   - side the base belongs to
	Returns: BOOL - registered
	Example: [getMarkerPos "base", 150, west] call MCC_fnc_medevacAddBase;
*/
#include "medevacDefines.hpp"

params [["_pos", [], [[], objNull]], ["_radius", MEDEVAC_BASE_DEFAULT_RADIUS, [0]], ["_side", sideUnknown, [west]]];

if (!isServer) exitWith {false};
if (_pos isEqualType objNull) then {_pos = getPosATL _pos};
if (count _pos < 2 || {!(_side in MEDEVAC_SIDES)}) exitWith {false};

private _bases = missionNamespace getVariable [MEDEVAC_BASES_VAR, []];
_bases pushBack [[_pos select 0, _pos select 1, 0], _radius max MEDEVAC_LZ_STEP, _side];
missionNamespace setVariable [MEDEVAC_BASES_VAR, _bases];
//Vehicles that stop at a base get refueled, rearmed and repaired there
if (isNil {missionNamespace getVariable MEDEVAC_BASE_SERVICE_LOOP_VAR}) then {
	missionNamespace setVariable [MEDEVAC_BASE_SERVICE_LOOP_VAR, true];
	[] spawn MCC_fnc_baseServiceLoop;
};
true
