/*
	MCC_fnc_medevacLeaveGroup
	Server: units leave their group so nobody (their leader, a GAIA commander) keeps waiting for them.
	All AI given go together into one new group of their side; every player who is not his group's leader
	gets a group of his own (a player leader is never taken out of his group).
	Used for medevac patients when loaded and for squad members who missed an air evac.
	Params:
		0: OBJECT or ARRAY of OBJECT - units
		1: BOOL - (optional) the new AI group stays off auto GAIA (default true)
	Returns: ARRAY of GROUP - the new groups
	Example: [[_patient]] call MCC_fnc_medevacLeaveGroup;
*/
#include "medevacDefines.hpp"

params [["_units", [], [[], objNull]], ["_noGaia", true, [true]]];

if (!isServer) exitWith {[]};
if (_units isEqualType objNull) then {_units = [_units]};
_units = (_units arrayIntersect _units) select {!isNull _x && {alive _x}};

private _newGroups = [];
private _fnc_newGroup = {
	params ["_members", "_side"];
	private _grp = createGroup [_side, true];
	if (isNull _grp) exitWith {};
	_grp setVariable [MEDEVAC_VAR_NO_GAIA, _noGaia, true];
	_members joinSilent _grp;
	_newGroups pushBack _grp;
};

//Players: each on his own, unless he already is; a player who leads his group stays (he keeps his AI)
{
	if (count (units group _x) > 1 && {leader group _x != _x}) then {[[_x], side group _x] call _fnc_newGroup};
} forEach (_units select {isPlayer _x});

//AI: together per side, unless that is already their whole group
private _ai = _units select {!isPlayer _x};
{
	private _side = _x;
	private _members = _ai select {side group _x == _side};
	private _oldGroups = _members apply {group _x};
	private _alreadyAlone = (count (_oldGroups arrayIntersect _oldGroups)) == 1 && {(units (_oldGroups select 0)) isEqualTo _members};
	if (_members isNotEqualTo []) then {
		if (_alreadyAlone) then {
			(_oldGroups select 0) setVariable [MEDEVAC_VAR_NO_GAIA, _noGaia, true];
		} else {
			[_members, _side] call _fnc_newGroup;
		};
	};
} forEach MEDEVAC_SIDES;

_newGroups
