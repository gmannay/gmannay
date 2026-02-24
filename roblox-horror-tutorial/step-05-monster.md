# Step 5 — Monster AI (Chasing Survivors)

Now we make the Monster move! The Monster NPC (non-player character) will automatically
find and chase the nearest Survivor using Roblox's built-in pathfinding.

---

## What is an NPC?

An NPC is a character controlled by code, not a player. In our horror game, the Monster
could be an NPC that hunts players automatically. This makes the game scary even when
playing alone!

---

## Setting Up the Monster NPC

Before adding the script, you need an NPC model in Workspace:

1. Go to **Explorer > Workspace > Click +**
2. Choose **Model** — name it `MonsterNPC`
3. Inside that model, add a **Humanoid** (click + on MonsterNPC > Humanoid)
4. Add a **HumanoidRootPart** Part (the body center)
5. Add more Parts for the body (head, torso, arms, legs)

**Shortcut:** Search the Toolbox for a free Roblox NPC model and insert it!

---

## PathfindingService

This service lets NPCs navigate around obstacles automatically.

```lua
local PathfindingService = game:GetService("PathfindingService")

local path = PathfindingService:CreatePath()
path:ComputeAsync(startPosition, targetPosition)  -- calculate the route

local waypoints = path:GetWaypoints()  -- get the list of steps
```

---

## Magnitude — Measuring Distance

```lua
local dist = (pointA - pointB).Magnitude
```

`Magnitude` gives you the distance between two positions in 3D space (in "studs").
We use this to find which survivor is closest to the monster.

---

## How the Script Works

1. Every 0.5 seconds, look at all survivors
2. Find the one that is closest (using Magnitude)
3. Calculate a path to them using PathfindingService
4. Walk along that path step by step

---

## Try It Now

1. Set up your MonsterNPC model in Workspace
2. Add a **Script** inside the MonsterNPC model (not ServerScriptService!)
3. Paste the code from **[step-05-MonsterAI.lua](step-05-MonsterAI.lua)**
4. Press **Play** and watch the monster walk toward you!

> **Tip:** The script uses `script.Parent` to refer to the model it lives inside.
> This is why the script must be inside the NPC, not in ServerScriptService.

---

## Summary

- NPCs are characters controlled by code
- `PathfindingService` calculates routes around obstacles
- `Magnitude` measures the distance between two points
- `script.Parent` refers to the object that contains the script
- `WaitForChild()` safely waits for an object to exist before using it

**Next step:** [Step 6 — Survivor Tasks](step-06-survivors.md)
