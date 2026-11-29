/*
	MCC_fnc_medevacCall
	Client: asks the server for a medevac at a position for the player's side.
	Params:
		0: ARRAY - position (empty: the player's position)
	Returns: nothing
	Example: [getPosATL player] call MCC_fnc_medevacCall;
*/
params [["_pos", [], [[]]]];

if (!hasInterface || {isNull player}) exitWith {};
if (_pos isEqualTo []) then {_pos = getPosATL player};

[_pos, side group player, player] remoteExec ["MCC_fnc_medevacRequest", 2];
