/*
	MCC_fnc_medevacFindHeli
	Server: picks one of the side's helicopters already in the mission (placed in Eden or Zeus) for a
	medevac or air evac. It must be alive, able to move, fuelled, not on another job (medevac, air evac,
	MCC Evac, CAS, GAIA air support or transport), not locked by the mission, have no player in it, not be
	a drone, and have enough free cargo seats. A crewed helicopter must be flown by AI the server owns; an
	empty one must stand on the ground and be owned by the server.
	The side is its crew's side, for an empty one its config side (or the side of a friendly base it
	stands in). Closest to the pickup first, armed ones preferred.
	Params:
		0: SIDE   - side
		1: ARRAY  - pickup position
		2: NUMBER - free cargo seats needed
	Returns: OBJECT - helicopter, objNull when none fits
	Example: private _heli = [west, _pos, 4] call MCC_fnc_medevacFindHeli;
*/
#include "medevacDefines.hpp"

params [["_side", sideUnknown, [west]], ["_pos", [], [[]]], ["_seats", 1, [0]]];

if (_pos isEqualTo []) exitWith {objNull};

private _bases = missionNamespace getVariable [MEDEVAC_BASES_VAR, []];
private _fnc_heliSide = {
	params ["_heli"];
	private _crew = (crew _heli) select {alive _x};
	if (_crew isNotEqualTo []) exitWith {side group (_crew select 0)};
	private _cfgSide = MEDEVAC_CONFIG_SIDES param [getNumber (configOf _heli >> "side"), civilian];
	if (_cfgSide in MEDEVAC_SIDES) exitWith {_cfgSide};
	private _baseIndex = _bases findIf {(_heli distance2D (_x select 0)) < (_x select 1)};
	if (_baseIndex >= 0) exitWith {(_bases select _baseIndex) select 2};
	sideUnknown
};

private _fnc_isArmed = {
	params ["_heli"];
	((allTurrets [_heli, false]) findIf {
		private _cfg = [_heli, _x] call BIS_fnc_turretConfig;
		getNumber (_cfg >> "isCopilot") != 1 && {((getArray (_cfg >> "weapons")) select {!(_x in MEDEVAC_IGNORE_WEAPONS)}) isNotEqualTo []}
	}) >= 0
};

private _candidates = [];
{
	private _heli = _x;
	private _crew = (crew _heli) select {alive _x};
	private _driver = driver _heli;
	private _grp = group _driver;
	if (
		_heli isKindOf "Helicopter"
		&& {alive _heli}
		&& {canMove _heli}
		&& {fuel _heli >= MEDEVAC_MIN_FUEL}
		&& {!unitIsUAV _heli}
		&& {!(_heli getVariable [MEDEVAC_VAR_CREW, false])}
		&& {isNil {_heli getVariable MEDEVAC_VAR_EVAC_START}}
		&& {(locked _heli) < MEDEVAC_MISSION_LOCKED}
		&& {_heli getVariable ["MCC_casDone", true]}
		&& {(_crew findIf {isPlayer _x}) < 0}
		&& {([_heli] call _fnc_heliSide) == _side}
		&& {count ((fullCrew [_heli, "cargo", true]) select {isNull (_x select 0)}) >= _seats}
		&& {
			if (_crew isEqualTo []) then {
				local _heli && {isTouchingGround _heli || {((getPosATL _heli) select 2) < MEDEVAC_LOW_HEIGHT}}
			} else {
				alive _driver
				&& {local _driver}
				&& {!((_grp getVariable ["GAIA_Order", ""]) in MEDEVAC_GAIA_BUSY_ORDERS)}
				&& {!(_grp getVariable [MEDEVAC_VAR_NO_GAIA, false]) || {isTouchingGround _heli}}
			}
		}
	) then {
		// Transports waiting in the pool (MCC_transportPool, set by GAIA_fnc_autoAir) go before other aircraft
		private _score = (_heli distance2D _pos)
			- ([0, MEDEVAC_ARMED_BONUS] select ([_heli] call _fnc_isArmed))
			- ([0, MEDEVAC_POOL_BONUS] select (_heli getVariable ["MCC_transportPool", false]));
		_candidates pushBack [_score, _heli];
	};
} forEach (vehicles select {_x isKindOf "Helicopter"});

if (_candidates isEqualTo []) exitWith {objNull};
_candidates sort true;
(_candidates select 0) select 1
