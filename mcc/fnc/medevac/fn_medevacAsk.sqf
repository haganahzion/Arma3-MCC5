/*
	MCC_fnc_medevacAsk
	Client: asks the player "Request medevac? Press Y for yes, N for no". A key handler on the main display
	takes Y or N only while the question is open and is removed after the answer or after 20 seconds,
	so Y (Zeus) works normally the rest of the time.
	Params: none
	Returns: BOOL - the question was shown
	Example: [] call MCC_fnc_medevacAsk;
*/
#include "medevacDefines.hpp"

if (!hasInterface) exitWith {false};
private _display = findDisplay 46;
if (isNull _display || {!isNil {missionNamespace getVariable MEDEVAC_ASK_EH_VAR}}) exitWith {false};

private _eh = _display displayAddEventHandler ["KeyDown", {
	params ["", "_key", "_shift", "_ctrl", "_alt"];
	if (_shift || {_ctrl} || {_alt}) exitWith {false};
	if (_key == MEDEVAC_KEY_YES) exitWith {[true] call MCC_fnc_medevacAnswer; true};
	if (_key == MEDEVAC_KEY_NO) exitWith {[false] call MCC_fnc_medevacAnswer; true};
	false
}];
missionNamespace setVariable [MEDEVAC_ASK_EH_VAR, _eh];
missionNamespace setVariable [MEDEVAC_ASK_UNTIL_VAR, time + MEDEVAC_ASK_TIMEOUT];
hint MEDEVAC_MSG_ASK;

//No answer in time: close the question
[] spawn {
	waitUntil {sleep 0.5; isNil {missionNamespace getVariable MEDEVAC_ASK_EH_VAR} || {time > (missionNamespace getVariable [MEDEVAC_ASK_UNTIL_VAR, 0])}};
	if (!isNil {missionNamespace getVariable MEDEVAC_ASK_EH_VAR}) then {[false, true] call MCC_fnc_medevacAnswer};
};

true
