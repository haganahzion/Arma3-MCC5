class general
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\general";
	class pre_init
	{
		preInit = 1;
		description = "Pre init mod only";
	};
	#else
	file = "mcc\fnc\general";
	#endif

	class login {};
	class activateAddons {preInit = 1; description = "Pre init addon";};
	class gear	{preInit = 1; description = "Assign gear by roles";};

	class mobileRespawn	{description = "will move the respawn marker to the current position of the unit while the unit is alive, if the unit dead will move the marker to the prvious location.";};
	class buildingPosCount	{description = "return the ammount of indexed positions in a building.";};
	class makeUnitsArray	{description = "returns a unit array consist of all the units from the given function and simulation in format [_cfgclass,_vehicleDisplayName].";};
	class countGroup	{description = "Count the number of infantry, vehicles, tank, air, ships in a group.";};
	class PiPOpen	{description = "Do the transmitting feed animation.";};
	class time2String	{description = "convert time to string.";};
	class time	{description = "convert time to hh:mm:ss.";};
	class setVehicleInit	{description = "Sets vehicle init.";};
	class setVehicleName	{description = "Sets vehicle name.";};
	class setTime	{description = "Setstime on all clients.";};
	class setWeather	{description = "Sets weather  on all clients  - skip time by one hour to make the weather change.";};
	class globalSay3D	{description = "Say sound on 3d on all clients.";};
	class globalHint	{description = "Broadcast a meesege on all clients.";};
	class globalExecute	{description = "Global execute a command on selected clients or server.";};
	class groupChat	{description = "Send chat across MP.";};
	class moveToPos		{description = "move an object to a new location.";};
	class pickItem	{description = "Make a vehicle class item pickable and add variable to it.";};
	class broadcast	{description = "Create a virtual camera and broadcast a short PiP video to all clients for 15 seconds.";};
	class paradrop	{description = "Create a HALO or regular parachute jump for the given unit.";};
	class realParadrop	{description = "Create a HALO or regular parachute jump for the given units with simulation of runing out of an airplane.";};
	class realParadropPlayer	{description = "Handle the paradrop from the unit side.";};
	class countGroupHC	{description = "Count the number of infantry, vehicles, tank, air, ships in a group expand.";};
	class manageWp	{description = "Create and control AI WP on map.";};
	class sync	{description = "Sync the player with the server.";};
	class objectMapper	{description = "Takes an array of data about a dynamic object template and creates the objects.";};
	class findRoadsLeadingZone	{description = "Find Road segments leading to an area.";};
	class nearestRoad	{description = "Return a Road segments array near positions";};
	class garrison	{description = "Populate soldiers inside empty houses";};
	class saveToSQM	{description = "Save MCC's placments in SQM file format and copy it to clipboard";};
	class saveToMCC	{description = "prepare the mcc_output variable";};
	class loadFromMCC	{description = "Load the mcc_output variable";};
	class saveToComp	{description = "Save MCC's 3D editor placments in composition format";};
	class replaceString	{description = "Filter a string and removes certain characters ( _filter)";};
	class dirToString	{description = "Get direction integer and return it as a strin North, east exc";};
	class startLocations	{description = "Teleport the player when start location has been found";};
	class spawnGroup	{description = "MCC Custom group spawning";};
	class keyToName		{description = "get idkKey and return string with his name";};
	class makeBriefing	{description = "Server Only - create a Logic based briefing";};
	class handleAddaction	{description = "Handle addactions after respawn - init";};
	class ppEffects	{description = "Create effects to all players";};
	class SetPitchBankYaw	{};
	class openArtillery {};
	class deleteBrush{};
	class crewCount {description = "return empty seats of a specific vehicle with or without FFV (firing From Vehicles)";};
	class addVelocity {description = "adds velocity to object depends on its current velocity";};
	class makeTask {description = "Handles tasks on the server using BI setTask fnc";};
	class halt {description = "halt all function in game";};
};

class ied
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\ied";
	#else
	file = "mcc\fnc\ied";
	#endif

	class IedFakeExplosion	{description = "Create a fake explosion.";};
	class IedDeadlyExplosion	{description = "Create a deadly explosion.";};
	class IedDisablingExplosion	{description = "Create a disabling explosion.";};
	class ACSingle	{description = "Create an armed civilian at the given position.";};
	class trapSingle	{description = "Create an IED at the given position.";};
	class iedHit		{description = "Determine what will happened when an IED got hit.";};
	class ambushSingle	{description = "Create an ambush group.";};
	class createIED		{description = "Create the IED mechanic.";};
	class manageAmbush	{description = "Manage ambush behavior in a group.";};
	class manageAC		{description = "Manage armed civilian behavior.";};
	class SBSingle		{description = "Place suicide bomber.";};
	class manageSB		{description = "Manage SB bomber behavior.";};
	class mineSingle	{description = "Create a mine field.";};
	class iedSync {};
};

class cas
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\cas";
	#else
	file = "mcc\fnc\cas";
	#endif

	class CreateAmmoDrop	{description = "drop an object from a plane and attach paracute to it, thanks to BIS.";};
	class createPlane		{description = "create a flying plane from the given type and return the plane , pilot and group.";};
	class deletePlane		{description = "set a plane to move to a location and delete it once it come closer then 800 meters.";};
	class airDrop		{description = "Handles CAS and airdrop requests on the server";};
	class uavDetect {};
	class cas {description = "Simulate Zeus CAS with moded vehicles";};
};

class artillery
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\artillery";
	#else
	file = "mcc\fnc\artillery";
	#endif

	class CBU	{description = "drop a bomb that explode to some skeets with paracute the explode to some kind of CBU.";};
	class SADARM	{description = "drop a bomb that explode to some skeets that will search and destroy near by armor.";};
	class artyBomb	{description = "Create artillery strike with sounds on given spot.";};
	class artyFlare	{description = "Create a flare.";};
	class artyDPICM	{description = "Create DPICM artillery barage.";};
	class amb_Art	{description = "Create ambient artillery barage.";};
	class calcSolution	{description = "calculate artillery solution high or low";};
	class artyGetSolution	{description = "Broadcast artillery solution high or low";};
	class consoleFireArtillery	{description = "Broadcast artillery to artillery units";};
	class artillery {};
};

class groupGen
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\groupGen";
	#else
	file = "mcc\fnc\groupGen";
	#endif

	class groupGenRefresh	{description = "Refresh the group gen markers";};
	class groupSpawn		{description = "Create a group on the server";};
	class groupGenUMRefresh	{description = "Refresh the group gen units lists";};
};

class console
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\console";
	#else
	file = "mcc\fnc\console";
	#endif

	class consoleClickGroupIcon	{description = "Define icon behaviot when clicked on the MCC Console";};
};

class mp
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\mp";
	#else
	file = "mcc\fnc\mp";
	#endif

	class vote	{description = "Start a voting process.";};
	class getActiveSides	{description = "Return an array of the active sides in a role selection game.";};
	class PDAcreatemarker	{description = "Creates markers on mp per side and delete them after a period of time";};
	class construction		{description = "Constract a tactical building on the server side";};
	class construct_base	{description = "Constract a building in base";};
	class addRating			{description = "Adds rating to a specific player";};
	class radioSupport		{description = "Broadcast radio support to all elements not including the broadcaster group";};
	class inidbGet	{};
	class inidbSet 	{};
	class handleDB {};
	class saveServer {description = "Save persistent data about the server to the server";};
	class loadServer {description = "Load persistent data about the server from the server";};
	class savePlayer {description = "Save persistent data about the player to the server";};
	class loadPlayer {description = "Load persistent data about the player from the server";};
	class clearPersistentData {description = "Clear all data from saved files";};
};

class actions
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\actions";
	#else
	file = "mcc\fnc\actions";
	#endif

	class ilsChilds		{description = "Handles ILS childs";};
	class dragObject	{description = "Start a dragging animation must be run local on the dragging unit";};
	class releaseObject	{description = "stop a dragging animation must be run local on the dragging unit";};
	class releasePod	{description = "Release a pod from Taru helicopter";};
	class attachPod		{description = "Attach a pod to Taru helicopter";};
	class vault			{description = "Vault over an obstacle";};
	class cover			{description = "Manage cover mechanics";};
	class coverInit		{preInit = 1; description = "Init Cover System";};
	class weaponSelect	{description = "Change weapons and throw utility";};
	class utilityUse	{description = "use utility";};
	class grenadeThrow	{description = "Throw grenades";};
	class pickKit		{description = "pick up dead unit kit";};
	class canAttachPod	{description = "check if can attach pod";};
	class addILSChildrenACE {description = "Add ILS actions to ACE ui";};
	class spotEnemy {description = "spot an enmey from ACE menu";};
	class callSupport {description = "Call support from ACE menu";};
	class callConstruct {description = "Call construct from ACE menu";};
	class resupply {description = "Resupply ammo from an ammo box";};
	class breakdown {description = "Breakdown MCC crate into supplies";};
	class ACEdropAmmobox {description = "Drop MCC ammbox in ACE";};
};

class evac
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\evac";
	#else
	file = "mcc\fnc\evac";
	#endif

	class evacDelete {description = "Delete the given vehicle or it's driver";};
	class evacMove {description = "Move a vehicle to selected WP";};
	class evacSpawn {description = "Spawn a vehicle with crew and gunners, mark it as an evac vehicle";};
	class repairEvac {description = "Repair evac helicopter";};
	class setEvac {description = "Sets an empty ot AI vehicle into an ecav for a specific side";};
	class fastRopeLocal {description = "handles fast rope on clients";};
};

class dynamicDialog
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\dynamicDialog";
	#else
	file = "mcc\fnc\dynamicDialog";
	#endif

	class initDynamicDialog {description = "init the dynamic dialog";};
};

class compat
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\compat";
	#else
	file = "mcc\fnc\compat";
	#endif

	class detectMods {preInit = 1; description = "Detect CBA/ACE/RHS/CUP once and set MCC_is* flags";};
	class compatPreset {description = "Best default class list for a key for the loaded mods";};
	class compatApply {description = "Swap a class-list setting for the mod preset if it is at vanilla default / expand auto";};
	class compatSlugMagazines {description = "Cached CfgMagazines scan for shotgun slug magazines";};
	class compatGroupUnits {description = "cfgMCCRtsGroups units for a side with RHS/CUP variants";};
	class factionCrew {description = "Replace vehicle crew of another faction with the given faction's own men";};
	class compatInit {postInit = 1; description = "Apply mod presets to class-list settings, re-apply on CBA_SettingChanged";};
};

class intro
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\intro";
	#else
	file = "mcc\fnc\intro";
	#endif
	class operationIntroStart {description = "Server: operation intro with hold fire for every AI group until it ends";};
	class operationIntro {description = "Client: operation intro screen";};
};

class edenWizard
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\edenWizard";
	#else
	file = "mcc\fnc\edenWizard";
	#endif
	class edenWizardGenerate {description = "Eden menu: generate a Mission Wizard mission as Eden entities (editor only)";};
	class edenWizardClear {description = "Eden menu: delete the MCC Mission Wizard layers (editor only)";};
	class edenWizardBuild {description = "Editor wizard: builds the mission from MCC5MW_ctx";};
	class edenWizardOptions {description = "Editor wizard: reads the MCC5_MW scenario attributes";};
	class edenWizardFactionData {description = "Editor wizard: faction units/vehicles/groups from config (cached)";};
	class edenWizardFactionCombo {description = "Eden attribute control: faction drop-down load/save";};
	class edenWizardCreate {description = "Editor wizard: create one Eden entity in the wizard layer";};
	class edenWizardName {description = "Editor wizard: unique variable name";};
	class edenWizardFindPos {description = "Editor wizard: terrain position helpers";};
	class edenWizardSetting {description = "Editor wizard: MW class-list setting";};
	class edenWizardZone {description = "Editor wizard: trigger + MCC Create Zones module";};
	class edenWizardAssign {description = "Editor wizard: sync a group to the zone Assign to Zone module";};
	class edenWizardSpawnGroup {description = "Editor wizard: place an AI group";};
	class edenWizardGarrison {description = "Editor wizard: units in building positions";};
	class edenWizardTask {description = "Editor wizard: task logic + success/fail triggers";};
	class edenWizardObjective {description = "Editor wizard: build one objective";};
	class edenWizardPopulate {description = "Editor wizard: main zone forces and threats";};
};

class squadSwitch
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\squadSwitch";
	#else
	file = "mcc\fnc\squadSwitch";
	#endif

	class squadSwitchInit {postInit = 1; description = "Players: take over a squadmate when you die (MCC_squadSwitch)";};
	class squadSwitch {description = "Switch the dead player into the nearest squadmate or ally";};
};

class airCallouts
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\airCallouts";
	#else
	file = "mcc\fnc\airCallouts";
	#endif

	class airCalloutsServer {postInit = 1; description = "Server: build pilot callouts for every side with players";};
	class airCalloutsBuild {description = "Server: one side's callouts from what its squads have spotted";};
	class airCalloutsClient {postInit = 1; description = "Players: draw callouts for crews of armed aircraft";};
	class airCalloutsActive {description = "Callouts to show to the current unit, or []";};
	class airCalloutsUnit {description = "Zeus remote controlled unit, else the player";};
	class airCalloutsText {description = "Callout label with distance";};
	class isArmedAircraft {description = "Aircraft has a real weapon (cached on the vehicle)";};
};

class fireSupport
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\fireSupport";
	#else
	file = "mcc\fnc\fireSupport";
	#endif

	class fireSupportRequest {description = "Server: artillery or air support on a position for a side";};
	class fireSupportNotify {description = "Client: show the reply to a fire support request";};
	class fireSupportCall {description = "Client: ask the server for fire support";};
	class fireSupportAreaClear {description = "Server: no able enemy near a position";};
	class fireSupportTrack {description = "Server: start live status for an accepted fire support request";};
	class fireSupportTick {description = "Server: update and end fire support request statuses";};
};

class squadTerminal
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\squadTerminal";
	#else
	file = "mcc\fnc\squadTerminal";
	#endif

	class squadTerminalInit {postInit = 1; description = "Players: Squad Terminal keybind and action";};
	class squadTerminalAllowed {};
	class squadTerminalOpen {};
	class squadTerminalOnLoad {};
	class squadTerminalOnUnload {};
	class squadTerminalBuild {};
	class squadTerminalDraw {};
	class squadTerminalMapClick {};
	class squadTerminalButton {};
	class squadTerminalSend {};
	class squadTerminalStatus {};
	class squadTerminalRefresh {};
	class squadTerminalIcon {};
	class squadTerminalUnitType {};
	class squadTerminalSideColor {};
	class squadTerminalTheme {};
};

class medevac
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\medevac";
	#else
	file = "mcc\fnc\medevac";
	#endif

	class airEvacCall {description = "Client: asks the server for an air evac of the player's squad at a position.";};
	class airEvacRequest {description = "Server: sends a transport helicopter that picks up the requesting player and their squad and flies...";};
	class airEvacRun {description = "Server: runs one air evac from start to end.";};
	class medevacArrive {description = "Server: drop-off, heal, rearm and let out everyone the helicopter brought.";};
	class medevacClearance {description = "Clear radius a helicopter needs to land (half its size plus a margin).";};
	class medevacLeaveGroup {description = "Server: an evacuated AI soldier leaves his group for a new non-GAIA group.";};
	class medevacRearmLocal {description = "Local: give back the pickup loadout with full magazines.";};
	class medevacStatus {description = "Server: medevac / air evac step for MCC_fnc_supportStatusSet.";};
	class medevacStoreLoadouts {description = "Server: remember the loadouts of everyone aboard at pickup.";};
	class medevacBasePad {description = "A free helipad inside a base, the first landing spot at a base.";};
	class medevacCrewHeli {description = "Server: fill empty crew seats (pilot, copilot, gunners, medics) and set the crew up.";};
	class medevacFindHeli {description = "Server: pick a free helicopter of the side already in the mission.";};
	class medevacPrepareHeli {description = "Server: put a crewed helicopter on the job (locks, enemy get-in, damage watcher).";};
	class medevacReleaseHeli {description = "Server: end the job of a mission helicopter and give it back to its crew.";};
	class medevacTakeHeli {description = "Server: take a mission helicopter for a medevac or air evac.";};
	class medevacAddBase {description = "Server: registers a friendly base where medevac and air evac helicopters take their passengers.";};
	class medevacAnswer {description = "Client: closes the 'Request medevac?' question (removes the key handler) and sends the request on yes.";};
	class medevacAsk {description = "Client: asks the player 'Request medevac? Press Y for yes, N for no'.";};
	class medevacAskLoop {description = "Client: background loop.";};
	class medevacCall {description = "Client: asks the server for a medevac at a position for the player's side.";};
	class medevacCarry {description = "Server: a medic walks to an unconscious patient, carries them to the helicopter on the shoulder and...";};
	class medevacCleanup {description = "Server: ends a mission.";};
	class medevacDepart {description = "Server: the helicopter flies back where it came from and is removed once no player is near it.";};
	class medevacDestination {description = "Server: where a medevac or air evac takes its passengers.";};
	class medevacEnemyNear {description = "True when a living enemy unit or crewed vehicle of the given side is near a position.";};
	class medevacFindLZ {description = "Finds a flat clear landing spot, searching outward in rings from a center.";};
	class medevacFindWounded {description = "Server: finds wounded soldiers of a side near one or more positions, unconscious first, then nearest.";};
	class medevacFlyTo {description = "Server: flies the mission's helicopter to a landing position and lands it there (an invisible helipad...";};
	class medevacGaiaLoop {description = "Server: background loop.";};
	class medevacHealLocal {description = "Runs where the patient is local: fully heals and wakes up the unit (ACE3 medical, MCC medic system, vanilla).";};
	class medevacHeliClass {description = "Server: picks the helicopter class for a medevac or an air evac.";};
	class medevacInit {description = "Starts the medevac background loops once per machine: the GAIA leader request loop on the server and...";};
	class medevacLoad {description = "Server: puts a patient in a cargo seat of the helicopter.";};
	class medevacNotify {description = "Client: shows a medevac / air evac message to this player (hint and system chat).";};
	class medevacRequest {description = "Server: starts a medevac for the wounded near a position.";};
	class medevacRun {description = "Server: runs one medevac from start to end.";};
	class medevacSeatLocal {description = "Runs where the unit is local: puts it in, orders it into, or takes it out of the medevac helicopter.";};
	class medevacSpawnHeli {description = "Server: creates the helicopter flying at the spawn position with only the crew it needs: pilot.";};
	class medevacSpawnPos {description = "Server: where the helicopter appears, about 2.5 km from the landing zone on the side of the...";};
	class medevacTakeOff {description = "Server: the mission's helicopter lifts off and heads for a position.";};
	class medevacTell {description = "Server: sends a message to every player among the given units.";};
	class medevacValidate {description = "Server: checks a medevac or air evac request and registers it as a new mission.";};
	class medevacWoundState {description = "How badly a unit is hurt, for ACE3 medical, the MCC medic system and vanilla.";};
	class moduleFriendlyBase {description = "Eden module 'MCC 5 Friendly Base' (MCC_Module_friendlyBase): registers a friendly base for medevac...";};
};

class insertion
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\insertion";
	#else
	file = "mcc\fnc\insertion";
	#endif

	class insertionFly {description = "Server: fly an aircraft to a point and insert its cargo (parachute, fast rope, landing)";};
	class insertionParaJump {description = "Where the unit is local: jump with a parachute and land on the point";};
	class insertionRopeSlide {description = "Where the unit is local: slide down a rope from a hovering helicopter";};
	class insertionClearSpot {description = "Clear spot for a landing or fast rope near a point";};
	class insertionRopeOrigins {description = "Rope points of a helicopter";};
	class insertionGetOut {description = "Where the unit is local: get out of a landed insertion helicopter";};
};

class supportStatus
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\supportStatus";
	#else
	file = "mcc\fnc\supportStatus";
	#endif

	class supportStatusSet {description = "Server: add, update or remove a support call in progress for a side";};
};

class resupply
{
	#ifdef MCCMODE
	file = "\mcc_sandbox_mod\mcc\fnc\resupply";
	#else
	file = "mcc\fnc\resupply";
	#endif

	class resupplyRestoreGroup {description = "Server: gives a borrowed base truck's own AI driver and group back as they were.";};
	class resupplyBorrowTruck {description = "Server: takes a base truck for a resupply job (new driver or its own AI driver).";};
	class resupplyFindTruck {description = "Server: a free supply truck of a side parked at a base, ammo trucks first.";};
	class resupplyPrepDriver {description = "Server: sets up the supply truck's job group and driver.";};
	class resupplyCall {description = "Client: ask the server for a supply truck";};
	class resupplyCleanup {};
	class resupplyDriveTo {};
	class resupplyFindSpot {};
	class resupplyGaiaLoop {};
	class resupplyGroupNeeds {};
	class resupplyInit {};
	class resupplyNearestBase {};
	class resupplyRequest {description = "Server: send a supply truck from the nearest friendly base";};
	class resupplyRun {};
	class resupplySpawnTruck {};
	class resupplyStation {};
	class resupplyStatus {};
	class resupplyTell {};
	class resupplyTruckClass {};
	class resupplyUnitLocal {};
	class resupplyUnitNeeds {};
	class resupplyVehicleLocal {};
	class resupplyWeaponMags {};
	class resupplyServiceVehicle {description = "Server: full ammo, fuel and repair for a vehicle, wherever it is local.";};
	class baseServiceLoop {description = "Server: vehicles that stop at a friendly base get refueled, rearmed and repaired.";};
};
