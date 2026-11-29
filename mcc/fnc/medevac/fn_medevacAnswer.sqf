/*
	MCC_fnc_medevacAnswer
	Client: closes the "Request medevac?" question (removes the key handler) and sends the request on yes.
	Params:
		0: BOOL - yes
		1: BOOL - (optional) closed because nobody answered
	Returns: nothing
	Example: [true] call MCC_fnc_medevacAnswer;
*/
#include "medevacDefines.hpp"

params [["_yes", false, [false]], ["_timedOut", false, [false]]];

private _eh = missionNamespace getVariable MEDEVAC_ASK_EH_VAR;
if (isNil "_eh") exitWith {};
(findDisplay 46) displayRemoveEventHandler ["KeyDown", _eh];
missionNamespace setVariable [MEDEVAC_ASK_EH_VAR, nil];

if (_yes) then {
	[getPosATL player] call MCC_fnc_medevacCall;
	hint MEDEVAC_MSG_REQUESTED;
} else {
	if (_timedOut) then {hintSilent ""} else {hint MEDEVAC_MSG_NOT_REQUESTED};
};
