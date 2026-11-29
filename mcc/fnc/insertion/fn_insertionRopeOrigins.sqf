/*==================================================================MCC_fnc_insertionRopeOrigins=====================================================================
	Where the fast ropes hang from a helicopter, in model space. Uses the helicopter's ACE3 rope points when its config
	has them, else a table of vanilla helicopters, else two points beside the cabin.
	Params:
		0: OBJECT - helicopter
	Returns: ARRAY - list of [x, y, z] model offsets (at least one)
	Example: _origins = [_heli] call MCC_fnc_insertionRopeOrigins;
//==================================================================================================================================================================*/
#include "insertionDefines.hpp"

params [["_heli", objNull, [objNull]]];

if (isNull _heli) exitWith {INSERT_ROPE_ORIGIN_DEFAULT};

//ACE rope points can also be memory point names, only offsets are used here
private _ace = (getArray (configOf _heli >> INSERT_ACE_CFG_ORIGINS)) select {_x isEqualType [] && {count _x == 3}};
if (_ace isNotEqualTo []) exitWith {_ace};

private _table = INSERT_ROPE_TABLE;
private _known = _table findIf {_heli isKindOf (_x select 0)};
if (_known >= 0) exitWith {(_table select _known) select 1};

INSERT_ROPE_ORIGIN_DEFAULT
