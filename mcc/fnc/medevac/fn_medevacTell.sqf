/*
	MCC_fnc_medevacTell
	Server: sends a message to every player among the given units. AI units are skipped.
	Params:
		0: OBJECT or ARRAY of OBJECT - who to tell
		1: STRING - message
	Returns: nothing
	Example: [_requester, "Medevac on the way."] call MCC_fnc_medevacTell;
*/
params [["_units", [], [[], objNull]], ["_text", "", [""]]];

if (_units isEqualType objNull) then {_units = [_units]};
if (_text == "") exitWith {};

{
	if (!isNull _x && {isPlayer _x}) then {[_text] remoteExec ["MCC_fnc_medevacNotify", _x]};
} forEach (_units arrayIntersect _units);
