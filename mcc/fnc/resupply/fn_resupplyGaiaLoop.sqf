/*
	MCC_fnc_resupplyGaiaLoop
	Server: background loop. AI leaders of GAIA groups call a supply truck when the group is low on ammo or its
	vehicles are low on fuel or ammo, the leader is on foot or in a land vehicle on land (never aircraft or
	boats), the leader is not fighting and no enemy is close. Never for groups led by
	a player (players use the Squad Terminal). Requests of a side are spaced by RESUPPLY_GAIA_SIDE_GAP; base,
	cooldown, one truck per area and the per side limit are checked by MCC_fnc_resupplyRequest.
	Started once by MCC_fnc_resupplyInit; run with spawn.
	Params: none
	Returns: nothing
	Example: [] spawn MCC_fnc_resupplyGaiaLoop;
*/
#include "resupplyDefines.hpp"

if (!isServer) exitWith {};

while {true} do {
	sleep RESUPPLY_GAIA_INTERVAL;

	if (
		(missionNamespace getVariable [RESUPPLY_SET_ENABLED, true])
		&& {missionNamespace getVariable [RESUPPLY_SET_GAIA, true]}
		&& {!isNil "GAIA_fnc_getGroups"}
		&& {(missionNamespace getVariable [RESUPPLY_BASES_VAR, []]) isNotEqualTo []}
	) then {
		private _sideNext = missionNamespace getVariable [RESUPPLY_SIDE_NEXT_VAR, createHashMap];
		{
			private _grp = _x;
			private _side = side _grp;
			private _leader = leader _grp;
			if (
				alive _leader
				&& {!isPlayer _leader}
				&& {_side in RESUPPLY_SIDES}
				&& {time >= (_sideNext getOrDefault [str _side, 0])}
				&& {time >= (_grp getVariable [RESUPPLY_VAR_GROUP_NEXT, 0])}
				&& {!(_grp getVariable [RESUPPLY_VAR_NO_GAIA, false])}
				&& {behaviour _leader != "COMBAT"}
				&& {lifeState _leader != "INCAPACITATED"}
				&& {isNull objectParent _leader || {(objectParent _leader) isKindOf RESUPPLY_LAND_KIND}}
				&& {!surfaceIsWater (getPosATL _leader)}
				&& {[_grp] call MCC_fnc_resupplyGroupNeeds}
				&& {!([getPosATL _leader, _side, RESUPPLY_ENEMY_CLOSE] call MCC_fnc_medevacEnemyNear)}
			) then {
				if ([getPosATL _leader, _side, _leader] call MCC_fnc_resupplyRequest) then {
					_sideNext set [str _side, time + RESUPPLY_GAIA_SIDE_GAP];
				};
			};
		} forEach ([] call GAIA_fnc_getGroups);
		missionNamespace setVariable [RESUPPLY_SIDE_NEXT_VAR, _sideNext];
	};
};
