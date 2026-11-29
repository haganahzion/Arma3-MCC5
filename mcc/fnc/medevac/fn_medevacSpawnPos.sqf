/*
	MCC_fnc_medevacSpawnPos
	Server: where the helicopter appears, about 2.5 km from the landing zone on the side of the destination
	(behind friendly lines), away from players and enemies.
	Params:
		0: ARRAY - landing zone
		1: ARRAY - destination
		2: SIDE  - side
	Returns: ARRAY - spawn position [x, y, 0]
	Example: private _spawn = [_lz, _destPos, west] call MCC_fnc_medevacSpawnPos;
*/
#include "medevacDefines.hpp"

params [["_lz", [], [[]]], ["_dest", [], [[]]], ["_side", sideUnknown, [west]]];

private _dir = if ((_lz distance2D _dest) > 1) then {_lz getDir _dest} else {random 360};
private _players = allPlayers select {alive _x};

private _result = [];
{
	private _pos = _lz getPos [MEDEVAC_SPAWN_DIST, _dir + _x];
	if (
		(_players findIf {(_x distance2D _pos) < MEDEVAC_SPAWN_MIN_PLAYER}) < 0
		&& {!([_pos, _side, MEDEVAC_DEST_ENEMY_RADIUS] call MCC_fnc_medevacEnemyNear)}
	) exitWith {_result = _pos};
} forEach [0, 25, -25, 50, -50, 75, -75, 110, -110, 180];

if (_result isEqualTo []) then {_result = _lz getPos [MEDEVAC_SPAWN_DIST, _dir]};
[_result select 0, _result select 1, 0]
