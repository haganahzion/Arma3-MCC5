/*
	MCC_fnc_medevacGaiaLoop
	Server: background loop. AI leaders of GAIA groups call a medevac when a soldier of the group is
	unconscious or badly hurt and no enemy is close to him. Cooldown, one helicopter per area and the per side
	limit are checked by MCC_fnc_medevacValidate. Started once by MCC_fnc_medevacInit; run with spawn.
	Params: none
	Returns: nothing
	Example: [] spawn MCC_fnc_medevacGaiaLoop;
*/
#include "medevacDefines.hpp"

if (!isServer) exitWith {};

while {true} do {
	sleep MEDEVAC_GAIA_INTERVAL;

	if (
		(missionNamespace getVariable [MEDEVAC_SET_ENABLED, true])
		&& {missionNamespace getVariable [MEDEVAC_SET_GAIA, true]}
		&& {!isNil "GAIA_fnc_getGroups"}
	) then {
		{
			private _grp = _x;
			private _leader = leader _grp;
			if (
				alive _leader
				&& {!isPlayer _leader}
				&& {(side _grp) in MEDEVAC_SIDES}
				&& {time >= (_grp getVariable [MEDEVAC_VAR_GROUP_NEXT, 0])}
				&& {([_leader] call MCC_fnc_medevacWoundState) != MEDEVAC_STATE_UNCONSCIOUS}
			) then {
				private _wounded = (units _grp) select {
					private _state = [_x] call MCC_fnc_medevacWoundState;
					// ROS AI Revive: its medics get the first go; only call after MEDEVAC_ROS_GRACE seconds down
					private _rosWaiting = false;
					if (MEDEVAC_ROS_LOADED) then {
						if (_state == MEDEVAC_STATE_OK) then {
							_x setVariable [MEDEVAC_VAR_DOWN_SINCE, nil];
						} else {
							private _since = _x getVariable [MEDEVAC_VAR_DOWN_SINCE, -1];
							if (_since < 0) then {_since = time; _x setVariable [MEDEVAC_VAR_DOWN_SINCE, time]};
							_rosWaiting = (time - _since) < MEDEVAC_ROS_GRACE || {MEDEVAC_ROS_BUSY(_x)};
						};
					};
					isNull objectParent _x
					&& {!(_x getVariable [MEDEVAC_VAR_ASSIGNED, false])}
					&& {_state > MEDEVAC_STATE_OK}
					&& {!_rosWaiting}
				};
				if (_wounded isNotEqualTo []) then {
					private _woundedPos = getPosATL (_wounded select 0);
					if !([_woundedPos, side _grp, MEDEVAC_ENEMY_CLOSE] call MCC_fnc_medevacEnemyNear) then {
						[_woundedPos, side _grp, _leader] call MCC_fnc_medevacRequest;
					};
				};
			};
		} forEach ([] call GAIA_fnc_getGroups);
	};
};
