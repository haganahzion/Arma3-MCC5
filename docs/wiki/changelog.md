# Changelog

A short summary of what changed in MCC 5. The full list is in `MCC_changelog.txt` (sections R34 and R35) in the mod.


## v5.2.5

- SOG AI: with the SOG AI mod loaded, its own revive and healing runs the player's SOG AI squad. The MCC medic system stays off those soldiers: no MCC damage, bleeding or AI medics, and Complex System leaves their first aid kits alone. Other squads still use the MCC medic system, and you can still call medevac for the squad. Turn off the new SOG AI Handles Its Squad setting (MCC Medical System, on by default) to give the squad back to MCC
- CAS fires much closer to friendlies: danger close is measured from the enemies themselves, not the old middle of the fight, and friendly aircraft flying by no longer count as friendlies on the ground
- Air Danger Close is 150 m (was 250 m); new Player Air Danger Close (100 m, 0 = off) for air support players call
- Fixed a medevac or air evac helicopter waiting forever when a medic or crewman died outside

## v5.2.4

- Squad Terminal: new Screen style setting (off by default). Vietnam era gives it an old 1960s and 70s army console look: olive case, green screen with scan lines, amber lamps and typewriter letters. On a server the server or admin choice is used by everyone

## v5.2.3

- GAIA CAS helicopters and jets circle the fight in their own orbit and height, above the highest ground around it, so they stop crashing into the ground and into each other
- Bases refuel, rearm and repair any friendly helicopter, plane or vehicle that lands or parks there (setting: Base Service)
- Medical trucks and trucks under GAIA parked at a base are used for resupply
- Clear Area and seek and destroy tasks can be completed: unconscious, captive or a few hiding enemies no longer hold the area
- Base modules: changing the Radius resizes the circle around the module in Eden
- Medevac heal also clears your screen (blur, blood, dirt and debris)

## v5.2.2

- Transport helicopters stay where they were placed until a medevac, air evac or transport call, even under GAIA

## v5.2.1

- Fixed GAIA squads not going to their tasks
- CAS markers clear as soon as the enemies are dead
- New BLUFOR, OPFOR and Independent base modules; medevac lands on base helipads
- Support uses your own helicopters, trucks and aircraft; transport helicopters wait for calls
- GAIA aircraft no longer fire near friendlies

## v5.2.0

- New resupply truck from your friendly base (Squad Terminal and GAIA squad leaders)
- Medevac and air evac overhaul: armed helicopter, door gunners, whole squad boards, heal and rearm at base
- GAIA squads move faster between tasks, cross rivers and finish cleared tasks
- GAIA aircraft rearm at home, CAS markers clear when the area is clear

## v5.1.9

- Badly wounded men get a medevac right away with ROS AI Revive

## v5.1.8

- Works with ROS AI Revive

## v5.1.7

- New Squad Terminal (single player): map, fire support, medevac and air evac
- New Medevac and Air Evac, with a Friendly Base module for where they fly
- Reinforcements overhauled: any unit can parachute, fast rope or land on the point
- AI aircraft join GAIA automatically

## v5.1.6

- CAS markers only show while a squad needs CAS, with a new callout each time
- Fixed GAIA squads stopping at a task and never finishing it

## v5.1.5

- Fixed the operation screen showing ANY instead of the mission name and enemy

## v5.1.4

- New Air Support Location System
- Minor GAIA fixes

## v5.1.3

- Fixed screen blur after Squad Switch

## v5.1.2

- Major GAIA Improvements for AIR units
- New Squad Switch Feature

## v5.1.1

- Security and Performance Improvements

## v5.1.0

- MCC no longer changes terrain detail, grass or view distance on load (they default to "keep game setting").
- Operation screen no longer flashes.
- GAIA: fixes for split attacks, threat counting, smoke, player vehicles, Zeus camera caching, group deletion.
- Mission Wizard: failed objectives end the mission as a loss, reinforcement hang and errors fixed, late joiners can free hostages, placement fixes.
- Off by default now: save gear on respawn, extra ticket loss, stun slugs, ambient fire. Stamina, artillery computer and time speed are only changed when you change the setting.

## v5.0.5

- GAIA only manages its own groups. Zeus and other mods' groups (CAS, helicopter LZ drops, reinforcements) keep their waypoints in a fight.
- MCC's Zeus lists the modules and objects of every loaded mod.
- Fixed an IED error with editor module settings.

## v5.0.4

- GAIA task groups put the task first: they march straight to it, return fire on the way, only stop to fight enemies within 150 m, and are no longer sent off to other fights. Lost or stuck groups get their order again.
- GAIA no longer spawns reinforcements for a side that has players. New setting: Reinforcements For Player Sides (off).

## v5.0.2

- Fixed GAIA Control Group sending groups to the map corner when a task's destination was an object or missing.
- AI groups that follow tasks now also see the editor Mission Wizard's tasks.
- Groups the editor Mission Wizard puts in zones are registered with GAIA straight away and can be cached.
- The Zeus MCC 5 button makes placed modules editable on the server.
- "Disable Fatigue" now works the right way round; Group Radio Distance goes up to 5000 m.
- Fixed setting labels (View Distance, Grass Detail, IEDs hidden) and the "Ambient Units" module name.
- The cache objective is now spelled "Destroy Weapon Cache".
- The mod's Website button and in-game help link to this wiki.

## v5.0.1

The full MCC 5 overhaul: a new Eden and Zeus interface, a rewritten GAIA AI commander, an in-editor Mission Wizard, ACE3/RHS/CUP support and optional limited logistics.

The release notes say this build has not been tested in game yet. Please report problems with your RPT log and a screenshot. See [Troubleshooting](troubleshooting.md).

Also new: MCC 5 artwork (logo and loading screen).

## R35: the MCC 5 roadmap

### New interface
- The old MCC main menu ("--= MCC =--" action / Ctrl+Del) is gone. MCC users get Zeus automatically (setting "Zeus for MCC Users"). Limit it with the Access Rights module.
- New Zeus modules: Mission Wizard, Artillery, Convoy Spawn / Drive To, Air Drop, CAS Console, Reinforcements, Paradrop, Delete Brush, Jukebox, Hostage, Briefing, Broadcast, Save/Load, Start Location, Mission Start, Arsenal.
- New Zeus module **GAIA: Control Group**: GAIA takes over any AI group, uses vehicles, works through the side's tasks and then patrols.
- New Eden modules: Mission Wizard, Convoy, Fire Mission, Music/Sound.
- New Eden attributes: GAIA control on groups, Zeus editable on objects.
- Eden scenario attributes for logistics, Mission Wizard, campaign, GAIA support and Zeus access, in the **MCC 5** menu.
- The editor Mission Wizard: all the old options, up to 8 objectives of all 12 types, factions from a list, and it builds the whole mission as editor objects in an "MCC Mission Wizard" layer. See [Mission Wizard](mission-wizard.md).

### GAIA / AI
- Performance rewrite: group registry, one scheduler, cached classification, no 91 zone limit, dynamic simulation caching.
- Vehicles: AI borrow empty vehicles for long trips, dismount with the leader at the objective, re-mount after contact, and detect stuck or wrong-way vehicles. Fixed AI driving to the map center.
- AI call artillery, CAS and reinforcements. Coordinated attack, flank, support-by-fire and reserve roles.
- Headless client balancing across all headless clients.
- Works with LAMBS Danger, LAMBS Suppression and HBQ Advanced Driving AI (detected automatically).

See [GAIA AI](gaia.md).

### Missions
- Mission Wizard up to 8 objectives, mission size (Small to Huge), unit cap.
- Campaign with up to 3 AOs at the same time. See [Campaign](campaign.md).

### Mods
- ACE3, RHS and CUP detected automatically. Class lists switch to the loaded mods. See [Mod support](mod-support.md).

### Logistics
- Optional limited logistics (Off / Fuel only / Full): supply trucks and crates run out and refill at bases. See [Limited logistics](logistics.md).
- Side resources are server-authoritative.

## R34: the MCC 5 revamp

### Security
- All `BIS_fnc_MP` calls replaced with `remoteExec`.
- No more code sent over the network (`BIS_fnc_spawn`, `compile format`, remoteExec "call" or "addAction" with code). Named functions instead.
- Rebuilt remoteExec whitelist (functions and engine commands). The mod no longer forces remoteExec mode 2.
- New Eden attribute: Network Security (Normal / Strict).
- `mcc\cfg\strictRemoteExec.txt` explains how to lock down public servers.
- CBA text settings are read as data (`parseSimpleArray`) instead of being run as code.

See [Multiplayer and security](multiplayer-and-security.md).

### Changed
- 154 scripts that ran through `execVM` are now compiled once as functions.
- CBA settings use `CBA_fnc_addSetting`.
- Wiki links point to mccsandbox.fandom.com.

### Fixed
- Hidden characters in config.cpp broke the "Add Valor" Zeus module entry.
- A Mission Wizard error message used an invalid remoteExec target.

## Other fixes in MCC 5

From the release notes:
- Broken Add Valor Zeus module.
- Set Resources swapping ammo and repair.
- East crates ignored.
- Settings registered twice.
- Mission Wizard hanging.
- Settings modules not applying.

## Coming from an older MCC

- The MCC menu is gone. Use Zeus modules and Eden modules and attributes.
- Missions made with older MCC versions are not supported.
- Don't load an older MCC and MCC 5 together.
