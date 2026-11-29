/*
	MCC_fnc_operationIntro  (clients, sent by MCC_fnc_operationIntroStart)
	Operation intro screen: letterbox, camera sweep over the operation area (or the player's own view), the operation
	name, place, time and weather, the enemy and the objectives, and a "weapons hold" countdown that ends with
	"weapons free". The player can't fire while it plays. When it ends the client sets MCC_opIntroDone on the player
	so the server can let every AI group fire again.
	Order of work: wait for the mission to load, fade to black, build every control hidden, place the camera and let
	the scene stream in, then reveal everything in one go. A watchdog restores the camera, HUD and screen if any step
	fails or hangs.
	Params:
		0: ARRAY - [prefix, name, location, enemy, objectives, center, music, cinematic]
			prefix     STRING  e.g. "OPERATION" or "BLACK OPS"
			name       STRING  operation name, e.g. "Silver Arrow"
			location   STRING  nearest place name ("" for none)
			enemy      STRING  enemy faction name
			objectives ARRAY of STRING
			center     ARRAY   position of the operation area ([] = the player's position)
			music      STRING  CfgMusic class, "" for none
			cinematic  BOOL    true: camera over the area, false: title card over the player's view
		1: SIDE   - only players of this side see it (sideUnknown = everyone)
		2: NUMBER - intro id from the server
	Returns: nothing
*/
#define RSC_NAME "MCC_RscOperationIntro"
#define LAYER_NAME "MCC_opIntro"
// Own layer for the black fades: other scripts (respawn, role selection, other mods) fade on the default layer
#define LAYER_BLACK "MCC_opIntroBlack"

// Loading: seconds to wait for the mission to load, then frames and seconds for the loading screen to close
#define LOAD_WAIT 120
#define SETTLE_FRAMES 10
#define SETTLE_TIME 1
// Multiplayer client state "BRIEFING READ": the player is in the mission
#define CLIENT_STATE_PLAYING 10
// Seconds to wait for the player to be alive with no other camera or dialog open; after that the intro plays as a
// title card over the player's own view instead of taking the camera
#define READY_WAIT 15
// Seconds to wait for the resource to preload and open, and for the scene under the camera to stream in
#define RSC_WAIT 3
#define CAM_PRELOAD_WAIT 8
// Frames the hidden controls are drawn almost invisible so their fonts load before the reveal
#define WARM_FRAMES 3
#define WARM_FADE 0.97
// Seconds after which the watchdog ends the intro whatever state it is in
#define WATCHDOG_TIME 90

// Black screen fades (seconds)
#define FADE_TO_BLACK 0.6
#define FADE_FROM_BLACK 2
#define FADE_OUT_BLACK 1
#define FADE_END_IN 1.5
#define BLACK_HOLD 999
// Seconds the colour grading takes to fade in and out (switching it instantly is a visible flash)
#define PP_FADE 1
#define PP_PRIORITY 1501
#define PP_NEUTRAL [1, 1, 0, [0, 0, 0, 0], [1, 1, 1, 1], [0.299, 0.587, 0.114, 0]]
#define PP_GRADE [1, 1.06, -0.01, [0.1, 0.12, 0.1, 0.06], [1, 0.96, 0.88, 0.8], [0.299, 0.587, 0.114, 0]]

// Camera
#define NVG_SUN_LIMIT 0.2
#define CAM_DIST_START 420
#define CAM_DIST_END 260
#define CAM_HEIGHT_START 170
#define CAM_HEIGHT_END 90
#define CAM_ORBIT_DEG 50
#define CAM_FOV_START 0.75
#define CAM_FOV_END 0.5
#define CAM_MOVE_TIME 30

// Look
#define FONT_MONO "EtelkaMonospacePro"
#define FONT_BOLD "PuristaBold"
#define FONT_MEDIUM "PuristaMedium"
#define FONT_LIGHT "PuristaLight"
#define HEX_ACCENT "#F29E26"
#define HEX_TEXT "#ECEFE8"
#define HEX_DIM "#9AA39A"
#define COLOR_ACCENT [0.95, 0.62, 0.15, 1]
#define COLOR_BAR [0, 0, 0, 1]
#define COLOR_PANEL [0, 0, 0, 0.55]
#define COLOR_HOLD [0.75, 0.15, 0.1, 0.9]
#define COLOR_FREE [0.2, 0.6, 0.2, 0.9]

// Text size: same formula as the base RscStructuredText "size", so <t size='1'> is one unit. Control heights are
// worked out from it (and grown to the real text height) so no line is cut off at any interface size.
#define TEXT_UNIT ((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)
#define LINE_SPACING 1.3
#define SIZE_HEADER 0.8
#define SIZE_LABEL 1.1
#define SIZE_TITLE 3.2
#define SIZE_SUB 1.2
#define SIZE_ROW 0.85
#define SIZE_PILL 1
#define SIZE_HINT 0.8

// Layout, in parts of the safe zone width (W) or height (H)
#define BAR_H 0.1
#define MARGIN_W 0.04
#define BLOCK_X_W 0.08
#define BLOCK_Y_H 0.3
#define BLOCK_W 0.5
#define BLOCK_GAP_H 0.008
#define STRIPE_GAP_W 0.012
#define STRIPE_W 0.0025
#define RULE_W 0.3
#define RULE_H 0.004
#define TITLE_SLIDE_W 0.03
#define PANEL_W 0.34
#define PANEL_PAD_H 0.014
#define PANEL_GAP_H 0.03
#define KEY_W 0.09
#define PILL_W 0.18
#define PILL_PAD_H 0.01
#define HEADER_W 0.5

// Timing (seconds)
#define LETTERBOX_TIME 1
#define FADE_SHORT 0.5
#define FADE_MED 0.8
#define FADE_LONG 1.2
#define STEP_SHORT 0.4
#define STEP_MED 0.8
#define STEP_LONG 1.2
#define ROW_STAGGER 0.15
#define COUNTDOWN_FROM 5
#define FREE_HOLD 1.5
#define MUSIC_FADE 6
#define MUSIC_TAIL 5
#define MUSIC_VOLUME_DEFAULT 0.5

// Texts and limits
#define PREFIX_MAX 24
#define NAME_MAX 40
#define TEXT_MAX 70
#define MAX_OBJECTIVE_LINES 5
#define FALLBACK_PREFIX "OPERATION"
#define FALLBACK_ENEMY "Unknown"
#define FALLBACK_OBJECTIVE "See the briefing"
#define TEXT_HEADER "MCC 5   /   OPERATION ORDER"
#define TEXT_HINT_HOLD "ALL UNITS HOLD FIRE UNTIL THE ORDER ENDS"
#define TEXT_HINT_FREE "GOOD LUCK"
#define TEXT_PILL_HOLD "WEAPONS HOLD   %1"
#define TEXT_PILL_FREE "WEAPONS FREE"
#define TEXT_MORE "+%1 more in the briefing"
#define KEY_ENEMY "ENEMY"
#define KEY_TIME "TIME"
#define KEY_GRID "GRID"
#define KEY_TASKS "TASKS"
#define SOUND_TICK "FD_Timer_F"
#define SOUND_FREE "FD_Start_F"

if (!hasInterface) exitWith {};
if (!canSuspend) exitWith {_this spawn MCC_fnc_operationIntro};

params [["_data", [], [[]]], ["_side", sideUnknown, [sideUnknown]], ["_id", 0, [0]]];
if ((missionNamespace getVariable ["MCC_opIntroShown", 0]) == _id) exitWith {};
MCC_opIntroShown = _id;

// Shared state for the cleanup and the watchdog. MCC_fnc_MWopenBriefing waits for "finished", so it's set before
// any wait: the briefing then never opens on top of the intro.
private _state = createHashMapFromArray [["id", _id], ["finished", false], ["black", false]];
MCC_opIntroState = _state;

// If this script dies before the real watchdog starts, the briefing must not wait for ever.
// Nothing is on screen yet at this point, so marking it finished is enough.
[_state] spawn {
	params ["_state"];
	uiSleep (LOAD_WAIT + READY_WAIT + WATCHDOG_TIME);
	_state set ["finished", true];
};

// Ends the intro without anything shown yet
private _fnc_skip = {
	params ["_state"];
	_state set ["finished", true];
	if (!isNull player) then {player setVariable ["MCC_opIntroDone", _state getOrDefault ["id", 0], true]};
};

// Puts everything back: hold fire handler, camera, colour grading, screen layers, HUD, music. Safe to call twice.
private _fnc_cleanup = {
	params ["_state"];
	if (_state getOrDefault ["finished", true]) exitWith {};
	_state set ["finished", true];

	private _eh = _state getOrDefault ["firedEH", -1];
	private _unit = _state getOrDefault ["firedUnit", objNull];
	if (_eh > -1 && {!isNull _unit}) then {_unit removeEventHandler ["FiredMan", _eh]};

	private _black = _state getOrDefault ["blackLayer", -1];
	private _cam = _state getOrDefault ["cam", objNull];
	if (!isNull _cam) then {
		// Switch back under a black screen so the jump to the player's view never shows
		if (_black > -1) then {_black cutText ["", "BLACK FADED", BLACK_HOLD]};
		_cam cameraEffect ["terminate", "back"];
		camDestroy _cam;
		camUseNVG false;
	};

	private _pp = _state getOrDefault ["pp", []];
	{
		_x ppEffectAdjust PP_NEUTRAL;
		_x ppEffectCommit PP_FADE;
	} forEach _pp;
	_pp spawn {
		uiSleep PP_FADE;
		{ppEffectDestroy _x} forEach _this;
	};

	private _layer = _state getOrDefault ["layer", -1];
	if (_layer > -1) then {_layer cutText ["", "PLAIN"]};
	if (_black > -1 && {(_state getOrDefault ["black", false]) || {!isNull _cam}}) then {
		_black cutText ["", "BLACK IN", FADE_END_IN];
		_state set ["black", false];
	};
	showHUD (_state getOrDefault ["hud", true]);

	if ((_state getOrDefault ["musicName", ""]) != "") then {
		[_state getOrDefault ["music", MUSIC_VOLUME_DEFAULT]] spawn {
			params ["_volume"];
			MUSIC_TAIL fadeMusic 0;
			sleep MUSIC_TAIL;
			playMusic "";
			0 fadeMusic _volume;
		};
	};
	if (!isNull player) then {player setVariable ["MCC_opIntroDone", _state getOrDefault ["id", 0], true]};
};

//------------------------------------------------------------ Wait for the mission to load ------------------------------------------------------------
// diag_tickTime for the time limits: on a joining client "time" jumps to the server's time a few seconds in
private _loadBy = diag_tickTime + LOAD_WAIT;
waitUntil {
	sleep 0.2;
	(!isNull player && {!isNull (findDisplay 46)} && {time > 1}
		&& {!isMultiplayer || {isServer} || {getClientStateNumber >= CLIENT_STATE_PLAYING}})
	|| {diag_tickTime > _loadBy}
};
if (isNull player || {isNull (findDisplay 46)}) exitWith {[_state] call _fnc_skip};
private _settleFrame = diag_frameNo + SETTLE_FRAMES;
waitUntil {diag_frameNo > _settleFrame};
sleep SETTLE_TIME;

// Joined after the hold ended, too late, or not for this side
if !(missionNamespace getVariable ["MCC_opIntroHold", true]) exitWith {[_state] call _fnc_skip};
if (_side != sideUnknown && {side group player != _side}) exitWith {[_state] call _fnc_skip};

// Don't take the camera from a respawn screen, a role selection dialog, the map or another script's camera
private _fnc_ready = {alive player && {!dialog} && {!visibleMap} && {cameraOn == vehicle player} && {isNull curatorCamera}};
private _readyBy = diag_tickTime + READY_WAIT;
waitUntil {sleep 0.2; (call _fnc_ready) || {diag_tickTime > _readyBy}};

//------------------------------------------------------------ Intro data, read once with fallbacks ------------------------------------------------------------
_data params [
	["_prefix", "", [""]],
	["_name", "", [""]],
	["_location", "", [""]],
	["_enemy", "", [""]],
	["_objectives", [], [[]]],
	["_center", [], [[]]],
	["_music", "", [""]],
	["_cinematic", true, [true]]
];
if !(call _fnc_ready) then {_cinematic = false};

private _fnc_esc = {
	params ["_s"];
	_s = (_s splitString "&") joinString "&amp;";
	_s = (_s splitString "<") joinString "&lt;";
	(_s splitString ">") joinString "&gt;"
};
private _fnc_spaced = {
	params ["_s"];
	(toUpperANSI _s splitString "") joinString " "
};
// Trimmed text, the fallback when empty, cut to a maximum length
private _fnc_text = {
	params ["_value", "_fallback", "_max"];
	private _s = if (_value isEqualType "") then {[_value] call BIS_fnc_trimString} else {""};
	if (_s == "") then {_s = _fallback};
	if (count _s > _max) then {_s = (_s select [0, _max - 3]) + "..."};
	_s
};

if !(count _center >= 2 && {((_center select [0, 2]) findIf {!(_x isEqualType 0)}) < 0}) then {_center = getPosATL player};
_center = [_center select 0, _center select 1, 0];

private _place = [_location, getText (configFile >> "CfgWorlds" >> worldName >> "description"), TEXT_MAX] call _fnc_text;
if (_place == "") then {_place = worldName};
_prefix = [_prefix, FALLBACK_PREFIX, PREFIX_MAX] call _fnc_text;
_name = [_name, [briefingName, _place, NAME_MAX] call _fnc_text, NAME_MAX] call _fnc_text;
_enemy = [_enemy, FALLBACK_ENEMY, TEXT_MAX] call _fnc_text;
_objectives = (_objectives select {_x isEqualType "" && {([_x] call BIS_fnc_trimString) != ""}}) apply {[_x, "", TEXT_MAX] call _fnc_text};
if !(_music isEqualType "") then {_music = ""};

date params ["_year", "_month", "_day"];
private _months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
private _dateText = format ["%1 %2 %3", _day, _months select ((_month - 1) max 0 min 11), _year];
private _timeText = [daytime, "HH:MM"] call BIS_fnc_timeToString;
private _weather = switch (true) do {
	case (rain > 0.3): {"Rain"};
	case (overcast > 0.7): {"Overcast"};
	case (overcast > 0.35): {"Cloudy"};
	default {"Clear"};
};
if (fog > 0.3) then {_weather = _weather + ", fog"};
private _grid = mapGridPosition _center;

private _rows = [[KEY_ENEMY, _enemy], [KEY_TIME, format ["%1  %2", _timeText, _weather]], [KEY_GRID, _grid]];
if (_objectives isEqualTo []) then {
	_rows pushBack [KEY_TASKS, FALLBACK_OBJECTIVE];
} else {
	{
		if (_forEachIndex < MAX_OBJECTIVE_LINES) then {
			_rows pushBack [[KEY_TASKS, ""] select (_forEachIndex > 0), format ["%1%2  %3", ["0", ""] select (_forEachIndex >= 9), _forEachIndex + 1, _x]];
		};
	} forEach _objectives;
	if (count _objectives > MAX_OBJECTIVE_LINES) then {_rows pushBack ["", format [TEXT_MORE, count _objectives - MAX_OBJECTIVE_LINES]]};
};

//------------------------------------------------------------ Start: state, watchdog, hold fire, black ------------------------------------------------------------
// Register the intro layer before the black one so the black is drawn in front of it
private _layer = LAYER_NAME call BIS_fnc_rscLayer;
private _black = LAYER_BLACK call BIS_fnc_rscLayer;
_state set ["layer", _layer];
_state set ["blackLayer", _black];
_state set ["hud", shownHUD];
_state set ["music", musicVolume];
_state set ["musicName", _music];

[_state, _fnc_cleanup] spawn {
	params ["_state", "_fnc_cleanup"];
	private _deadline = time + WATCHDOG_TIME;
	waitUntil {sleep 1; (_state getOrDefault ["finished", true]) || {time > _deadline}};
	[_state] call _fnc_cleanup;
};

_state set ["firedUnit", player];
_state set ["firedEH", player addEventHandler ["FiredMan", {
	params ["", "", "", "", "", "", "_projectile"];
	deleteVehicle _projectile;
}]];

// Cinematic: fade the player's view to black (a fade, not a cut) and keep it black until everything is ready
if (_cinematic) then {
	_state set ["black", true];
	_black cutText ["", "BLACK OUT", FADE_TO_BLACK];
	sleep FADE_TO_BLACK;
	_black cutText ["", "BLACK FADED", BLACK_HOLD];
};
showHUD false;

//------------------------------------------------------------ Screen, built hidden ------------------------------------------------------------
private _rscBy = diag_tickTime + RSC_WAIT;
waitUntil {(preloadTitleRsc [RSC_NAME, "PLAIN"]) || {diag_tickTime > _rscBy}};
uiNamespace setVariable [RSC_NAME, displayNull];
_layer cutRsc [RSC_NAME, "PLAIN", 0, false];
_rscBy = diag_tickTime + RSC_WAIT;
waitUntil {!isNull (uiNamespace getVariable [RSC_NAME, displayNull]) || {diag_tickTime > _rscBy}};
private _d = uiNamespace getVariable [RSC_NAME, displayNull];
if (isNull _d) exitWith {[_state] call _fnc_cleanup};

private _sx = safezoneX;
private _sy = safezoneY;
private _sw = safezoneW;
private _sh = safezoneH;
private _u = TEXT_UNIT;
private _barH = BAR_H * _sh;
// Every control that fades in; they start almost invisible and are hidden fully once their fonts are loaded
private _all = [];

private _fnc_ctrl = {
	params ["_class", "_pos", ["_fade", WARM_FADE]];
	private _c = _d ctrlCreate [_class, -1];
	_c ctrlSetPosition _pos;
	_c ctrlSetFade _fade;
	_c ctrlCommit 0;
	_c
};
// Structured text sized to its text: never shorter than one line, taller when the text wraps. _text is escaped.
private _fnc_label = {
	params ["_pos", "_font", "_size", "_color", "_text", ["_align", "left"]];
	_pos params ["_lx", "_ly", "_lw"];
	private _minH = _size * _u * LINE_SPACING;
	private _c = ["RscStructuredText", [_lx, _ly, _lw, _minH]] call _fnc_ctrl;
	_c ctrlSetStructuredText parseText format ["<t font='%1' size='%2' color='%3' align='%4'>%5</t>", _font, _size, _color, _align, _text];
	private _h = (ctrlTextHeight _c) max _minH;
	_c ctrlSetPosition [_lx, _ly, _lw, _h];
	_c ctrlCommit 0;
	_all pushBack _c;
	[_c, _h]
};
private _fnc_moveY = {
	params ["_c", "_y"];
	(ctrlPosition _c) params ["_cx", "", "_cw", "_ch"];
	_c ctrlSetPosition [_cx, _y, _cw, _ch];
	_c ctrlCommit 0;
};

// Letterbox, off screen until the reveal
private _top = ["RscText", [_sx, _sy - _barH, _sw, _barH], 0] call _fnc_ctrl;
_top ctrlSetBackgroundColor COLOR_BAR;
private _bottom = ["RscText", [_sx, _sy + _sh, _sw, _barH], 0] call _fnc_ctrl;
_bottom ctrlSetBackgroundColor COLOR_BAR;

// Header line in the top bar
private _headerY = _sy + (_barH - SIZE_HEADER * _u * LINE_SPACING) / 2;
([[_sx + MARGIN_W * _sw, _headerY, HEADER_W * _sw], FONT_MONO, SIZE_HEADER, HEX_DIM, TEXT_HEADER] call _fnc_label) params ["_header"];
([[_sx + (1 - MARGIN_W - HEADER_W) * _sw, _headerY, HEADER_W * _sw], FONT_MONO, SIZE_HEADER, HEX_DIM,
	[format ["%1   /   %2   /   GRID %3", _dateText, _timeText, _grid]] call _fnc_esc, "right"] call _fnc_label) params ["_headerR"];

// Title block: label, name, accent rule, place. Stacked by the real height of each line.
private _bx = _sx + BLOCK_X_W * _sw;
private _bw = BLOCK_W * _sw;
private _blockTop = _sy + BLOCK_Y_H * _sh;
private _cy = _blockTop;
([[_bx, _cy, _bw], FONT_MEDIUM, SIZE_LABEL, HEX_ACCENT, [[_prefix] call _fnc_spaced] call _fnc_esc] call _fnc_label) params ["_label", "_labelH"];
_cy = _cy + _labelH;
([[_bx + TITLE_SLIDE_W * _sw, _cy, _bw], FONT_BOLD, SIZE_TITLE, HEX_TEXT, [toUpperANSI _name] call _fnc_esc] call _fnc_label) params ["_title", "_titleH"];
private _titlePos = [_bx, _cy, _bw, _titleH];
_cy = _cy + _titleH + BLOCK_GAP_H * _sh;
private _rule = ["RscText", [_bx, _cy, 0, RULE_H * _sh], 0] call _fnc_ctrl;
_rule ctrlSetBackgroundColor COLOR_ACCENT;
private _ruleY = _cy;
_cy = _cy + RULE_H * _sh + BLOCK_GAP_H * _sh;
([[_bx, _cy, _bw], FONT_LIGHT, SIZE_SUB, HEX_DIM, [format ["%1   /   %2", toUpperANSI _place, toUpperANSI worldName]] call _fnc_esc] call _fnc_label) params ["_sub", "_subH"];
_cy = _cy + _subH;
private _stripe = ["RscText", [_bx - STRIPE_GAP_W * _sw, _blockTop, STRIPE_W * _sw, 0], 0] call _fnc_ctrl;
_stripe ctrlSetBackgroundColor COLOR_ACCENT;
private _blockH = _cy - _blockTop;

// Order panel on the right, above the bottom bar. The background is created first so it is drawn behind the rows.
private _pw = PANEL_W * _sw;
private _px = _sx + _sw - MARGIN_W * _sw - _pw;
private _pad = PANEL_PAD_H * _sh;
private _keyW = KEY_W * _sw;
private _panel = ["RscText", [_px, _sy, _pw, 0]] call _fnc_ctrl;
_panel ctrlSetBackgroundColor COLOR_PANEL;
_all pushBack _panel;
private _panelLine = ["RscText", [_px, _sy, _pw, RULE_H * _sh]] call _fnc_ctrl;
_panelLine ctrlSetBackgroundColor COLOR_ACCENT;
_all pushBack _panelLine;
private _rowCtrls = [];
private _ph = _pad;
{
	_x params ["_key", "_value"];
	([[_px + _pad, _sy, _keyW], FONT_MONO, SIZE_ROW, HEX_ACCENT, [_key] call _fnc_esc] call _fnc_label) params ["_k", "_kh"];
	([[_px + _pad + _keyW, _sy, _pw - 2 * _pad - _keyW], FONT_MONO, SIZE_ROW, HEX_TEXT, [_value] call _fnc_esc] call _fnc_label) params ["_v", "_vh"];
	_rowCtrls pushBack [_k, _v, _ph];
	_ph = _ph + (_kh max _vh);
} forEach _rows;
_ph = _ph + _pad;
private _py = _sy + _sh - _barH - PANEL_GAP_H * _sh - _ph;
_panel ctrlSetPosition [_px, _py, _pw, _ph];
_panel ctrlCommit 0;
[_panelLine, _py] call _fnc_moveY;
{
	_x params ["_k", "_v", "_off"];
	[_k, _py + _off] call _fnc_moveY;
	[_v, _py + _off] call _fnc_moveY;
} forEach _rowCtrls;

// Bottom bar: hint on the left, weapons hold pill on the right
private _hintH = SIZE_HINT * _u * LINE_SPACING;
([[_sx + MARGIN_W * _sw, _sy + _sh - _barH + (_barH - _hintH) / 2, HEADER_W * _sw], FONT_MONO, SIZE_HINT, HEX_DIM, TEXT_HINT_HOLD] call _fnc_label) params ["_hint"];
private _pillW = PILL_W * _sw;
private _pillTextH = SIZE_PILL * _u * LINE_SPACING;
private _pillH = _pillTextH + 2 * PILL_PAD_H * _sh;
private _pillX = _sx + _sw - MARGIN_W * _sw - _pillW;
private _pillY = _sy + _sh - _barH + (_barH - _pillH) / 2;
private _pillBg = ["RscText", [_pillX, _pillY, _pillW, _pillH]] call _fnc_ctrl;
_pillBg ctrlSetBackgroundColor COLOR_HOLD;
_all pushBack _pillBg;
([[_pillX, _pillY + PILL_PAD_H * _sh, _pillW], FONT_BOLD, SIZE_PILL, HEX_TEXT, format [TEXT_PILL_HOLD, COUNTDOWN_FROM], "center"] call _fnc_label) params ["_pillText"];
private _fnc_pill = {
	params ["_text"];
	_pillText ctrlSetStructuredText parseText format ["<t font='%1' size='%2' color='%3' align='center'>%4</t>", FONT_BOLD, SIZE_PILL, HEX_TEXT, _text];
};
private _fnc_hint = {
	params ["_text"];
	_hint ctrlSetStructuredText parseText format ["<t font='%1' size='%2' color='%3'>%4</t>", FONT_MONO, SIZE_HINT, HEX_DIM, _text];
};

//------------------------------------------------------------ Camera, preloaded under the black screen ------------------------------------------------------------
private _cam = objNull;
private _camEnd = [];
if (_cinematic) then {
	private _dir = random 360;
	private _p1 = _center getPos [CAM_DIST_START, _dir];
	_p1 set [2, CAM_HEIGHT_START];
	_camEnd = _center getPos [CAM_DIST_END, _dir + CAM_ORBIT_DEG];
	_camEnd set [2, CAM_HEIGHT_END];

	showCinemaBorder false;
	_cam = "camera" camCreate _p1;
	_state set ["cam", _cam];
	_cam cameraEffect ["internal", "back"];
	cameraEffectEnableHUD false;
	camUseNVG (sunOrMoon < NVG_SUN_LIMIT);
	_cam camSetTarget _center;
	_cam camSetFov CAM_FOV_START;
	_cam camCommit 0;

	// Stream in the start of the sweep, then its end, so nothing pops in once the screen is visible
	_cam camPreparePos _p1;
	_cam camPrepareTarget _center;
	_cam camPrepareFov CAM_FOV_START;
	_cam camPreload CAM_PRELOAD_WAIT;
	private _camBy = diag_tickTime + CAM_PRELOAD_WAIT;
	waitUntil {camPreloaded _cam || {diag_tickTime > _camBy}};
	waitUntil {(preloadCamera _camEnd) || {diag_tickTime > _camBy}};
};

private _warmFrame = diag_frameNo + WARM_FRAMES;
waitUntil {diag_frameNo > _warmFrame};
{
	_x ctrlSetFade 1;
	_x ctrlCommit 0;
} forEach _all;

if (_state getOrDefault ["finished", true]) exitWith {};

//------------------------------------------------------------ Reveal ------------------------------------------------------------
// Light colour grading, faded in (no film grain: it flickers)
private _pp = [];
private _cc = -1;
private _prio = PP_PRIORITY;
while {_cc = ppEffectCreate ["ColorCorrections", _prio]; _cc < 0} do {_prio = _prio + 1};
_cc ppEffectEnable true;
_cc ppEffectAdjust PP_NEUTRAL;
_cc ppEffectCommit 0;
_cc ppEffectAdjust PP_GRADE;
_cc ppEffectCommit (PP_FADE * 2);
_pp pushBack _cc;
_state set ["pp", _pp];

if (_cinematic) then {
	_cam camSetPos _camEnd;
	_cam camSetFov CAM_FOV_END;
	_cam camCommit CAM_MOVE_TIME;
};
if (_music != "") then {playMusic _music};
if (_cinematic) then {
	_black cutText ["", "BLACK IN", FADE_FROM_BLACK];
	_state set ["black", false];
};

private _fnc_show = {
	params ["_c", "_time", ["_pos", []]];
	if (_pos isNotEqualTo []) then {_c ctrlSetPosition _pos};
	_c ctrlSetFade 0;
	_c ctrlCommit _time;
};

_top ctrlSetPosition [_sx, _sy, _sw, _barH];
_bottom ctrlSetPosition [_sx, _sy + _sh - _barH, _sw, _barH];
_top ctrlCommit LETTERBOX_TIME;
_bottom ctrlCommit LETTERBOX_TIME;
sleep LETTERBOX_TIME;

[_header, FADE_MED] call _fnc_show;
[_headerR, FADE_MED] call _fnc_show;
sleep STEP_SHORT;

_stripe ctrlSetPosition [_bx - STRIPE_GAP_W * _sw, _blockTop, STRIPE_W * _sw, _blockH];
_stripe ctrlCommit FADE_MED;
[_label, FADE_MED] call _fnc_show;
sleep STEP_SHORT;
[_title, FADE_LONG, _titlePos] call _fnc_show;
sleep STEP_MED;
_rule ctrlSetPosition [_bx, _ruleY, RULE_W * _sw, RULE_H * _sh];
_rule ctrlCommit FADE_MED;
[_sub, FADE_MED] call _fnc_show;
sleep STEP_LONG;

[_panel, FADE_SHORT] call _fnc_show;
[_panelLine, FADE_SHORT] call _fnc_show;
sleep STEP_SHORT;
{
	_x params ["_k", "_v"];
	[_k, FADE_SHORT] call _fnc_show;
	[_v, FADE_SHORT] call _fnc_show;
	sleep ROW_STAGGER;
} forEach _rowCtrls;
sleep STEP_MED;

[_hint, FADE_SHORT] call _fnc_show;
[_pillBg, FADE_SHORT] call _fnc_show;
[_pillText, FADE_SHORT] call _fnc_show;
sleep STEP_SHORT;

//------------------------------------------------------------ Weapons hold, then weapons free ------------------------------------------------------------
for "_i" from COUNTDOWN_FROM to 1 step -1 do {
	if (_state getOrDefault ["finished", true]) exitWith {};
	[format [TEXT_PILL_HOLD, _i]] call _fnc_pill;
	playSound SOUND_TICK;
	sleep 1;
};
if (_state getOrDefault ["finished", true]) exitWith {};
_pillBg ctrlSetBackgroundColor COLOR_FREE;
[TEXT_PILL_FREE] call _fnc_pill;
[TEXT_HINT_FREE] call _fnc_hint;
playSound SOUND_FREE;
if (_music != "") then {MUSIC_FADE fadeMusic 0};
sleep FREE_HOLD;

//------------------------------------------------------------ Out ------------------------------------------------------------
// The watchdog may have ended it during a sleep: never black the screen after that
if (_state getOrDefault ["finished", true]) exitWith {};
if (_cinematic) then {
	_state set ["black", true];
	_black cutText ["", "BLACK OUT", FADE_OUT_BLACK];
	sleep FADE_OUT_BLACK;
} else {
	{
		_x ctrlSetFade 1;
		_x ctrlCommit FADE_MED;
	} forEach ((allControls _d) - [_top, _bottom]);
	_top ctrlSetPosition [_sx, _sy - _barH, _sw, _barH];
	_bottom ctrlSetPosition [_sx, _sy + _sh, _sw, _barH];
	_top ctrlCommit LETTERBOX_TIME;
	_bottom ctrlCommit LETTERBOX_TIME;
	sleep LETTERBOX_TIME;
};

[_state] call _fnc_cleanup;
