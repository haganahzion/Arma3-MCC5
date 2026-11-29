/*==================================================================MCC_fnc_insertionFly============================================================================
	Server: flies an aircraft carrying units to a point and puts them on it, then sends the aircraft away and deletes it.
	Works for any infantry and any aircraft:
		parachute  - any aircraft. It flies straight over the point at the jump height and the units jump so the stick
		             is centred on the point; chutes open by themselves and AI chutes are steered onto the point.
		land       - helicopter. Lands on the nearest open flat spot and the units get out.
		fast rope  - helicopter. Hovers over the point (or the nearest spot with open sky within a short radius)
		             and the units slide down. ACE3 fast rope is used when ACE is loaded and the helicopter supports it,
		             else (and for anybody ACE left aboard) the MCC rope that works on every helicopter.
	Must run scheduled (spawn it, or call it from a spawned script). Returns after the units are on the ground.
	Params:
		0: OBJECT - aircraft with its crew and the units inside
		1: ARRAY - units and/or groups to insert (only those inside the aircraft are used)
		2: ARRAY - insertion point
		3: NUMBER (optional) - 0 parachute, 1 land, 2 fast rope
		4: ARRAY (optional) - where the aircraft flies to and is deleted, [] = back where it came from
		5: BOOL (optional) - HALO jump (parachute only)
		6: NUMBER (optional) - jump height ATL in metres (parachute only), -1 = mission setting
		7: BOOL (optional) - delete the aircraft once it is away
	Returns: ARRAY - the inserted units
	Example: [_heli, [_group], _pos, 2, _spawnPos] call MCC_fnc_insertionFly;
//==================================================================================================================================================================*/
#include "insertionDefines.hpp"

params [
	["_aircraft", objNull, [objNull]],
	["_cargo", [], [[]]],
	["_target", [], [[]], [2, 3]],
	["_mode", INSERT_MODE_PARA, [0]],
	["_away", [], [[]]],
	["_halo", false, [false]],
	["_dropATL", -1, [0]],
	["_cleanup", true, [false]]
];

if (!isServer || {isNull _aircraft} || {_target isEqualTo []}) exitWith {[]};
if (!canSuspend) exitWith {_this spawn MCC_fnc_insertionFly; []};

private _units = [];
{
	if (_x isEqualType grpNull) then {{_units pushBackUnique _x} forEach (units _x)} else {_units pushBackUnique _x};
} forEach _cargo;
_units = _units select {alive _x && {vehicle _x == _aircraft}};

private _pilot = driver _aircraft;
if (isNull _pilot || {_units isEqualTo []}) exitWith {[]};
private _crewGroup = group _pilot;
private _isHeli = _aircraft isKindOf "Helicopter";
if (!_isHeli) then {_mode = INSERT_MODE_PARA};
private _point = [_target select 0, _target select 1, 0];
if (_away isEqualTo []) then {_away = getPosATL _aircraft};

_crewGroup setVariable [INSERT_VAR_NO_GAIA, true, true];
_crewGroup setBehaviour "CARELESS";
_crewGroup setCombatMode "BLUE";
_crewGroup allowFleeing 0;

//GAIA must not adopt the cargo groups while they sit in the aircraft; the flag is lifted once they are down
private _cargoGroups = [];
{_cargoGroups pushBackUnique (group _x)} forEach _units;
_cargoGroups = _cargoGroups select {!(_x getVariable [INSERT_VAR_NO_GAIA, false])};
{_x setVariable [INSERT_VAR_NO_GAIA, true, true]} forEach _cargoGroups;

//Units still inside the aircraft
private _fnc_aboard = {_units select {alive _x && {vehicle _x == _aircraft}}};

//Fly to a spot and wait until close, slowing helicopters down on the way
private _fnc_approach = {
	params ["_spot", "_closeDist", "_slowDist", "_slowSpeed"];
	_pilot doMove _spot;
	private _slowed = false;
	private _reorder = time + INSERT_REORDER_TICK;
	private _timeout = time + INSERT_APPROACH_TIMEOUT;
	waitUntil {
		sleep INSERT_APPROACH_TICK;
		private _dist = _aircraft distance2D _spot;
		if (!_slowed && {_dist < _slowDist}) then {_aircraft forceSpeed _slowSpeed; _slowed = true};
		if (time > _reorder) then {_pilot doMove _spot; _reorder = time + INSERT_REORDER_TICK};
		!alive _aircraft || {!alive _pilot} || {_dist < _closeDist} || {time > _timeout}
	};
	alive _aircraft && {alive _pilot}
};

switch (_mode) do {
	//------------------------------------------------------------- Parachute -------------------------------------------------------------
	case INSERT_MODE_PARA: {
		if (_dropATL <= 0) then {
			_dropATL = if (_halo) then {INSERT_HALO_ATL} else {missionNamespace getVariable [INSERT_SET_JUMP_ATL, INSERT_JUMP_ATL]};
		};
		_aircraft flyInHeight _dropATL;

		//Aim past the point so the aircraft flies straight over it instead of slowing down to a waypoint
		private _overfly = _point getPos [INSERT_PARA_OVERFLY, _aircraft getDir _point];
		_pilot doMove _overfly;

		private _slowed = false;
		private _lastDist = 1e9;
		private _reorder = time + INSERT_REORDER_TICK;
		private _timeout = time + INSERT_APPROACH_TIMEOUT;
		waitUntil {
			sleep INSERT_APPROACH_TICK;
			private _dist = _aircraft distance2D _point;
			if (_isHeli && {!_slowed} && {_dist < INSERT_PARA_SLOW_DIST}) then {_aircraft forceSpeed INSERT_PARA_HELI_SPEED; _slowed = true};
			if (time > _reorder) then {_pilot doMove _overfly; _reorder = time + INSERT_REORDER_TICK};

			//Release lead: half the stick before the point plus the exit time
			private _speed = vectorMagnitude (velocity _aircraft);
			private _lead = (_speed * INSERT_PARA_INTERVAL * (count _units)) / 2 + _speed * INSERT_PARA_EXIT_LEAD;
			private _passing = (_dist > _lastDist) && {_dist < INSERT_PARA_PASS_DIST};
			_lastDist = _dist;
			!alive _aircraft || {!alive _pilot} || {_dist <= _lead} || {_passing} || {time > _timeout}
		};
		if (!alive _aircraft) exitWith {};

		[_aircraft, true] spawn MCC_fnc_heliOpenCloseDoor;
		{
			if (alive _x && {vehicle _x == _aircraft}) then {
				private _args = [_x, _aircraft, _point, _forEachIndex, _halo];
				if (local _x) then {_args spawn MCC_fnc_insertionParaJump} else {_args remoteExec ["MCC_fnc_insertionParaJump", _x]};
			};
			sleep INSERT_PARA_INTERVAL;
		} forEach _units;

		private _wait = time + INSERT_EXIT_ALL_TIMEOUT;
		waitUntil {sleep 0.5; (call _fnc_aboard) isEqualTo [] || {time > _wait}};
	};

	//------------------------------------------------------------- Landing -------------------------------------------------------------
	case INSERT_MODE_LAND: {
		private _spot = [_point, INSERT_CLEAR_LAND_RADIUS, INSERT_CLEAR_LAND_ROTOR, true] call MCC_fnc_insertionClearSpot;
		_aircraft flyInHeight INSERT_HELI_APPROACH_ATL;
		if !([_spot, INSERT_HELI_CAPTURE_DIST, INSERT_HELI_SLOW_DIST, INSERT_HELI_SLOW_SPEED] call _fnc_approach) exitWith {};

		private _pad = createVehicle [INSERT_LAND_PAD, _spot, [], 0, "CAN_COLLIDE"];
		_aircraft land "GET OUT";
		private _wait = time + INSERT_LAND_HELI_TIMEOUT;
		waitUntil {sleep 0.5; !alive _aircraft || {((getPosATL _aircraft) select 2) < INSERT_LAND_TOUCH_ATL} || {time > _wait}};

		if (alive _aircraft && {((getPosATL _aircraft) select 2) < INSERT_LAND_TOUCH_ATL}) then {
			//Players may be locked in: unlock, then each unit gets out where it is local
			_aircraft lock false;
			{
				private _args = [_x, _aircraft];
				if (local _x) then {_args call MCC_fnc_insertionGetOut} else {_args remoteExec ["MCC_fnc_insertionGetOut", _x]};
				sleep INSERT_PARA_INTERVAL;
			} forEach (call _fnc_aboard);
			_wait = time + INSERT_EXIT_ALL_TIMEOUT;
			waitUntil {sleep 0.5; (call _fnc_aboard) isEqualTo [] || {time > _wait}};
		};
		deleteVehicle _pad;
	};

	//------------------------------------------------------------- Fast rope -------------------------------------------------------------
	default {
		private _spot = [_point, INSERT_CLEAR_ROPE_RADIUS, INSERT_CLEAR_ROTOR] call MCC_fnc_insertionClearSpot;
		_aircraft flyInHeight INSERT_HELI_APPROACH_ATL;
		if !([_spot, INSERT_HELI_CAPTURE_DIST, INSERT_HELI_SLOW_DIST, INSERT_HELI_SLOW_SPEED] call _fnc_approach) exitWith {};

		//Hover hold: the pilot stops flying by himself and the helicopter is kept over the spot at rope height
		_aircraft flyInHeight INSERT_ROPE_HOVER_ATL;
		_pilot disableAI "MOVE";
		_aircraft setVariable [INSERT_VAR_HOLD, true];
		[_aircraft, _spot] spawn {
			params ["_heli", "_spot"];
			while {alive _heli && {_heli getVariable [INSERT_VAR_HOLD, false]}} do {
				if (local _heli) then {
					private _pos = getPosASL _heli;
					private _v = velocity _heli;
					private _atl = (getPosATL _heli) select 2;
					private _want = [
						((((_spot select 0) - (_pos select 0)) * INSERT_HOVER_GAIN_POS) max -INSERT_HOVER_MAX_SPEED) min INSERT_HOVER_MAX_SPEED,
						((((_spot select 1) - (_pos select 1)) * INSERT_HOVER_GAIN_POS) max -INSERT_HOVER_MAX_SPEED) min INSERT_HOVER_MAX_SPEED,
						(((INSERT_ROPE_HOVER_ATL - _atl) * INSERT_HOVER_GAIN_ALT) max -INSERT_HOVER_MAX_CLIMB) min INSERT_HOVER_MAX_CLIMB
					];
					_heli setVelocity (_v vectorAdd ((_want vectorDiff _v) vectorMultiply INSERT_HOVER_BLEND));
				};
				sleep INSERT_HOVER_TICK;
			};
		};

		private _wait = time + INSERT_HOVER_SETTLE_TIMEOUT;
		waitUntil {
			sleep 0.5;
			!alive _aircraft
			|| {
				(_aircraft distance2D _spot) < INSERT_HOVER_SETTLE_DIST
				&& {(vectorMagnitude (velocity _aircraft)) < INSERT_HOVER_SETTLE_SPEED}
				&& {abs (((getPosATL _aircraft) select 2) - INSERT_ROPE_HOVER_ATL) < INSERT_HOVER_SETTLE_ALT}
			}
			|| {time > _wait}
		};

		if (alive _aircraft) then {
			[_aircraft, true] spawn MCC_fnc_heliOpenCloseDoor;

			//ACE3 fast rope for helicopters that support it
			private _cfg = configOf _aircraft;
			private _aceMode = getNumber (_cfg >> INSERT_ACE_CFG_ENABLED);
			if (
				(missionNamespace getVariable [INSERT_SET_ACE, true])
				&& {isClass (configFile >> "CfgPatches" >> INSERT_ACE_PATCH)}
				&& {!isNil "ace_fastroping_fnc_deployAI"}
				&& {_aceMode > 0}
				//ACE deployAI is run here on the server: only for AI that is local to it
				&& {(_units findIf {!local _x || {isPlayer _x}}) < 0}
			) then {
				if (_aceMode == INSERT_ACE_NEEDS_FRIES && {isNull (_aircraft getVariable [INSERT_ACE_VAR_FRIES, objNull])}) then {
					[_aircraft] call ace_fastroping_fnc_equipFRIES;
					sleep INSERT_ACE_EQUIP_WAIT;
				};
				if (_aceMode != INSERT_ACE_NEEDS_FRIES || {!isNull (_aircraft getVariable [INSERT_ACE_VAR_FRIES, objNull])}) then {
					private _protected = _units select {local _x};
					{_x allowDamage false} forEach _protected;
					[_aircraft, false, false] call ace_fastroping_fnc_deployAI;
					private _aceWait = time + INSERT_ACE_TIMEOUT;
					waitUntil {
						sleep 1;
						!alive _aircraft
						|| {((call _fnc_aboard) findIf {((assignedVehicleRole _x) param [0, ""]) == "cargo"}) < 0 && {(_aircraft getVariable [INSERT_ACE_VAR_ROPES, []]) isEqualTo []}}
						|| {time > _aceWait}
					};
					//ACE gives the pilot back his movement when its ropes are cut, the hover hold still needs it off
					_pilot disableAI "MOVE";
					[_protected] spawn {
						params ["_list"];
						private _wait = time + INSERT_LAND_TIMEOUT;
						waitUntil {sleep 1; (_list findIf {alive _x && {!isNull attachedTo _x || {!isNull objectParent _x} || {((getPosATL _x) select 2) > INSERT_LANDED_ATL}}}) < 0 || {time > _wait}};
						sleep INSERT_LAND_SAFE;
						{_x allowDamage true} forEach _list;
					};
				};
			};

			//MCC rope for everybody still aboard (no ACE, helicopter without ACE support, or seats ACE does not handle)
			private _left = call _fnc_aboard;
			if (_left isNotEqualTo [] && {alive _aircraft}) then {
				private _origins = [_aircraft] call MCC_fnc_insertionRopeOrigins;
				private _ropes = _origins apply {ropeCreate [_aircraft, _x, INSERT_ROPE_LENGTH]};
				{
					private _args = [_x, _aircraft, _origins select (_forEachIndex % (count _origins))];
					if (local _x) then {_args spawn MCC_fnc_insertionRopeSlide} else {_args remoteExec ["MCC_fnc_insertionRopeSlide", _x]};
					sleep (INSERT_ROPE_INTERVAL / (count _origins));
				} forEach _left;

				private _ropeWait = time + INSERT_EXIT_ALL_TIMEOUT + INSERT_ROPE_LENGTH / INSERT_ROPE_SLIDE_SPEED;
				waitUntil {
					sleep 0.5;
					!alive _aircraft
					|| {(call _fnc_aboard) isEqualTo [] && {((attachedObjects _aircraft) arrayIntersect _units) isEqualTo []}}
					|| {time > _ropeWait}
				};
				{if (!isNull _x) then {ropeDestroy _x}} forEach _ropes;
			};
		};

		_aircraft setVariable [INSERT_VAR_HOLD, false];
		_pilot enableAI "MOVE";
	};
};

//Out of the aircraft: AI must not board it again while it is still around
(_units select {isNull objectParent _x}) allowGetIn false;

//Fly away and clean up
if (alive _aircraft) then {
	[_aircraft, false] spawn MCC_fnc_heliOpenCloseDoor;
	if (_isHeli) then {_aircraft land "NONE"};
	_aircraft forceSpeed -1;
	_aircraft flyInHeight ([INSERT_HELI_DEPART_ATL, _dropATL max INSERT_HELI_DEPART_ATL] select (_mode == INSERT_MODE_PARA));
	_crewGroup setSpeedMode "FULL";
	_crewGroup move _away;
	_pilot doMove _away;
};

if (_cleanup) then {
	[_aircraft, _away] spawn {
		params ["_aircraft", "_away"];
		private _timeout = time + INSERT_CLEANUP_TIMEOUT;
		waitUntil {sleep 2; isNull _aircraft || {!alive _aircraft} || {(_aircraft distance2D _away) < INSERT_CLEANUP_DIST} || {time > _timeout}};
		if (isNull _aircraft || {!alive _aircraft}) exitWith {};
		//Never delete an aircraft with a player inside
		if (((crew _aircraft) findIf {isPlayer _x}) >= 0) exitWith {};
		private _group = group (driver _aircraft);
		{_aircraft deleteVehicleCrew _x} forEach (crew _aircraft);
		deleteVehicle _aircraft;
		if (!isNull _group && {(units _group) isEqualTo []}) then {deleteGroup _group};
	};
};

//Wait for everybody to be on the ground
private _landWait = time + INSERT_LAND_TIMEOUT;
waitUntil {
	sleep 2;
	(_units findIf {alive _x && {!isNull objectParent _x || {!isNull attachedTo _x} || {((getPosATL _x) select 2) > INSERT_LANDED_ATL}}}) < 0
	|| {time > _landWait}
};
_units allowGetIn true;
{_x setVariable [INSERT_VAR_NO_GAIA, false, true]} forEach _cargoGroups;

_units select {alive _x}
