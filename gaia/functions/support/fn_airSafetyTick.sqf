/* ----------------------------------------------------------------------------
Function: GAIA_fnc_airSafetyTick

Description:
	Fast danger close check for GAIA aircraft between two GAIA cycles (server,
	called by GAIA_fnc_perFrame every GAIA_AIR_SAFETY_INTERVAL seconds). An
	aircraft attacking a spot (air support fight or a normal attack order) where
	friendlies have come within MCC_GAIA_AIR_DANGERCLOSE of every enemy there
	(GAIA_fnc_airFightSafe) holds off at once (GAIA_fnc_airHold). A spot a player
	asked for is checked at the spot with MCC_GAIA_AIR_DANGERCLOSE_PLAYER. The next GAIA cycle gives it a safe fight or its normal
	orders back (GAIA_fnc_airSupport).

Parameters:
	none

Returns:
	NUMBER - aircraft told to hold off
---------------------------------------------------------------------------- */
#include "..\gaiaDefines.hpp"

if (!isServer) exitWith {0};
if !(missionNamespace getVariable ["MCC_GAIA_AIR_SUPPORT", true]) exitWith {0};

private _playerDanger = missionNamespace getVariable ["MCC_GAIA_AIR_DANGERCLOSE_PLAYER", GAIA_AIR_DANGERCLOSE_PLAYER_DEFAULT];
private _held = 0;
{
	private _grp = _x;
	private _veh = vehicle leader _grp;
	if (alive leader _grp && {_veh isKindOf "Air"} && {((units _grp) findIf {isPlayer _x}) < 0}) then {
		private _order = _grp getVariable ["GAIA_Order", ""];
		private _target = switch (_order) do {
			case GAIA_AIR_ORDER: {_grp getVariable ["GAIA_airTarget", []]};
			case "DoAttack": {_grp getVariable ["GAIA_OrderPosition", []]};
			default {[]};
		};
		if (
			_target isEqualType []
			&& {count _target >= 2}
			&& {
				private _forced = (_grp getVariable [GAIA_AIR_FORCED_VAR, []]) param [0, []];
				if (_forced isEqualTo _target) then {
					[_target, side _grp, _playerDanger, _veh] call GAIA_fnc_friendlyNear
				} else {
					!([_target, side _grp, -1, _veh] call GAIA_fnc_airFightSafe)
				}
			}
			&& {[_grp, _target] call GAIA_fnc_airHold}
		) then {_held = _held + 1};
	};
} forEach ([] call GAIA_fnc_getGroups);

_held
