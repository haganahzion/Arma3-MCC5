/*
	MCC_fnc_resupplyWeaponMags
	Magazines a weapon takes (its magazines and magazine wells), lower case, cached per weapon.
	Params:
		0: STRING - weapon class
	Returns: ARRAY of STRING - lower case magazine classes, [] for no weapon
	Example: private _mags = [primaryWeapon _unit] call MCC_fnc_resupplyWeaponMags;
*/
#include "resupplyDefines.hpp"

params [["_weapon", "", [""]]];

if (_weapon == "") exitWith {[]};

private _cache = missionNamespace getVariable [RESUPPLY_MAG_CACHE_VAR, createHashMap];
missionNamespace setVariable [RESUPPLY_MAG_CACHE_VAR, _cache];
private _key = toLower _weapon;
if (_key in _cache) exitWith {_cache get _key};

private _mags = ([_weapon] call BIS_fnc_compatibleMagazines) apply {toLower _x};
_cache set [_key, _mags];
_mags
