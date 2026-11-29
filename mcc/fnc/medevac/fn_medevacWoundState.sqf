/*
	MCC_fnc_medevacWoundState
	How badly a unit is hurt, for ACE3 medical, the MCC medic system and vanilla.
	Params:
		0: OBJECT - unit
	Returns: NUMBER - 0 fine or dead, 1 badly hurt but awake, 2 unconscious
	Example: if (([_unit] call MCC_fnc_medevacWoundState) > 0) then {...};
*/
#include "medevacDefines.hpp"

params [["_unit", objNull, [objNull]]];

if (isNull _unit || {!alive _unit} || {!(_unit isKindOf "CAManBase")}) exitWith {MEDEVAC_STATE_OK};

if (
	lifeState _unit == "INCAPACITATED"
	|| {_unit getVariable ["ACE_isUnconscious", false]}
	|| {_unit getVariable ["MCC_medicUnconscious", false]}
) exitWith {MEDEVAC_STATE_UNCONSCIOUS};

private _severe = if (MEDEVAC_ACE_MEDICAL) then {
	((_unit getVariable ["ace_medical_bloodVolume", MEDEVAC_ACE_BLOOD_DEFAULT]) < MEDEVAC_ACE_BLOOD_SEVERE)
	|| {_unit getVariable ["ace_medical_isLimping", false]}
} else {
	(damage _unit >= MEDEVAC_DAMAGE_SEVERE) || {(_unit getHitPointDamage "HitLegs") >= MEDEVAC_LEGS_SEVERE}
};

[MEDEVAC_STATE_OK, MEDEVAC_STATE_SEVERE] select _severe
