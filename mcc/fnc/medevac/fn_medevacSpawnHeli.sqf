/*
	MCC_fnc_medevacSpawnHeli
	Server: creates the helicopter flying at the spawn position with only the crew it needs: pilot,
	copilot (when the helicopter has a copilot seat), door gunners (air evac, only turrets with weapons,
	at most 2) and medics in the back (medevac). Fills the mission's heli, group, crew and medics.
	Params:
		0: HASHMAP - mission
		1: STRING  - helicopter class
		2: ARRAY   - spawn position
		3: ARRAY   - position to face
		4: BOOL    - add door gunners
		5: NUMBER  - medics to put in the back
	Returns: OBJECT - helicopter, objNull on failure
	Example: [_m, "B_Heli_Transport_01_F", _spawn, _lz, false, 2] call MCC_fnc_medevacSpawnHeli;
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

private _side = _mission get MV_SIDE;
private _sideIndex = (MEDEVAC_SIDES find _side) max 0;

private _heli = createVehicle [_class, [_spawn select 0, _spawn select 1, MEDEVAC_FLY_HEIGHT], [], 0, "FLY"];
if (isNull _heli) exitWith {objNull};
_heli setDir (_spawn getDir _face);
_heli setPosATL [_spawn select 0, _spawn select 1, MEDEVAC_FLY_HEIGHT];
_heli setVelocityModelSpace [0, MEDEVAC_SPEED_EST, 0];
_heli setVariable [MEDEVAC_VAR_CREW, true, true];
_mission set [MV_HELI, _heli];

private _grp = createGroup [_side, true];
//GAIA must never adopt this group
_grp setVariable [MEDEVAC_VAR_NO_GAIA, true, true];
_mission set [MV_GROUP, _grp];
private _crew = [];
private _fnc_unit = {
	params ["_unitClass"];
	private _unit = _grp createUnit [_unitClass, _spawn, [], 0, "NONE"];
	_unit setVariable [MEDEVAC_VAR_CREW, true, true];
	_crew pushBack _unit;
	_unit
};

//Pilots: the helicopter's own crew class when it is a soldier
private _pilotClass = getText (configOf _heli >> "crew");
if !(_pilotClass isKindOf "CAManBase") then {_pilotClass = MEDEVAC_DEF_PILOT select _sideIndex};

private _pilot = [_pilotClass] call _fnc_unit;
_pilot moveInDriver _heli;

private _gunnerCount = 0;
{
	private _turretCfg = [_heli, _x] call BIS_fnc_turretConfig;
	if (getNumber (_turretCfg >> "isCopilot") == 1) then {
		private _copilot = [_pilotClass] call _fnc_unit;
		_copilot moveInTurret [_heli, _x];
	} else {
		private _weapons = (getArray (_turretCfg >> "weapons")) select {!(_x in MEDEVAC_IGNORE_WEAPONS)};
		if (_gunners && {_weapons isNotEqualTo []} && {_gunnerCount < AIREVAC_MAX_GUNNERS}) then {
			private _gunner = [_pilotClass] call _fnc_unit;
			_gunner moveInTurret [_heli, _x];
			_gunnerCount = _gunnerCount + 1;
		};
	};
} forEach (allTurrets [_heli, false]);

//Medics of the helicopter's faction, else the side's default medic
private _medics = [];
if (_medicCount > 0) then {
	private _faction = getText (configOf _heli >> "faction");
	private _medicCache = missionNamespace getVariable [MEDEVAC_MEDIC_CACHE_VAR, createHashMap];
	missionNamespace setVariable [MEDEVAC_MEDIC_CACHE_VAR, _medicCache];
	private _medicClass = _medicCache getOrDefault [_faction, ""];
	if (_medicClass == "") then {
		private _cond = format ["getNumber (_x >> 'scope') == 2 && {getText (_x >> 'faction') == '%1'} && {getNumber (_x >> 'attendant') == 1} && {(configName _x) isKindOf 'CAManBase'}", _faction];
		private _found = (_cond configClasses (configFile >> "CfgVehicles")) apply {configName _x};
		_medicClass = if (_found isEqualTo []) then {MEDEVAC_DEF_MEDIC select _sideIndex} else {_found select 0};
		_medicCache set [_faction, _medicClass];
	};
	for "_i" from 1 to _medicCount do {
		private _medic = [_medicClass] call _fnc_unit;
		_medic assignAsCargo _heli;
		_medic moveInCargo _heli;
		if (vehicle _medic == _heli) then {
			_medics pushBack _medic;
		} else {
			_crew deleteAt (_crew find _medic);
			deleteVehicle _medic;
		};
	};
};

_grp selectLeader _pilot;
_grp setBehaviour "CARELESS";
_grp setCombatMode "BLUE";
_grp allowFleeing 0;
_heli lockDriver true;
_heli flyInHeight MEDEVAC_FLY_HEIGHT;

_mission set [MV_CREW, _crew];
_mission set [MV_MEDICS, _medics];
_heli
