/*
	MCC_fnc_fireSupportNotify  (client, remote executed by the server)
	Tells the player what came of his fire support request (MCC_fnc_fireSupportRequest) in chat and
	raises the CBA local event MCC_FS_REPLY_EVENT with [code, text] so the Squad Terminal can show it.
	Only the server may send it.
	Params:
		0: STRING - reply code (MCC_FS_REPLY_*)
		1: STRING - map grid of the target
		2: STRING - aircraft name (AIR replies)
	Returns: nothing
*/
#include "fireSupportDefines.hpp"

params [["_code", "", [""]], ["_grid", "", [""]], ["_name", "", [""]]];

if (!hasInterface) exitWith {};
if (isRemoteExecuted && {!(remoteExecutedOwner in MCC_FS_SERVER_OWNERS)}) exitWith {};

private _texts = createHashMapFromArray MCC_FS_REPLY_TEXTS;
private _text = format [_texts getOrDefault [_code, _texts get MCC_FS_REPLY_NONE], _grid, _name];
systemChat _text;
[MCC_FS_REPLY_EVENT, [_code, _text]] call CBA_fnc_localEvent;
