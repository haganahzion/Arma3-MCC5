# AI mod compatibility

GAIA is a commander. It decides where groups go, which vehicle they use and when to call support. It works alongside these AI mods:

- **LAMBS Danger.fsm**
- **LAMBS Suppression**
- **HBQ Advanced Driving AI**

MCC detects them when the game starts. You don't need to set anything.

## What is detected

At start the RPT log shows one line like this:

```
GAIA: AI mods detected - LAMBS Danger: true, LAMBS Suppression: false, HBQ Advanced Driving AI: false
```

How MCC finds them:
- LAMBS Danger: the addon `lambs_danger` is loaded.
- LAMBS Suppression: the addon `lambs_suppression` is loaded.
- HBQ Advanced Driving AI: any loaded addon whose name contains both "hbq" and "driv".

## LAMBS Danger

With LAMBS Danger active:
- GAIA leaves contact tactics to LAMBS. It does not force group behaviour every cycle while a group is in contact. It only sets it again when it gives a new order.
- When GAIA vehicle groups meet the enemy, dismounting in contact is LAMBS's call. GAIA only puts the group back into its vehicle after the fight.

Groups running a **LAMBS task waypoint** (a scripted waypoint from LAMBS) are left alone by GAIA. GAIA treats them like fortify groups and does not give them new orders.

## LAMBS Suppression

MCC detects LAMBS Suppression and writes it in the RPT. The code has no further special handling for it, so the two just run side by side.

MCC also has its own **Suppression Effects** setting (MCC User Interface, off by default). It is a separate, client side effect.

## HBQ Advanced Driving AI

With HBQ active, GAIA leaves stuck vehicles and route recovery to HBQ:
- GAIA's own "not getting closer, plan a new route, then go on foot" check for vehicle groups is turned off.
- **Unstick Vehicles** (flip, re-route, back up, drop the order) is skipped.

GAIA still picks rides, dismounts and remounts.

## ROS AI Revive

Works alongside MCC. ROS medics get the first go at downed men:

- badly wounded men who are awake get a medevac right away (ROS only treats downed men),
- for an unconscious man, GAIA squad leaders give ROS 90 seconds to revive him before they call a medevac; after that the medevac takes him even if a ROS medic is still on the way,
- a medevac never takes a man while a ROS medic is dragging or reviving him,
- a man the medevac heals is handed back to ROS's own reset, so he isn't left "captive" (ROS makes downed men captive, which enemies ignore),
- Squad Switch never puts you into a downed man or a ROS medic in the middle of a drag or revive.

Use one revive system at a time: turn the MCC medic system off when you run ROS AI Revive.

## SOG AI

SOG AI (Johnnyboy, Steam Workshop 2812560646) runs the player's AI squad: hand signal commands, leapfrog moves and its own AI revive. MCC finds it when the addon `JBOY_SOGAI_mod` is loaded.

If the MCC medic system is on, it steps aside for the SOG AI squad, so the two revive systems don't fight over the same men. For the player and every soldier in the SOG AI team's group:
- MCC's damage handling, bleeding and knock-outs are skipped. SOG AI decides who goes down and who gets revived.
- MCC doesn't send its own AI medics to them, and doesn't pull them away to treat other soldiers.
- With **Complex System** on, MCC doesn't swap their First Aid Kits and Medikits for MCC items.

Everyone else, other players' squads and AI groups, still uses the MCC medic system. Medevac and air evac still work for the SOG AI squad when you call them.

To give the squad back to the MCC medic system, turn off **SOG AI Handles Its Squad** in **MCC Medical System** (on by default). SOG AI doesn't work with ACE Medical, and neither does the MCC medic system.

## Auto, On, Off

Two CBA settings in **MCC GAIA > AI Mod Compatibility** let you override detection. They are also in MCC 5 Mission Settings.

| Setting | Auto (default) | On | Off |
|---|---|---|---|
| **LAMBS Danger Compatibility** | Cooperate if LAMBS Danger is loaded | Always act as if LAMBS Danger is loaded | Never, GAIA behaves as without LAMBS |
| **HBQ Driving AI Compatibility** | Cooperate if HBQ is loaded | Always act as if HBQ is loaded | Never, GAIA uses its own unstick logic |

When to change them:
- Set **Off** if you have the mod loaded but want GAIA to keep full control.
- Set **On** if your version of the mod is not detected. For HBQ the addon name is not documented, so MCC guesses it from the name.

There is no override setting for LAMBS Suppression.

See also [GAIA AI](gaia.md) and [Settings](settings.md#mcc-gaia---ai-mod-compatibility).
