/*
	MCC_fnc_squadTerminalSend  (players)
	Sends a call from the terminal at a map position, using the support functions of the mission:
		fire support  [_pos, "ARTY" | "AIR" | "AUTO"] call MCC_fnc_fireSupportCall
		medevac       [_pos] call MCC_fnc_medevacCall
		air evac      [_pos] call MCC_fnc_airEvacCall
		resupply      [_pos] call MCC_fnc_resupplyCall
	A function that is not in the mission, or that returns false, is reported on the status line.
	Params:
		0: STRING - pick mode (MCC_ST_MODE_*)
		1: ARRAY  - position (2D or 3D)
	Returns: BOOL - true when the call was sent
*/
#include "squadTerminalDefines.hpp"

params [["_mode", "", [""]], ["_pos", [], [[]], [2, 3]]];
if (_mode == MCC_ST_MODE_NONE || {count _pos < 2}) exitWith {false};

if ((diag_tickTime - (uiNamespace getVariable [MCC_ST_UI_LAST_SEND, -1e10])) < MCC_ST_SEND_COOLDOWN) exitWith {
	[MCC_ST_TXT_WAIT, (([] call MCC_fnc_squadTerminalTheme) get MCC_ST_TH_BAD)] call MCC_fnc_squadTerminalStatus;
	false
};

private _target = [_pos select 0, _pos select 1, 0];
private _call = switch (_mode) do {
	case MCC_ST_MODE_ARTY: {[MCC_ST_FNC_FIRE, [_target, _mode], MCC_ST_TXT_CALL_ARTY]};
	case MCC_ST_MODE_AIR: {[MCC_ST_FNC_FIRE, [_target, _mode], MCC_ST_TXT_CALL_AIR]};
	case MCC_ST_MODE_AUTO: {[MCC_ST_FNC_FIRE, [_target, _mode], MCC_ST_TXT_CALL_AUTO]};
	case MCC_ST_MODE_MEDEVAC: {[MCC_ST_FNC_MEDEVAC, [_target], MCC_ST_TXT_CALL_MEDEVAC]};
	case MCC_ST_MODE_AIREVAC: {[MCC_ST_FNC_AIREVAC, [_target], MCC_ST_TXT_CALL_AIREVAC]};
	case MCC_ST_MODE_RESUPPLY: {[MCC_ST_FNC_RESUPPLY, [_target], MCC_ST_TXT_CALL_RESUPPLY]};
	default {[]};
};
if (_call isEqualTo []) exitWith {false};
_call params ["_fncName", "_args", "_label"];

private _fnc = missionNamespace getVariable [_fncName, 0];
if !(_fnc isEqualType {}) exitWith {
	[format [MCC_ST_TXT_MISSING, _label], (([] call MCC_fnc_squadTerminalTheme) get MCC_ST_TH_BAD)] call MCC_fnc_squadTerminalStatus;
	false
};

uiNamespace setVariable [MCC_ST_UI_LAST_SEND, diag_tickTime];
uiNamespace setVariable [MCC_ST_UI_MODE, MCC_ST_MODE_NONE];
uiNamespace setVariable [MCC_ST_UI_FIRE_OPEN, false];
[] call MCC_fnc_squadTerminalRefresh;

private _result = _args call _fnc;
if (!isNil "_result" && {_result isEqualTo false}) exitWith {
	[format [MCC_ST_TXT_REFUSED, _label], (([] call MCC_fnc_squadTerminalTheme) get MCC_ST_TH_BAD)] call MCC_fnc_squadTerminalStatus;
	false
};

[format [MCC_ST_TXT_SENT, _label, mapGridPosition _target], (([] call MCC_fnc_squadTerminalTheme) get MCC_ST_TH_OK)] call MCC_fnc_squadTerminalStatus;
true
