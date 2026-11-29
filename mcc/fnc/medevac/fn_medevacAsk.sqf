/*
	MCC_fnc_medevacAsk
	Client: asks the player "Request medevac? Press Y for yes, N for no". While the question is open:
	- a key handler on the main display takes Y and N and swallows them (also any key bound to Zeus),
	- the flag MCC_medevacAsking is true so other key handlers can skip,
	- Zeus opened by the same key press is closed again right away (also for a moment after the answer),
	- "Request medevac" and "No medevac" are in the action menu as a second way to answer.
	Everything is removed after the answer or after 20 seconds.
	Params: none
	Returns: BOOL - the question was shown
	Example: [] call MCC_fnc_medevacAsk;
*/
#include "medevacDefines.hpp"

if (!hasInterface || {isNull player}) exitWith {false};
private _display = findDisplay 46;
if (isNull _display || {!isNil {missionNamespace getVariable MEDEVAC_ASK_EH_VAR}}) exitWith {false};

private _eh = _display displayAddEventHandler ["KeyDown", {
	params ["", "_key", "_shift", "_ctrl", "_alt"];
	if (isNil {missionNamespace getVariable MEDEVAC_ASK_EH_VAR}) exitWith {false};
	if (!_shift && {!_ctrl} && {!_alt}) then {
		if (_key == MEDEVAC_KEY_YES) exitWith {[true] call MCC_fnc_medevacAnswer};
		if (_key == MEDEVAC_KEY_NO) exitWith {[false] call MCC_fnc_medevacAnswer};
	};
	//Swallow our keys and the Zeus key while the question is open
	_key in [MEDEVAC_KEY_YES, MEDEVAC_KEY_NO] || {_key in (actionKeys "curatorInterface")}
}];
missionNamespace setVariable [MEDEVAC_ASK_EH_VAR, _eh];
missionNamespace setVariable [MEDEVAC_ASK_UNTIL_VAR, time + MEDEVAC_ASK_TIMEOUT];
missionNamespace setVariable [MEDEVAC_ASKING_VAR, true];

private _yes = player addAction [MEDEVAC_ACTION_YES, {[true] call MCC_fnc_medevacAnswer}, nil, MEDEVAC_ACTION_PRIORITY, true, true];
private _no = player addAction [MEDEVAC_ACTION_NO, {[false] call MCC_fnc_medevacAnswer}, nil, MEDEVAC_ACTION_PRIORITY - 1, false, true];
missionNamespace setVariable [MEDEVAC_ASK_ACTIONS_VAR, [player, _yes, _no]];

hint MEDEVAC_MSG_ASK;

//Watch: close Zeus if the key still opened it, close the question when nobody answers
[] spawn {
	private _fnc_open = {!isNil {missionNamespace getVariable MEDEVAC_ASK_EH_VAR}};
	waitUntil {
		if (!isNull (findDisplay MEDEVAC_CURATOR_IDD)) then {(findDisplay MEDEVAC_CURATOR_IDD) closeDisplay 2};
		if ((call _fnc_open) && {time > (missionNamespace getVariable [MEDEVAC_ASK_UNTIL_VAR, 0])}) then {[false, true] call MCC_fnc_medevacAnswer};
		!(call _fnc_open) && {time > (missionNamespace getVariable [MEDEVAC_ASK_GRACE_VAR, 0])}
	};
	missionNamespace setVariable [MEDEVAC_ASKING_VAR, false];
};

true
