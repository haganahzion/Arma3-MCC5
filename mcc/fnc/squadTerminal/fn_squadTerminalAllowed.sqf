/*
	MCC_fnc_squadTerminalAllowed  (players)
	Can this unit use the Squad Terminal now? Single player only, the MCC_squadTerminal setting on,
	the unit alive and awake and not in Zeus.
	Params:
		0: OBJECT - unit
		1: BOOL   - (optional) tell the player why not in a chat line, default false
	Returns: BOOL
*/
#include "squadTerminalDefines.hpp"

params [["_unit", objNull, [objNull]], ["_tell", false, [false]]];

private _why = switch (true) do {
	case (isMultiplayer): {MCC_ST_TXT_ONLY_SP};
	case !(missionNamespace getVariable [MCC_ST_SETTING_ON, true]): {MCC_ST_TXT_OFF};
	case (
		!alive _unit
		|| {_unit getVariable ["MCC_medicUnconscious", false]}
		|| {lifeState _unit == "INCAPACITATED"}
		|| {!isNull curatorCamera}
	): {MCC_ST_TXT_DEAD};
	default {""};
};

if (_tell && {_why != ""}) then {systemChat _why};
_why == ""
