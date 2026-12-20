/*
	MCC_fnc_medicSogAI
	Whether SOG AI's own revive and healing looks after this unit, so the MCC medic system leaves it alone.
	True when SOG AI is loaded, the setting MCC_medicSogAI is on and the unit is in the SOG AI team's group.
	The unit's owner works it out and shares it on the unit (MCC_medicSogAIUnit), so other machines can read it.
	Params:
		0: OBJECT - unit
	Returns: BOOL
	Example: if ([_unit] call MCC_fnc_medicSogAI) exitWith {};
*/
#include "medicDefines.hpp"

params [["_unit", objNull, [objNull]]];

if (isNull _unit || {!(missionNamespace getVariable [MEDIC_SOGAI_SETTING, true])}) exitWith {false};

private _loaded = missionNamespace getVariable MEDIC_SOGAI_LOADED_VAR;
if (isNil "_loaded") then {
	_loaded = isClass (configFile >> "CfgPatches" >> MEDIC_SOGAI_PATCH);
	missionNamespace setVariable [MEDIC_SOGAI_LOADED_VAR, _loaded];
};
if (!_loaded) exitWith {false};

if !(local _unit) exitWith {_unit getVariable [MEDIC_SOGAI_UNIT_VAR, false]};

private _team = missionNamespace getVariable [MEDIC_SOGAI_TEAM_VAR, []];
if !(_team isEqualType []) then {_team = []};

private _groups = [];
{
	if (_x isEqualType objNull && {!isNull _x}) then {_groups pushBackUnique (group _x)};
} forEach _team;

private _handled = (_unit in _team) || {(group _unit) in _groups};

if (_handled isNotEqualTo (_unit getVariable [MEDIC_SOGAI_UNIT_VAR, false])) then {
	_unit setVariable [MEDIC_SOGAI_UNIT_VAR, _handled, true];
};

_handled
