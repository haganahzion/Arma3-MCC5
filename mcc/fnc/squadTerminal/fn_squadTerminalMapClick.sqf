/*
	MCC_fnc_squadTerminalMapClick  (players, MouseButtonDown / MouseButtonUp of the terminal map)
	A press and release of the same button, quick and without dragging, is a click; dragging the map
	stays a drag. Left click sends the call being picked at that point, right click cancels it.
	Params:
		0: CONTROL - map
		1: NUMBER  - mouse button (0 left, 1 right)
		2: NUMBER  - screen x
		3: NUMBER  - screen y
		4: BOOL    - true on release, false on press
	Returns: nothing
*/
#include "squadTerminalDefines.hpp"

params [["_map", controlNull, [controlNull]], ["_button", -1, [0]], ["_xPos", 0, [0]], ["_yPos", 0, [0]], ["_isUp", false, [false]]];

if (!_isUp) exitWith {
	uiNamespace setVariable [MCC_ST_UI_DOWN, [_button, _xPos, _yPos, diag_tickTime]];
};

(uiNamespace getVariable [MCC_ST_UI_DOWN, []]) params [["_downButton", -1], ["_downX", 0], ["_downY", 0], ["_downTime", -1]];
uiNamespace setVariable [MCC_ST_UI_DOWN, []];

if (
	_downButton != _button
	|| {(diag_tickTime - _downTime) > MCC_ST_CLICK_TIME}
	|| {([_downX, _downY, 0] vectorDistance [_xPos, _yPos, 0]) > MCC_ST_CLICK_MOVE}
) exitWith {};

private _mode = uiNamespace getVariable [MCC_ST_UI_MODE, MCC_ST_MODE_NONE];
switch (_button) do {
	case 0: {
		if (_mode != MCC_ST_MODE_NONE) then {
			[_mode, _map ctrlMapScreenToWorld [_xPos, _yPos]] call MCC_fnc_squadTerminalSend;
		};
	};
	case 1: {
		if (_mode != MCC_ST_MODE_NONE || {uiNamespace getVariable [MCC_ST_UI_FIRE_OPEN, false]}) then {
			[MCC_ST_BTN_CANCEL] call MCC_fnc_squadTerminalButton;
		};
	};
};
