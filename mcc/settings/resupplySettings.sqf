//Resupply trucks. Variable names must match mcc\fnc\resupply\resupplyDefines.hpp

//Enabled (also starts the GAIA request loop on the server)
[
	"MCC_resupply_enabled",
	"CHECKBOX",
	["Resupply Trucks", "Squads can call a supply truck from the nearest friendly base. It brings ammo, fuel, repairs and first aid"],
	["MCC Resupply", "General"],
	true,
	true,
	{
		params ["_value"];
		if (_value) then {[] call MCC_fnc_resupplyInit};
	}
] call CBA_fnc_addSetting;

[
	"MCC_resupply_baseService",
	"CHECKBOX",
	["Base Service", "Helicopters, planes and vehicles that land or park at a friendly base and stand still for a few seconds get refueled, rearmed and repaired"],
	["MCC Resupply", "General"],
	true,
	true
] call CBA_fnc_addSetting;

[
	"MCC_resupply_stayTime",
	"SLIDER",
	["Stay Time (s)", "How long the supply truck stays with the squad before it drives back"],
	["MCC Resupply", "General"],
	[60, 1200, 300, 0],
	true
] call CBA_fnc_addSetting;

[
	"MCC_resupply_maxActive",
	"SLIDER",
	["Trucks Per Side", "Most supply trucks a side can have out at the same time"],
	["MCC Resupply", "General"],
	[1, 6, 2, 0],
	true
] call CBA_fnc_addSetting;

[
	"MCC_resupply_cooldown",
	"SLIDER",
	["Cooldown (s)", "Seconds before the same player or AI group can call another supply truck"],
	["MCC Resupply", "General"],
	[0, 3600, 600, 0],
	true
] call CBA_fnc_addSetting;

[
	"MCC_resupply_gaiaAuto",
	"CHECKBOX",
	["GAIA Leaders Call Trucks", "AI leaders of GAIA groups call a supply truck when the group runs low on ammo or fuel and no enemy is close"],
	["MCC Resupply", "Requests"],
	true,
	true
] call CBA_fnc_addSetting;

//Truck per side. When the class does not exist, another truck of the side is used
[
	"MCC_resupply_truckWest",
	"EDITBOX",
	["Supply Truck BLUFOR", "Truck class. An ammo truck lets players use the normal rearm action"],
	["MCC Resupply", "Trucks"],
	"B_Truck_01_ammo_F",
	true
] call CBA_fnc_addSetting;

[
	"MCC_resupply_truckEast",
	"EDITBOX",
	["Supply Truck OPFOR", "Truck class. An ammo truck lets players use the normal rearm action"],
	["MCC Resupply", "Trucks"],
	"O_Truck_03_ammo_F",
	true
] call CBA_fnc_addSetting;

[
	"MCC_resupply_truckIndep",
	"EDITBOX",
	["Supply Truck Independent", "Truck class. An ammo truck lets players use the normal rearm action"],
	["MCC Resupply", "Trucks"],
	"I_Truck_02_ammo_F",
	true
] call CBA_fnc_addSetting;

//Off: only trucks already at the base are sent. On: a truck is created at the base when none is there
[
	"MCC_resupply_spawnTrucks",
	"CHECKBOX",
	["Spawn Trucks When None", "Create a supply truck at the base when no supply truck of the side is parked there. Off: only trucks already at the base are sent"],
	["MCC Resupply", "Trucks"],
	false,
	true
] call CBA_fnc_addSetting;
