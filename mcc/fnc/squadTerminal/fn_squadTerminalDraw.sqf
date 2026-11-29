/*
	MCC_fnc_squadTerminalDraw  (players, Draw handler of the terminal map, every frame)
	Draws only from the lists MCC_fnc_squadTerminalBuild keeps; the only per frame work is reading the
	live position of friendly leaders and squad members.
	Order: the Vietnam era screen wash and scan lines (when that style is on), bases, enemies, callouts, support calls in progress, friendly groups, own squad, then the pick cursor on top.
	Params:
		0: CONTROL - map
	Returns: nothing
*/
#include "squadTerminalDefines.hpp"

params [["_map", controlNull, [controlNull]]];
if (isNull _map) exitWith {};

private _theme = [] call MCC_fnc_squadTerminalTheme;
private _font = _theme get MCC_ST_TH_FONT;
private _fontBold = _theme get MCC_ST_TH_FONT_BOLD;
private _accent = _theme get MCC_ST_TH_ACCENT;
private _cursor = _theme get MCC_ST_TH_CURSOR;

// Old tube screen: a green wash over the visible map, then thin dark rows every MCC_ST_SCANLINE_STEP screen units
private _tint = _theme get MCC_ST_TH_TINT;
if (_tint isNotEqualTo []) then {
	(ctrlPosition _map) params ["_sx", "_sy", "_sw", "_sh"];
	private _topLeft = _map ctrlMapScreenToWorld [_sx, _sy];
	private _bottomRight = _map ctrlMapScreenToWorld [_sx + _sw, _sy + _sh];
	_topLeft params ["_left", "_top"];
	_bottomRight params ["_right", "_bottom"];
	private _center = [(_left + _right) / 2, (_top + _bottom) / 2, 0];
	_map drawRectangle [_center, abs (_right - _left) / 2, abs (_top - _bottom) / 2, 0, _tint, MCC_ST_FILL_SOLID];

	private _scan = _theme get MCC_ST_TH_SCANLINE;
	if (_scan isNotEqualTo [] && {_sh > 0}) then {
		private _rows = floor (_sh / MCC_ST_SCANLINE_STEP);
		private _worldStep = (_bottom - _top) / _rows;
		for "_i" from 1 to _rows do {
			private _wy = _top + _i * _worldStep;
			_map drawLine [[_left, _wy, 0], [_right, _wy, 0], _scan];
		};
	};
};

(uiNamespace getVariable [MCC_ST_UI_BASES, []]) params [["_bases", []], ["_baseColor", MCC_ST_COLOR_OTHER]];
{
	_x params ["_pos", "_radius"];
	if (_radius > 0) then {_map drawEllipse [_pos, _radius, _radius, 0, _baseColor, ""]};
	_map drawIcon [MCC_ST_ICON_BASE, _baseColor, _pos, MCC_ST_SIZE_BASE, MCC_ST_SIZE_BASE, 0, MCC_ST_TXT_BASE, 1, MCC_ST_MAP_TEXT, _font, "right"];
} forEach _bases;

{
	_x params ["_pos", "_icon", "_color"];
	_map drawIcon [_icon, _color, _pos, MCC_ST_SIZE_ENEMY, MCC_ST_SIZE_ENEMY, 0];
} forEach (uiNamespace getVariable [MCC_ST_UI_ENEMY, []]);

{
	_x params ["_pos", "_label"];
	_map drawIcon [MCC_ST_ICON_CALLOUT, MCC_ST_COLOR_CALLOUT, _pos, MCC_ST_SIZE_CALLOUT, MCC_ST_SIZE_CALLOUT, 0, _label, 1, MCC_ST_MAP_TEXT, _font, "right"];
} forEach (uiNamespace getVariable [MCC_ST_UI_CALLOUTS, []]);

{
	_x params ["_pos", "_icon", "_color", "_label"];
	_map drawIcon [_icon, _color, _pos, MCC_ST_SIZE_SUPPORT, MCC_ST_SIZE_SUPPORT, 0, _label, 1, MCC_ST_MAP_TEXT, _fontBold, "right"];
} forEach (uiNamespace getVariable [MCC_ST_UI_SUPPORT, []]);

{
	_x params ["_leader", "_icon", "_label", "_color"];
	if (!isNull _leader) then {
		_map drawIcon [_icon, _color, getPosASLVisual _leader, MCC_ST_SIZE_GROUP, MCC_ST_SIZE_GROUP, 0, _label, 1, MCC_ST_MAP_TEXT, _font, "right"];
	};
} forEach (uiNamespace getVariable [MCC_ST_UI_FRIENDLY, []]);

(uiNamespace getVariable [MCC_ST_UI_SQUAD, []]) params [["_leader", objNull], ["_icon", ""], ["_label", ""], ["_members", []]];
{
	if (!isNull _x) then {
		private _color = [_accent, _cursor] select (_x isEqualTo player);
		_map drawIcon [MCC_ST_ICON_MEMBER, _color, getPosASLVisual _x, MCC_ST_SIZE_MEMBER, MCC_ST_SIZE_MEMBER, getDirVisual _x];
	};
} forEach _members;
if (!isNull _leader) then {
	_map drawIcon [_icon, _accent, getPosASLVisual _leader, MCC_ST_SIZE_SQUAD, MCC_ST_SIZE_SQUAD, 0, _label, 1, MCC_ST_MAP_TEXT, _fontBold, "right"];
};

// Pick cursor: the target or pickup point under the mouse; an evac suggests the player's position
private _mode = uiNamespace getVariable [MCC_ST_UI_MODE, MCC_ST_MODE_NONE];
if (_mode != MCC_ST_MODE_NONE) then {
	private _isEvac = _mode in MCC_ST_EVAC_MODES;
	private _cursorIcon = [MCC_ST_ICON_CURSOR, MCC_ST_ICON_PICKUP] select _isEvac;
	if (_isEvac) then {
		_map drawIcon [MCC_ST_ICON_PICKUP, _accent, getPosASLVisual player, MCC_ST_SIZE_CURSOR, MCC_ST_SIZE_CURSOR, 0, MCC_ST_TXT_HERE, 1, MCC_ST_MAP_TEXT, _fontBold, "right"];
	};
	private _mouse = uiNamespace getVariable [MCC_ST_UI_MOUSE, []];
	if (_mouse isNotEqualTo []) then {
		_map drawIcon [_cursorIcon, _cursor, _mouse, MCC_ST_SIZE_CURSOR, MCC_ST_SIZE_CURSOR, 0, mapGridPosition _mouse, 1, MCC_ST_MAP_TEXT, _theme get MCC_ST_TH_FONT_MONO, "right"];
	};
};
