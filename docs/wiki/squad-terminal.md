# Squad Terminal, medevac and air evac

## Squad Terminal

The Squad Terminal is a map screen for the player's squad. It works in single player only for now, and it is on by default there (**MCC Squad Terminal** in CBA settings).

Open it with **Ctrl+T**, the action menu entry **Squad Terminal**, or ACE self-interaction when ACE3 is loaded.

What it shows:

- your squad (highlighted) and the other friendly groups of your side, with NATO icons and the leader's name,
- enemies your side knows about, at the position they were last seen: what GAIA knows, what any friendly squad leader or you can see, and the pilot callouts. Older contacts fade out (**Contact Age**, 300 s). Enemies nobody on your side has seen are never shown,
- friendly bases (from the **MCC 5 Friendly Base** module).

Buttons:

- **Fire support**: pick **Artillery**, **Air** or **Best available**, then click the target on the map. Artillery uses an idle GAIA mortar or artillery group of your side in range. Air sends a GAIA armed aircraft of your side to the spot, or, when only players fly, turns it into an urgent pilot callout. Danger close targets are refused.
- **Medevac**: click where the wounded are.
- **Air evac**: click the pickup point (or **Here**) to have your whole squad picked up.
- **Center on me** and **Close**. Right click or Esc cancels a pick.

## Medevac

A medical helicopter of your side flies in, lands as close to the wounded as it can (a bush or a single tree doesn't stop it; with no landing zone within 300 m you get "Medevac not possible, no landing zone"), and two medics get out. They look for wounded friendlies within 150 m: unconscious ones are carried to the helicopter, wounded ones walk to it. Up to two wounded per trip. Treatment starts in flight, and the patients are dropped off healed at the destination.

Who can call one:

- players, from the Squad Terminal,
- a player who is badly wounded (not unconscious) is asked "Request medevac? Press Y for yes, N for no",
- GAIA squad leaders, for their unconscious or badly wounded men when no enemy is close.

Settings are under **MCC Medevac**: on/off, wounded per trip, search radius, helicopters per side at once, cooldown, GAIA requests, asking players, and the helicopter class per side (by default any medical helicopter of the side's faction).

## Air evac

From the Squad Terminal only. A transport helicopter picks up you and your squad: the one of your side with the most seats that still fits the squad, crewed only by a pilot, copilot and up to two door gunners. It lands at the nearest landing zone to the pickup point, waits for the squad to board, and flies you to the destination.

## Resupply truck

From the Squad Terminal (**Resupply**, then click the spot or **Here**), or called by GAIA squad leaders whose men are low on ammo. A supply truck of your side drives from the nearest **MCC 5 Friendly Base** (no base, no truck) to the spot and stays 5 minutes: every friendly soldier within 30 m gets his magazines refilled and is healed, and vehicles within 40 m are rearmed, refuelled and repaired. Then it drives back to the base. Settings are under **MCC Resupply**.

## Where medevac and air evac fly to

1. the nearest **MCC 5 Friendly Base** of your side,
2. else the nearest helipad at least 1 km away with no enemy within 800 m,
3. else a spot about 2.5 km away from the enemy, toward friendly forces.

## MCC 5 Friendly Base module

Place it in Eden (Modules, MCC, **MCC 5 Friendly Base**), set its **Side** (BLUFOR, OPFOR, Independent) and **Radius**. Its area shows as a circle around the module in Eden. Medevac and air evac fly there, and the Squad Terminal shows it.

## Reinforcements and insertion

Any infantry can be inserted by **parachute**, **fast rope** or **helicopter landing**, from the Zeus Reinforcements and Paradrop modules:

- units without a parachute get one before they jump and get their own backpack back after landing,
- the aircraft flies over the exact point and the drop is timed so the stick lands on it; AI parachutes are steered onto the point,
- fast rope works from any helicopter: it hovers over a clear spot at the point and the units slide down (ACE3 fast rope is used when ACE is loaded and the helicopter supports it),
- units are protected from damage while they jump or slide.

Settings are under **MCC Insertion**: parachute class, jump height, safe descent and ACE fast rope.

## Aircraft and GAIA

AI aircraft in the air with no orders of their own join GAIA automatically after about 20 seconds (**Aircraft Join GAIA**, on by default), so they fly air support for their side. Aircraft flown by players, aircraft with waypoints or a task, transports carrying other troops, UAVs, and MCC's own CAS, evac, medevac and insertion flights are left alone. Mission makers can keep any group out with `_group setVariable ["MCC_noAutoGAIA", true, true];`.
