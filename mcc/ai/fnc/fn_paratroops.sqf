/*==================================================================MCC_fnc_paratroops==========================================================================
//Contorol the paratroop reinforcement spawn
// Example:[_pos,_paraSide,_paraType,_p_mcc_zone_markername,_p_mcc_zone_behavior,_p_mcc_awareness,_p_mcc_spawnfaction,_startPosDir] spawn MCC_fnc_paratroops;
// <IN>
//	_pos:					Array- position.
//	_paraSide:				String, side to call "West","East","Resistance"
//	_paraType:				Integer, 	0 - "paradrop: small - Spec-Ops "
//										1 - "paradrop: medium - QRF"
//										2 - "paradrop: large - Airborne"
//										3 - "drop-off: small - Spec-Ops "
//										4 - "drop-off: medium - QRF"
//										5 - "drop-off: large - Airborne"
//										6 - "fast-rope: small - Spec-Ops "
//										7 - "fast-rope: medium - QRF"
//										8 - "fast-rope: large - Airborne"
//	_p_mcc_zone_markername		String, Zone number the helicopter's cargo will patrol that zone.
//	_p_mcc_zone_behavior		String, The helicopter's cargo will have this behavior ("MOVE","FORTIFY" exc...)
// 	_p_mcc_awareness			String, The helicopter's cargo will have this awareness ("default","safe" exc...)
//	_p_mcc_spawnfaction			String, Faction name.
//	_startPosDir				Array, spawn and de-spawn location for the helicopter.
//	_maxUnits					Number (optional), most units (helicopter crew and cargo) to create, -1 (default) = no limit, other negatives = none
//==============================================================================================================================================================*/
#include "..\..\fnc\insertion\insertionDefines.hpp"
#define PARA_MIN_CARGO 2
#define PARA_NO_CAP -1
#define PARA_UNLIMITED 1e6
//Most cargo per insertion size (small, medium, large) and per spawned group
#define PARA_GROUP_SMALL 6
#define PARA_GROUP_MEDIUM 12
#define PARA_GROUP_LARGE 18
#define PARA_GROUP_SIZE 6
//MCC_fnc_manageWp waypoint type "SAD"
#define PARA_WP_SAD 3
private ["_away","_p_mcc_zone_markername","_heli","_heliCrew","_pos","_paraSide", "_paraType", "_helitype","_heli_pilot","_spawn","_heliPilot","_gunnersGroup","_type","_entry","_turrets","_path", "_timeOut","_unit", "_side", "_spawnParaGroup", "_paraGroupArray", "_paraGroup", "_paraMode", "_heliCrewCount","_p_mcc_spawnfaction", "_p_mcc_zone_behavior", "_mcc_awareness", "_newParaGroup", "_rampOutPos", "_flyHeight","_dropPos", "_rope", "_ropes","_vehicleClass"];

if !(["MCC_fnc_paratroops"] call MCC_fnc_remoteTrusted) exitWith {};

_pos 					= _this select 0;
_paraSide				= param [1,"",["",east]];
_paraType 				=  if (TypeName  (_this select 2) == "STRING") then {parseNumber (_this select 2)} else {(_this select 2)};
_p_mcc_zone_markername  = _this select 3;
_p_mcc_zone_behavior	= _this select 4;
_p_mcc_awareness		= _this select 5;
_p_mcc_spawnfaction		= _this select 6;
_startPosDir			= _this select 7;
private _maxUnits		= param [8, PARA_NO_CAP, [0]];
private _unitsLeft		= [_maxUnits max 0, PARA_UNLIMITED] select (_maxUnits == PARA_NO_CAP);
if (_unitsLeft == 0) exitWith {diag_log format ["MCC: paratroops skipped, no units left under the cap (%1)", _p_mcc_spawnfaction]};

if ( isNil "_startPosDir" ) then {
	_spawn = [(_pos select 0)+1000,_pos select 1,(_pos select 2) + 100];
	_away  = [(_pos select 0)-2000,_pos select 1,(_pos select 2) + 100];
} else {
	_spawndir = [_pos, _startPosDir] call BIS_fnc_dirTo;
	_spawn = [_pos,2000,_spawndir] call BIS_fnc_relpos;
	_away  = [_pos,2000,_spawndir - 180] call BIS_fnc_relpos;
};

//id sent a string
if (typeName _paraSide isEqualTo typeName sideLogic) then {
	_paraSide = str _paraSide;
};
_unitspawned = [];
_paraGroupArray = [];
_customParaGroup = false;
_dropPos = [];
_rampOutPos = [];
_ropes = [];
_actualRopes = [];

// get group configs
{
	if ( ((_x select 3) == "Rifle Squad") || ((_x select 3) == "Recon Team") ) then {
		_paraGroupArray pushBack (format ["%1", ( _x select 2)]);
	};
} forEach ([_paraSide,_p_mcc_spawnfaction,"Infantry","LAND"] call mcc_make_array_grps);

//Only groups whose every unit is of the faction
_paraGroupArray = _paraGroupArray select {
	private _grpCfg = [_x] call MCC_fnc_configFromString;
	(_grpCfg isEqualType configNull) && {isClass _grpCfg} && {
		(("isClass _x" configClasses _grpCfg) findIf {(toLowerANSI getText (configFile >> "CfgVehicles" >> getText (_x >> "vehicle") >> "faction")) != (toLowerANSI _p_mcc_spawnfaction)}) < 0
	}
};


if ( (count _paraGroupArray) == 0 ) then {
	_customParaGroup = true;
	_unitsArray = [];

	//Let's build the faction unit's array
	{
		_unitsArray	pushBack (_x select 0);
	} foreach ([_p_mcc_spawnfaction,"soldier","",false] call MCC_fnc_makeUnitsArray);

	//diag_log format ["MCC paradrop custom array: %1", _unitsArray];

	if ( (count _unitsArray) == 0 ) exitWith {};

	_paraGroupArray set [0, _unitsArray];

	//diag_log format ["MCC paradrop custom array: %1", count _paraGroupArray];
};

if ( (count _paraGroupArray) == 0 ) exitWith { diag_log format ["MCC Warning: no suitable paratrooper group found for %1", _this]; player groupChat format ["Error: no suitable paratrooper group for this Faction"]; };

//Set default helicopter and crew
switch (_paraSide) do {
	case "WEST": {
		_side = west;
		switch (_paraType % 3) do
		{
			case 0: // 0, 3, 6
			{
				_helitype = "B_Heli_Light_01_F";
				//_spawnParaGroup = _paraGroupArray select 1;
				_spawnParaGroup = _paraGroupArray select ((count _paraGroupArray) -1);
				_ropes = [[0.6,0.5,0],[-0.8,0.5,0]];
			};
			case 1: // 1, 4, 7
			{
				_helitype = "B_Heli_Transport_01_F";
				_spawnParaGroup = _paraGroupArray select ((count _paraGroupArray) -1);
				_ropes = [[-1.11,2.5,0],[1.11,2.5,0]];
			};
			case 2: // 2, 5, 8
			{
				_helitype = "B_Heli_Transport_03_F";
				_spawnParaGroup = _paraGroupArray select 0;
				_ropes = [[1,-4,-1],[-1,-4,-1]];
			};
		};
	};

	case "EAST": {
		_side = east;
		switch (_paraType % 3) do
		{
			case 0:
			{
				_helitype = "O_Heli_Attack_02_F";
				_spawnParaGroup = _paraGroupArray select ((count _paraGroupArray) - 1);
				_ropes = [[1.35,1.35,0],[-1.45,1.35,0]];
			};
			case 1:
			{
				_helitype = "O_Heli_Light_02_F";
				_spawnParaGroup = _paraGroupArray select ((count _paraGroupArray) -1);
				//_ropes = [[1.3,1.3,-25],[-1.3,1.3,-25]];
				_ropes = [[1.3,1.3,0],[-1.3,1.3,0]];
			};
			case 2:
			{
				_helitype = "O_Heli_Transport_04_covered_F";
				_spawnParaGroup = _paraGroupArray select 0;
				_ropes = [[1,-4,-1],[-1,-4,-1]];
			};
		};
	};

	default {
		_side = resistance;
		_helitype = "I_Heli_Transport_02_F";

		switch (_paraType % 3) do
		{
			case 0:
			{
				_helitype = "I_Heli_light_03_F";
				_spawnParaGroup = _paraGroupArray select ((count _paraGroupArray) -1);
				_ropes = [[1.3,1.3,0],[-1.3,1.3,0]];
			};
			case 1:
			{
				_helitype = "I_Heli_light_03_unarmed_F";
				_spawnParaGroup = _paraGroupArray select ((count _paraGroupArray) -1);
				_ropes = [[1.3,1.3,0],[-1.3,1.3,0]];
			};
			case 2:
			{
				_helitype = "I_Heli_Transport_02_F";
				_spawnParaGroup = _paraGroupArray select 0;
				_ropes = [[1,-5,0],[-1,-5,0]];
			};
		};
	};
};


if ( isNil "_spawnParaGroup" ) exitWith { diag_log format ["MCC ERROR: no group found for %1", _this]; };

//Try to find an helicopter from the faction
private ["_minSpaces","_vehiclesTypesArray","_availableSpaces","_newHeliClassesArray","_totalSeats","_crewSeats"];
_minSpaces = switch (_paraType % 3) do {
				case 0: {6};
				case 1: {12};
				default {18};
			};

_vehiclesTypesArray = [_p_mcc_spawnfaction,"helicopterrtd","air"] call MCC_fnc_makeUnitsArray;
if (count _vehiclesTypesArray < 2) then {
	_vehiclesTypesArray = [_p_mcc_spawnfaction,"helicopterrtd"] call MCC_fnc_makeUnitsArray;
};

_vehiclesTypesArray = _vehiclesTypesArray + ([_p_mcc_spawnfaction,"helicopterX"] call MCC_fnc_makeUnitsArray);

_newHeliClassesArray = [];

for "_i" from 0 to (count _vehiclesTypesArray)-1 step 1 do {
	_vehicleClass = (_vehiclesTypesArray select _i) select 0;
    _availableSpaces = [_vehicleClass, "allCargo"] call MCC_fnc_crewCount;

	//if enogh cargo space add it
	if ( _availableSpaces >= _minSpaces) then {
		_newHeliClassesArray pushBack [_availableSpaces, _vehicleClass]
	};
};

if (count _newHeliClassesArray > 0) then {
	_newHeliClassesArray sort true;
	_helitype = (_newHeliClassesArray select 0) select 1;
} else {
	//The side default helicopter only when it is of this faction, else the faction's helicopter with the most seats
	if ((toLowerANSI getText (configFile >> "CfgVehicles" >> _helitype >> "faction")) != (toLowerANSI _p_mcc_spawnfaction)) then {
		private _fallback = [];
		{
			private _seats = [_x select 0, "allCargo"] call MCC_fnc_crewCount;
			if (_seats >= PARA_MIN_CARGO) then {_fallback pushBack [_seats, _x select 0]};
		} forEach _vehiclesTypesArray;
		_fallback sort false;
		_helitype = if (_fallback isEqualTo []) then {""} else {(_fallback select 0) select 1};
	};
};

if (_helitype == "") exitWith {diag_log format ["MCC Warning: faction %1 has no helicopter with seats, no aerial reinforcement", _p_mcc_spawnfaction]};

//Mode follows the insertion type: 0-2 parachute, 3-5 drop-off (landing), 6-8 fast rope
_paraMode = [INSERT_MODE_PARA, INSERT_MODE_LAND, INSERT_MODE_ROPE] select (((floor (_paraType / 3)) max 0) min 2);
_flyHeight = if (_paraMode == INSERT_MODE_PARA) then {
	missionNamespace getVariable [INSERT_SET_JUMP_ATL, INSERT_JUMP_ATL]
} else {
	INSERT_HELI_APPROACH_ATL
};

//The helicopter crew must fit under the cap
if (([_helitype, false] call BIS_fnc_crewCount) > (_unitsLeft min (["left", ["gen", _side]] call MCC_fnc_MWbudget))) exitWith {
	diag_log format ["MCC: paratroops skipped, the %1 crew does not fit under the unit cap", _helitype];
};

_heli 				= [_helitype, _spawn, _pos, _flyHeight, false, _side] call MCC_fnc_createPlane;
if (!isNil "MCC_fnc_factionCrew") then {[_heli, _p_mcc_spawnfaction] call MCC_fnc_factionCrew};
["trim", [crew _heli, "gen"]] call MCC_fnc_MWbudget;
if (isNull driver _heli) exitWith {
	{_heli deleteVehicleCrew _x} forEach (crew _heli);
	deleteVehicle _heli;
	diag_log "MCC: paratroops skipped, the helicopter crew does not fit under the unit cap";
};
_unitsLeft = (_unitsLeft - (count crew _heli)) max 0;
_heliCrew			= group _heli;
_heliPilot			= driver _heli;
crew _heli joinSilent _heliCrew;
_heliCrew setVariable [INSERT_VAR_NO_GAIA, true, true];

if ( _heliType == "I_Heli_Transport_02_F" ) then
{
	if (_paraSide == "EAST") then
	{
		_heli setObjectTextureGlobal [0,'#(rgb,8,8,3)color(0.635,0.576,0.447,0.5)'];
		_heli setObjectTextureGlobal [1,'#(rgb,8,8,3)color(0.635,0.576,0.447,0.5)'];
		_heli setObjectTextureGlobal [2,'#(rgb,8,8,3)color(0.635,0.576,0.447,0.5)'];
	};
	if (_paraSide == "WEST") then
	{
		_heli setObjectTextureGlobal [0,'#(rgb,8,8,3)color(0.960,0.990,0.990,0.1)'];
		_heli setObjectTextureGlobal [1,'#(rgb,8,8,3)color(0.960,0.990,0.990,0.1)'];
		_heli setObjectTextureGlobal [2,'#(rgb,8,8,3)color(0.960,0.990,0.990,0.1)'];
	};
};

_heli setBehaviour "CARELESS";

//Drop-off and fast rope fly back where they came from, a parachute drop flies on
if (_paraMode != INSERT_MODE_PARA) then {_away = _spawn};

private ["_cargoNum","_cargoGroups","_spawnGround"];
//--------spawn the jumping group----------------------
//On the ground far from the drop point, then straight into the helicopter. Whoever finds no seat is deleted.
_spawnGround = [_spawn select 0, _spawn select 1, 0];
_cargoNum = ([_helitype, "allCargo"] call MCC_fnc_crewCount) min _unitsLeft;
_cargoNum = _cargoNum min ([PARA_GROUP_SMALL, PARA_GROUP_MEDIUM, PARA_GROUP_LARGE] select (_paraType % 3));
_cargoGroups = [];

for "_i" from 0 to (ceil (_cargoNum / PARA_GROUP_SIZE)) step 1 do {
	if (_cargoNum <= 0) exitWith {};

	if !( _customParaGroup ) then {
		_unitspawned = [_spawnGround, _side, ([_spawnParaGroup] call MCC_fnc_configFromString),[],[],[0.1,(missionNamespace getVariable ["MCC_AI_Skill",0.5])],[],[(PARA_GROUP_SIZE min _cargoNum), 0]] call MCC_fnc_spawnGroup;
	} else {
		_unitspawned = createGroup _side;
		for "_z" from 1 to (PARA_GROUP_SIZE min _cargoNum) step 1 do {
			_unit = _unitspawned createUnit [selectRandom _spawnParaGroup, _spawnGround, [], 5, "NONE"];
		};
	};

	//Seat limit and the unit cap
	private _members = units _unitspawned;
	if (count _members > _cargoNum) then {
		{deleteVehicle _x} forEach (_members select [_cargoNum, count _members]);
		_members resize _cargoNum;
	};
	_members = ["trim", [_members, "gen"]] call MCC_fnc_MWbudget;

	{
		_x assignAsCargo _heli;
		_x moveInCargo _heli;
		if (vehicle _x != _heli) then {_x moveInAny _heli};
	} forEach _members;
	{deleteVehicle _x} forEach (_members select {vehicle _x != _heli});
	_members = _members select {!isNull _x && {vehicle _x == _heli}};
	if (_members isEqualTo []) exitWith {deleteGroup _unitspawned};

	_cargoGroups pushBack _unitspawned;
	_cargoNum = _cargoNum - (count _members);

	{
		_x setSkill ["aimingspeed", (missionNamespace getVariable ["MCC_AI_Aim",0.1])];
		_x setSkill ["spotdistance", (missionNamespace getVariable ["MCC_AI_Spot",0.3])];
		_x setSkill ["aimingaccuracy", (missionNamespace getVariable ["MCC_AI_Aim",0.1])];
		_x setSkill ["aimingshake", (missionNamespace getVariable ["MCC_AI_Aim",0.1])];
		_x setSkill ["spottime", (missionNamespace getVariable ["MCC_AI_Spot",0.3])];
		_x setSkill ["commanding", (missionNamespace getVariable ["MCC_AI_Command",0.5])];
		_x setSkill ["general", (missionNamespace getVariable ["MCC_AI_Skill",0.5])];
	} forEach _members;

	//Curator
	{_x addCuratorEditableObjects [_members, false]} forEach allCurators;
};

if (_cargoGroups isEqualTo []) exitWith {
	diag_log format ["MCC Warning: paratroops found no seat for any unit in %1", _helitype];
	{_heli deleteVehicleCrew _x} forEach (crew _heli);
	deleteVehicle _heli;
	deleteGroup _heliCrew;
};

//Fly, insert on the point, send the helicopter away and delete it; returns once everybody is on the ground
[_heli, _cargoGroups, _pos, _paraMode, _away, false, _flyHeight] call MCC_fnc_insertionFly;

//Orders at the point
if (isNil "_p_mcc_awareness" || {!(_p_mcc_awareness isEqualType "")} || {!((toUpper _p_mcc_awareness) in ["CARELESS","SAFE","AWARE","COMBAT","STEALTH"])}) then {_p_mcc_awareness = "AWARE"};
{_x setBehaviour _p_mcc_awareness} forEach _cargoGroups;

private _zone = if (isNil "_p_mcc_zone_markername") then {""} else {
	if (_p_mcc_zone_markername isEqualType "") then {_p_mcc_zone_markername} else {str _p_mcc_zone_markername}
};
if ((_p_mcc_zone_behavior in ["MOVE","NOFOLLOW","FORTIFY"]) && {_zone != ""}) then {
	{
		_x setVariable ["GAIA_ZONE_INTEND",[_zone,_p_mcc_zone_behavior], true];
		if (!isNil "GAIA_fnc_registerGroup") then {[_x] call GAIA_fnc_registerGroup};
	} foreach _cargoGroups;
} else {
	//Seek and destroy around the point (also when a GAIA behavior has no zone number)
	[1,_pos,[PARA_WP_SAD,"NO CHANGE","NO CHANGE","FULL","AWARE","true", "",0],_cargoGroups] spawn MCC_fnc_manageWp;
};
