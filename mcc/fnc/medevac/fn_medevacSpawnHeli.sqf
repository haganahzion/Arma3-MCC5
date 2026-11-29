/*
	MCC_fnc_medevacSpawnHeli
	Server: creates a helicopter flying at the spawn position with only the crew it needs: pilot, copilot,
	door gunners on every turret with weapons (when asked) and medics in the back. Used only when the
	"Spawn Helicopters When None" setting is on. The helicopter and its crew are deleted at the end.
	Params:
		0: HASHMAP - mission
		1: STRING  - helicopter class
		2: ARRAY   - spawn position
		3: ARRAY   - position to face
		4: BOOL    - add door gunners
		5: NUMBER  - medics to put in the back
	Returns: OBJECT - helicopter, objNull on failure
	Example: [_m, "B_Heli_Transport_01_F", _spawn, _lz, true, 2] call MCC_fnc_medevacSpawnHeli;
*/
#include "medevacDefines.hpp"

params [
	["_mission", createHashMap, [createHashMap]],
	["_class", "", [""]],
	["_spawn", [], [[]]],
	["_face", [], [[]]],
	["_gunners", false, [false]],
	["_medicCount", 0, [0]]
];

if (_class == "" || {_spawn isEqualTo []}) exitWith {objNull};

private _heli = createVehicle [_class, [_spawn select 0, _spawn select 1, MEDEVAC_FLY_HEIGHT], [], 0, "FLY"];
if (isNull _heli) exitWith {objNull};
_heli setDir (_spawn getDir _face);
_heli setPosATL [_spawn select 0, _spawn select 1, MEDEVAC_FLY_HEIGHT];
_heli setVelocityModelSpace [0, MEDEVAC_SPEED_EST, 0];
_mission set [MV_OWNED, true];
_mission set [MV_HELI, _heli];

private _grp = createGroup [_mission get MV_SIDE, true];
//GAIA must never adopt this group
_grp setVariable [MEDEVAC_VAR_NO_GAIA, true, true];

[_mission, _heli, _grp, _gunners, _medicCount] call MCC_fnc_medevacCrewHeli;
[_mission, _heli] call MCC_fnc_medevacPrepareHeli;
_heli
