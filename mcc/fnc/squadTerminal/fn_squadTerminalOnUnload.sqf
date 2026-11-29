/*
	MCC_fnc_squadTerminalOnUnload  (players, onUnload of MCC_RscSquadTerminal)
	Stops the list loop, removes the map and key handlers and clears every stored list.
	Params:
		0: DISPLAY
	Returns: nothing
*/
#include "squadTerminalDefines.hpp"

params [["_display", displayNull, [displayNull]]];

private _pfh = uiNamespace getVariable [MCC_ST_UI_PFH, -1];
if (_pfh >= 0) then {[_pfh] call CBA_fnc_removePerFrameHandler};

if (!isNull _display) then {
	private _map = _display displayCtrl MCC_ST_IDC_MAP;
	{_map ctrlRemoveAllEventHandlers _x} forEach ["Draw", "MouseMoving", "MouseButtonDown", "MouseButtonUp"];
	_display displayRemoveAllEventHandlers "KeyDown";
};

{uiNamespace setVariable [_x, nil]} forEach [
	MCC_ST_UI_DISPLAY, MCC_ST_UI_PFH, MCC_ST_UI_MODE, MCC_ST_UI_FIRE_OPEN, MCC_ST_UI_MOUSE, MCC_ST_UI_DOWN,
	MCC_ST_UI_FRIENDLY, MCC_ST_UI_SQUAD, MCC_ST_UI_ENEMY, MCC_ST_UI_CALLOUTS, MCC_ST_UI_BASES, MCC_ST_UI_SUPPORT, MCC_ST_UI_THEME
];
