/* ----------------------------------------------------------------------------
Function: GAIA_fnc_airFightSafe

Description:
	Air danger close check for a whole fight (server). A fight's stored position is
	where its first enemy was seen and can be far from where the enemies are now,
	so the check is made at the enemies themselves: the fight is safe to attack when
	at least one enemy the side knows of in it (within MCC_GAIA_CA_SIZE) has no
	friendly within the radius (GAIA_fnc_friendlyNear). Only the
	GAIA_AIR_SAFE_ENEMIES enemies closest to the fight's position are looked at.
	With no known enemy in it, the fight's position itself is checked.

Parameters:
	0: ARRAY  - fight (CA) position
	1: SIDE   - side that wants to attack
	2: NUMBER - (optional) radius in meters, default setting MCC_GAIA_AIR_DANGERCLOSE
	3: OBJECT - (optional) vehicle to leave out (the attacking aircraft)

Returns:
	BOOL - true when the aircraft may attack

Example:
	if ([_caPos, east] call GAIA_fnc_airFightSafe) then {...};
---------------------------------------------------------------------------- */
#include "..\gaiaDefines.hpp"

params [["_caPos", [], [[]]], ["_side", sideUnknown, [west]], ["_radius", -1, [0]], ["_ignore", objNull, [objNull]]];

if (count _caPos < 2) exitWith {false};

private _suffix = [_side] call GAIA_fnc_sideSuffix;
private _infoVar = GAIA_TARGET_INFO_VAR + _suffix;
private _caSize = missionNamespace getVariable ["MCC_GAIA_CA_SIZE", 200];

private _enemyPos = [];
{
	private _info = _x getVariable [_infoVar, []];
	if (alive _x && {count _info > 1}) then {
		private _p = _info select 1;
		if (_p isEqualType [] && {count _p >= 2} && {(_p distance2D _caPos) < _caSize}) then {_enemyPos pushBack _p};
	};
} forEach (missionNamespace getVariable [GAIA_KNOWN_TARGETS_VAR + _suffix, []]);

if (_enemyPos isEqualTo []) exitWith {!([_caPos, _side, _radius, _ignore] call GAIA_fnc_friendlyNear)};

_enemyPos = [_enemyPos, [], {_x distance2D _caPos}, "ASCEND"] call BIS_fnc_sortBy;
((_enemyPos select [0, GAIA_AIR_SAFE_ENEMIES]) findIf {!([_x, _side, _radius, _ignore] call GAIA_fnc_friendlyNear)}) > -1
