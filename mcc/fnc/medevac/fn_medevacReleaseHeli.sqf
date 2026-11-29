/*
	MCC_fnc_medevacReleaseHeli
	Server: ends the job of a helicopter that was already in the mission (MCC_fnc_medevacTakeHeli). The units
	added for the job (pilots, gunners, medics) are deleted. Its own crew gets back its AI features, and its
	group its waypoints, behaviour, combat mode, GAIA flag and GAIA zone (a GAIA group is registered with
	GAIA again). Locks and damage are put back as they were and the helicopter is left where it is.
	Params:
		0: HASHMAP - mission
	Returns: nothing
	Example: [_m] call MCC_fnc_medevacReleaseHeli;
*/
#include "medevacDefines.hpp"

params [["_mission", createHashMap, [createHashMap]]];

private _heli = _mission getOrDefault [MV_HELI, objNull];
private _added = _mission getOrDefault [MV_ADDED, []];
private _oldCrew = (_mission getOrDefault [MV_OLD_CREW, []]) select {!isNull _x};

//Units added for the job
{
	if (!isNull _x) then {
		if (!isNull _heli && {vehicle _x == _heli}) then {_heli deleteVehicleCrew _x} else {deleteVehicle _x};
	};
} forEach _added;

//Own crew: AI features as they were
{_x setVariable [MEDEVAC_VAR_CREW, nil, true]} forEach _oldCrew;
{
	_x params ["_unit", "_features"];
	if (!isNull _unit && {alive _unit}) then {
		{
			_x params ["_feature", "_on"];
			if (_on) then {_unit enableAI _feature} else {_unit disableAI _feature};
		} forEach _features;
	};
} forEach (_mission getOrDefault [MV_OLD_AI, []]);

//Own group: waypoints, behaviour, combat mode, GAIA
(_mission getOrDefault [MV_OLD_GROUP, []]) params [
	["_grp", grpNull], ["_waypoints", []], ["_current", 0], ["_behaviour", ""], ["_combat", ""],
	"_noGaia", ["_gaiaZone", []], "_autoAir"
];
if (!isNull _grp) then {
	for "_i" from (count (waypoints _grp)) - 1 to 0 step -1 do {deleteWaypoint [_grp, _i]};
	{
		_x params ["_wpPos", "_wpType", "_wpBehaviour", "_wpSpeed", "_wpCombat", "_wpFormation", "_wpStatements", "_wpRadius", "_wpTimeout"];
		private _wp = _grp addWaypoint [_wpPos, 0];
		_wp setWaypointType _wpType;
		_wp setWaypointBehaviour _wpBehaviour;
		_wp setWaypointSpeed _wpSpeed;
		_wp setWaypointCombatMode _wpCombat;
		_wp setWaypointFormation _wpFormation;
		_wp setWaypointStatements _wpStatements;
		_wp setWaypointCompletionRadius _wpRadius;
		_wp setWaypointTimeout _wpTimeout;
	} forEach _waypoints;
	if (_current < count (waypoints _grp)) then {_grp setCurrentWaypoint [_grp, _current]};
	if (_behaviour != "") then {_grp setBehaviour _behaviour};
	if (_combat != "") then {_grp setCombatMode _combat};
	_grp setVariable [MEDEVAC_VAR_NO_GAIA, if (isNil "_noGaia") then {nil} else {_noGaia}, true];
	_grp setVariable [MEDEVAC_GAIA_AUTO_AIR_VAR, if (isNil "_autoAir") then {nil} else {_autoAir}, true];
	//Back to GAIA when it was a GAIA group
	if (_gaiaZone isNotEqualTo []) then {
		_grp setVariable [MEDEVAC_GAIA_ZONE_VAR, _gaiaZone, true];
		if (!isNil "GAIA_fnc_registerGroup") then {[_grp] call GAIA_fnc_registerGroup};
	};
};

private _tempGrp = _mission getOrDefault [MV_GROUP, grpNull];
if (!isNull _tempGrp && {_tempGrp != _grp} && {(units _tempGrp) isEqualTo []}) then {deleteGroup _tempGrp};

//The helicopter itself: locks and damage as they were (only what MCC_fnc_medevacPrepareHeli changed)
if (!isNull _heli && {alive _heli}) then {
	if (!isNil {_mission get MV_OLD_LOCK}) then {
		(_mission get MV_OLD_LOCK) params [["_lock", 0], ["_lockDriver", false]];
		{
			_x params ["_path", "_wasLocked"];
			_heli lockTurret [_path, _wasLocked];
		} forEach (_mission getOrDefault [MV_OLD_TURRET_LOCKS, []]);
		_heli lockDriver _lockDriver;
		_heli lock _lock;
	};
	private _eh = _mission getOrDefault [MV_EH, -1];
	if (_eh >= 0) then {_heli removeEventHandler ["GetIn", _eh]};
	_heli allowDamage (_mission getOrDefault [MV_OLD_DAMAGE, true]);
	if (isTouchingGround _heli && {(crew _heli) findIf {alive _x} < 0}) then {_heli engineOn false};
};
if (!isNull _heli) then {_heli setVariable [MEDEVAC_VAR_CREW, nil, true]};
