/*
	MCC_fnc_resupplyTruckClass
	Server: the supply truck class of a side. Uses the class from the side's CBA setting when it exists in
	config as a land vehicle, else the vanilla default and fallbacks of the side, else any vanilla truck of the
	side (ammo trucks first). The result is cached per class asked for.
	Params:
		0: SIDE - side
	Returns: STRING - vehicle class, "" when none was found
	Example: private _class = [west] call MCC_fnc_resupplyTruckClass;
*/
#include "resupplyDefines.hpp"

params [["_side", sideUnknown, [west]]];

private _sideIndex = RESUPPLY_SIDES find _side;
if (_sideIndex < 0) exitWith {""};

private _wanted = missionNamespace getVariable [RESUPPLY_SET_TRUCK + (RESUPPLY_SIDE_SUFFIX select _sideIndex), RESUPPLY_DEF_TRUCK select _sideIndex];
if !(_wanted isEqualType "") then {_wanted = RESUPPLY_DEF_TRUCK select _sideIndex};
_wanted = trim _wanted;

private _cache = missionNamespace getVariable [RESUPPLY_CLASS_CACHE_VAR, createHashMap];
missionNamespace setVariable [RESUPPLY_CLASS_CACHE_VAR, _cache];
private _cacheKey = format ["%1|%2", _side, _wanted];
if (_cacheKey in _cache) exitWith {_cache get _cacheKey};

private _cfgVehicles = configFile >> "CfgVehicles";
private _fnc_usable = {
	params ["_class"];
	_class != ""
	&& {isClass (_cfgVehicles >> _class)}
	&& {getNumber (_cfgVehicles >> _class >> "scope") >= 1}
	&& {_class isKindOf RESUPPLY_LAND_KIND}
	&& {getNumber (_cfgVehicles >> _class >> "hasDriver") > 0}
};

private _result = "";
{
	if ([_x] call _fnc_usable) exitWith {_result = _x};
} forEach ([_wanted, RESUPPLY_DEF_TRUCK select _sideIndex] + (RESUPPLY_FALLBACK_TRUCK select _sideIndex));

//Any vanilla truck of the side, ammo trucks first
if (_result == "") then {
	private _sideNumber = RESUPPLY_SIDE_NUMBERS select _sideIndex;
	private _found = ("getNumber (_x >> 'scope') == 2" configClasses _cfgVehicles) select {
		getNumber (_x >> "side") == _sideNumber
		&& {(configName _x) isKindOf RESUPPLY_TRUCK_KIND}
		&& {((configSourceAddonList _x) findIf {((toLower _x) find RESUPPLY_VANILLA_PREFIX) == 0}) >= 0}
	};
	private _ammo = _found select {getNumber (_x >> "transportAmmo") > 0};
	private _pick = [_found, _ammo] select (_ammo isNotEqualTo []);
	if (_pick isNotEqualTo []) then {_result = configName (_pick select 0)};
};

if (_result != _wanted) then {
	diag_log format ["MCC resupply: truck class '%1' for %2 not usable, using '%3'", _wanted, _side, _result];
};
_cache set [_cacheKey, _result];
_result
