/*
	MCC_fnc_squadTerminalStatus  (players)
	Shows a line on the terminal status bar under the map.
	Params:
		0: STRING - text
		1: ARRAY  - (optional) text colour RGBA
	Returns: nothing
*/
#include "squadTerminalDefines.hpp"

params [["_text", "", [""]], ["_color", MCC_ST_COLOR_TEXT, [[]], 4]];

private _ctrl = (uiNamespace getVariable [MCC_ST_UI_DISPLAY, displayNull]) displayCtrl MCC_ST_IDC_STATUS;
if (isNull _ctrl) exitWith {};
_ctrl ctrlSetText _text;
_ctrl ctrlSetTextColor _color;
