/*
	MCC_fnc_squadTerminalBuild  (players, every MCC_ST_REFRESH seconds while the terminal is open)
	Rebuilds the lists the map Draw handler draws from, so nothing is searched every frame:
		friendly groups of the player's side (icon by type, callsign and leader name)
		the player's own squad (members and leader)
		enemies the side knows about, at the position the side knows (never the true position):
			GAIA target info of the side (GAIA_KNOWN_TARGETS_<suffix>, info position)
			what every friendly leader and the player know (nearTargets perceived position and type)
			pilot callouts of the side (MCC_airCallouts_<suffix>)
		friendly bases of the side (MCC_friendlyBases)
		support calls of the side in progress (MCC_supportActive_<suffix>), on the map and in the panel
	Also updates the clock and the contact count, and closes the terminal when the player can't use it.
	Params: none
	Returns: nothing
*/
#include "squadTerminalDefines.hpp"
#include "..\airCallouts\airCalloutsDefines.hpp"

private _display = uiNamespace getVariable [MCC_ST_UI_DISPLAY, displayNull];
if (isNull _display) exitWith {
	private _pfh = uiNamespace getVariable [MCC_ST_UI_PFH, -1];
	if (_pfh >= 0) then {[_pfh] call CBA_fnc_removePerFrameHandler};
	uiNamespace setVariable [MCC_ST_UI_PFH, nil];
};
if !([player] call MCC_fnc_squadTerminalAllowed) exitWith {_display closeDisplay 2};

private _player = player;
private _squadGroup = group _player;
private _side = side _squadGroup;
private _sideColor = [_side] call MCC_fnc_squadTerminalSideColor;
private _maxAge = (missionNamespace getVariable [MCC_ST_SETTING_AGE, MCC_ST_DEFAULT_AGE]) max 1;
// Support call icons: vanilla marker icons from config, the heal picture for medevac when it exists
private _iconFire = getText (configFile >> "CfgMarkers" >> "mil_destroy" >> "icon");
if (_iconFire == "") then {_iconFire = MCC_ST_ICON_CURSOR};
private _iconPickup = getText (configFile >> "CfgMarkers" >> "mil_pickup" >> "icon");
if (_iconPickup == "") then {_iconPickup = MCC_ST_ICON_PICKUP};
private _iconHeal = [_iconPickup, MCC_ST_ICON_HEAL] select (fileExists MCC_ST_ICON_HEAL);
private _iconResupply = switch (true) do {
	case (fileExists MCC_ST_ICON_REARM): {MCC_ST_ICON_REARM};
	case (fileExists MCC_ST_ICON_TRUCK): {MCC_ST_ICON_TRUCK};
	default {_iconPickup};
};
private _suffix = if (isNil MCC_ST_FNC_SUFFIX) then {""} else {[_side] call GAIA_fnc_sideSuffix};

// Friendly groups: [leader, icon, label, colour]; own squad: [leader, icon, label, members]
private _friendly = [];
private _squad = [];
private _observers = [_player];
{
	private _group = _x;
	private _units = (units _group) select {alive _x};
	if (_units isNotEqualTo []) then {
		private _leader = leader _group;
		if (!alive _leader) then {_leader = _units select 0};
		_observers pushBackUnique _leader;
		private _icon = [MCC_ST_FRIENDLY_PREFIX, [vehicle _leader] call MCC_fnc_squadTerminalUnitType] call MCC_fnc_squadTerminalIcon;
		private _label = format ["%1  %2", groupId _group, name _leader];
		if (_group isEqualTo _squadGroup) then {
			_squad = [_leader, _icon, _label, _units];
		} else {
			_friendly pushBack [_leader, _icon, _label, _sideColor];
		};
	};
} forEach (groups _side);

// Enemies the side knows, keyed by hashValue of the object (objects can't be hashmap keys): [known position, age in seconds, icon]
private _known = createHashMap;
private _fnc_addKnown = {
	params ["_obj", "_pos", "_age", "_type"];
	private _key = hashValue _obj;
	private _old = _known getOrDefault [_key, []];
	if (_old isEqualTo [] || {(_old select 1) > _age}) then {
		_known set [_key, [_pos, _age, [MCC_ST_ENEMY_PREFIX, [_type] call MCC_fnc_squadTerminalUnitType] call MCC_fnc_squadTerminalIcon]];
	};
};

if (_suffix != "") then {
	private _infoVar = MCC_ST_GAIA_INFO_VAR + _suffix;
	{
		private _info = _x getVariable [_infoVar, []];
		if (count _info >= 2 && {alive _x}) then {
			private _age = time - (_info select 0);
			if (_age < _maxAge) then {[_x, _info select 1, _age, typeOf _x] call _fnc_addKnown};
		};
	} forEach ((missionNamespace getVariable [MCC_ST_GAIA_KNOWN_VAR + _suffix, []]) select {!isNull _x});
};

{
	private _observer = _x;
	{
		_x params ["_pos", "_type", "_tSide", "", "_obj", "_accuracy"];
		if (
			!isNull _obj
			&& {_tSide != _side}
			&& {(_tSide getFriend _side) < MCC_ST_ENEMY_FRIENDSHIP}
			&& {_accuracy < MCC_ST_MAX_ACCURACY}
			&& {alive _obj}
			&& {!captive _obj}
		) then {
			private _age = (time - ((_observer targetKnowledge _obj) select 2)) max 0;
			if (_age < _maxAge) then {[_obj, _pos, _age, _type] call _fnc_addKnown};
		};
	} forEach (_observer nearTargets MCC_ST_SCAN_RANGE);
} forEach _observers;

// Enemy draw list: [position, icon, colour faded by age]
private _enemy = values _known apply {
	_x params ["_pos", "_age", "_icon"];
	private _color = +MCC_ST_COLOR_ENEMY;
	_color set [3, 1 - (1 - MCC_ST_MIN_ALPHA) * ((_age / _maxAge) min 1)];
	[_pos, _icon, _color]
};

// Pilot callouts: [position, label]
private _callouts = [];
if (_suffix != "") then {
	{
		_x params [["_pos", [], [[]]], "", ["_class", "", [""]]];
		if (_pos isNotEqualTo []) then {
			private _labelIndex = MCC_CALLOUT_LABELS findIf {(_x select 0) == _class};
			_callouts pushBack [_pos, ["", (MCC_CALLOUT_LABELS select _labelIndex) select 1] select (_labelIndex > -1)];
		};
	} forEach (missionNamespace getVariable [MCC_CALLOUT_VAR + _suffix, []]);
};

// Friendly bases: [position, radius]
private _bases = [];
{
	_x params [["_pos", [], [[], objNull]], ["_radius", 0, [0]], ["_baseSide", sideUnknown, [sideUnknown]]];
	if (_baseSide isEqualTo _side && {_pos isNotEqualTo []}) then {
		if (_pos isEqualType objNull) then {_pos = getPosASL _pos};
		_bases pushBack [_pos, _radius];
	};
} forEach (missionNamespace getVariable [MCC_ST_BASES_VAR, []]);

private _theme = [] call MCC_fnc_squadTerminalTheme;
private _upper = _theme get MCC_ST_TH_UPPER;
private _fnc_case = {[_this, toUpper _this] select _upper};

// Support calls in progress: map [position, icon, colour, label], panel rows "TYPE  grid  status"
private _support = [];
private _rows = [];
if (_suffix != "") then {
	{
		_x params [["_id", "", [""]], ["_type", "", [""]], ["_pos", [], [[]]], ["_status", "", [""]]];
		if (count _pos >= 2 && {_status != ""}) then {
			private _style = switch (_type) do {
				case MCC_ST_SUPPORT_MEDEVAC: {[_iconHeal, MCC_ST_COLOR_MEDEVAC_CALL]};
				case MCC_ST_SUPPORT_AIREVAC: {[_iconPickup, MCC_ST_COLOR_AIREVAC_CALL]};
				case MCC_ST_SUPPORT_RESUPPLY: {[_iconResupply, MCC_ST_COLOR_RESUPPLY_CALL]};
				default {[_iconFire, MCC_ST_COLOR_FIRE_CALL]};
			};
			_style params ["_icon", "_color"];
			_support pushBack [_pos, _icon, _color, format [MCC_ST_TXT_CALL_LABEL, _type, _status]];
			_rows pushBack format ["<t color='%1'>%2</t>", _color call BIS_fnc_colorRGBAtoHTML, (format [MCC_ST_TXT_CALL_ROW, _type, mapGridPosition _pos, _status]) call _fnc_case];
		};
	} forEach (missionNamespace getVariable [MCC_ST_SUPPORT_VAR + _suffix, []]);
};
private _more = count _rows - MCC_ST_SUPPORT_ROWS;
if (_more > 0) then {
	_rows resize MCC_ST_SUPPORT_ROWS;
	_rows pushBack ((format [MCC_ST_TXT_MORE_CALLS, _more]) call _fnc_case);
};
if (_rows isEqualTo []) then {_rows = [MCC_ST_TXT_NO_CALLS call _fnc_case]};
private _callsText = _rows joinString "<br/>";
(_display displayCtrl MCC_ST_IDC_CALLS) ctrlSetStructuredText parseText format [
	"<t size='%1' font='%2' color='%3'>%4</t>", MCC_ST_TEXT_CALLS, _theme get MCC_ST_TH_FONT_MONO, _theme get MCC_ST_TH_HEX_DIM, _callsText
];

uiNamespace setVariable [MCC_ST_UI_FRIENDLY, _friendly];
uiNamespace setVariable [MCC_ST_UI_SUPPORT, _support];
uiNamespace setVariable [MCC_ST_UI_SQUAD, _squad];
uiNamespace setVariable [MCC_ST_UI_ENEMY, _enemy];
uiNamespace setVariable [MCC_ST_UI_CALLOUTS, _callouts];
uiNamespace setVariable [MCC_ST_UI_BASES, [_bases, _sideColor]];

private _countText = format [MCC_ST_TXT_COUNT, count _enemy + count _callouts];
(_display displayCtrl MCC_ST_IDC_COUNT) ctrlSetText (_countText call _fnc_case);
(_display displayCtrl MCC_ST_IDC_CLOCK) ctrlSetStructuredText parseText format [
	"<t align='right' font='%1' color='%2'>%3</t>",
	_theme get MCC_ST_TH_FONT_MONO, _theme get MCC_ST_TH_HEX_DIM,
	format [MCC_ST_TXT_CLOCK, mapGridPosition _player, [dayTime, "HH:MM"] call BIS_fnc_timeToString]
];
