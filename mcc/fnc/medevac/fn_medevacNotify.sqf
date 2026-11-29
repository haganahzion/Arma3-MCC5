/*
	MCC_fnc_medevacNotify
	Client: shows a medevac / air evac message to this player (hint and system chat).
	Only accepts calls from the server or from this machine.
	Params:
		0: STRING - message
	Returns: nothing
	Example: ["Medevac on the way."] remoteExec ["MCC_fnc_medevacNotify", _player];
*/
#include "medevacDefines.hpp"

params [["_text", "", [""]]];

if (!hasInterface || {_text == ""}) exitWith {};
if !(MEDEVAC_FROM_SERVER) exitWith {};

hintSilent _text;
systemChat _text;
