/*==================================================================MCC_fnc_insertionGetOut=========================================================================
	One unit gets out of a landed insertion helicopter. Runs where the unit is local (moveOut needs that):
	the server sends it with remoteExec to the unit.
	Params:
		0: OBJECT - the unit
		1: OBJECT - the helicopter
	Returns: nothing
	Example: [_unit, _heli] remoteExec ["MCC_fnc_insertionGetOut", _unit];
//==================================================================================================================================================================*/
params [
	["_unit", objNull, [objNull]],
	["_heli", objNull, [objNull]]
];

if !(["MCC_fnc_insertionGetOut"] call MCC_fnc_remoteTrusted) exitWith {};
if (isNull _unit || {!local _unit} || {!alive _unit} || {vehicle _unit != _heli}) exitWith {};

unassignVehicle _unit;
moveOut _unit;
