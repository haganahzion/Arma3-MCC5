/*
	MCC_fnc_airCalloutsUnit
	The unit whose eyes the player looks through: the Zeus remote controlled unit, else the player.
	Returns: OBJECT
*/
private _rc = missionNamespace getVariable ["bis_fnc_moduleRemoteControl_unit", objNull];
[_rc, player] select (isNull _rc || {!alive _rc})
