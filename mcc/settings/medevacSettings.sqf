//Medevac and air evac. Variable names must match mcc\fnc\medevac\medevacDefines.hpp

//Enabled (also starts the GAIA request loop on the server and the wounded question on clients)
[
	"MCC_medevac_enabled",
	"CHECKBOX",
	["Medevac", "Allow medevac helicopters for wounded soldiers"],
	["MCC Medevac", "General"],
	true,
	true,
	{
		params ["_value"];
		if (_value) then {[] call MCC_fnc_medevacInit};
	}
] call CBA_fnc_addSetting;

[
	"MCC_airEvac_enabled",
	"CHECKBOX",
	["Air Evac", "Allow players to call a helicopter that picks up their squad"],
	["MCC Medevac", "General"],
	true,
	true
] call CBA_fnc_addSetting;

[
	"MCC_medevac_maxWounded",
	"SLIDER",
	["Wounded Per Trip", "Most wounded one medevac helicopter takes"],
	["MCC Medevac", "General"],
	[1, 6, 2, 0],
	true
] call CBA_fnc_addSetting;

[
	"MCC_medevac_searchRadius",
	"SLIDER",
	["Search Radius (m)", "Medics look for wounded this far from the landing zone"],
	["MCC Medevac", "General"],
	[50, 500, 150, 0],
	true
] call CBA_fnc_addSetting;

[
	"MCC_medevac_maxActive",
	"SLIDER",
	["Helicopters Per Side", "Most medevac and air evac helicopters a side can have at the same time"],
	["MCC Medevac", "General"],
	[1, 6, 2, 0],
	true
] call CBA_fnc_addSetting;

[
	"MCC_medevac_cooldown",
	"SLIDER",
	["Cooldown (s)", "Seconds before the same player or AI group can call another helicopter"],
	["MCC Medevac", "General"],
	[0, 1800, 300, 0],
	true
] call CBA_fnc_addSetting;

[
	"MCC_medevac_gaiaAuto",
	"CHECKBOX",
	["GAIA Leaders Call Medevac", "AI leaders of GAIA groups call a medevac when a soldier is badly hurt and no enemy is close"],
	["MCC Medevac", "Requests"],
	true,
	true
] call CBA_fnc_addSetting;

[
	"MCC_medevac_askPlayers",
	"CHECKBOX",
	["Ask Wounded Players", "Badly hurt players are asked if they want a medevac (Y for yes, N for no)"],
	["MCC Medevac", "Requests"],
	true,
	true
] call CBA_fnc_addSetting;

//Helicopters: by default only the side's own helicopters already in the mission are used
[
	"MCC_medevac_spawnHelis",
	"CHECKBOX",
	["Spawn Helicopters When None", "Off: a side only gets a medevac or air evac from its own helicopters placed in the mission. On: a new helicopter is spawned when none is free"],
	["MCC Medevac", "Helicopters"],
	false,
	true
] call CBA_fnc_addSetting;

//Medevac helicopter per side (only used to spawn one) (armed transport, door gunners are filled). When the class does not exist or has too few seats, a fallback of the side is used
[
	"MCC_medevac_heliWest",
	"EDITBOX",
	["Medevac Heli BLUFOR", "Helicopter class. Needs at least 4 cargo seats (2 medics, 2 wounded)"],
	["MCC Medevac", "Helicopters"],
	"B_Heli_Transport_01_F",
	true
] call CBA_fnc_addSetting;

[
	"MCC_medevac_heliEast",
	"EDITBOX",
	["Medevac Heli OPFOR", "Helicopter class. Needs at least 4 cargo seats (2 medics, 2 wounded)"],
	["MCC Medevac", "Helicopters"],
	"O_Heli_Light_02_dynamicLoadout_F",
	true
] call CBA_fnc_addSetting;

[
	"MCC_medevac_heliIndep",
	"EDITBOX",
	["Medevac Heli Independent", "Helicopter class. Needs at least 4 cargo seats (2 medics, 2 wounded)"],
	["MCC Medevac", "Helicopters"],
	"I_Heli_light_03_dynamicLoadout_F",
	true
] call CBA_fnc_addSetting;

//Air evac helicopter per side. Empty: the side's helicopter with the most seats (every gunner seat is filled)
[
	"MCC_airEvac_heliWest",
	"EDITBOX",
	["Air Evac Heli BLUFOR", "Helicopter class. Empty: the side's helicopter with the most seats"],
	["MCC Medevac", "Helicopters"],
	"",
	true
] call CBA_fnc_addSetting;

[
	"MCC_airEvac_heliEast",
	"EDITBOX",
	["Air Evac Heli OPFOR", "Helicopter class. Empty: the side's helicopter with the most seats"],
	["MCC Medevac", "Helicopters"],
	"",
	true
] call CBA_fnc_addSetting;

[
	"MCC_airEvac_heliIndep",
	"EDITBOX",
	["Air Evac Heli Independent", "Helicopter class. Empty: the side's helicopter with the most seats"],
	["MCC Medevac", "Helicopters"],
	"",
	true
] call CBA_fnc_addSetting;
