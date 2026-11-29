/*
	MCC_fnc_resupplyUnitNeeds
	True when a soldier is hurt, is low on spare magazines for his primary weapon (fewer than the target),
	or carries a magazine that is not full.
	Params:
		0: OBJECT - unit
		1: NUMBER - spare primary magazines wanted
	Returns: BOOL
	Example: if ([_unit, 6] call MCC_fnc_resupplyUnitNeeds) then {...};
*/
#include "resupplyDefines.hpp"

params [["_unit", objNull, [objNull]], ["_target", RESUPPLY_PRIMARY_TARGET, [0]]];

if (!alive _unit) exitWith {false};
if (damage _unit > 0 || {lifeState _unit == "INCAPACITATED"}) exitWith {true};
if (RESUPPLY_ACE_MEDICAL && {(_unit getVariable ["ace_medical_bloodVolume", RESUPPLY_ACE_BLOOD_FULL]) < RESUPPLY_ACE_BLOOD_FULL}) exitWith {true};

private _weapon = primaryWeapon _unit;
private _compatible = [_weapon] call MCC_fnc_resupplyWeaponMags;
if (_compatible isNotEqualTo [] && {({(toLower _x) in _compatible} count (magazines _unit)) < _target}) exitWith {true};

//A magazine (loaded or carried) that is not full
private _cfgMags = configFile >> "CfgMagazines";
((magazinesAmmoFull _unit) findIf {
	_x params ["_mag", "_ammo"];
	_ammo < getNumber (_cfgMags >> _mag >> "count")
}) >= 0
