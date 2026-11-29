/*
	MCC_fnc_squadTerminalButton  (players)
	Handles the terminal buttons. A call button starts picking a point on the map (pressing it again
	stops); Fire support first opens the choice Artillery / Air / Best available.
	Params:
		0: STRING - a pick mode (MCC_ST_MODE_*) or a button action (MCC_ST_BTN_*)
	Returns: nothing
*/
#include "squadTerminalDefines.hpp"

params [["_action", "", [""]]];

private _display = uiNamespace getVariable [MCC_ST_UI_DISPLAY, displayNull];
if (isNull _display) exitWith {};

private _mode = uiNamespace getVariable [MCC_ST_UI_MODE, MCC_ST_MODE_NONE];
private _fireOpen = uiNamespace getVariable [MCC_ST_UI_FIRE_OPEN, false];

private _fnc_setMode = {
	params ["_newMode", "_newFireOpen"];
	uiNamespace setVariable [MCC_ST_UI_MODE, _newMode];
	uiNamespace setVariable [MCC_ST_UI_FIRE_OPEN, _newFireOpen];
	[] call MCC_fnc_squadTerminalRefresh;
};

switch (true) do {
	case (_action == MCC_ST_BTN_FIRE): {
		private _open = !(_fireOpen || {_mode in MCC_ST_FIRE_MODES});
		[MCC_ST_MODE_NONE, _open] call _fnc_setMode;
		[[MCC_ST_TXT_READY, MCC_ST_TXT_PICK_FIRE] select _open] call MCC_fnc_squadTerminalStatus;
	};
	case (_action in MCC_ST_FIRE_MODES || {_action in MCC_ST_EVAC_MODES}): {
		private _isFire = _action in MCC_ST_FIRE_MODES;
		if (_action == _mode) then {
			[MCC_ST_MODE_NONE, _isFire] call _fnc_setMode;
			[MCC_ST_TXT_CANCELLED] call MCC_fnc_squadTerminalStatus;
		} else {
			[_action, _isFire] call _fnc_setMode;
			private _hint = switch (true) do {
				case _isFire: {MCC_ST_TXT_PICK_TARGET};
				case (_action == MCC_ST_MODE_RESUPPLY): {MCC_ST_TXT_PICK_RESUPPLY};
				default {MCC_ST_TXT_PICK_PICKUP};
			};
			[_hint, ([] call MCC_fnc_squadTerminalTheme) get MCC_ST_TH_ACCENT] call MCC_fnc_squadTerminalStatus;
		};
	};
	case (_action == MCC_ST_BTN_HERE): {
		if (_mode in MCC_ST_EVAC_MODES) then {[_mode, getPosASL player] call MCC_fnc_squadTerminalSend};
	};
	case (_action == MCC_ST_BTN_CANCEL): {
		[MCC_ST_MODE_NONE, false] call _fnc_setMode;
		[MCC_ST_TXT_CANCELLED] call MCC_fnc_squadTerminalStatus;
	};
	case (_action == MCC_ST_BTN_CENTER): {
		private _map = _display displayCtrl MCC_ST_IDC_MAP;
		_map ctrlMapAnimAdd [MCC_ST_CENTER_TIME, ctrlMapScale _map, getPosASLVisual player];
		ctrlMapAnimCommit _map;
	};
	case (_action == MCC_ST_BTN_CLOSE): {
		_display closeDisplay 2;
	};
};
