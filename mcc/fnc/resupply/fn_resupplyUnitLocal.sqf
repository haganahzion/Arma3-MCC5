/*
	MCC_fnc_resupplyUnitLocal
	Runs where the unit is local: fills every magazine of the unit's current loadout (MCC_fnc_medevacRearmLocal),
	adds spare magazines for the primary weapon and the handgun while there is room, and heals the unit
	(MCC_fnc_medevacHealLocal). Only accepts calls from the server or from this machine.
	Params:
		0: OBJECT - unit
	Returns: nothing
	Example: [_unit] remoteExec ["MCC_fnc_resupplyUnitLocal", _unit];
*/
#include "resupplyDefines.hpp"

params [["_unit", objNull, [objNull]]];

if !(RESUPPLY_FROM_SERVER) exitWith {};
if (isNull _unit || {!local _unit} || {!alive _unit}) exitWith {};

[_unit] call MCC_fnc_medevacHealLocal;
[_unit, []] call MCC_fnc_medevacRearmLocal;

//Spare magazines: the type in the weapon, else the weapon's first magazine
private _fnc_topUp = {
	params ["_weapon", "_loaded", "_target"];
	if (_weapon == "") exitWith {};
	private _compatible = [_weapon] call MCC_fnc_resupplyWeaponMags;
	if (_compatible isEqualTo []) exitWith {};
	private _mag = _loaded param [0, ""];
	if (_mag == "") then {_mag = (getArray (configFile >> "CfgWeapons" >> _weapon >> "magazines")) param [0, ""]};
	if (_mag == "") exitWith {};
	private _have = {(toLower _x) in _compatible} count (magazines _unit);
	for "_i" from (_have + 1) to _target do {
		if !(_unit canAdd _mag) exitWith {};
		_unit addMagazine _mag;
	};
};
[primaryWeapon _unit, primaryWeaponMagazine _unit, RESUPPLY_PRIMARY_TARGET] call _fnc_topUp;
[handgunWeapon _unit, handgunMagazine _unit, RESUPPLY_HANDGUN_TARGET] call _fnc_topUp;
