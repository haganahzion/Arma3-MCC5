/*
	MCC_fnc_squadTerminalRefresh  (players)
	Shows, hides and highlights the terminal buttons for the current pick mode: the fire support
	choices while Fire support is open, Here only for medevac, air evac and resupply, Cancel while picking.
	Params: none
	Returns: nothing
*/
#include "squadTerminalDefines.hpp"

private _display = uiNamespace getVariable [MCC_ST_UI_DISPLAY, displayNull];
if (isNull _display) exitWith {};

private _mode = uiNamespace getVariable [MCC_ST_UI_MODE, MCC_ST_MODE_NONE];
private _fireOpen = (uiNamespace getVariable [MCC_ST_UI_FIRE_OPEN, false]) || {_mode in MCC_ST_FIRE_MODES};

private _theme = [] call MCC_fnc_squadTerminalTheme;
private _fnc_mark = {
	params ["_idc", "_active"];
	private _ctrl = _display displayCtrl _idc;
	_ctrl ctrlSetBackgroundColor ([_theme get MCC_ST_TH_BUTTON, _theme get MCC_ST_TH_ACTIVE] select _active);
	_ctrl ctrlSetTextColor ([_theme get MCC_ST_TH_TEXT, _theme get MCC_ST_TH_ACTIVE_TEXT] select _active);
};

[MCC_ST_IDC_FIRE, _fireOpen] call _fnc_mark;
{
	_x params ["_idc", "_choice"];
	(_display displayCtrl _idc) ctrlShow _fireOpen;
	[_idc, _mode == _choice] call _fnc_mark;
} forEach [[MCC_ST_IDC_ARTY, MCC_ST_MODE_ARTY], [MCC_ST_IDC_AIR, MCC_ST_MODE_AIR], [MCC_ST_IDC_AUTO, MCC_ST_MODE_AUTO]];

[MCC_ST_IDC_MEDEVAC, _mode == MCC_ST_MODE_MEDEVAC] call _fnc_mark;
[MCC_ST_IDC_AIREVAC, _mode == MCC_ST_MODE_AIREVAC] call _fnc_mark;
[MCC_ST_IDC_RESUPPLY, _mode == MCC_ST_MODE_RESUPPLY] call _fnc_mark;

(_display displayCtrl MCC_ST_IDC_HERE) ctrlShow (_mode in MCC_ST_EVAC_MODES);
(_display displayCtrl MCC_ST_IDC_CANCEL) ctrlShow (_mode != MCC_ST_MODE_NONE || _fireOpen);
