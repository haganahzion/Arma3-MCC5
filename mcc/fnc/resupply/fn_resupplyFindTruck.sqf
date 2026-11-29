/*
	MCC_fnc_resupplyFindTruck
	Server: a supply truck of a side parked at a base (inside the base radius plus RESUPPLY_BASE_TRUCK_MARGIN)
	that is free to go: alive, can move, has fuel, stands still, no player inside, not on another resupply job,
	and either empty or driven by an AI of the side who is local to the server and has no other crew with him
	(and whose group, when it is a GAIA group, has no GAIA order going on).
	Ammo trucks first, then any truck with fuel or repair cargo; nearest to the base center first.
	Params:
		0: ARRAY - base [position, radius] (MCC_fnc_resupplyNearestBase)
		1: SIDE  - side
	Returns: OBJECT - truck, objNull when none
	Example: private _truck = [_base, west] call MCC_fnc_resupplyFindTruck;
*/
#include "resupplyDefines.hpp"

params [["_base", [], [[]]], ["_side", sideUnknown, [west]]];

_base params [["_basePos", [], [[]]], ["_radius", 0, [0]]];
private _sideIndex = RESUPPLY_SIDES find _side;
if (count _basePos < 2 || {_sideIndex < 0}) exitWith {objNull};
private _sideNumber = RESUPPLY_SIDE_NUMBERS select _sideIndex;

private _fnc_cargo = {
	params ["_veh"];
	private _cfg = configOf _veh;
	private _ammo = getAmmoCargo _veh > 0 || {getNumber (_cfg >> "transportAmmo") > 0};
	private _other = getFuelCargo _veh > 0 || {getRepairCargo _veh > 0} || {getNumber (_cfg >> "transportFuel") > 0} || {getNumber (_cfg >> "transportRepair") > 0};
	[[0, 1] select _other, 2] select _ammo
};

private _found = [];
{
	private _veh = _x;
	private _crew = (crew _veh) select {alive _x};
	private _driver = driver _veh;
	private _rank = [_veh] call _fnc_cargo;
	if (
		_rank > 0
		&& {alive _veh}
		&& {canMove _veh}
		&& {fuel _veh > 0}
		&& {(speed _veh) < RESUPPLY_PARKED_SPEED}
		&& {!(_veh getVariable [RESUPPLY_VAR_BUSY, false])}
		&& {(_crew findIf {isPlayer _x}) < 0}
		&& {
			if (_crew isEqualTo []) then {
				getNumber (configOf _veh >> "side") == _sideNumber
			} else {
				_crew isEqualTo [_driver]
				&& {local _driver}
				&& {side group _driver isEqualTo _side}
				&& {lifeState _driver != "INCAPACITATED"}
				&& {
					private _driverGroup = group _driver;
					isNil {_driverGroup getVariable RESUPPLY_GAIA_INTEND_VAR}
					|| {(_driverGroup getVariable [RESUPPLY_GAIA_ORDER_VAR, ""]) isEqualTo ""}
				}
			}
		}
	) then {
		_found pushBack [-_rank, _veh distance2D _basePos, _veh];
	};
} forEach (_basePos nearEntities [RESUPPLY_LAND_KIND, _radius + RESUPPLY_BASE_TRUCK_MARGIN]);

if (_found isEqualTo []) exitWith {objNull};
_found sort true;
(_found select 0) select 2
