/* ----------------------------------------------------------------------------
Function: GAIA_fnc_airCanSupport

Description:
	Can this GAIA air group fly air support right now? Alive leader in a live
	aircraft that can fire, has real ammo and enough fuel, no player in the
	group, no transport order, no LAMBS task waypoint, not flying home to
	rearm and not borrowed by a medevac / air evac (MCC_medevacCrew). Used by GAIA_fnc_airSupport and by player fire support requests.

Parameters:
	0: GROUP

Returns:
	BOOL

Example:
	private _air = _groups select {[_x] call GAIA_fnc_airCanSupport};
---------------------------------------------------------------------------- */
#include "..\gaiaDefines.hpp"

params [["_grp", grpNull, [grpNull]]];

if (isNull _grp) exitWith {false};

private _veh = vehicle leader _grp;
alive leader _grp
&& {_veh isKindOf "Air"}
&& {alive _veh}
&& {!(_veh getVariable ["MCC_medevacCrew", false])}
// Transport helicopters wait for medevac, air evac and transport calls; they never fly CAS
&& {!([_veh] call GAIA_fnc_isTransportHeli)}
&& {canFire _veh}
&& {[_veh] call GAIA_fnc_airHasAmmo}
&& {fuel _veh > GAIA_AIR_MIN_FUEL}
&& {((units _grp) findIf {isPlayer _x}) < 0}
&& {((_grp getVariable ["GAIA_Order", ""]) find "Transport") < 0}
&& {(_grp getVariable ["GAIA_Order", ""]) != GAIA_AIR_RTB_ORDER}
&& {!([_grp] call GAIA_fnc_hasLambsWaypoint)}
