// Squad Terminal: shared numbers, names, texts and layout

// Dialog (idd must match class MCC_RscSquadTerminal in mcc\dialogs\mcc_squadTerminal.hpp)
#define MCC_ST_DIALOG				"MCC_RscSquadTerminal"
#define MCC_ST_IDD					9830
#define MCC_ST_IDC_MAP				9831
#define MCC_ST_IDC_STATUS			9832
#define MCC_ST_IDC_CLOCK			9833
#define MCC_ST_IDC_COUNT			9834
#define MCC_ST_IDC_CALLS			9835
#define MCC_ST_IDC_FIRE				9840
#define MCC_ST_IDC_ARTY				9841
#define MCC_ST_IDC_AIR				9842
#define MCC_ST_IDC_AUTO				9843
#define MCC_ST_IDC_MEDEVAC			9844
#define MCC_ST_IDC_AIREVAC			9845
#define MCC_ST_IDC_HERE				9846
#define MCC_ST_IDC_CANCEL			9847
#define MCC_ST_IDC_CENTER			9848
#define MCC_ST_IDC_CLOSE			9849
#define MCC_ST_IDC_RESUPPLY			9850

// Control classes from mcc_squadTerminal.hpp, and the vanilla map
#define MCC_ST_CLASS_TEXT			"MCC_SquadTerminal_Text"
#define MCC_ST_CLASS_STEXT			"MCC_SquadTerminal_StructuredText"
#define MCC_ST_CLASS_BUTTON			"MCC_SquadTerminal_Button"
#define MCC_ST_CLASS_BUTTON_OLD		"MCC_SquadTerminal_ButtonVintage"
#define MCC_ST_CLASS_MAP			"RscMapControl"

// uiNamespace keys
#define MCC_ST_UI_DISPLAY			"MCC_squadTerminal_display"
#define MCC_ST_UI_PFH				"MCC_squadTerminal_pfh"
#define MCC_ST_UI_MODE				"MCC_squadTerminal_mode"
#define MCC_ST_UI_FIRE_OPEN			"MCC_squadTerminal_fireOpen"
#define MCC_ST_UI_MOUSE				"MCC_squadTerminal_mouse"
#define MCC_ST_UI_DOWN				"MCC_squadTerminal_down"
#define MCC_ST_UI_FRIENDLY			"MCC_squadTerminal_friendly"
#define MCC_ST_UI_SQUAD				"MCC_squadTerminal_squad"
#define MCC_ST_UI_ENEMY				"MCC_squadTerminal_enemy"
#define MCC_ST_UI_BASES				"MCC_squadTerminal_bases"
#define MCC_ST_UI_LAST_SEND			"MCC_squadTerminal_lastSend"
#define MCC_ST_UI_CALLOUTS			"MCC_squadTerminal_callouts"
#define MCC_ST_UI_SUPPORT			"MCC_squadTerminal_support"
#define MCC_ST_UI_THEME				"MCC_squadTerminal_theme"
// localNamespace key of the marker icon cache
#define MCC_ST_ICON_CACHE			"MCC_squadTerminal_icons"

// Button actions that are not pick modes
#define MCC_ST_BTN_FIRE				"FIRE"
#define MCC_ST_BTN_HERE				"HERE"
#define MCC_ST_BTN_CANCEL			"CANCEL"
#define MCC_ST_BTN_CENTER			"CENTER"
#define MCC_ST_BTN_CLOSE			"CLOSE"

// Unit variable holding the action menu id
#define MCC_ST_ACTION_VAR			"MCC_squadTerminal_action"

// Settings (mcc\settings\squadTerminalSettings.sqf)
#define MCC_ST_SETTING_ON			"MCC_squadTerminal"
#define MCC_ST_SETTING_AGE			"MCC_squadTerminalContactAge"
#define MCC_ST_DEFAULT_AGE			300
#define MCC_ST_SETTING_STYLE		"MCC_squadTerminalStyle"
#define MCC_ST_STYLE_MODERN			0
#define MCC_ST_STYLE_VINTAGE		1

// Pick modes: what a map click sends
#define MCC_ST_MODE_NONE			""
#define MCC_ST_MODE_ARTY			"ARTY"
#define MCC_ST_MODE_AIR				"AIR"
#define MCC_ST_MODE_AUTO			"AUTO"
#define MCC_ST_MODE_MEDEVAC			"MEDEVAC"
#define MCC_ST_MODE_AIREVAC			"AIREVAC"
#define MCC_ST_MODE_RESUPPLY		"RESUPPLY"
#define MCC_ST_FIRE_MODES			[MCC_ST_MODE_ARTY, MCC_ST_MODE_AIR, MCC_ST_MODE_AUTO]
// Calls sent to a point near the squad (the Here button is shown)
#define MCC_ST_EVAC_MODES			[MCC_ST_MODE_MEDEVAC, MCC_ST_MODE_AIREVAC, MCC_ST_MODE_RESUPPLY]

// Functions from other MCC parts (may be missing in a mission)
#define MCC_ST_FNC_FIRE				"MCC_fnc_fireSupportCall"
#define MCC_ST_FNC_MEDEVAC			"MCC_fnc_medevacCall"
#define MCC_ST_FNC_AIREVAC			"MCC_fnc_airEvacCall"
#define MCC_ST_FNC_RESUPPLY			"MCC_fnc_resupplyCall"
#define MCC_ST_FNC_SUFFIX			"GAIA_fnc_sideSuffix"

// Data from other MCC parts
#define MCC_ST_BASES_VAR			"MCC_medevac_bases"
#define MCC_ST_GAIA_INFO_VAR		"GAIA_TargetInfo_"
#define MCC_ST_GAIA_KNOWN_VAR		"GAIA_KNOWN_TARGETS_"
// Support calls in progress (MCC_fnc_supportStatusSet): [[id, type, position, status, time], ...]
#define MCC_ST_SUPPORT_VAR			"MCC_supportActive_"
#define MCC_ST_SUPPORT_MEDEVAC		"MEDEVAC"
#define MCC_ST_SUPPORT_AIREVAC		"AIREVAC"
#define MCC_ST_SUPPORT_RESUPPLY		"RESUPPLY"
// Most calls listed in the side panel
#define MCC_ST_SUPPORT_ROWS			5

// Seconds between two rebuilds of the draw lists
#define MCC_ST_REFRESH				1.5
// How far (m) each friendly leader's own knowledge is read
#define MCC_ST_SCAN_RANGE			1500
// Squad knowledge with a worse position accuracy (m) than this is not shown
#define MCC_ST_MAX_ACCURACY			60
// Friendship under this value means enemy (same value GAIA uses)
#define MCC_ST_ENEMY_FRIENDSHIP		0.6
// Seconds a click needs to be released within, and how far (screen units) the mouse may move, to count as a click
#define MCC_ST_CLICK_TIME			0.4
#define MCC_ST_CLICK_MOVE			0.01
// Seconds before the same call can be sent again
#define MCC_ST_SEND_COOLDOWN		3
// Lowest alpha of the oldest enemy contact
#define MCC_ST_MIN_ALPHA			0.25
// Map zoom used by Center on me, and how long the move takes (s)
#define MCC_ST_CENTER_ZOOM			0.08
#define MCC_ST_CENTER_TIME			0.4

// Marker icons (CfgMarkers class names; the icon path is read from config)
#define MCC_ST_FRIENDLY_PREFIX		"b_"
#define MCC_ST_ENEMY_PREFIX			"o_"
#define MCC_ST_TYPE_INF				"inf"
#define MCC_ST_TYPE_MOTOR			"motor_inf"
#define MCC_ST_TYPE_MECH			"mech_inf"
#define MCC_ST_TYPE_ARMOR			"armor"
#define MCC_ST_TYPE_AIR				"air"
#define MCC_ST_TYPE_PLANE			"plane"
#define MCC_ST_TYPE_NAVAL			"naval"
#define MCC_ST_TYPE_STATIC			"art"
#define MCC_ST_TYPE_UNKNOWN			"unknown"
#define MCC_ST_ICON_MEMBER			"\A3\ui_f\data\map\vehicleicons\iconMan_ca.paa"
#define MCC_ST_ICON_CURSOR			"\A3\ui_f\data\map\markers\military\destroy_CA.paa"
#define MCC_ST_ICON_PICKUP			"\A3\ui_f\data\map\markers\military\pickup_CA.paa"
#define MCC_ST_ICON_CALLOUT			"\A3\ui_f\data\map\markers\military\warning_CA.paa"
#define MCC_ST_ICON_BASE			"\A3\ui_f\data\map\markers\nato\b_hq.paa"
#define MCC_ST_ICON_HEAL			"\A3\ui_f\data\map\vehicleicons\pictureHeal_ca.paa"
// Resupply call: the rearm task icon, else the truck map icon
#define MCC_ST_ICON_REARM			"\A3\ui_f\data\igui\cfg\simpleTasks\types\rearm_ca.paa"
#define MCC_ST_ICON_TRUCK			"\A3\ui_f\data\map\vehicleicons\iconTruck_ca.paa"

// Draw sizes (pixels) and fonts
#define MCC_ST_SIZE_GROUP			26
#define MCC_ST_SIZE_SQUAD			32
#define MCC_ST_SIZE_MEMBER			16
#define MCC_ST_SIZE_ENEMY			24
#define MCC_ST_SIZE_CALLOUT			22
#define MCC_ST_SIZE_CURSOR			30
#define MCC_ST_SIZE_BASE			24
#define MCC_ST_SIZE_SUPPORT			30
#define MCC_ST_MAP_TEXT				0.04
#define MCC_ST_FONT_MONO			"EtelkaMonospacePro"
#define MCC_ST_FONT_MEDIUM			"PuristaMedium"
#define MCC_ST_FONT_BOLD			"PuristaBold"
#define MCC_ST_FONT_LIGHT			"PuristaLight"

// Colours
#define MCC_ST_COLOR_WEST			[0, 0.3, 0.6, 1]
#define MCC_ST_COLOR_EAST			[0.5, 0, 0, 1]
#define MCC_ST_COLOR_INDEP			[0, 0.5, 0, 1]
#define MCC_ST_COLOR_OTHER			[0.4, 0, 0.5, 1]
#define MCC_ST_COLOR_ENEMY			[0.9, 0.1, 0.05, 1]
#define MCC_ST_COLOR_CALLOUT		[1, 0.45, 0.1, 1]
#define MCC_ST_COLOR_FIRE_CALL		[1, 0.55, 0, 1]
#define MCC_ST_COLOR_MEDEVAC_CALL	[0.2, 0.85, 0.35, 1]
#define MCC_ST_COLOR_AIREVAC_CALL	[0.25, 0.6, 1, 1]
#define MCC_ST_COLOR_RESUPPLY_CALL	[0.9, 0.85, 0.25, 1]
#define MCC_ST_COLOR_ACCENT			[0.95, 0.62, 0.15, 1]
#define MCC_ST_COLOR_CURSOR			[1, 1, 1, 1]
#define MCC_ST_COLOR_BG				[0.04, 0.05, 0.05, 0.94]
#define MCC_ST_COLOR_PANEL			[0.09, 0.1, 0.1, 1]
#define MCC_ST_COLOR_HEADER			[0, 0, 0, 0.85]
#define MCC_ST_COLOR_TEXT			[0.93, 0.94, 0.91, 1]
#define MCC_ST_COLOR_DIM			[0.6, 0.64, 0.6, 1]
#define MCC_ST_COLOR_OK				[0.45, 0.85, 0.45, 1]
#define MCC_ST_COLOR_BAD			[1, 0.35, 0.3, 1]
#define MCC_ST_COLOR_ACTIVE			[0.95, 0.62, 0.15, 0.85]
#define MCC_ST_COLOR_ACTIVE_TEXT	[0, 0, 0, 1]
#define MCC_ST_COLOR_BUTTON			[0.16, 0.17, 0.17, 1]
#define MCC_ST_HEX_ACCENT			"#F29E26"
#define MCC_ST_HEX_DIM				"#9AA39A"

// Screen style (MCC_fnc_squadTerminalTheme): keys of the theme hash map
#define MCC_ST_TH_BG				"bg"
#define MCC_ST_TH_HEADER			"header"
#define MCC_ST_TH_PANEL				"panel"
#define MCC_ST_TH_TEXT				"text"
#define MCC_ST_TH_DIM				"dim"
#define MCC_ST_TH_ACCENT			"accent"
#define MCC_ST_TH_BUTTON			"button"
#define MCC_ST_TH_ACTIVE			"active"
#define MCC_ST_TH_ACTIVE_TEXT		"activeText"
#define MCC_ST_TH_OK				"ok"
#define MCC_ST_TH_BAD				"bad"
#define MCC_ST_TH_CURSOR			"cursor"
#define MCC_ST_TH_HEX_ACCENT		"hexAccent"
#define MCC_ST_TH_HEX_DIM			"hexDim"
#define MCC_ST_TH_FONT				"font"
#define MCC_ST_TH_FONT_BOLD			"fontBold"
#define MCC_ST_TH_FONT_LABEL		"fontLabel"
#define MCC_ST_TH_FONT_MONO			"fontMono"
#define MCC_ST_TH_BUTTON_CLASS		"buttonClass"
#define MCC_ST_TH_TITLE				"title"
#define MCC_ST_TH_UPPER				"upper"
#define MCC_ST_TH_PROMPT			"prompt"
#define MCC_ST_TH_FRAME				"frame"
#define MCC_ST_TH_TINT				"tint"
#define MCC_ST_TH_SCANLINE			"scanline"

// Vietnam era screen: olive drab case, green phosphor glass, amber lamps, teletype letters
#define MCC_ST_OLD_COLOR_BG			[0.16, 0.18, 0.11, 0.97]
#define MCC_ST_OLD_COLOR_HEADER		[0.09, 0.1, 0.06, 1]
#define MCC_ST_OLD_COLOR_PANEL		[0.02, 0.05, 0.03, 1]
#define MCC_ST_OLD_COLOR_TEXT		[0.45, 0.95, 0.5, 1]
#define MCC_ST_OLD_COLOR_DIM		[0.27, 0.62, 0.33, 1]
#define MCC_ST_OLD_COLOR_ACCENT		[1, 0.69, 0, 1]
#define MCC_ST_OLD_COLOR_BUTTON		[0.05, 0.13, 0.07, 1]
#define MCC_ST_OLD_COLOR_ACTIVE		[0.45, 0.95, 0.5, 0.9]
#define MCC_ST_OLD_COLOR_ACTIVE_TEXT	[0.02, 0.05, 0.03, 1]
#define MCC_ST_OLD_COLOR_OK			[0.6, 1, 0.6, 1]
#define MCC_ST_OLD_COLOR_BAD		[1, 0.35, 0.2, 1]
#define MCC_ST_OLD_COLOR_CURSOR		[0.75, 1, 0.75, 1]
#define MCC_ST_OLD_COLOR_FRAME		[0.27, 0.62, 0.33, 0.8]
// Laid over the map: a green wash, then dark lines like the rows of an old tube screen
#define MCC_ST_OLD_COLOR_TINT		[0.05, 0.3, 0.1, 0.35]
#define MCC_ST_OLD_COLOR_SCANLINE	[0, 0.08, 0.02, 0.2]
#define MCC_ST_OLD_HEX_ACCENT		"#FFB000"
#define MCC_ST_OLD_HEX_DIM			"#45A054"
#define MCC_ST_OLD_FONT				"EtelkaMonospacePro"
#define MCC_ST_OLD_FONT_TITLE		"LucidaConsoleB"
#define MCC_ST_OLD_PROMPT			"> "
#define MCC_ST_TXT_TITLE_OLD		"SQUAD TERMINAL  MOD 67"
// Screen units between two scan lines, and the frame line thickness (parts of W and H)
#define MCC_ST_SCANLINE_STEP		0.006
#define MCC_ST_FRAME_W				0.0015
#define MCC_ST_FRAME_H				0.0025
#define MCC_ST_FILL_SOLID			"#(rgb,8,8,3)color(1,1,1,1)"

// Layout, in parts of the safe zone width (W) or height (H)
#define MCC_ST_PAD_W				0.008
#define MCC_ST_PAD_H				0.012
#define MCC_ST_HEADER_H				0.05
#define MCC_ST_FOOTER_H				0.04
#define MCC_ST_PANEL_W				0.21
#define MCC_ST_STRIPE_W				0.003
#define MCC_ST_BUTTON_H				0.045
#define MCC_ST_LABEL_H				0.03
#define MCC_ST_GAP_H				0.008
#define MCC_ST_SECTION_H			0.02
#define MCC_ST_LEGEND_H				0.17
#define MCC_ST_CALLS_H				0.17
// Text heights as in the base MCC dialogs (one GUI text unit)
#define MCC_ST_TEXT_UNIT			((((safezoneW / safezoneH) min 1.2) / 1.2) / 25)
#define MCC_ST_TEXT_TITLE			1.2
#define MCC_ST_TEXT_BUTTON			1
#define MCC_ST_TEXT_LABEL			0.8
#define MCC_ST_TEXT_STATUS			0.85
#define MCC_ST_TEXT_LEGEND			0.75
#define MCC_ST_TEXT_CALLS			0.8
#define MCC_ST_TEXT_CHOICE			0.8

// Opening
#define MCC_ST_KEY_MOD				"MCC"
#define MCC_ST_KEY_ID				"squadTerminal"
// DIK_T with Ctrl ([shift, ctrl, alt])
#define MCC_ST_KEY_DEFAULT			[20, [false, true, false]]
#define MCC_ST_ACTION_PRIORITY		0
#define MCC_ST_ACE_ACTION_ID		"MCC_squadTerminal"
#define MCC_ST_ACE_ICON				"\A3\ui_f\data\igui\cfg\simpleTasks\types\map_ca.paa"
// Escape key
#define MCC_ST_DIK_ESCAPE			1

// Texts
#define MCC_ST_TXT_NAME				"Squad Terminal"
#define MCC_ST_TXT_TITLE			"MCC 5   /   SQUAD TERMINAL"
#define MCC_ST_TXT_KEY_TIP			"Open the MCC 5 Squad Terminal (single player only)"
#define MCC_ST_TXT_ONLY_SP			"Squad Terminal works in single player only"
#define MCC_ST_TXT_OFF				"Squad Terminal is turned off for this mission"
#define MCC_ST_TXT_DEAD				"Squad Terminal can't be used right now"
#define MCC_ST_TXT_SUPPORT			"SUPPORT"
#define MCC_ST_TXT_MAP				"MAP"
#define MCC_ST_TXT_LEGEND			"LEGEND"
#define MCC_ST_TXT_FIRE				"Fire support"
#define MCC_ST_TXT_ARTY				"Artillery"
#define MCC_ST_TXT_AIR				"Air"
#define MCC_ST_TXT_AUTO				"Best available"
#define MCC_ST_TXT_MEDEVAC			"Medevac"
#define MCC_ST_TXT_AIREVAC			"Air evac"
#define MCC_ST_TXT_RESUPPLY			"Resupply"
#define MCC_ST_TXT_HERE				"Here"
#define MCC_ST_TXT_CANCEL			"Cancel"
#define MCC_ST_TXT_CENTER			"Center on me"
#define MCC_ST_TXT_CLOSE			"Close"
#define MCC_ST_TXT_TIP_HERE			"Use your own position"
#define MCC_ST_TXT_READY			"Ready. Choose a call on the right."
#define MCC_ST_TXT_PICK_TARGET		"Click on the map to choose the target. Right click cancels."
#define MCC_ST_TXT_PICK_PICKUP		"Click on the map to choose the pickup point, or press Here."
#define MCC_ST_TXT_PICK_RESUPPLY	"Click on the map to choose where the supply truck should go, or press Here."
#define MCC_ST_TXT_PICK_FIRE		"Choose Artillery, Air or Best available."
#define MCC_ST_TXT_CANCELLED		"Cancelled."
#define MCC_ST_TXT_SENT				"%1 requested at grid %2."
#define MCC_ST_TXT_REFUSED			"%1 could not be sent right now."
#define MCC_ST_TXT_MISSING			"%1 is not available in this mission."
#define MCC_ST_TXT_WAIT				"Wait a moment before sending another call."
#define MCC_ST_TXT_CLOCK			"GRID %1   %2"
#define MCC_ST_TXT_COUNT			"Known enemy contacts: %1"
#define MCC_ST_TXT_BASE				"Base"
#define MCC_ST_TXT_CALL_ARTY		"Artillery"
#define MCC_ST_TXT_CALL_AIR			"Air support"
#define MCC_ST_TXT_CALL_AUTO		"Fire support"
#define MCC_ST_TXT_CALL_MEDEVAC		"Medevac"
#define MCC_ST_TXT_CALL_AIREVAC		"Air evac"
#define MCC_ST_TXT_CALL_RESUPPLY	"Resupply"
#define MCC_ST_TXT_LEG_SQUAD		"Your squad"
#define MCC_ST_TXT_LEG_FRIENDLY		"Friendly squads"
#define MCC_ST_TXT_LEG_ENEMY		"Enemy seen (fades with age)"
#define MCC_ST_TXT_LEG_CALLOUT		"Enemy called out by pilots"
#define MCC_ST_TXT_LEG_BASE			"Friendly base"
#define MCC_ST_TXT_CALLS			"ACTIVE CALLS"
#define MCC_ST_TXT_NO_CALLS			"No calls in progress"
#define MCC_ST_TXT_CALL_LABEL		"%1  %2"
#define MCC_ST_TXT_CALL_ROW			"%1  %2  %3"
#define MCC_ST_TXT_MORE_CALLS		"+%1 more"
