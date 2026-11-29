/*
	MCC_fnc_baseServiceLoop
	Server: background loop. A vehicle that lands or parks inside a friendly base (Base modules,
	MCC_fnc_medevacAddBase) is refueled, rearmed and repaired once it has stood still there for
	RESUPPLY_BASE_SERVICE_DELAY seconds: helicopters and planes on the ground, cars, trucks and tanks.
	Empty vehicles and vehicles whose crew is friendly to the base's side only. Once per stop: it has to
	leave the base or drive or take off again before it is serviced again. Players aboard are told.
	Off with the CBA setting RESUPPLY_SET_BASE_SERVICE.
	Started once by MCC_fnc_medevacAddBase; run with spawn.
	Params: none
	Returns: nothing
	Example: [] spawn MCC_fnc_baseServiceLoop;
*/
#include "resupplyDefines.hpp"

if (!isServer) exitWith {};

//Vehicles stopped in a base: vehicle -> time it stopped there, or -1 once serviced
private _stopped = createHashMap;

while {true} do {
	sleep RESUPPLY_BASE_SERVICE_INTERVAL;

	private _bases = missionNamespace getVariable [RESUPPLY_BASES_VAR, []];
	if (!(missionNamespace getVariable [RESUPPLY_SET_BASE_SERVICE, true]) || {_bases isEqualTo []}) then {
		_stopped = createHashMap;
		continue;
	};

	private _seen = createHashMap;
	{
		_x params [["_basePos", [], [[]]], ["_radius", 0, [0]], ["_side", sideUnknown, [west]]];
		if (count _basePos >= 2) then {
			{
				private _veh = _x;
				private _crew = (crew _veh) select {alive _x};
				private _key = netId _veh;
				if (
					alive _veh
					&& {!(_key in _seen)}
					&& {(speed _veh) < RESUPPLY_PARKED_SPEED}
					&& {!(_veh isKindOf "Air") || {isTouchingGround _veh}}
					&& {!(_veh getVariable [RESUPPLY_VAR_BUSY, false])}
					&& {_crew isEqualTo [] || {(_crew findIf {(_side getFriend (side group _x)) < RESUPPLY_FRIENDSHIP}) < 0}}
				) then {
					_seen set [_key, true];
					private _since = _stopped getOrDefault [_key, time];
					if (_since >= 0 && {(time - _since) >= RESUPPLY_BASE_SERVICE_DELAY}) then {
						[_veh] call MCC_fnc_resupplyServiceVehicle;
						_since = -1;
						private _players = _crew select {isPlayer _x};
						if (_players isNotEqualTo []) then {[_players, RESUPPLY_MSG_BASE_SERVICE] call MCC_fnc_medevacTell};
					};
					_stopped set [_key, _since];
				};
			} forEach (_basePos nearEntities [RESUPPLY_SERVICE_KINDS, _radius]);
		};
	} forEach _bases;

	//Gone, moving or out of the base: serviced again on its next stop
	{
		if !(_x in _seen) then {_stopped deleteAt _x};
	} forEach (keys _stopped);
};
