/*
	MCC_fnc_medevacArrive
	Server: drop-off at the destination. Everyone the helicopter brought is healed, gets the loadout they had
	at pickup with full magazines (both on their own machine), and gets out. Medevaced AI then guard the
	drop-off point (GUARD waypoint) in their own group, which GAIA does not adopt. Call from scheduled code.
	Params:
		0: HASHMAP - mission
	Returns: ARRAY of OBJECT - the units that were let out
	Example: private _out = [_m] call MCC_fnc_medevacArrive;
*/
#include "medevacDefines.hpp"

params [["_mission", createHashMap, [createHashMap]]];

private _heli = _mission getOrDefault [MV_HELI, objNull];
if (isNull _heli) exitWith {[]};
private _crew = _mission getOrDefault [MV_CREW, []];
private _aboard = (crew _heli) select {alive _x && {!(_x in _crew)}};

{
	[_x] remoteExec ["MCC_fnc_medevacHealLocal", _x];
	[_x, _x getVariable [MEDEVAC_VAR_LOADOUT, []]] remoteExec ["MCC_fnc_medevacRearmLocal", _x];
	[_x, _heli, MEDEVAC_SEAT_OUT] remoteExec ["MCC_fnc_medevacSeatLocal", _x];
	_x setVariable [MEDEVAC_VAR_LOADOUT, nil];
} forEach _aboard;
sleep MEDEVAC_DROP_WAIT;
{if (alive _x && {vehicle _x == _heli}) then {[_x, _heli, MEDEVAC_SEAT_OUT] remoteExec ["MCC_fnc_medevacSeatLocal", _x]}} forEach _aboard;
sleep MEDEVAC_DROP_WAIT;

//Medevac: AI patients (already in their own group, off auto GAIA) guard the drop-off point
if ((_mission get MV_TYPE) == MEDEVAC_TYPE_MEDEVAC) then {
	private _dropPos = getPosATL _heli;
	private _groups = (_aboard select {alive _x && {!isPlayer _x}}) apply {group _x};
	{
		private _grp = _x;
		_grp setVariable [MEDEVAC_VAR_NO_GAIA, true, true];
		if (local _grp && {(units _grp) findIf {isPlayer _x} < 0}) then {
			for "_i" from (count (waypoints _grp)) - 1 to 0 step -1 do {deleteWaypoint [_grp, _i]};
			private _wp = _grp addWaypoint [_dropPos, MEDEVAC_GUARD_RADIUS];
			_wp setWaypointType "GUARD";
			_grp setBehaviour "AWARE";
		};
	} forEach (_groups arrayIntersect _groups);
};

_aboard
