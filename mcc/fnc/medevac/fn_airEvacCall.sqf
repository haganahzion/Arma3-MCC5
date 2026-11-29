/*
	MCC_fnc_airEvacCall
	Client: asks the server for an air evac of the player's squad at a position.
	Params:
		0: ARRAY - pickup position (empty: the player's position)
	Returns: nothing
	Example: [getPosATL player] call MCC_fnc_airEvacCall;
*/
params [["_pos", [], [[]]]];

if (!hasInterface || {isNull player}) exitWith {};
if (_pos isEqualTo []) then {_pos = getPosATL player};

[_pos, side group player, player] remoteExec ["MCC_fnc_airEvacRequest", 2];
