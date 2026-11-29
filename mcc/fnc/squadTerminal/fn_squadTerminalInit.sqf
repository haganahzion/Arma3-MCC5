/*
	MCC_fnc_squadTerminalInit  (postInit, players)
	Adds the ways to open the Squad Terminal: a CBA keybind (default Ctrl+T) and, in single player,
	an ACE self-interaction entry when ACE is loaded, else an action menu entry on the player's unit.
	The keybind is added in multiplayer too, so pressing it there says the terminal is single player only.
	Params: none
	Returns: nothing
*/
#include "squadTerminalDefines.hpp"

if (!hasInterface) exitWith {};

if (!isNil "CBA_fnc_addKeybind") then {
	[MCC_ST_KEY_MOD, MCC_ST_KEY_ID, [MCC_ST_TXT_NAME, MCC_ST_TXT_KEY_TIP], {
		[] call MCC_fnc_squadTerminalOpen
	}, {}, MCC_ST_KEY_DEFAULT, false] call CBA_fnc_addKeybind;
};

if (isMultiplayer) exitWith {};

if (isClass (configFile >> "CfgPatches" >> "ace_interact_menu")) then {
	private _action = [MCC_ST_ACE_ACTION_ID, MCC_ST_TXT_NAME, MCC_ST_ACE_ICON,
		{[] call MCC_fnc_squadTerminalOpen},
		{params ["", "_player"]; [_player] call MCC_fnc_squadTerminalAllowed}
	] call ace_interact_menu_fnc_createAction;
	["CAManBase", 1, ["ACE_SelfActions"], _action, true] call ace_interact_menu_fnc_addActionToClass;
} else {
	// Keep one action on whatever unit the player controls (respawn, team switch)
	["unit", {
		params [["_newUnit", objNull, [objNull]], ["_oldUnit", objNull, [objNull]]];
		if (!isNull _oldUnit) then {
			private _id = _oldUnit getVariable [MCC_ST_ACTION_VAR, -1];
			if (_id >= 0) then {_oldUnit removeAction _id};
			_oldUnit setVariable [MCC_ST_ACTION_VAR, nil];
		};
		if (!isNull _newUnit && {(_newUnit getVariable [MCC_ST_ACTION_VAR, -1]) < 0}) then {
			private _id = _newUnit addAction [
				MCC_ST_TXT_NAME,
				{[] call MCC_fnc_squadTerminalOpen},
				nil, MCC_ST_ACTION_PRIORITY, false, true, "",
				"_this isEqualTo _target && {[_this] call MCC_fnc_squadTerminalAllowed}"
			];
			_newUnit setVariable [MCC_ST_ACTION_VAR, _id];
		};
	}, true] call CBA_fnc_addPlayerEventHandler;
};
