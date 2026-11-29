/*
	MCC_fnc_medevacCrewHeli
	Server: fills the empty crew seats of a mission helicopter with new units in the given group: pilot,
	copilot, door gunners on every turret with weapons (when asked) and medics in the back. Seats that
	already have crew are left as they are. Then sets the crew up for the job: gunners fire on sight,
	pilots and medics ignore enemies. Fills the mission's group, crew, added units, medics and gunners.
	Params:
		0: HASHMAP - mission
		1: OBJECT  - helicopter
		2: GROUP   - crew group
		3: BOOL    - fill door gunner seats
		4: NUMBER  - medics to put in the back
	Returns: nothing
	Example: [_m, _heli, _grp, true, 2] call MCC_fnc_medevacCrewHeli;
*/
#include "medevacDefines.hpp"

params [
	["_mission", createHashMap, [createHashMap]],
	["_heli", objNull, [objNull]],
	["_grp", grpNull, [grpNull]],
	["_gunners", false, [false]],
	["_medicCount", 0, [0]]
];

if (isNull _heli || {isNull _grp}) exitWith {};

private _side = _mission get MV_SIDE;
private _sideIndex = (MEDEVAC_SIDES find _side) max 0;
private _spawnPos = getPosATL _heli;
private _added = _mission getOrDefault [MV_ADDED, []];
_mission set [MV_ADDED, _added];

private _fnc_unit = {
	params ["_unitClass"];
	private _unit = _grp createUnit [_unitClass, _spawnPos, [], 0, "NONE"];
	_unit setVariable [MEDEVAC_VAR_CREW, true, true];
	_added pushBack _unit;
	_unit
};

//Pilots: the helicopter's own crew class when it is a soldier
private _pilotClass = getText (configOf _heli >> "crew");
if !(_pilotClass isKindOf "CAManBase") then {_pilotClass = MEDEVAC_DEF_PILOT select _sideIndex};

if (isNull (driver _heli) || {!alive (driver _heli)}) then {
	if (!isNull (driver _heli)) then {moveOut (driver _heli)};
	private _pilot = [_pilotClass] call _fnc_unit;
	_pilot moveInDriver _heli;
};

private _gunnerUnits = [];
private _crewTurrets = [];
{
	private _path = _x;
	private _turretCfg = [_heli, _path] call BIS_fnc_turretConfig;
	private _isCopilot = getNumber (_turretCfg >> "isCopilot") == 1;
	private _weapons = (getArray (_turretCfg >> "weapons")) select {!(_x in MEDEVAC_IGNORE_WEAPONS)};
	private _isGunner = !_isCopilot && {_weapons isNotEqualTo []};
	if (_isCopilot || {_gunners && {_isGunner}}) then {
		private _current = _heli turretUnit _path;
		if (isNull _current || {!alive _current}) then {
			private _unit = [_pilotClass] call _fnc_unit;
			_unit moveInTurret [_heli, _path];
			_current = _unit;
		};
		if (_isGunner) then {_gunnerUnits pushBack _current};
		_crewTurrets pushBack _path;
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
			_added deleteAt (_added find _medic);
			deleteVehicle _medic;
		};
	};
};

//Crew: everyone in a crew seat plus the medics
private _crew = (((fullCrew [_heli, "", false]) select {(_x select 1) != "cargo"}) apply {_x select 0}) + _medics;
_crew = _crew select {alive _x};
{_x setVariable [MEDEVAC_VAR_CREW, true, true]} forEach _crew;

if (!isNull (driver _heli)) then {_grp selectLeader (driver _heli)};
//Gunners open fire on enemies on sight; pilots and medics ignore enemies and keep doing their job
_grp setBehaviour MEDEVAC_CREW_BEHAVIOUR;
_grp setCombatMode MEDEVAC_CREW_COMBAT_MODE;
_grp allowFleeing 0;
{
	private _unit = _x;
	if (_unit in _gunnerUnits) then {
		{_unit enableAI _x} forEach MEDEVAC_GUNNER_AI;
	} else {
		{_unit disableAI _x} forEach MEDEVAC_NON_GUNNER_AI_OFF;
	};
	_unit allowFleeing 0;
} forEach _crew;

_mission set [MV_GROUP, _grp];
_mission set [MV_CREW, _crew];
_mission set [MV_MEDICS, _medics];
_mission set [MV_GUNNERS, _gunnerUnits];
_mission set [MV_CREW_TURRETS, _crewTurrets];
