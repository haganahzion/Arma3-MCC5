/*
	MCC_fnc_squadTerminalStatus  (players)
	Shows a line on the terminal status bar under the map.
	Params:
		0: STRING - text
		1: ARRAY  - (optional) text colour RGBA, default the theme text colour
	Returns: nothing
*/
#include "squadTerminalDefines.hpp"

params [["_text", "", [""]], ["_color", [], [[]], [0, 4]]];

private _ctrl = (uiNamespace getVariable [MCC_ST_UI_DISPLAY, displayNull]) displayCtrl MCC_ST_IDC_STATUS;
if (isNull _ctrl) exitWith {};
private _theme = [] call MCC_fnc_squadTerminalTheme;
if (_color isEqualTo []) then {_color = _theme get MCC_ST_TH_TEXT};
if (_theme get MCC_ST_TH_UPPER) then {_text = toUpper _text};
_ctrl ctrlSetText ((_theme get MCC_ST_TH_PROMPT) + _text);
_ctrl ctrlSetTextColor _color;
