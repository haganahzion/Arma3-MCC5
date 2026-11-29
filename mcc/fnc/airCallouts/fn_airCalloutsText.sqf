/*
	MCC_fnc_airCalloutsText
	Label for a callout, e.g. "ARMOR  1.4 km".
	Params:
		0: STRING - CA class
		1: NUMBER - distance in meters
	Returns: STRING
*/
#include "airCalloutsDefines.hpp"

params [["_class", "", [""]], ["_dist", 0, [0]]];
private _labels = localNamespace getVariable "MCC_airCalloutLabels";
if (isNil "_labels") then {_labels = createHashMapFromArray MCC_CALLOUT_LABELS; localNamespace setVariable ["MCC_airCalloutLabels", _labels]};
private _label = _labels getOrDefault [_class, "ENEMY"];
private _range = if (_dist >= 1000) then {format ["%1 km", (_dist / 1000) toFixed 1]} else {format ["%1 m", round _dist]};
format ["%1  %2", _label, _range]
