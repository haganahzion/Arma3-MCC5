/*
	MCC_fnc_squadTerminalOpen  (players)
	Opens the Squad Terminal when the player may use it (MCC_fnc_squadTerminalAllowed tells why not).
	Params: none
	Returns: BOOL - true when the key press was used (terminal opened or the player was told why not)
*/
#include "squadTerminalDefines.hpp"

if !([player, true] call MCC_fnc_squadTerminalAllowed) exitWith {true};
if (dialog || {!isNull (uiNamespace getVariable [MCC_ST_UI_DISPLAY, displayNull])}) exitWith {false};
createDialog MCC_ST_DIALOG
