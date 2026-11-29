//==================================================================MCC_fnc_reinforcement===============================================================================================
//Contorol the paratroop reinforcement spawn
// Example:[_endPos,_side,_size,_zoneMarker,_faction,_startPosDir] spawn MCC_fnc_reinforcement;
// <IN>
//	_endPos:					Array- position.
//	_side:					String or side, side to call "West","East","Resistance"
//	_size:					Integer, 	0 -"small
//								1 - medium
//								2 - large
//	_zoneMarker				String, Zone number the reinforcement's cargo will patrol that zone.
//	_faction					String, Faction name.
//	_startPosDir				Array, spawn and de-spawn location for the reinforcement.
//	_maxUnits				Number (optional), most units (crew and cargo) to create, -1 (default) = no limit, other negatives = none
//	_insertion				Number (optional), 0 (default) motorized by road, 1 parachute, 2 fast rope, 3 helicopter landing (air insertion by MCC_fnc_paratroops)
//===========================================================================================================================================================================
#define REINF_NO_CAP -1
#define REINF_UNLIMITED 1e6
#define REINF_BY_ROAD 0
#define REINF_BY_PARACHUTE 1
#define REINF_BY_FASTROPE 2
#define REINF_BY_LANDING 3
//Sizes 9-11 (small, medium, large) and the MCC_fnc_paratroops type offset of each air insertion
#define REINF_SIZE_FIRST 9
#define REINF_SIZE_COUNT 3
#define REINF_PARA_OFFSETS [0, 0, 6, 3]

private ["_unitsArray","_endPos","_side","_size","_zoneMarker","_faction","_startPosDir","_vehiclesArray","_groupVehicles","_limit",
         "_counter","_vehicleClass","_nearRoads","_vehicle","_vehiclesTypesArray","_cargoyGroupArray"];
if !(["MCC_fnc_reinforcement"] call MCC_fnc_remoteTrusted) exitWith {};

_endPos 				= _this select 0;
_side					= _this select 1;
_size 					=  if (TypeName  (_this select 2) == "STRING") then {parseNumber (_this select 2)} else {(_this select 2)};
_zoneMarker 			=  if (TypeName  (_this select 3) == "STRING") then {(_this select 3)} else {str (_this select 3)};
_faction				= _this select 4;
_startPosDir			= _this select 5;
private _maxUnits	= param [6, REINF_NO_CAP, [0]];
private _noCap		= _maxUnits == REINF_NO_CAP;
private _unitsLeft	= [_maxUnits max 0, REINF_UNLIMITED] select _noCap;

if (_unitsLeft == 0) exitWith {diag_log format ["MCC: reinforcement skipped, no units left under the cap (%1)", _faction]};

if (TypeName _side == "STRING") then
{
	switch (toUpper _side) do
	{
		case "WEST": {_side = west};
		case "EAST": {_side = east};
		case "GUER": {_side = resistance};
		case "CIV": {_side = civilian};
	};
};

//Air insertion: the same faction, zone and cap, brought in by helicopter
private _insertion = param [7, REINF_BY_ROAD, [0]];
if (_insertion > REINF_BY_ROAD) exitWith {
	private _sizeIndex = ((_size - REINF_SIZE_FIRST) max 0) min (REINF_SIZE_COUNT - 1);
	private _paraType = _sizeIndex + (REINF_PARA_OFFSETS select ((_insertion min REINF_BY_LANDING) max REINF_BY_ROAD));
	[_endPos, _side, _paraType, _zoneMarker, "MOVE", "AWARE", _faction, _startPosDir, _maxUnits] call MCC_fnc_paratroops;
};

_unitsArray 	= [_faction,"soldier","men",false] call MCC_fnc_makeUnitsArray;
if (count _unitsArray < 4) then {
	_unitsArray = [_faction,"soldier","",false] call MCC_fnc_makeUnitsArray;
};

if ( (count _unitsArray) == 0 ) exitWith { diag_log format ["MCC Warning: no suitable reinforcement group found for %1", _this]; systemchat format ["Error: no suitable reinforcement group for this Faction"]; };

_vehiclesTypesArray 	= [_faction,"carx","car"] call MCC_fnc_makeUnitsArray;

if(count _vehiclesTypesArray < 2) then {
	_vehiclesTypesArray = [_faction,"carx"] call MCC_fnc_makeUnitsArray;
};

if ( (count _vehiclesTypesArray) == 0 ) exitWith { diag_log format ["MCC Warning: no suitable reinforcement group found for %1", _this]; systemchat format ["Error: no suitable reinforcement group for this Faction"]; };

//Find a road
//MCC_fnc_nearestRoad returns the sorted road array (empty when there is no road)
_nearRoads = ([_startPosDir,500] call MCC_fnc_nearestRoad) param [0, objNull];

if ( isnull _nearRoads) exitWith { diag_log format ["MCC Warning: no suitable reinforcement place found for %1", _this]; systemchat format ["Error: no suitable reinforcement place found"]; };
_startPosDir = getposAtl _nearRoads;

//Let's build the group and vehicles
_groupVehicles = creategroup _side;

_size = _size - 9;
_limit = [2,3,4] select _size;
_counter = 1;
_vehiclesArray = [];

//Give up after 50 picks when the faction has no vehicle with seats or turrets
private _attempts = 0;
while {_counter <=_limit && {_attempts < 50}} do
{
	_attempts = _attempts + 1;
	_vehicleClass = (_vehiclesTypesArray call BIS_fnc_selectRandom) select 0;

	//Skip vehicles whose crew does not fit under the cap
	if (([_vehicleClass, false] call BIS_fnc_crewCount) <= _unitsLeft && {(getNumber (configfile >> "CfgVehicles" >> _vehicleClass >> "transportSoldier") > 2) || (count (configfile >> "CfgVehicles" >> _vehicleClass >> "Turrets") >0)}) then
	{
		_isFlat = _startPosDir findEmptyPosition [10, 100];
		if (count _isFlat == 0) then {_isFlat = _startPosDir};
		_vehicle = [_isFlat , ([_isFlat, _endPos] call BIS_fnc_dirTo), _vehicleClass, _groupVehicles, true, true, _faction] call MCC_fnc_spawnVehicle;
		if (!isNil "MCC_fnc_MWbudget") then {["trim", [crew (_vehicle select 0), "gen"]] call MCC_fnc_MWbudget};
		private _crewNow = {alive _x} count (crew (_vehicle select 0));
		if (_crewNow > _unitsLeft) then {{(_vehicle select 0) deleteVehicleCrew _x} forEach ((crew (_vehicle select 0)) select [_unitsLeft, _crewNow]); _crewNow = _unitsLeft};
		if (_crewNow == 0) exitWith {deleteVehicle (_vehicle select 0)};
		_unitsLeft = _unitsLeft - _crewNow;
		_vehiclesArray set [count _vehiclesArray, (_vehicle select 0)];
		_counter = _counter + 1;

		//Curator
		{_x addCuratorEditableObjects [[(_vehicle select 0)],true]} forEach allCurators;
	};
};
if (_vehiclesArray isEqualTo []) exitWith {deleteGroup _groupVehicles; diag_log format ["MCC Warning: no suitable reinforcement vehicle found for %1", _this];};
sleep 0.5;
_groupVehicles setFormation "COLUMN";

_cargoyGroupArray = [];
{
	if (_unitsLeft > 0) then {_unitsLeft = _unitsLeft - ([_x, [_unitsLeft, REINF_NO_CAP] select _noCap] call MCC_fnc_populateVehicle)};
} foreach _vehiclesArray;

sleep 1;

//Find a road near destination
_nearRoads = [_endPos,500] call MCC_fnc_nearestRoad;
_nearRoads = if (_nearRoads isEqualTo []) then {objNull} else {selectRandom _nearRoads};

//Add WP
private ["_wpPos","_car1","_car","_transportCars","_transportCarsGroup"];
if (isnull  _nearRoads) then
{
	_wpPos = _endPos;
}
else
{
	_wpPos = getposAtl _nearRoads;
};

_wp = _groupVehicles addWaypoint [_wpPos, 30];
_wp setWaypointType "MOVE";
_wp setWaypointCompletionRadius 500;
_wp setwaypointCombatMode "YELLOW";
_wp setWaypointFormation "COLUMN";
_wp setWaypointBehaviour "SAFE";
_wp setWaypointSpeed "FULL";

_car1 = vehicle leader _groupVehicles;
waitUntil {sleep 5; (!(canMove _car1) || (currentCommand _car1 == "") || (_car1 distance _wpPos) < 250); };

//Stop WP
[2,_wpPos,[0,"NO CHANGE","NO CHANGE","UNCHANGED","UNCHANGED","", {},0],[_groupVehicles]] call MCC_fnc_manageWp;
sleep 3;

private ["_transportCars","_transportCarsGroup"];
_transportCars = [];
_transportCarsGroup = createGroup _side;

{
	if !( isNil "_x" ) then
	{
		_car = _x;

		//If transport car
		if ((count (configfile >> "CfgVehicles" >> typeOF _car >> "Turrets")  == 0)) then {
			_transportCars pushBack _car;
			[_car] joinSilent _transportCarsGroup;
		};

		waitUntil { (currentCommand _car == "") };
		{
			if ( !( (_x == driver _car) || (_x == gunner _car) || (_x == commander _car) ) && ( alive _x ) ) then
			{
				if !(group _x in _cargoyGroupArray) then {_cargoyGroupArray set [count _cargoyGroupArray, group _x]};
				unassignVehicle _x;
				_x action ["getOut", _car];
				sleep 0.6;
			};
		} foreach crew _car;

	};
} foreach _vehiclesArray;

_vehiclesArray = _vehiclesArray - _transportCars;

{
	_x setVariable ["GAIA_ZONE_INTEND",[_zoneMarker,"MOVE"], true];
	[_x] call GAIA_fnc_registerGroup;
} foreach _cargoyGroupArray;

sleep 10;

_groupVehicles setVariable ["GAIA_ZONE_INTEND",[_zoneMarker,"MOVE"], true];
[_groupVehicles] call GAIA_fnc_registerGroup;
_transportCarsGroup setVariable ["GAIA_ZONE_INTEND",[_zoneMarker,"MOVE"], true];
[_transportCarsGroup] call GAIA_fnc_registerGroup;