/* ----------------------------------------------------------------------------
Function: GAIA_fnc_airForceTo

Description:
	Sends the side's best available GAIA aircraft to a position for a while
	(server). Best: the closest one in range (Helicopter Range, planes
	GAIA_AIR_PLANE_RANGE_FACTOR times as far) that can fly support
	(GAIA_fnc_airCanSupport); one already sent somewhere else only when no other
	is free. The aircraft gets GAIA_AIR_FORCED_VAR and GAIA_fnc_airSupport flies
	it there from the next GAIA cycle. Never creates an aircraft.

Parameters:
	0: SIDE
	1: ARRAY  - position
	2: NUMBER - (optional) seconds, default GAIA_AIR_FORCED_TIME

Returns:
	GROUP - the aircraft group, grpNull when none is available

Example:
	private _air = [east, _caPos] call GAIA_fnc_airForceTo;
---------------------------------------------------------------------------- */
#include "..\gaiaDefines.hpp"

params [["_side", sideUnknown, [west]], ["_pos", [], [[]]], ["_time", GAIA_AIR_FORCED_TIME, [0]]];

if (!isServer || {count _pos < 2}) exitWith {grpNull};
if !(missionNamespace getVariable ["MCC_GAIA_AIR_SUPPORT", true]) exitWith {grpNull};

private _heliRange = missionNamespace getVariable ["MCC_GAIA_AIR_RANGE", 4000];
private _best = grpNull;
private _bestScore = 1e12;
{
	private _veh = vehicle leader _x;
	if ([_x] call GAIA_fnc_airCanSupport) then {
		private _range = [_heliRange * GAIA_AIR_PLANE_RANGE_FACTOR, _heliRange] select (_veh isKindOf "Helicopter");
		private _dist = _veh distance2D _pos;
		private _forced = _x getVariable [GAIA_AIR_FORCED_VAR, []];
		private _busy = _forced isNotEqualTo [] && {time < (_forced param [1, 0])};
		private _score = _dist + ([0, 1e9] select _busy);
		if (_dist < _range && {_score < _bestScore}) then {_best = _x; _bestScore = _score};
	};
} forEach ([_side] call GAIA_fnc_getGroups);

if (!isNull _best) then {
	_best setVariable [GAIA_AIR_FORCED_VAR, [[_pos select 0, _pos select 1, 0], time + _time], false];
};
_best
