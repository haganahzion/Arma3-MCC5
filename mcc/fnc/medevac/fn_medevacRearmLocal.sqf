/*
	MCC_fnc_medevacRearmLocal
	Runs where the unit is local: gives the unit the loadout it had at pickup with every magazine full
	(weapons' loaded magazines and magazines in uniform, vest and backpack). Only accepts calls from the
	server or from this machine.
	Params:
		0: OBJECT - unit
		1: ARRAY  - loadout from getUnitLoadout at pickup ([] = the unit's current loadout)
	Returns: nothing
	Example: [_unit, _loadout] remoteExec ["MCC_fnc_medevacRearmLocal", _unit];
*/
#include "medevacDefines.hpp"

params [["_unit", objNull, [objNull]], ["_loadout", [], [[]]]];

if !(MEDEVAC_FROM_SERVER) exitWith {};
if (isNull _unit || {!local _unit} || {!alive _unit}) exitWith {};
if (count _loadout < MEDEVAC_LOADOUT_SIZE) then {_loadout = getUnitLoadout _unit};
if (count _loadout < MEDEVAC_LOADOUT_SIZE) exitWith {};

private _cfgMags = configFile >> "CfgMagazines";
private _fnc_full = {
	params ["_mag"];
	private _count = getNumber (_cfgMags >> _mag >> "count");
	[_count, 1] select (_count < 1)
};

//Weapons: [weapon, muzzle, pointer, optic, [magazine, ammo], [second magazine, ammo], bipod]
{
	private _weapon = _loadout select _x;
	if (_weapon isEqualType [] && {count _weapon > MEDEVAC_LOADOUT_MAG2}) then {
		{
			private _mag = _weapon select _x;
			if (_mag isEqualType [] && {count _mag == 2} && {(_mag select 0) isEqualType ""} && {(_mag select 0) != ""}) then {
				_mag set [1, [_mag select 0] call _fnc_full];
			};
		} forEach [MEDEVAC_LOADOUT_MAG1, MEDEVAC_LOADOUT_MAG2];
	};
} forEach MEDEVAC_LOADOUT_WEAPONS;

//Containers: [class, [[item, count] or [magazine, count, ammo], ...]]
{
	private _container = _loadout select _x;
	if (_container isEqualType [] && {count _container == 2} && {(_container select 1) isEqualType []}) then {
		{
			if (_x isEqualType [] && {count _x == 3} && {(_x select 0) isEqualType ""} && {isClass (_cfgMags >> (_x select 0))}) then {
				_x set [2, [_x select 0] call _fnc_full];
			};
		} forEach (_container select 1);
	};
} forEach MEDEVAC_LOADOUT_CONTAINERS;

_unit setUnitLoadout _loadout;
