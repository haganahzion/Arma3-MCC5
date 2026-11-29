private ["_unit","_plane","_positions","_dir","_isHalo","_jumpReady","_unitPosition","_isCargo","_y","_x","_pos","_vehicle","_init","_time","_light","_pod"];
_plane 		= _this select 0;												//where from
_unit 		= _this select 1;												//Who is jumping
_unitNumber	= _this select 2;												//what is his jumper number
_isCargo	= false;

_positions 	= [[-0.5,-2.5,-2.23],[0.5,-2.5,-2.23],[-0.5,-1,-2.23],[0.5,-1,-2.23],[-0.5,0.5,-2.23],[0.5,0.5,-2.23],
				[-0.5,2,-2.23],[0.5,2,-2.23],[-0.5,3.5,-2.23],[0.5,3.5,-2.23],[-0.5,4.5,-2.23],[0.5,4.5,-2.23]];

//set the units looking the ramp
_dir			= 180;
_unitPosition 	= _positions select _unitNumber;

//correct hight for the new airplane
if (typeOf _plane == "B_T_VTOL_01_infantry_F") then {
	_unitPosition set [2,-5.7];
};

_isHalo			= _plane getvariable ["MCCisHALO",0];
_jumpReady		= _plane getvariable "MCCjumpReady";

sleep .1;

if (isNull _unit) exitwith {};

if (!local _unit || !alive _plane) exitwith {};

if (isplayer _unit) then {
	titleText ["","BLACK FADED",5];
};

//Pod or plane
_pod = if (_isHalo ==1) then {_plane getVariable ["MCC_attachedPod",objnull]} else {_plane};

//put the unit in the vehicle
while {vehicle _unit != _pod &&
	   alive _pod &&
	   alive _unit &&
	   _pod emptyPositions "cargo" > 0
	  } do {
	if (vehicle _unit != _unit) then {unassignVehicle _unit};
	_unit assignAsCargo _pod ;
	_unit moveInCargo _pod ;
	sleep 1;
};


sleep 5;
//Drop pods: the pod release drops the unit. Parachute, HALO and helicopter insertions are run by the server (MCC_fnc_insertionFly)
if (_isHalo == 1) then {
	[position _unit,["", _unit],false,(position _unit) select 2,0,false,true,false] spawn MCC_fnc_paradrop;
};

if (isplayer _unit) then {

	//Make some lights will you? testLight
	_light = "#lightpoint" createVehicleLocal [1,1,1];
	_light lightAttachObject [_plane, [0,4,-1]];
	_light setLightBrightness 0.05;
	_light setLightAmbient[.1, 0, 0];
	_light setLightColor[.3, 0, 0];

	//Cinametic
	if (!alive _unit || !alive _plane) exitWith {};
	private ["_camera","_relPos","_relDir"];
	_camera = "Camera" camcreate getpos _unit;
	_camera cameraeffect ["internal","back"];
	_camera camPrepareFOV 0.900;
	_camera camsetTarget vehicle _unit;
	cameraEffectEnableHUD false;
	showCinemaBorder true;

	_relPos = [getpos _plane,150,getdir _plane] call BIS_fnc_relpos;
	_relPos set [2, (getpos _plane select 2)+2];
	_camera camsetpos _relPos;
	_camera camcommit 0;
	titleText ["","BLACK IN",1];

	sleep 2;

	for [{_x=0},{_x < 20},{_x=_x+1}] do
	{
		_relDir = if (getdir _plane > 270) then {360 - (getdir _plane) + 90} else {(getdir _plane) + 90};
		_relPos = [getpos _plane,20,_relDir] call BIS_fnc_relpos;
		_relPos set [2, (getpos _plane select 2)+2];
		_camera camsetpos _relPos;
		_camera camcommit 0.5;
		sleep 0.5;
		if (_x == 10) then {[] call MCC_fnc_camp_showOSD};
	};

	//_camera attachTo [_plane , [20,5,-1]];
	_relDir = if (getdir _plane > 270) then {360 - (getdir _plane) + 90} else {(getdir _plane) + 90};
	_relPos = [getpos _plane,10,_relDir] call BIS_fnc_relpos;
	_camera camsetTarget _unit;
	_camera camsetpos _relPos;
	_camera camsetFOV 0.01;
	_camera camcommit 2;
	sleep 2;
	_camera cameraEffect ["TERMINATE", "BACK"];
	camdestroy _camera;
	_camera = nil;
};

if (!isnil "_light") then {
	[_light, _plane, _unit] spawn {
		params ["_light", "_plane", "_unit"];
		waitUntil {sleep 1; vehicle _unit != _plane || {!alive _unit}};
		deleteVehicle _light;
	};
};
