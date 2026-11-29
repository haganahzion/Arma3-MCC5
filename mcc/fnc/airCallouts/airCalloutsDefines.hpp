// Pilot callouts: shared numbers and names (server builds, clients draw)

// Seconds between two server updates
#define MCC_CALLOUT_INTERVAL		5
// Most callouts sent per side
#define MCC_CALLOUT_MAX				12
// missionNamespace variable with a side's callouts (+ GAIA_fnc_sideSuffix), public
#define MCC_CALLOUT_VAR				"MCC_airCallouts_"
// Urgency levels
#define MCC_CALLOUT_URGENT			2
#define MCC_CALLOUT_SEMI			1
// Red without armor: friendlies in contact with at least this many enemy points
#define MCC_CALLOUT_RED_POINTS		40
// Friendly leaders in combat this close (m) count as being in contact
#define MCC_CALLOUT_CONTACT_RANGE	600
// Callouts closer than this (m) between two updates are the same fight
#define MCC_CALLOUT_SAME_SPOT		250
// CA classes that are always urgent
#define MCC_CALLOUT_RED_CLASSES		["Tank","MechanizedInfantry","AA"]

// Plain names for the CA classes shown to the pilot
#define MCC_CALLOUT_LABELS			[["Tank","ARMOR"],["MechanizedInfantry","ARMORED INFANTRY"],["AA","ANTI-AIR"],["Artillery","ARTILLERY"],["Static","STATIC GUNS"],["MotorizedInfantry","VEHICLES"],["Car","VEHICLES"],["MotorizedRecon","VEHICLES"],["Ship","BOATS"],["ReconInfantry","INFANTRY"],["Infantry","INFANTRY"],["Helicopter","AIRCRAFT"]]

// Drawing
#define MCC_CALLOUT_ICON			"\A3\ui_f\data\map\markers\military\destroy_CA.paa"
#define MCC_CALLOUT_RED_COLOR		[1, 0.15, 0.1, 0.95]
#define MCC_CALLOUT_YELLOW_COLOR	[1, 0.8, 0.1, 0.9]
#define MCC_CALLOUT_ICON_SIZE_3D	1.1
#define MCC_CALLOUT_TEXT_SIZE_3D	0.035
#define MCC_CALLOUT_ICON_SIZE_MAP	26
#define MCC_CALLOUT_HEIGHT			3
// Weapons that don't make an aircraft armed (countermeasures, lasers, horns, smoke)
#define MCC_CALLOUT_UNARMED_WEAPONS	["flare","laser","horn","smoke","cmlauncher","chaff"]
// A callout stays only while the side knows of an able enemy this close (m) to it, knowledge at least this much
#define MCC_CALLOUT_ENEMY_RADIUS	150
#define MCC_CALLOUT_KNOWS			1.5
