/*
	MCC_fnc_fireSupportTick  (server)
	Updates the live status of accepted fire support requests (MCC_fnc_fireSupportTrack) and ends them.
		ARTY  - "Firing" while the group's fire mission on the target runs; ends when its rounds are done,
		        the mission was cancelled or the group is gone.
		AIR   - "En route", then "On station" within MCC_FS_ON_STATION_RANGE, "Holding" while friendlies are
		        too close (GAIA_fnc_airHold; the requester is told once); ends when the request time
		        runs out, another request took the aircraft, it can no longer fly support (lost, out of
		        ammo, left GAIA) or no able enemy is left there. Ending it lets the aircraft go back to GAIA.
		PILOT - "Waiting for a pilot" while the callout is listed; ends when it runs out or the area is clear
		        (MCC_fnc_airCalloutsBuild drops it).
	An ended request gets the status "", which removes it from the list players see.
	Params:
		0: STRING - (optional) only this request id, default all
	Returns: nothing
*/
#include "..\..\..\gaia\functions\gaiaDefines.hpp"
#include "fireSupportDefines.hpp"

params [["_only", "", [""]]];

if (!isServer) exitWith {};

private _active = localNamespace getVariable [MCC_FS_ACTIVE_VAR, createHashMap];
private _ids = if (_only == "") then {keys _active} else {[_only]};

{
	private _id = _x;
	private _entry = _active getOrDefault [_id, []];
	if (_entry isNotEqualTo []) then {
		_entry params ["_side", "_kind", "_pos", "_grp", "_until", "_last", ["_requester", objNull], ["_toldHold", false]];
		private _status = "";
		private _type = MCC_FS_STATUS_TYPE_CAS;

		switch (_kind) do {
			case MCC_FS_KIND_ARTY: {
				_type = MCC_FS_STATUS_TYPE_ARTY;
				if (
					!isNull _grp
					&& {alive leader _grp}
					&& {time < _until}
					&& {(_grp getVariable ["GAIA_MortarRound", 0]) > 0}
					&& {((_grp getVariable ["GAIA_MortarTarget", [0,0,0]]) distance2D _pos) < 1}
				) then {_status = MCC_FS_STATUS_FIRING};
			};
			case MCC_FS_KIND_AIR: {
				private _forced = if (isNull _grp) then {[]} else {_grp getVariable [GAIA_AIR_FORCED_VAR, []]};
				private _ours = _forced isNotEqualTo [] && {((_forced select 0) distance2D _pos) < 1};
				if (
					_ours
					&& {time < (_forced param [1, 0])}
					&& {(_grp getVariable ["GAIA_ZONE_INTEND", []]) isNotEqualTo []}
					&& {[_grp] call GAIA_fnc_airCanSupport}
					&& {!([_pos, _side] call MCC_fnc_fireSupportAreaClear)}
				) then {
					if ((_grp getVariable [GAIA_AIR_HOLD_VAR, []]) isEqualTo (_forced select 0)) then {
						_status = MCC_FS_STATUS_HOLDING;
						if (!_toldHold && {!isNull _requester} && {isPlayer _requester}) then {
							[MCC_FS_REPLY_HOLD, mapGridPosition _pos, ""] remoteExecCall ["MCC_fnc_fireSupportNotify", owner _requester];
							_entry set [7, true];
						};
					} else {
						_status = [MCC_FS_STATUS_EN_ROUTE, MCC_FS_STATUS_ON_STATION] select (((vehicle leader _grp) distance2D _pos) < MCC_FS_ON_STATION_RANGE);
					};
				} else {
					// Over: the aircraft goes back to GAIA's own fights (unless another request has it now)
					if (_ours) then {_grp setVariable [GAIA_AIR_FORCED_VAR, nil, false]};
				};
			};
			case MCC_FS_KIND_PILOT: {
				private _list = missionNamespace getVariable [MCC_FS_CALLOUT_VAR + ([_side] call GAIA_fnc_sideSuffix), []];
				private _listed = (_list findIf {((_x select 0) distance2D _pos) < 1 && {time < (_x select 1)}}) > -1;
				if (_listed && {time < _until} && {!([_pos, _side] call MCC_fnc_fireSupportAreaClear)}) then {_status = MCC_FS_STATUS_WAITING};
			};
		};

		if (_status == "") then {_active deleteAt _id};
		if (_status != _last) then {
			if (_status != "") then {_entry set [5, _status]};
			if (!isNil "MCC_fnc_supportStatusSet") then {[_id, _side, _type, _pos, _status] call MCC_fnc_supportStatusSet};
		};
	};
} forEach _ids;
