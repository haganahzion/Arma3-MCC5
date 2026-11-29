/*
	MCC_fnc_airCalloutsBuild  (server, scheduled)
	Turns the fights where a side's squads need CAS into callouts for its pilots.
	When GAIA runs this side its target data is used as it is. Otherwise the same GAIA target scan
	runs here on its own (what the side's AI groups can see), without any GAIA orders.
	Only fights where a friendly squad is in contact count (a leader in combat within
	MCC_CALLOUT_CONTACT_RANGE); once the squad stops fighting there or the enemy is gone, the callout
	is dropped. Fights are ranked with GAIA_fnc_prioritizeCAs and marked:
		red    - armor or AA, or a strong enemy (MCC_CALLOUT_RED_POINTS)
		yellow - any other enemy our squads are fighting
	Fire support requests a player sent for this side while only players fly armed aircraft
	(MCC_fnc_fireSupportRequest, MCC_FS_CALLOUT_VAR) come first as urgent callouts until they run out.
	A fight or request with no able enemy left within MCC_GAIA_CA_SIZE (MCC_fnc_fireSupportAreaClear,
	true positions, only used to remove markers) is dropped; a cleared request ends early.
	The list is only broadcast when it changed.
	Params:
		0: SIDE
	Returns: nothing
	Published: MCC_CALLOUT_VAR + side suffix = [[position, urgency, class, enemy points], ...] best first
*/
#include "airCalloutsDefines.hpp"
#include "..\fireSupport\fireSupportDefines.hpp"

params [["_side", sideUnknown, [sideUnknown]]];
if (!isServer || {isNil "GAIA_fnc_analyzeTargets"}) exitWith {};

private _suffix = [_side] call GAIA_fnc_sideSuffix;

// GAIA already scans a side it runs (also before its first cycle finished): never run the scan twice at once
private _gaiaRuns = (missionNamespace getVariable ["MCC_GAIA_OPERATIONAL_" + _suffix, false])
	|| {([_side] call GAIA_fnc_getGroups) isNotEqualTo []};
if (!_gaiaRuns) then {
	// The scan hands back its debug markers so the next run can delete them
	private _mkVar = "MCC_calloutMarkers_" + _suffix;
	private _mk = [_side, localNamespace getVariable [_mkVar, []]] call GAIA_fnc_analyzeTargets;
	localNamespace setVariable [_mkVar, [_mk, []] select (isNil "_mk")];
	[_side] call GAIA_fnc_getConflictAreas;
};

private _caList = missionNamespace getVariable ["MCC_GAIA_CA_" + _suffix, []];
private _groups = (groups _side) select {(units _x) isNotEqualTo []};

private _callouts = [];
if (_caList isNotEqualTo []) then {
	([_side, _caList, {[_side, _this select 0] call GAIA_fnc_getConflictAreaCost}, _groups] call GAIA_fnc_prioritizeCAs) params ["_sorted", "_info"];

	private _fighting = (_groups select {alive leader _x && {behaviour leader _x == "COMBAT"}}) apply {getPosATL leader _x};

	{
		private _caPos = _x;
		(_info getOrDefault [_caPos, [0, "Infantry", 0, 0]]) params ["", "_class", "_enemy"];
		// No friendly squad fighting there, or nobody left to fight: nobody needs CAS on it
		if (
			(count _callouts) < MCC_CALLOUT_MAX
			&& {(_fighting findIf {(_x distance2D _caPos) < MCC_CALLOUT_CONTACT_RANGE}) > -1}
			&& {!([_caPos, _side] call MCC_fnc_fireSupportAreaClear)}
		) then {
			private _urgency = [MCC_CALLOUT_SEMI, MCC_CALLOUT_URGENT] select (
				(_class in MCC_CALLOUT_RED_CLASSES) || {_enemy >= MCC_CALLOUT_RED_POINTS}
			);
			_callouts pushBack [[round (_caPos select 0), round (_caPos select 1), 0], _urgency, _class, round _enemy];
		};
	} forEach _sorted;
	_callouts resize ((count _callouts) min MCC_CALLOUT_MAX);
};

// Player requests: urgent and first; a fight on the same spot is shown once
private _reqVar = MCC_FS_CALLOUT_VAR + _suffix;
private _requests = [];
// Unscheduled, so a request that arrives right now is not lost
isNil {
	_requests = (missionNamespace getVariable [_reqVar, []]) select {
		time < (_x select 1) && {!([_x select 0, _side] call MCC_fnc_fireSupportAreaClear)}
	};
	missionNamespace setVariable [_reqVar, _requests];
};
if (_requests isNotEqualTo []) then {
	_callouts = _callouts select {
		private _spot = _x select 0;
		(_requests findIf {((_x select 0) distance2D _spot) < MCC_CALLOUT_SAME_SPOT}) < 0
	};
	_callouts = (_requests apply {
		[[round ((_x select 0) select 0), round ((_x select 0) select 1), 0], MCC_CALLOUT_URGENT, _x select 2, 0]
	}) + _callouts;
	_callouts resize ((count _callouts) min MCC_CALLOUT_MAX);
};

private _var = MCC_CALLOUT_VAR + _suffix;
if !(_callouts isEqualTo (missionNamespace getVariable [_var, []])) then {
	missionNamespace setVariable [_var, _callouts, true];
};
