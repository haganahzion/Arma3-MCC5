/*
	MCC_fnc_squadTerminalDraw  (players, Draw handler of the terminal map, every frame)
	Draws only from the lists MCC_fnc_squadTerminalBuild keeps; the only per frame work is reading the
	live position of friendly leaders and squad members.
	Order: bases, enemies, callouts, support calls in progress, friendly groups, own squad, then the pick cursor on top.
	Params:
		0: CONTROL - map
	Returns: nothing
*/
#include "squadTerminalDefines.hpp"

params [["_map", controlNull, [controlNull]]];
if (isNull _map) exitWith {};

(uiNamespace getVariable [MCC_ST_UI_BASES, []]) params [["_bases", []], ["_baseColor", MCC_ST_COLOR_OTHER]];
{
	_x params ["_pos", "_radius"];
	if (_radius > 0) then {_map drawEllipse [_pos, _radius, _radius, 0, _baseColor, ""]};
	_map drawIcon [MCC_ST_ICON_BASE, _baseColor, _pos, MCC_ST_SIZE_BASE, MCC_ST_SIZE_BASE, 0, MCC_ST_TXT_BASE, 1, MCC_ST_MAP_TEXT, MCC_ST_FONT_MEDIUM, "right"];
} forEach _bases;

{
	_x params ["_pos", "_icon", "_color"];
	_map drawIcon [_icon, _color, _pos, MCC_ST_SIZE_ENEMY, MCC_ST_SIZE_ENEMY, 0];
} forEach (uiNamespace getVariable [MCC_ST_UI_ENEMY, []]);

{
	_x params ["_pos", "_label"];
	_map drawIcon [MCC_ST_ICON_CALLOUT, MCC_ST_COLOR_CALLOUT, _pos, MCC_ST_SIZE_CALLOUT, MCC_ST_SIZE_CALLOUT, 0, _label, 1, MCC_ST_MAP_TEXT, MCC_ST_FONT_MEDIUM, "right"];
} forEach (uiNamespace getVariable [MCC_ST_UI_CALLOUTS, []]);

{
	_x params ["_pos", "_icon", "_color", "_label"];
	_map drawIcon [_icon, _color, _pos, MCC_ST_SIZE_SUPPORT, MCC_ST_SIZE_SUPPORT, 0, _label, 1, MCC_ST_MAP_TEXT, MCC_ST_FONT_BOLD, "right"];
} forEach (uiNamespace getVariable [MCC_ST_UI_SUPPORT, []]);

{
	_x params ["_leader", "_icon", "_label", "_color"];
	if (!isNull _leader) then {
		_map drawIcon [_icon, _color, getPosASLVisual _leader, MCC_ST_SIZE_GROUP, MCC_ST_SIZE_GROUP, 0, _label, 1, MCC_ST_MAP_TEXT, MCC_ST_FONT_MEDIUM, "right"];
	};
} forEach (uiNamespace getVariable [MCC_ST_UI_FRIENDLY, []]);

(uiNamespace getVariable [MCC_ST_UI_SQUAD, []]) params [["_leader", objNull], ["_icon", ""], ["_label", ""], ["_members", []]];
{
	if (!isNull _x) then {
		private _color = [MCC_ST_COLOR_ACCENT, MCC_ST_COLOR_CURSOR] select (_x isEqualTo player);
		_map drawIcon [MCC_ST_ICON_MEMBER, _color, getPosASLVisual _x, MCC_ST_SIZE_MEMBER, MCC_ST_SIZE_MEMBER, getDirVisual _x];
	};
} forEach _members;
if (!isNull _leader) then {
	_map drawIcon [_icon, MCC_ST_COLOR_ACCENT, getPosASLVisual _leader, MCC_ST_SIZE_SQUAD, MCC_ST_SIZE_SQUAD, 0, _label, 1, MCC_ST_MAP_TEXT, MCC_ST_FONT_BOLD, "right"];
};

// Pick cursor: the target or pickup point under the mouse; an evac suggests the player's position
private _mode = uiNamespace getVariable [MCC_ST_UI_MODE, MCC_ST_MODE_NONE];
if (_mode != MCC_ST_MODE_NONE) then {
	private _isEvac = _mode in MCC_ST_EVAC_MODES;
	private _cursorIcon = [MCC_ST_ICON_CURSOR, MCC_ST_ICON_PICKUP] select _isEvac;
	if (_isEvac) then {
		_map drawIcon [MCC_ST_ICON_PICKUP, MCC_ST_COLOR_ACCENT, getPosASLVisual player, MCC_ST_SIZE_CURSOR, MCC_ST_SIZE_CURSOR, 0, MCC_ST_TXT_HERE, 1, MCC_ST_MAP_TEXT, MCC_ST_FONT_BOLD, "right"];
	};
	private _mouse = uiNamespace getVariable [MCC_ST_UI_MOUSE, []];
	if (_mouse isNotEqualTo []) then {
		_map drawIcon [_cursorIcon, MCC_ST_COLOR_CURSOR, _mouse, MCC_ST_SIZE_CURSOR, MCC_ST_SIZE_CURSOR, 0, mapGridPosition _mouse, 1, MCC_ST_MAP_TEXT, MCC_ST_FONT_MONO, "right"];
	};
};
