# Squad Terminal, medevac and air evac

## Squad Terminal

The Squad Terminal is a map screen for the player's squad. It works in single player only for now, and it is on by default there (**MCC Squad Terminal** in CBA settings).

Open it with **Ctrl+T**, the action menu entry **Squad Terminal**, or ACE self-interaction when ACE3 is loaded.

What it shows:

- your squad (highlighted) and the other friendly groups of your side, with NATO icons and the leader's name,
- enemies your side knows about, at the position they were last seen: what GAIA knows, what any friendly squad leader or you can see, and the pilot callouts. Older contacts fade out (**Contact Age**, 300 s). Enemies nobody on your side has seen are never shown,
- your side's bases (from the **MCC 5 BLUFOR / OPFOR / Independent Base** modules).

Buttons:

- **Fire support**: pick **Artillery**, **Air** or **Best available**, then click the target on the map. Artillery uses an idle GAIA mortar or artillery group of your side in range. Air sends a GAIA armed aircraft of your side to the spot, or, when only players fly, turns it into an urgent pilot callout. Air support is refused only when friendlies are within **Player Air Danger Close** (100 m) of the spot you click.
- **Medevac**: click where the wounded are.
- **Air evac**: click the pickup point (or **Here**) to have your whole squad picked up.
- **Center on me** and **Close**. Right click or Esc cancels a pick.

Screen style (**Screen style** under **MCC Squad Terminal**):

- **Modern** (default): the dark grey screen with orange highlights.
- **Vietnam era (1960s and 70s)**: an old army console. Olive case, green screen glass with scan lines over the map, amber lamps, and typewriter style capital letters.

The server or admin picks the style for everyone on a server (it is a server setting). In single player you pick it yourself. A mission maker can also set it in Eden under **MCC 5 Mission Settings**. The new style shows the next time the terminal is opened.

## Medevac

A helicopter your side already has in the mission (placed in Eden or Zeus, e.g. a Blackhawk) flies in, lands as close to the wounded as it can (a bush or a single tree doesn't stop it; with no landing zone within 300 m you get "Medevac not possible, no landing zone"), and two medics get out. They look for wounded friendlies within 150 m: unconscious ones are carried to the helicopter, wounded ones walk to it. Up to two wounded per trip. Treatment starts in flight, and the patients are dropped off healed and rearmed at the destination. A healed player's screen is cleared too (blur, blood, dirt and debris). The helicopter then flies back to where it started and is left there. With no free helicopter you get "No helicopter available for medevac": MCC doesn't create one unless **Spawn Helicopters When None** is on. If the helicopter has no crew, a pilot, copilot, gunners and two medics are put in it for the trip.

Who can call one:

- players, from the Squad Terminal,
- a player who is badly wounded (not unconscious) is asked "Request medevac? Press Y for yes, N for no",
- GAIA squad leaders, for their unconscious or badly wounded men when no enemy is close.

Settings are under **MCC Medevac**: on/off, wounded per trip, search radius, helicopters per side at once, cooldown, GAIA requests, asking players, **Spawn Helicopters When None** (off), and the helicopter class per side used only when spawning.

## Air evac

From the Squad Terminal only. One of your side's helicopters already in the mission picks up you and your squad (it needs seats for the whole squad; empty seats in the crew are filled with a pilot, copilot and door gunners). Like medevac, nothing is spawned unless **Spawn Helicopters When None** is on. It lands at the nearest landing zone to the pickup point, waits for the squad to board, and flies you to the destination.

## Resupply truck

From the Squad Terminal (**Resupply**, then click the spot or **Here**), or called by GAIA squad leaders whose men are low on ammo. A supply truck your side has parked at its nearest base (ammo trucks first) drives from there (no base or no truck, no resupply; **Spawn Trucks When None** turns spawning back on) to the spot and stays 5 minutes: every friendly soldier within 30 m gets his magazines refilled and is healed, and vehicles within 40 m are rearmed, refuelled and repaired. Then it drives back to where it was parked. Ammo, fuel, repair and medical trucks are all used, and so is a truck you put under GAIA: it leaves GAIA for the trip and goes back to it after. Settings are under **MCC Resupply**.

## Where medevac and air evac fly to

1. the nearest base module of your side,
2. else the nearest helipad at least 1 km away with no enemy within 800 m,
3. else a spot about 2.5 km away from the enemy, toward friendly forces.

## Base modules

There is one per side: **MCC 5 BLUFOR Base**, **MCC 5 OPFOR Base** and **MCC 5 Independent Base** (Eden, Modules, MCC). Place one where that side's base is and set its **Radius** (or drag the circle around it). Its area shows as a circle around the module in Eden, and the circle follows the Radius you type in. That side's medevac and air evac fly there, its supply trucks start from there, and the Squad Terminal shows it. Each side can have several bases; the nearest one is used. The older single "MCC 5 Friendly Base" module still works in missions that already use it.

## Base service

A friendly helicopter, plane, truck or tank that lands or parks inside a base and stands still for 10 seconds is refueled, rearmed and repaired, once per stop. Players aboard get a message. Fly or drive off and come back to be serviced again. Turn it off with **Base Service** under **MCC Resupply**.

## Reinforcements and insertion

Any infantry can be inserted by **parachute**, **fast rope** or **helicopter landing**, from the Zeus Reinforcements and Paradrop modules:

- units without a parachute get one before they jump and get their own backpack back after landing,
- the aircraft flies over the exact point and the drop is timed so the stick lands on it; AI parachutes are steered onto the point,
- fast rope works from any helicopter: it hovers over a clear spot at the point and the units slide down (ACE3 fast rope is used when ACE is loaded and the helicopter supports it),
- units are protected from damage while they jump or slide.

Settings are under **MCC Insertion**: parachute class, jump height, safe descent and ACE fast rope.

## Aircraft and GAIA

AI-crewed combat aircraft (attack helicopters and planes) with no orders of their own, placed in Eden or Zeus, flying or parked, join GAIA automatically after about 20 seconds (**Aircraft Join GAIA**, on by default), so they fly CAS for their side.

Transport helicopters (4 or more passenger seats, e.g. a Blackhawk or CH-53, door guns or not) never join GAIA by themselves, and even when you put one under GAIA by hand GAIA never sends it on attacks, CAS or patrols (one already sent off flies back and lands where it was placed): they stay where they were placed, on the ground or hovering, and wait in the pool for medevac and air evac calls, which use them first.

Also left alone: aircraft flown by players, aircraft with waypoints or a task (give a parked aircraft a waypoint, or the opt-out below, to keep it waiting), transports carrying other troops, UAVs, and MCC's own CAS, evac, medevac and insertion flights are left alone. Mission makers can keep any group out with `_group setVariable ["MCC_noAutoGAIA", true, true];`.

## Nothing is spawned by default

Medevac, air evac, resupply and GAIA's CAS only use what each side already has in the mission: its helicopters, trucks and armed aircraft. Every side works the same, enemy GAIA sides included. Each system has its own setting to spawn vehicles again when a side has none (off by default): **Spawn Helicopters When None**, **Spawn Trucks When None** and **Spawn CAS Planes**.
