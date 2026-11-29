/*
	MCC_fnc_medevacEnemyNear
	True when a living enemy unit or crewed vehicle of the given side is near a position.
	Params:
		0: ARRAY  - position
		1: SIDE   - friendly side
		2: NUMBER - radius (m)
	Returns: BOOL
	Example: [_pos, west, 300] call MCC_fnc_medevacEnemyNear;
*/
#include "medevacDefines.hpp"

params [["_pos", [], [[], objNull]], ["_side", sideUnknown, [west]], ["_radius", MEDEVAC_ENEMY_CLOSE, [0]]];

if (_pos isEqualTo []) exitWith {false};

((_pos nearEntities [MEDEVAC_ENEMY_TYPES, _radius]) findIf {
	alive _x && {(_side getFriend (side _x)) < MEDEVAC_ENEMY_FRIENDSHIP}
}) >= 0
