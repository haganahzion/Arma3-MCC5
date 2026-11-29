/*
	MCC_fnc_airCalloutsClient  (postInit, players)
	Shows the ground callouts (MCC_fnc_airCalloutsBuild) to pilots and gunners of armed aircraft:
	a red (urgent) or yellow (semi urgent) marker on each spotted enemy position, in the world with
	what it is and how far it is, and on the map. A new urgent callout is also read out in chat with
	its grid. Works for the unit you are remote controlling in Zeus too.
	Nothing is drawn unless you sit in a crew seat of an armed aircraft.
*/
#include "airCalloutsDefines.hpp"

if (!hasInterface) exitWith {};

localNamespace setVariable ["MCC_airCalloutLabels", createHashMapFromArray MCC_CALLOUT_LABELS];

addMissionEventHandler ["Draw3D", {
	private _list = call MCC_fnc_airCalloutsActive;
	if (_list isEqualTo []) exitWith {};
	private _from = vehicle (call MCC_fnc_airCalloutsUnit);
	{
		_x params ["_pos", "_urgency", "_class"];
		private _color = [MCC_CALLOUT_YELLOW_COLOR, MCC_CALLOUT_RED_COLOR] select (_urgency == MCC_CALLOUT_URGENT);
		drawIcon3D [
			MCC_CALLOUT_ICON, _color,
			[_pos select 0, _pos select 1, MCC_CALLOUT_HEIGHT],
			MCC_CALLOUT_ICON_SIZE_3D, MCC_CALLOUT_ICON_SIZE_3D, 0,
			[_class, _from distance2D _pos] call MCC_fnc_airCalloutsText,
			2, MCC_CALLOUT_TEXT_SIZE_3D, "PuristaMedium", "center", true
		];
	} forEach _list;
}];

// Map: drawn on the main map control once the map is open
addMissionEventHandler ["Map", {
	params ["_open"];
	if (!_open || {!isNil "MCC_airCalloutsMapEH"}) exitWith {};
	private _ctrl = (findDisplay 12) displayCtrl 51;
	if (isNull _ctrl) exitWith {};
	MCC_airCalloutsMapEH = _ctrl ctrlAddEventHandler ["Draw", {
		params ["_map"];
		private _list = call MCC_fnc_airCalloutsActive;
		if (_list isEqualTo []) exitWith {};
		private _from = vehicle (call MCC_fnc_airCalloutsUnit);
		{
			_x params ["_pos", "_urgency", "_class"];
			private _color = [MCC_CALLOUT_YELLOW_COLOR, MCC_CALLOUT_RED_COLOR] select (_urgency == MCC_CALLOUT_URGENT);
			_map drawIcon [
				MCC_CALLOUT_ICON, _color, _pos,
				MCC_CALLOUT_ICON_SIZE_MAP, MCC_CALLOUT_ICON_SIZE_MAP, 0,
				[_class, _from distance2D _pos] call MCC_fnc_airCalloutsText,
				1, 0.05, "PuristaMedium", "right"
			];
		} forEach _list;
	}];
}];

// Chat: read out each new urgent callout once while you fly
[] spawn {
	private _told = [];
	while {true} do {
		sleep (MCC_CALLOUT_INTERVAL / 2);
		// Squad leaders tell the server what their group sees: the server can't read what
		// player-led groups know, so without this a squad of players would never call anything out
		if (missionNamespace getVariable ["MCC_airCallouts", true] && {leader group player == player} && {!isServer}) then {
			[group player] call GAIA_fnc_reportTargets;
		};
		private _list = call MCC_fnc_airCalloutsActive;
		private _now = (_list select {(_x select 1) == MCC_CALLOUT_URGENT}) apply {_x select 0};
		{
			_x params ["_pos", "_urgency", "_class"];
			if (_urgency == MCC_CALLOUT_URGENT && {!(_pos in _told)}) then {
				private _label = (localNamespace getVariable "MCC_airCalloutLabels") getOrDefault [_class, "ENEMY"];
				systemChat format ["Ground team: urgent, %1 at grid %2", toLower _label, mapGridPosition _pos];
			};
		} forEach _list;
		_told = _now;
	};
};
