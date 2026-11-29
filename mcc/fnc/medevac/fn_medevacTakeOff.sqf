/*
	MCC_fnc_medevacTakeOff
	Server: the mission's helicopter lifts off and heads for a position.
	Params:
		0: HASHMAP - mission
		1: ARRAY   - position to fly to
	Returns: nothing
	Example: [_m, _destPos] call MCC_fnc_medevacTakeOff;
*/
#include "medevacDefines.hpp"

params [["_mission", createHashMap, [createHashMap]], ["_pos", [], [[]]]];

private _heli = _mission getOrDefault [MV_HELI, objNull];
if (!MEDEVAC_HELI_OK(_heli) || {_pos isEqualTo []}) exitWith {};

// Nobody outside holds the take-off: an AI pilot waits for every unit of his group that has a seat in the
// helicopter, a dead medic too. Crew left outside, dead or alive, gives up the seat and leaves the group
// (MCC_fnc_medevacCleanup still deletes them, they stay in MV_CREW).
private _grp = _mission getOrDefault [MV_GROUP, grpNull];
if (!isNull _grp) then {
	private _out = (units _grp) select {vehicle _x != _heli && {!isPlayer _x}};
	if (_out isNotEqualTo []) then {
		{unassignVehicle _x} forEach _out;
		_out joinSilent grpNull;
		if (!isNull (driver _heli) && {alive driver _heli}) then {_grp selectLeader (driver _heli)};
	};
};

_heli land "NONE";
_heli engineOn true;
_heli flyInHeight MEDEVAC_FLY_HEIGHT;
(_mission get MV_GROUP) move _pos;
