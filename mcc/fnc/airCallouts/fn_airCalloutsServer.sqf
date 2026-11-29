/*
	MCC_fnc_airCalloutsServer  (postInit, server)
	Every MCC_CALLOUT_INTERVAL seconds builds the pilot callouts for each side that has players
	(MCC_fnc_airCalloutsBuild). Does nothing while the MCC_airCallouts setting is off.
*/
#include "airCalloutsDefines.hpp"

if (!isServer) exitWith {};

[] spawn {
	while {true} do {
		sleep MCC_CALLOUT_INTERVAL;
		if (missionNamespace getVariable ["MCC_airCallouts", true]) then {
			private _sides = [];
			{_sides pushBackUnique (side group _x)} forEach (allPlayers - (entities "HeadlessClient_F"));
			{
				if (_x in [west, east, independent]) then {[_x] call MCC_fnc_airCalloutsBuild};
			} forEach _sides;
		};
	};
};
