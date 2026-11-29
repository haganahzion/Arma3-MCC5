/*
	MCC_fnc_medevacAskLoop
	Client: background loop. When this player is badly hurt but awake, on foot and not in Zeus, asks
	"Request medevac?" (MCC_fnc_medevacAsk). Asks again at most every few minutes.
	Started once by MCC_fnc_medevacInit; run with spawn.
	Params: none
	Returns: nothing
	Example: [] spawn MCC_fnc_medevacAskLoop;
*/
#include "medevacDefines.hpp"

if (!hasInterface) exitWith {};

private _next = 0;
while {true} do {
	sleep MEDEVAC_ASK_INTERVAL;

	if (
		time >= _next
		&& {missionNamespace getVariable [MEDEVAC_SET_ENABLED, true]}
		&& {missionNamespace getVariable [MEDEVAC_SET_ASK, true]}
		&& {!isNull player}
		&& {alive player}
		&& {isNull objectParent player}
		&& {isNull curatorCamera}
		&& {!isNull (findDisplay 46)}
		&& {isNil {missionNamespace getVariable MEDEVAC_ASK_EH_VAR}}
		&& {!(player getVariable [MEDEVAC_VAR_ASSIGNED, false])}
		&& {([player] call MCC_fnc_medevacWoundState) == MEDEVAC_STATE_SEVERE}
	) then {
		_next = time + MEDEVAC_ASK_REPEAT;
		[] call MCC_fnc_medevacAsk;
	};
};
