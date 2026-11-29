/*
	MCC_fnc_resupplyFindSpot
	A clear spot for a vehicle near a center: on the road nearest to the center when one is in the radius
	and has room, else any clear spot in the radius, else the center. Water is avoided.
	Params:
		0: ARRAY  - center
		1: NUMBER - search radius (m)
		2: STRING - vehicle class (sets the room needed)
		3: NUMBER - room searched around a road piece (m)
	Returns: ARRAY - position [x, y, 0]
	Example: private _spot = [_pos, 50, "B_Truck_01_ammo_F", 10] call MCC_fnc_resupplyFindSpot;
*/
#include "resupplyDefines.hpp"

params [["_center", [], [[]]], ["_radius", RESUPPLY_DEST_RADIUS, [0]], ["_class", "", [""]], ["_roadClear", RESUPPLY_DEST_ROAD_CLEAR, [0]]];

if (count _center < 2) exitWith {[0, 0, 0]};
_center = [_center select 0, _center select 1, 0];

private _fnc_dry = {params ["_p"]; _p isNotEqualTo [] && {!surfaceIsWater _p}};

//Roads, nearest to the center first
private _roads = (_center nearRoads _radius) select {isOnRoad (getPosATL _x)};
private _sorted = [_roads, [], {_x distance2D _center}, "ASCEND"] call BIS_fnc_sortBy;
private _spot = [];
{
	private _p = (getPosATL _x) findEmptyPosition [0, _roadClear, _class];
	if ([_p] call _fnc_dry) exitWith {_spot = _p};
} forEach _sorted;

if (_spot isEqualTo []) then {
	private _p = _center findEmptyPosition [0, _radius, _class];
	if ([_p] call _fnc_dry) then {_spot = _p};
};
if (_spot isEqualTo []) then {_spot = _center};
[_spot select 0, _spot select 1, 0]
