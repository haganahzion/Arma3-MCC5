/*
	MCC_fnc_medevacSpawnHeli
	Server: creates the helicopter flying at the spawn position with only the crew it needs: pilot,
	copilot (when the helicopter has a copilot seat), door gunners on every turret with weapons and medics
	in the back (medevac). Fills the mission's heli, group, crew and medics.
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

//Remember the real size of this class for later landing zones (MCC_fnc_medevacClearance)
private _sizeCache = missionNamespace getVariable [MEDEVAC_SIZE_CACHE_VAR, createHashMap];
missionNamespace setVariable [MEDEVAC_SIZE_CACHE_VAR, _sizeCache];
(boundingBoxReal _heli) params ["_bb1", "_bb2"];
_sizeCache set [_class, ((abs ((_bb2 select 0) - (_bb1 select 0))) max (abs ((_bb2 select 1) - (_bb1 select 1)))) / 2];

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
private _gunnerUnits = [];
private _crewTurrets = [];

{
	private _turretCfg = [_heli, _x] call BIS_fnc_turretConfig;
	if (getNumber (_turretCfg >> "isCopilot") == 1) then {
		private _copilot = [_pilotClass] call _fnc_unit;
		_copilot moveInTurret [_heli, _x];
		_crewTurrets pushBack _x;
	} else {
		private _weapons = (getArray (_turretCfg >> "weapons")) select {!(_x in MEDEVAC_IGNORE_WEAPONS)};
		if (_gunners && {_weapons isNotEqualTo []}) then {
			private _gunner = [_pilotClass] call _fnc_unit;
			_gunner moveInTurret [_heli, _x];
			_gunnerUnits pushBack _gunner;
			_crewTurrets pushBack _x;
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
_mission set [MV_GUNNERS, _gunnerUnits];
//Cargo open for players, crew seats closed (a player pilot would take the helicopter over)
_heli lock 0;
_heli lockDriver true;
{_heli lockTurret [_x, true]} forEach _crewTurrets;

//Enemies who get in anyway are put out again
_heli setVariable [MEDEVAC_VAR_HELI_SIDE, _side];
_heli addEventHandler ["GetIn", {
	params ["_veh", "", "_unit"];
	if (((_veh getVariable [MEDEVAC_VAR_HELI_SIDE, sideUnknown]) getFriend (side group _unit)) < MEDEVAC_ENEMY_FRIENDSHIP) then {moveOut _unit};
}];
_heli flyInHeight MEDEVAC_FLY_HEIGHT;

_mission set [MV_CREW, _crew];
_mission set [MV_MEDICS, _medics];
_mission set [MV_LZS, []];

//While it exists: never locked for players, and no damage close to and low over a landing zone
//while moving (approach, touchdown, take-off), so a rotor touching a tree or roof does not wreck it
[_heli, _mission] spawn {
	params ["_heli", "_mission"];
	private _protected = false;
	//Only while the server owns it: lock, land and damage commands need the helicopter local
	while {!isNull _heli && {alive _heli} && {local _heli}} do {
		if ((locked _heli) != 0) then {_heli lock 0};
		private _heliPos = getPosATL _heli;
		private _near = ((_heliPos select 2) < MEDEVAC_PROTECT_HEIGHT)
			&& {!(isTouchingGround _heli && {(speed _heli) < 1})}
			&& {((_mission getOrDefault [MV_LZS, []]) findIf {(_x distance2D _heliPos) < MEDEVAC_PROTECT_DIST}) >= 0};
		if (_near isNotEqualTo _protected) then {
			_protected = _near;
			_heli allowDamage !_protected;
		};
		sleep MEDEVAC_PROTECT_POLL;
	};
	if (!isNull _heli && {local _heli}) then {_heli allowDamage true};
};
_heli
