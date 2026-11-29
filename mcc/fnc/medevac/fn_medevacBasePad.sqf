/*
	MCC_fnc_medevacBasePad
	A free helipad inside a base: the landing spot medevac and air evac use first at a base. A pad is free when no
	other aircraft or vehicle stands on it and no other medevac / air evac helicopter is heading for it. The closest
	free pad to the base centre wins.
	Params:
		0: ARRAY  - base position
		1: NUMBER - base radius (m)
		2: OBJECT - the helicopter that will land (ignored when checking the pad is free)
	Returns: ARRAY - pad position (ATL, height 0), or [] when the base has no free pad
	Example:
		private _pad = [_basePos, _baseRadius, _heli] call MCC_fnc_medevacBasePad;
*/
#include "medevacDefines.hpp"

params [["_basePos", [], [[]]], ["_radius", MEDEVAC_BASE_DEFAULT_RADIUS, [0]], ["_heli", objNull, [objNull]]];

if (count _basePos < 2) exitWith {[]};

private _pads = nearestObjects [[_basePos select 0, _basePos select 1, 0], MEDEVAC_HELIPAD_TYPES, _radius max MEDEVAC_LZ_STEP, true];
private _index = _pads findIf {
	private _pad = _x;
	private _taken = _pad getVariable ["MCC_medevacPadTaken", objNull];
	!(_pad getVariable [MEDEVAC_VAR_PAD, false])
	&& {!surfaceIsWater (getPosATL _pad)}
	&& {isNull _taken || {_taken isEqualTo _heli} || {!alive _taken} || {(_taken distance2D _pad) > MEDEVAC_PAD_HOLD_DIST}}
	&& {((_pad nearEntities [["Air", "LandVehicle", "Ship"], MEDEVAC_PAD_FREE_RADIUS]) select {_x != _heli && {alive _x}}) isEqualTo []}
};
if (_index < 0) exitWith {[]};

private _pad = _pads select _index;
// Reserved for this helicopter until it is gone from the pad again
if (!isNull _heli) then {_pad setVariable ["MCC_medevacPadTaken", _heli]};
private _p = getPosATL _pad;
[_p select 0, _p select 1, 0]
