/*
	MCC_fnc_squadTerminalIcon  (players)
	Icon path of a NATO map marker from CfgMarkers, e.g. "b_" + "inf" gives the b_inf marker icon.
	A marker that doesn't exist falls back to <prefix>unknown. Paths are cached.
	Params:
		0: STRING - prefix, MCC_ST_FRIENDLY_PREFIX or MCC_ST_ENEMY_PREFIX
		1: STRING - type, MCC_ST_TYPE_*
	Returns: STRING - icon path
*/
#include "squadTerminalDefines.hpp"

params [["_prefix", MCC_ST_FRIENDLY_PREFIX, [""]], ["_type", MCC_ST_TYPE_UNKNOWN, [""]]];

private _cache = localNamespace getVariable MCC_ST_ICON_CACHE;
if (isNil "_cache") then {
	_cache = createHashMap;
	localNamespace setVariable [MCC_ST_ICON_CACHE, _cache];
};

private _key = _prefix + _type;
private _icon = _cache get _key;
if (isNil "_icon") then {
	_icon = getText (configFile >> "CfgMarkers" >> _key >> "icon");
	if (_icon == "") then {_icon = getText (configFile >> "CfgMarkers" >> (_prefix + MCC_ST_TYPE_UNKNOWN) >> "icon")};
	_cache set [_key, _icon];
};
_icon
