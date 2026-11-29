// Air insertion (parachute, fast rope, helicopter landing): shared numbers and names

// Insertion modes for MCC_fnc_insertionFly
#define INSERT_MODE_PARA			0
#define INSERT_MODE_LAND			1
#define INSERT_MODE_ROPE			2

// Settings (mcc/settings/insertionSettings.sqf) and their defaults
#define INSERT_SET_CHUTE			"MCC_insertion_parachuteClass"
#define INSERT_SET_JUMP_ATL			"MCC_insertion_jumpHeight"
#define INSERT_SET_SAFE				"MCC_insertion_safeDescent"
#define INSERT_SET_ACE				"MCC_insertion_useACEFastRope"
#define INSERT_PARA_BACKPACK		"B_Parachute"
#define INSERT_PARA_CHUTE_VEHICLE	"Steerable_Parachute_F"
#define INSERT_JUMP_ATL				300
#define INSERT_HALO_ATL				3000

// Unit variable: an insertion script is running for this unit
#define INSERT_VAR_BUSY				"MCC_insertion_busy"
// Group variable: GAIA never takes this group over (aircraft crews)
#define INSERT_VAR_NO_GAIA			"MCC_noAutoGAIA"
// Aircraft variable: the hover hold loop keeps running while true
#define INSERT_VAR_HOLD				"MCC_insertion_hold"

// Parachute jump
// Metres under the aircraft where the jumper is placed after leaving it
#define INSERT_PARA_EXIT_BELOW		8
// Metres behind the aircraft (against its flight direction)
#define INSERT_PARA_EXIT_BEHIND		6
// Share of the aircraft speed the jumper keeps
#define INSERT_PARA_EXIT_VEL		0.5
// Seconds of free fall before a static line jump opens
#define INSERT_PARA_STATIC_DELAY	1.5
// Metres: AI open the chute here on a HALO jump
#define INSERT_HALO_OPEN_ATL		200
// Metres: anybody still in free fall gets the chute opened here
#define INSERT_PARA_AUTO_OPEN_ATL	120
// Seconds to wait for the engine to open the chute before using a spare one
#define INSERT_PARA_OPEN_WAIT		2
// Seconds between two guidance updates
#define INSERT_PARA_TICK			0.25
// Speed (m/s): most sideways speed used to steer an AI chute to its spot
#define INSERT_PARA_GUIDE_SPEED		8
// Speed (m/s): most sideways speed used to steer an AI in free fall
#define INSERT_PARA_FREEFALL_SPEED	15
// Metres: below this the chute slows down sideways for a soft landing
#define INSERT_PARA_FLARE_ATL		15
// Speed (m/s): sideways speed limit below the flare height
#define INSERT_PARA_FLARE_SPEED		3
// Speed (m/s): smallest sink rate used to work out time to the ground
#define INSERT_PARA_MIN_SINK		1
// Metres: close enough to the landing spot
#define INSERT_PARA_ON_SPOT			3
// Metres: landing spots spread around the drop point (times square root of jumper number)
#define INSERT_PARA_SPREAD			6
// Degrees between two jumpers' landing spots
#define INSERT_PARA_SPREAD_ANGLE	137.5
// Seconds of damage protection after the chute opens when safe descent is off
#define INSERT_PARA_SAFE_AFTER_OPEN	3

// Aircraft approach for a parachute drop
// Metres past the drop point the aircraft is sent to, so it flies straight over it
#define INSERT_PARA_OVERFLY			1500
// Metres: helicopters slow down from here
#define INSERT_PARA_SLOW_DIST		1200
// Speed (m/s): helicopter speed during the drop
#define INSERT_PARA_HELI_SPEED		25
// Seconds between two jumpers
#define INSERT_PARA_INTERVAL		0.6
// Seconds of flight added to the release lead
#define INSERT_PARA_EXIT_LEAD		1
// Metres: if the aircraft starts moving away inside this range the drop starts at once
#define INSERT_PARA_PASS_DIST		600

// Helicopter approach for fast rope and landing
// Metres: approach height
#define INSERT_HELI_APPROACH_ATL	50
// Metres: slow down from here
#define INSERT_HELI_SLOW_DIST		400
// Speed (m/s): approach speed after slowing down
#define INSERT_HELI_SLOW_SPEED		15
// Metres: the hover hold takes over from here
#define INSERT_HELI_CAPTURE_DIST	80
// Metres: height when flying away
#define INSERT_HELI_DEPART_ATL		150
// Seconds: give up waiting for the aircraft to reach the point
#define INSERT_APPROACH_TIMEOUT		300
// Seconds between two approach checks
#define INSERT_APPROACH_TICK		0.5
// Seconds between two repeated move orders to the pilot
#define INSERT_REORDER_TICK			4

// Hover hold over the fast rope spot
// Seconds between two corrections
#define INSERT_HOVER_TICK			0.05
// Sideways speed (m/s) asked per metre away from the spot
#define INSERT_HOVER_GAIN_POS		0.3
// Climb speed (m/s) asked per metre away from the hover height
#define INSERT_HOVER_GAIN_ALT		0.5
// Speed (m/s): most sideways correction speed
#define INSERT_HOVER_MAX_SPEED		8
// Speed (m/s): most climb or sink correction speed
#define INSERT_HOVER_MAX_CLIMB		3
// Share of the difference corrected every tick
#define INSERT_HOVER_BLEND			0.25
// Metres: the helicopter counts as over the spot
#define INSERT_HOVER_SETTLE_DIST	4
// Speed (m/s): the helicopter counts as hovering
#define INSERT_HOVER_SETTLE_SPEED	1.5
// Metres: the helicopter counts as at hover height
#define INSERT_HOVER_SETTLE_ALT		3
// Seconds: start the rope descent anyway after this
#define INSERT_HOVER_SETTLE_TIMEOUT	30

// Fast rope
// Metres: hover height (flyInHeight minimum is 20)
#define INSERT_ROPE_HOVER_ATL		20
// Metres: rope length and longest slide
#define INSERT_ROPE_LENGTH			30
// Metres under the rope origin where the slide starts
#define INSERT_ROPE_START_BELOW		1.5
// Speed (m/s): slide speed
#define INSERT_ROPE_SLIDE_SPEED		6
// Seconds between two slide steps
#define INSERT_ROPE_TICK			0.05
// Metres: the slide ends this high above the ground
#define INSERT_ROPE_GROUND_GAP		0.4
// Metres: a unit higher than this after the slide is put on the ground
#define INSERT_ROPE_DROP_MAX		1.5
// Seconds between two units on the same rope
#define INSERT_ROPE_INTERVAL		1.2
#define INSERT_ROPE_ANIM			"LadderRifleStatic"
#define INSERT_ROPE_ORIGIN_DEFAULT	[[1.2,1,-0.5],[-1.2,1,-0.5]]
// Rope origins (model space) for vanilla helicopters without ACE data
#define INSERT_ROPE_TABLE [ \
	["B_Heli_Light_01_F", [[0.6,0.5,0],[-0.8,0.5,0]]], \
	["B_Heli_Transport_01_F", [[-1.11,2.5,0],[1.11,2.5,0]]], \
	["B_Heli_Transport_03_F", [[1,-4,-1],[-1,-4,-1]]], \
	["O_Heli_Attack_02_F", [[1.35,1.35,0],[-1.45,1.35,0]]], \
	["O_Heli_Light_02_F", [[1.3,1.3,0],[-1.3,1.3,0]]], \
	["O_Heli_Transport_04_covered_F", [[1,-4,-1],[-1,-4,-1]]], \
	["I_Heli_light_03_F", [[1.3,1.3,0],[-1.3,1.3,0]]], \
	["I_Heli_Transport_02_F", [[1,-5,0],[-1,-5,0]]] \
]

// ACE3 fast rope
#define INSERT_ACE_PATCH			"ace_fastroping"
#define INSERT_ACE_CFG_ENABLED		"ace_fastroping_enabled"
#define INSERT_ACE_CFG_ORIGINS		"ace_fastroping_ropeOrigins"
#define INSERT_ACE_VAR_FRIES		"ace_fastroping_FRIES"
#define INSERT_ACE_VAR_ROPES		"ace_fastroping_deployedRopes"
// Ace_fastroping_enabled value for helicopters that need a FRIES fitted
#define INSERT_ACE_NEEDS_FRIES		2
// Seconds for the FRIES to be fitted (ACE does it next frame)
#define INSERT_ACE_EQUIP_WAIT		1
// Seconds: after this units still aboard use the MCC rope
#define INSERT_ACE_TIMEOUT			90

// Landing
#define INSERT_LAND_PAD				"Land_HelipadEmpty_F"
// Metres: the helicopter counts as landed
#define INSERT_LAND_TOUCH_ATL		1.5
// Steepest ground for a landing spot
#define INSERT_LAND_GRADIENT		0.3
// Seconds: give up waiting for the touchdown
#define INSERT_LAND_HELI_TIMEOUT	90

// Clear spot search (fast rope and landing)
// Metres around the point searched for a fast rope spot
#define INSERT_CLEAR_ROPE_RADIUS	50
// Metres around the point searched for a landing spot
#define INSERT_CLEAR_LAND_RADIUS	150
// Metres of open sky needed around the rope spot (rotor)
#define INSERT_CLEAR_ROTOR			9
// Metres of open sky needed around a landing spot
#define INSERT_CLEAR_LAND_ROTOR		12
// Metres between two search rings
#define INSERT_CLEAR_STEP			8
// Metres above the ground where a probe line ends
#define INSERT_CLEAR_PROBE_LOW		0.3
// Metres: probe line length (straight down)
#define INSERT_CLEAR_PROBE_HIGH		60
// Most hits read per probe line
#define INSERT_CLEAR_PROBE_HITS		5

// After the drop
// Seconds for one unit to leave the aircraft
#define INSERT_EXIT_TIMEOUT			3
// Seconds for all jumpers to leave
#define INSERT_EXIT_ALL_TIMEOUT		20
// Metres: a unit counts as on the ground
#define INSERT_LANDED_ATL			1.5
// Seconds to wait for everybody to reach the ground
#define INSERT_LAND_TIMEOUT			180
// Seconds of damage protection after touching the ground
#define INSERT_LAND_SAFE			2
// Metres from the exit point where the aircraft is deleted
#define INSERT_CLEANUP_DIST			500
// Seconds: delete the aircraft after this anyway
#define INSERT_CLEANUP_TIMEOUT		180
