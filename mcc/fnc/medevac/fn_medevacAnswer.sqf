/*
	MCC_fnc_medevacAnswer
	Client: closes the "Request medevac?" question (key handler and action menu entries) and sends the
	request on yes.
	Params:
		0: BOOL - yes
		1: BOOL - (optional) closed because nobody answered
	Returns: BOOL - true (so a key handler swallows the key)
	Example: [true] call MCC_fnc_medevacAnswer;
*/
#include "medevacDefines.hpp"

params [["_yes", false, [false]], ["_timedOut", false, [false]]];

private _eh = missionNamespace getVariable MEDEVAC_ASK_EH_VAR;
if (isNil "_eh") exitWith {true};
(findDisplay 46) displayRemoveEventHandler ["KeyDown", _eh];
missionNamespace setVariable [MEDEVAC_ASK_EH_VAR, nil];
//Zeus opened by this same key press is still closed for a moment
missionNamespace setVariable [MEDEVAC_ASK_GRACE_VAR, time + MEDEVAC_ASK_GRACE];

(missionNamespace getVariable [MEDEVAC_ASK_ACTIONS_VAR, []]) params [["_unit", objNull], ["_yesId", -1], ["_noId", -1]];
if (!isNull _unit) then {
	_unit removeAction _yesId;
	_unit removeAction _noId;
};
missionNamespace setVariable [MEDEVAC_ASK_ACTIONS_VAR, nil];

if (_yes) then {
	[getPosATL player] call MCC_fnc_medevacCall;
	hint MEDEVAC_MSG_REQUESTED;
} else {
	if (_timedOut) then {hintSilent ""} else {hint MEDEVAC_MSG_NOT_REQUESTED};
};
true
