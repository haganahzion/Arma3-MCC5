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
