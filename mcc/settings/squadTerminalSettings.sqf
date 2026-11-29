// ==================== Squad Terminal ==========================================
// Names match MCC_ST_SETTING_ON and MCC_ST_SETTING_AGE in mcc\fnc\squadTerminal\squadTerminalDefines.hpp

//Squad Terminal on/off (single player only, the setting can't turn it on in multiplayer)
[
    "MCC_squadTerminal",
    "CHECKBOX",
    ["Squad Terminal", "Players can open the MCC 5 Squad Terminal (map, fire support, medevac, air evac). Works in single player only."],
    "MCC Squad Terminal",
    true,
    true,
    {
        params ["_value"];
        if (_value && {isMultiplayer} && {hasInterface} && {!isNil "MCC_squadTerminal_settingSeen"}) then {
            systemChat "Squad Terminal works in single player only";
        };
        MCC_squadTerminal_settingSeen = true;
    }
] call CBA_fnc_addSetting;

//How long an enemy contact stays on the terminal map
[
    "MCC_squadTerminalContactAge",
    "SLIDER",
    ["Enemy contact time", "Seconds an enemy contact stays on the Squad Terminal map after your side last saw it"],
    "MCC Squad Terminal",
    [60, 1200, 300, 0],
    true
] call CBA_fnc_addSetting;

//Screen style. Global: on a server the server or admin value is used by every player; in single player it is the player's own choice.
//Values match MCC_ST_STYLE_MODERN and MCC_ST_STYLE_VINTAGE in mcc\fnc\squadTerminal\squadTerminalDefines.hpp
[
    "MCC_squadTerminalStyle",
    "LIST",
    ["Screen style", "How the Squad Terminal looks. Vietnam era is an old green screen in an olive case, like a 1960s and 70s army console. On a server the server or admin choice is used by everyone."],
    "MCC Squad Terminal",
    [[0, 1], ["Modern", "Vietnam era (1960s and 70s)"], 0],
    true
] call CBA_fnc_addSetting;
