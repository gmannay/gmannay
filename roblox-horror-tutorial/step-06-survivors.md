# Step 6 — Survivor Tasks

Survivors need something to do other than just run! We will add a **task system**:
survivors must touch glowing Parts (tasks) to complete objectives.
Complete all tasks = Survivors win!

---

## What Are Tasks?

Tasks are simple Parts placed in the Workspace. When a Survivor touches one, it:
- Changes color to show it's complete
- Adds to the completed task count
- Checks if all tasks are done (if so, survivors win!)

---

## Touch Events

Roblox Parts have a `Touched` event that fires whenever something touches them:

```lua
local part = workspace.MyPart

part.Touched:Connect(function(hit)
    -- "hit" is the object that touched the part
    print(hit.Name .. " touched the part!")
end)
```

`Connect()` links the event to your function. Every time the event fires, your function runs.

---

## Getting a Player From a Touch

When a Part is touched, `hit` is a **body part** (like a hand or foot), not the player.
To get the actual player:

```lua
part.Touched:Connect(function(hit)
    local character = hit.Parent             -- the player's character model
    local player = game.Players:GetPlayerFromCharacter(character)

    if player then
        print(player.Name .. " touched it!")
    end
end)
```

---

## Counting Completed Tasks

```lua
local tasksCompleted = 0    -- starts at zero
local tasksNeeded = 3       -- survivors need to complete 3 tasks

-- When a task is completed:
tasksCompleted = tasksCompleted + 1

if tasksCompleted >= tasksNeeded then
    print("Survivors WIN!")
end
```

---

## Setting Up Tasks in Roblox Studio

Before running the script, create task Parts in Workspace:

1. Click **+** on Workspace
2. Add a **Part** and name it `Task1`
3. Change its color to **Yellow** (so players can see it)
4. Make it larger so it's easy to touch
5. Repeat for `Task2` and `Task3`
6. Spread them around the map

---

## Try It Now

1. Create 3 Parts named `Task1`, `Task2`, `Task3` in Workspace
2. Add a Script to **ServerScriptService**
3. Paste the code from **[step-06-TaskSystem.lua](step-06-TaskSystem.lua)**
4. Press **Play** and walk into a task Part — it should turn green!

---

## Summary

- `Part.Touched:Connect(function)` — runs code when something touches the Part
- `Players:GetPlayerFromCharacter(character)` — converts a character to a Player
- A counter variable tracks how many tasks are done
- Comparing the counter to the goal triggers the win condition

**Next step:** [Step 7 — Horror Atmosphere](step-07-atmosphere.md)
