/*
	MCC_fnc_resupplyCall
	Client: asks the server for a supply truck at a position for the player's side.
	Params:
		0: ARRAY - where the truck should go (empty: the player's position)
	Returns: nothing
	Example: [getPosATL player] call MCC_fnc_resupplyCall;
*/
params [["_pos", [], [[]]]];

if (!hasInterface || {isNull player}) exitWith {};
if (_pos isEqualTo []) then {_pos = getPosATL player};

[_pos, side group player, player] remoteExec ["MCC_fnc_resupplyRequest", 2];
