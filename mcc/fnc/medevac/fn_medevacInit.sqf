/*
	MCC_fnc_medevacInit
	Starts the medevac background loops once per machine: the GAIA leader request loop on the server and the
	"request medevac?" question for badly hurt players on clients. Called by the "Medevac" CBA setting.
	Params: none
	Returns: nothing
	Example: [] call MCC_fnc_medevacInit;
*/
#include "medevacDefines.hpp"

if (isServer) then {
	if (isNil {missionNamespace getVariable MEDEVAC_ACTIVE_VAR}) then {missionNamespace setVariable [MEDEVAC_ACTIVE_VAR, []]};
	if (isNil {missionNamespace getVariable MEDEVAC_BASES_VAR}) then {missionNamespace setVariable [MEDEVAC_BASES_VAR, []]};
	if (isNil {missionNamespace getVariable MEDEVAC_COOLDOWN_VAR}) then {missionNamespace setVariable [MEDEVAC_COOLDOWN_VAR, createHashMap]};
	if (isNil {missionNamespace getVariable MEDEVAC_GAIA_LOOP_VAR}) then {
		missionNamespace setVariable [MEDEVAC_GAIA_LOOP_VAR, true];
		[] spawn MCC_fnc_medevacGaiaLoop;
	};
};

if (hasInterface && {isNil {missionNamespace getVariable MEDEVAC_ASK_LOOP_VAR}}) then {
	missionNamespace setVariable [MEDEVAC_ASK_LOOP_VAR, true];
	[] spawn MCC_fnc_medevacAskLoop;
};
