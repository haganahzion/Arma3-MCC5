/*
	MCC_fnc_moduleFriendlyBase
	Eden module "MCC 5 BLUFOR / OPFOR / Independent Base" (MCC_Module_friendlyBase): registers a friendly base for medevac and
	air evac destinations. Server only (isGlobal = 0). The radius is the Radius attribute; while that is left
	on its default, the module's area drawn in Eden is used instead.
	Params (module framework):
		0: OBJECT - the module logic
		1: ARRAY  - synced units (unused)
		2: BOOL   - activated
	Returns: nothing
*/
#include "medevacDefines.hpp"

params [
	["_logic", objNull, [objNull]],
	["_units", [], [[]]],
	["_activated", true, [true]]
];

if (!isServer || {isNull _logic} || {!_activated}) exitWith {};

//The per-side modules (MCC 5 BLUFOR / OPFOR / Independent Base) fix the side in their config (MCC_baseSide);
//the old Friendly Base module has a Side drop-down. Order in both: BLUFOR, OPFOR, Independent.
private _sideCfg = configOf _logic >> "MCC_baseSide";
private _sideIndex = if (isNumber _sideCfg) then {getNumber _sideCfg} else {_logic getVariable ["baseSide", 0]};
if !(_sideIndex isEqualType 0) then {_sideIndex = 0};
private _side = MEDEVAC_SIDES param [_sideIndex, west];

private _radius = _logic getVariable ["baseRadius", MEDEVAC_BASE_DEFAULT_RADIUS];
if !(_radius isEqualType 0) then {_radius = MEDEVAC_BASE_DEFAULT_RADIUS};
if (_radius == MEDEVAC_BASE_DEFAULT_RADIUS) then {
	private _area = _logic getVariable ["objectArea", []];
	if (_area isEqualType [] && {count _area >= 2} && {(_area select 0) isEqualType 0} && {(_area select 1) isEqualType 0}) then {
		_radius = (_area select 0) max (_area select 1);
	};
};

[getPosATL _logic, _radius, _side] call MCC_fnc_medevacAddBase;
