/*
	MCC_fnc_medevacHeliClass
	Server: picks the helicopter class for a medevac or an air evac.
	Medevac: the side's setting. While the setting is on its default, a medical helicopter of the side
	(config attendant = 1, from any loaded mod) with enough seats is used first.
	Air evac: the side's setting when it holds a valid class, else the side's helicopter with the most
	cargo seats that fits the passengers (or the one with the most seats when none fits).
	Params:
		0: SIDE   - side
		1: STRING - MEDEVAC_TYPE_MEDEVAC or MEDEVAC_TYPE_AIREVAC
		2: NUMBER - cargo seats needed
	Returns: STRING - helicopter class, "" when the side has none
	Example: private _class = [west, "medevac", 4] call MCC_fnc_medevacHeliClass;
*/
#include "medevacDefines.hpp"

params [["_side", sideUnknown, [west]], ["_type", MEDEVAC_TYPE_MEDEVAC, [""]], ["_seats", 1, [0]]];

private _sideIndex = MEDEVAC_SIDES find _side;
if (_sideIndex < 0) exitWith {""};

private _cfgVeh = configFile >> "CfgVehicles";
private _fnc_valid = {
	params ["_class"];
	_class isEqualType "" && {_class != ""} && {isClass (_cfgVeh >> _class)} && {_class isKindOf "Helicopter"}
};
private _fnc_cargo = {
	params ["_class"];
	getNumber (_cfgVeh >> _class >> "transportSoldier")
};

//Side helicopters from config, built once per side: [cargo seats, class, attendant]
private _cache = missionNamespace getVariable [MEDEVAC_HELI_CACHE_VAR, createHashMap];
missionNamespace setVariable [MEDEVAC_HELI_CACHE_VAR, _cache];
private _sideHelis = _cache getOrDefault [_sideIndex, []];
if (_sideHelis isEqualTo []) then {
	private _sideNum = MEDEVAC_SIDE_NUMBERS select _sideIndex;
	private _cond = format ["getNumber (_x >> 'scope') == 2 && {getNumber (_x >> 'side') == %1} && {getNumber (_x >> 'isUav') != 1} && {getNumber (_x >> 'transportSoldier') > 0} && {(configName _x) isKindOf 'Helicopter'}", _sideNum];
	_sideHelis = (_cond configClasses _cfgVeh) apply {[getNumber (_x >> "transportSoldier"), configName _x, getNumber (_x >> "attendant")]};
	_sideHelis sort true;
	_cache set [_sideIndex, _sideHelis];
};

private _setting = missionNamespace getVariable [
	([MEDEVAC_SET_HELI, MEDEVAC_SET_AIREVAC_HELI] select (_type == MEDEVAC_TYPE_AIREVAC)) + (MEDEVAC_SIDE_SUFFIX select _sideIndex),
	""
];

if (_type == MEDEVAC_TYPE_AIREVAC) exitWith {
	if ([_setting] call _fnc_valid) exitWith {_setting};
	private _fits = _sideHelis select {(_x select 0) >= _seats};
	if (_fits isNotEqualTo []) exitWith {(_fits select (count _fits - 1)) select 1};
	if (_sideHelis isNotEqualTo []) exitWith {(_sideHelis select (count _sideHelis - 1)) select 1};
	""
};

//Medevac
private _default = MEDEVAC_DEF_HELI select _sideIndex;
private _candidates = [];
if ([_setting] call _fnc_valid && {_setting != _default}) then {
	_candidates pushBack _setting;
} else {
	//Smallest medical helicopter of the side that fits
	_candidates append ((_sideHelis select {(_x select 2) == 1 && {(_x select 0) >= _seats}}) apply {_x select 1});
	_candidates pushBack _default;
};
_candidates append (MEDEVAC_FALLBACK_HELI select _sideIndex);

private _index = _candidates findIf {[_x] call _fnc_valid && {([_x] call _fnc_cargo) >= _seats}};
if (_index >= 0) exitWith {_candidates select _index};

private _anyIndex = _candidates findIf {[_x] call _fnc_valid};
if (_anyIndex >= 0) exitWith {_candidates select _anyIndex};
if (_sideHelis isNotEqualTo []) exitWith {(_sideHelis select (count _sideHelis - 1)) select 1};
""
