/*
	MCC_fnc_resupplyStation
	Server: the supply truck stays at the spot for the stay time. Every few seconds friendly soldiers of the side
	near the truck get their magazines filled and are healed, and friendly land vehicles near it get full ammo,
	fuel and repairs (on the machine where each one is local). AI of the calling group who are further away are
	sent to the truck once and follow their leader again after they were served. The requester is warned a
	minute before the truck leaves. Call from scheduled code.
	Params:
		0: HASHMAP - mission
	Returns: BOOL - true when the stay ran to the end, false when the truck or driver was lost
	Example: private _ok = [_m] call MCC_fnc_resupplyStation;
*/
#include "resupplyDefines.hpp"

params [["_mission", createHashMap, [createHashMap]]];

private _truck = _mission getOrDefault [RV_TRUCK, objNull];
private _driver = _mission getOrDefault [RV_DRIVER, objNull];
private _side = _mission get RV_SIDE;
private _reqGroup = _mission getOrDefault [RV_REQ_GROUP, grpNull];

private _stay = (missionNamespace getVariable [RESUPPLY_SET_STAY, RESUPPLY_DEF_STAY]) max RESUPPLY_WARN_BEFORE;
private _tEnd = time + _stay;
private _warned = false;

//Cargo is filled again in case players used it on the way
_truck setAmmoCargo 1;
if (getNumber (configOf _truck >> "transportFuel") > 0) then {_truck setFuelCargo 1};
if (getNumber (configOf _truck >> "transportRepair") > 0) then {_truck setRepairCargo 1};

[_mission, RESUPPLY_STEP_ON_STATION] call MCC_fnc_resupplyStatus;
[_mission, format [RESUPPLY_MSG_ARRIVED, round (_stay / 60)]] call MCC_fnc_resupplyTell;

private _calledIn = [];
private _ok = true;
while {time < _tEnd} do {
	if (!alive _truck || {!alive _driver}) exitWith {_ok = false};

	if (!_warned && {(_tEnd - time) <= RESUPPLY_WARN_BEFORE}) then {
		_warned = true;
		[_mission, RESUPPLY_MSG_LEAVING_SOON] call MCC_fnc_resupplyTell;
	};

	//Soldiers on foot
	{
		if (
			alive _x
			&& {side group _x isEqualTo _side}
			&& {time >= (_x getVariable [RESUPPLY_VAR_UNIT_NEXT, 0])}
			&& {[_x] call MCC_fnc_resupplyUnitNeeds}
		) then {
			_x setVariable [RESUPPLY_VAR_UNIT_NEXT, time + RESUPPLY_UNIT_INTERVAL];
			if (local _x) then {[_x] call MCC_fnc_resupplyUnitLocal} else {[_x] remoteExec ["MCC_fnc_resupplyUnitLocal", _x]};
			if (_x in _calledIn && {local _x}) then {_x doFollow (leader _x)};
		};
	} forEach (_truck nearEntities [RESUPPLY_MAN_KIND, RESUPPLY_UNIT_RADIUS]);

	//Land vehicles: empty ones and those crewed by friends
	{
		private _veh = _x;
		private _crew = (crew _veh) select {alive _x};
		if (
			alive _veh
			&& {_veh != _truck}
			&& {time >= (_veh getVariable [RESUPPLY_VAR_VEH_NEXT, 0])}
			&& {_crew isEqualTo [] || {(_crew findIf {(_side getFriend (side group _x)) < RESUPPLY_FRIENDSHIP}) < 0}}
		) then {
			_veh setVariable [RESUPPLY_VAR_VEH_NEXT, time + RESUPPLY_VEHICLE_INTERVAL];
			if (local _veh) then {[_veh] call MCC_fnc_resupplyVehicleLocal} else {[_veh] remoteExec ["MCC_fnc_resupplyVehicleLocal", _veh]};
			//Turret magazines are local to the turret's gunner or commander: refill those on his machine
			private _vehOwner = owner _veh;
			private _byOwner = createHashMap;
			{
				private _unit = _veh turretUnit _x;
				if (alive _unit && {(owner _unit) != _vehOwner}) then {
					private _entry = _byOwner getOrDefault [owner _unit, [_unit, []]];
					(_entry select 1) pushBack _x;
					_byOwner set [owner _unit, _entry];
				};
			} forEach (allTurrets [_veh, false]);
			{
				_y params ["_unit", "_paths"];
				[_veh, _paths] remoteExec ["MCC_fnc_resupplyVehicleLocal", _unit];
			} forEach _byOwner;
		};
	} forEach (_truck nearEntities [RESUPPLY_LAND_KIND, RESUPPLY_VEHICLE_RADIUS]);

	//AI of the calling group who are further away come to the truck once
	if (!isNull _reqGroup) then {
		{
			if (
				alive _x
				&& {!isPlayer _x}
				&& {local _x}
				&& {isNull objectParent _x}
				&& {!(_x in _calledIn)}
				&& {(_x distance2D _truck) > RESUPPLY_UNIT_RADIUS}
				&& {(_x distance2D _truck) < RESUPPLY_CALL_IN_RADIUS}
			) then {
				_calledIn pushBack _x;
				_x doMove (_truck getPos [RESUPPLY_CALL_IN_OFFSET, random 360]);
			};
		} forEach (units _reqGroup);
	};

	sleep RESUPPLY_STATION_POLL;
};

//Anyone still walking to the truck goes back to his leader
{if (alive _x && {local _x}) then {_x doFollow (leader _x)}} forEach _calledIn;
_ok
