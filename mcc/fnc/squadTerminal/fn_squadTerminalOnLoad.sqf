/*
	MCC_fnc_squadTerminalOnLoad  (players, onLoad of MCC_RscSquadTerminal)
	Builds the whole terminal with ctrlCreate: header, big map on the left, status line under it and the
	side panel with the call buttons and a legend. Adds the map and key handlers and starts the loop that
	rebuilds the draw lists every MCC_ST_REFRESH seconds (MCC_fnc_squadTerminalBuild).
	Params:
		0: DISPLAY
	Returns: nothing
*/
#include "squadTerminalDefines.hpp"

params [["_display", displayNull, [displayNull]]];
if (isNull _display) exitWith {};

uiNamespace setVariable [MCC_ST_UI_THEME, nil];
private _theme = [] call MCC_fnc_squadTerminalTheme;
uiNamespace setVariable [MCC_ST_UI_THEME, _theme];
private _upper = _theme get MCC_ST_TH_UPPER;
uiNamespace setVariable [MCC_ST_UI_DISPLAY, _display];
uiNamespace setVariable [MCC_ST_UI_MODE, MCC_ST_MODE_NONE];
uiNamespace setVariable [MCC_ST_UI_FIRE_OPEN, false];
uiNamespace setVariable [MCC_ST_UI_MOUSE, []];
uiNamespace setVariable [MCC_ST_UI_DOWN, []];
{uiNamespace setVariable [_x, []]} forEach [MCC_ST_UI_FRIENDLY, MCC_ST_UI_SQUAD, MCC_ST_UI_ENEMY, MCC_ST_UI_CALLOUTS, MCC_ST_UI_BASES, MCC_ST_UI_SUPPORT];

private _fnc_ctrl = {
	params ["_class", "_idc", "_pos", ["_color", []], ["_text", ""], ["_font", ""], ["_size", MCC_ST_TEXT_BUTTON]];
	if (_font == "") then {_font = _theme get MCC_ST_TH_FONT};
	if (_upper) then {_text = toUpper _text};
	private _ctrl = _display ctrlCreate [_class, _idc];
	_ctrl ctrlSetPosition _pos;
	if (_color isNotEqualTo []) then {_ctrl ctrlSetBackgroundColor _color};
	if (_class != MCC_ST_CLASS_STEXT) then {
		_ctrl ctrlSetFont _font;
		_ctrl ctrlSetFontHeight (MCC_ST_TEXT_UNIT * _size);
		if (_text != "") then {_ctrl ctrlSetText _text};
	};
	_ctrl ctrlCommit 0;
	_ctrl
};

private _fnc_button = {
	params ["_idc", "_pos", "_text", "_action", ["_tooltip", ""]];
	private _ctrl = [_theme get MCC_ST_TH_BUTTON_CLASS, _idc, _pos, _theme get MCC_ST_TH_BUTTON, _text] call _fnc_ctrl;
	_ctrl ctrlSetTextColor (_theme get MCC_ST_TH_TEXT);
	_ctrl setVariable ["MCC_squadTerminal_action", _action];
	if (_tooltip != "") then {_ctrl ctrlSetTooltip ([_tooltip, toUpper _tooltip] select _upper)};
	_ctrl ctrlAddEventHandler ["ButtonClick", {
		params ["_ctrl"];
		[_ctrl getVariable ["MCC_squadTerminal_action", ""]] call MCC_fnc_squadTerminalButton;
	}];
	_ctrl
};

private _fnc_label = {
	params ["_pos", "_text"];
	private _ctrl = [MCC_ST_CLASS_TEXT, -1, _pos, [], _text, _theme get MCC_ST_TH_FONT_LABEL, MCC_ST_TEXT_LABEL] call _fnc_ctrl;
	_ctrl ctrlSetTextColor (_theme get MCC_ST_TH_DIM);
	_ctrl
};

// Layout
private _x0 = safezoneX;
private _y0 = safezoneY;
private _w = safezoneW;
private _h = safezoneH;
private _padW = MCC_ST_PAD_W * _w;
private _padH = MCC_ST_PAD_H * _h;
private _headerH = MCC_ST_HEADER_H * _h;
private _footerH = MCC_ST_FOOTER_H * _h;
private _buttonH = MCC_ST_BUTTON_H * _h;
private _labelH = MCC_ST_LABEL_H * _h;
private _gapH = MCC_ST_GAP_H * _h;
private _sectionH = MCC_ST_SECTION_H * _h;

private _bodyY = _y0 + _headerH + _padH;
private _mapX = _x0 + _padW;
private _mapW = _w * (1 - MCC_ST_PANEL_W) - 3 * _padW;
private _mapH = _h * (1 - MCC_ST_HEADER_H - MCC_ST_FOOTER_H) - 3 * _padH;
private _panelX = _mapX + _mapW + _padW;
private _panelW = MCC_ST_PANEL_W * _w;
private _panelH = _h * (1 - MCC_ST_HEADER_H) - 2 * _padH;
private _innerX = _panelX + _padW;
private _innerW = _panelW - 2 * _padW;

// Background and header
[MCC_ST_CLASS_TEXT, -1, [_x0, _y0, _w, _h], _theme get MCC_ST_TH_BG] call _fnc_ctrl;
[MCC_ST_CLASS_TEXT, -1, [_x0, _y0, _w, _headerH], _theme get MCC_ST_TH_HEADER] call _fnc_ctrl;
[MCC_ST_CLASS_TEXT, -1, [_mapX, _y0 + _headerH * 0.2, MCC_ST_STRIPE_W * _w, _headerH * 0.6], _theme get MCC_ST_TH_ACCENT] call _fnc_ctrl;
private _title = [MCC_ST_CLASS_TEXT, -1, [_mapX + MCC_ST_STRIPE_W * _w + _padW, _y0, _w * 0.5, _headerH], [], _theme get MCC_ST_TH_TITLE, _theme get MCC_ST_TH_FONT_LABEL, MCC_ST_TEXT_TITLE] call _fnc_ctrl;
_title ctrlSetTextColor (_theme get MCC_ST_TH_TEXT);
private _clockH = MCC_ST_TEXT_UNIT * MCC_ST_TEXT_TITLE * 1.3;
[MCC_ST_CLASS_STEXT, MCC_ST_IDC_CLOCK, [_x0 + _w * 0.5, _y0 + (_headerH - _clockH) / 2, _w * 0.5 - _padW, _clockH]] call _fnc_ctrl;

// Vietnam era: a thin phosphor frame around the map glass, drawn before the map so it stays under it
private _frame = _theme get MCC_ST_TH_FRAME;
if (_frame isNotEqualTo []) then {
	private _fw = MCC_ST_FRAME_W * _w;
	private _fh = MCC_ST_FRAME_H * _h;
	[MCC_ST_CLASS_TEXT, -1, [_mapX - _fw, _bodyY - _fh, _mapW + 2 * _fw, _mapH + 2 * _fh], _frame] call _fnc_ctrl;
};

// Map
private _map = _display ctrlCreate [MCC_ST_CLASS_MAP, MCC_ST_IDC_MAP];
_map ctrlMapSetPosition [_mapX, _bodyY, _mapW, _mapH];
_map ctrlMapAnimAdd [0, MCC_ST_CENTER_ZOOM, getPosASLVisual player];
ctrlMapAnimCommit _map;

// Status line under the map
[MCC_ST_CLASS_TEXT, -1, [_mapX, _bodyY + _mapH + _padH, _mapW, _footerH], _theme get MCC_ST_TH_PANEL] call _fnc_ctrl;
[MCC_ST_CLASS_TEXT, -1, [_mapX, _bodyY + _mapH + _padH, MCC_ST_STRIPE_W * _w, _footerH], _theme get MCC_ST_TH_ACCENT] call _fnc_ctrl;
[MCC_ST_CLASS_TEXT, MCC_ST_IDC_STATUS, [_mapX + MCC_ST_STRIPE_W * _w + _padW, _bodyY + _mapH + _padH, _mapW - 2 * _padW, _footerH], [], "", _theme get MCC_ST_TH_FONT_MONO, MCC_ST_TEXT_STATUS] call _fnc_ctrl;

// Side panel
[MCC_ST_CLASS_TEXT, -1, [_panelX, _bodyY, _panelW, _panelH], _theme get MCC_ST_TH_PANEL] call _fnc_ctrl;
private _y = _bodyY + _padH;

[[_innerX, _y, _innerW, _labelH], MCC_ST_TXT_SUPPORT] call _fnc_label;
_y = _y + _labelH;
[MCC_ST_IDC_FIRE, [_innerX, _y, _innerW, _buttonH], MCC_ST_TXT_FIRE, MCC_ST_BTN_FIRE] call _fnc_button;
_y = _y + _buttonH + _gapH;

// Fire support choices, shown after pressing Fire support
private _gapW = _padW / 2;
private _choiceW = (_innerW - 2 * _gapW) / 3;
{
	_x params ["_idc", "_text", "_mode"];
	private _choice = [_idc, [_innerX + _forEachIndex * (_choiceW + _gapW), _y, _choiceW, _buttonH], _text, _mode] call _fnc_button;
	_choice ctrlSetFontHeight (MCC_ST_TEXT_UNIT * MCC_ST_TEXT_CHOICE);
} forEach [
	[MCC_ST_IDC_ARTY, MCC_ST_TXT_ARTY, MCC_ST_MODE_ARTY],
	[MCC_ST_IDC_AIR, MCC_ST_TXT_AIR, MCC_ST_MODE_AIR],
	[MCC_ST_IDC_AUTO, MCC_ST_TXT_AUTO, MCC_ST_MODE_AUTO]
];
_y = _y + _buttonH + _gapH;

[MCC_ST_IDC_MEDEVAC, [_innerX, _y, _innerW, _buttonH], MCC_ST_TXT_MEDEVAC, MCC_ST_MODE_MEDEVAC] call _fnc_button;
_y = _y + _buttonH + _gapH;
// Air evac and Resupply share a row, so the panel keeps its height
private _halfW = (_innerW - _gapW) / 2;
[MCC_ST_IDC_AIREVAC, [_innerX, _y, _halfW, _buttonH], MCC_ST_TXT_AIREVAC, MCC_ST_MODE_AIREVAC] call _fnc_button;
[MCC_ST_IDC_RESUPPLY, [_innerX + _halfW + _gapW, _y, _halfW, _buttonH], MCC_ST_TXT_RESUPPLY, MCC_ST_MODE_RESUPPLY] call _fnc_button;
_y = _y + _buttonH + _gapH;

// Shown while choosing a point on the map
[MCC_ST_IDC_HERE, [_innerX, _y, _halfW, _buttonH], MCC_ST_TXT_HERE, MCC_ST_BTN_HERE, MCC_ST_TXT_TIP_HERE] call _fnc_button;
[MCC_ST_IDC_CANCEL, [_innerX + _halfW + _gapW, _y, _halfW, _buttonH], MCC_ST_TXT_CANCEL, MCC_ST_BTN_CANCEL] call _fnc_button;
_y = _y + _buttonH + _sectionH;

[[_innerX, _y, _innerW, _labelH], MCC_ST_TXT_MAP] call _fnc_label;
_y = _y + _labelH;
[MCC_ST_IDC_CENTER, [_innerX, _y, _innerW, _buttonH], MCC_ST_TXT_CENTER, MCC_ST_BTN_CENTER] call _fnc_button;
_y = _y + _buttonH + _sectionH;

[[_innerX, _y, _innerW, _labelH], MCC_ST_TXT_LEGEND] call _fnc_label;
_y = _y + _labelH;
private _legend = [MCC_ST_CLASS_STEXT, -1, [_innerX, _y, _innerW, MCC_ST_LEGEND_H * _h]] call _fnc_ctrl;
private _side = side group player;
private _sideHex = ([_side] call MCC_fnc_squadTerminalSideColor) call BIS_fnc_colorRGBAtoHTML;
private _rows = [
	[[MCC_ST_FRIENDLY_PREFIX, MCC_ST_TYPE_INF] call MCC_fnc_squadTerminalIcon, _theme get MCC_ST_TH_HEX_ACCENT, MCC_ST_TXT_LEG_SQUAD],
	[[MCC_ST_FRIENDLY_PREFIX, MCC_ST_TYPE_INF] call MCC_fnc_squadTerminalIcon, _sideHex, MCC_ST_TXT_LEG_FRIENDLY],
	[[MCC_ST_ENEMY_PREFIX, MCC_ST_TYPE_INF] call MCC_fnc_squadTerminalIcon, (MCC_ST_COLOR_ENEMY) call BIS_fnc_colorRGBAtoHTML, MCC_ST_TXT_LEG_ENEMY],
	[MCC_ST_ICON_CALLOUT, (MCC_ST_COLOR_CALLOUT) call BIS_fnc_colorRGBAtoHTML, MCC_ST_TXT_LEG_CALLOUT],
	[MCC_ST_ICON_BASE, _sideHex, MCC_ST_TXT_LEG_BASE]
];
private _legendText = _rows apply {
	_x params ["_icon", "_hex", "_text"];
	format ["<img image='%1' color='%2' size='1.1'/>  <t font='%3' color='%4'>%5</t>", _icon, _hex, _theme get MCC_ST_TH_FONT, _theme get MCC_ST_TH_HEX_DIM, [_text, toUpper _text] select _upper]
};
_legend ctrlSetStructuredText parseText format ["<t size='%1'>%2</t>", MCC_ST_TEXT_LEGEND, _legendText joinString "<br/>"];
_y = _y + MCC_ST_LEGEND_H * _h + _gapH;

private _count = [MCC_ST_CLASS_TEXT, MCC_ST_IDC_COUNT, [_innerX, _y, _innerW, _labelH], [], "", _theme get MCC_ST_TH_FONT_MONO, MCC_ST_TEXT_LABEL] call _fnc_ctrl;
_count ctrlSetTextColor (_theme get MCC_ST_TH_DIM);
_y = _y + _labelH + _gapH;

[[_innerX, _y, _innerW, _labelH], MCC_ST_TXT_CALLS] call _fnc_label;
_y = _y + _labelH;
[MCC_ST_CLASS_STEXT, MCC_ST_IDC_CALLS, [_innerX, _y, _innerW, MCC_ST_CALLS_H * _h]] call _fnc_ctrl;

[MCC_ST_IDC_CLOSE, [_innerX, _bodyY + _panelH - _padH - _buttonH, _innerW, _buttonH], MCC_ST_TXT_CLOSE, MCC_ST_BTN_CLOSE] call _fnc_button;

// Map handlers
_map ctrlAddEventHandler ["Draw", {_this call MCC_fnc_squadTerminalDraw}];
_map ctrlAddEventHandler ["MouseMoving", {
	params ["_map", "_xPos", "_yPos", ["_mouseOver", true]];
	uiNamespace setVariable [MCC_ST_UI_MOUSE, [[], _map ctrlMapScreenToWorld [_xPos, _yPos]] select _mouseOver];
}];
_map ctrlAddEventHandler ["MouseButtonDown", {
	params ["_map", "_button", "_xPos", "_yPos"];
	[_map, _button, _xPos, _yPos, false] call MCC_fnc_squadTerminalMapClick;
}];
_map ctrlAddEventHandler ["MouseButtonUp", {
	params ["_map", "_button", "_xPos", "_yPos"];
	[_map, _button, _xPos, _yPos, true] call MCC_fnc_squadTerminalMapClick;
}];

// Esc while choosing a point only cancels the choice
_display displayAddEventHandler ["KeyDown", {
	params ["", "_key"];
	private _busy = (uiNamespace getVariable [MCC_ST_UI_MODE, MCC_ST_MODE_NONE]) != MCC_ST_MODE_NONE
		|| {uiNamespace getVariable [MCC_ST_UI_FIRE_OPEN, false]};
	if (_key == MCC_ST_DIK_ESCAPE && {_busy}) then {
		[MCC_ST_BTN_CANCEL] call MCC_fnc_squadTerminalButton;
		true
	} else {false};
}];

[] call MCC_fnc_squadTerminalRefresh;
[MCC_ST_TXT_READY] call MCC_fnc_squadTerminalStatus;
[] call MCC_fnc_squadTerminalBuild;

private _pfh = [{[] call MCC_fnc_squadTerminalBuild}, MCC_ST_REFRESH] call CBA_fnc_addPerFrameHandler;
uiNamespace setVariable [MCC_ST_UI_PFH, _pfh];
