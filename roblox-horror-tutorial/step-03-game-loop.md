# Step 3 — The Game Loop

Most Roblox games run in **rounds**. A round has:
1. A **lobby phase** — players wait and get ready
2. An **active phase** — the actual game (horror!)
3. A **reset phase** — scores reset, teams clear, repeat

We will build this round loop now.

---

## Loops

A loop repeats code over and over.

```lua
-- This runs forever (useful for a game that never stops)
while true do
    print("This keeps printing!")
    task.wait(1)   -- wait 1 second before repeating
end
```

Without `task.wait()`, the loop would freeze Roblox! Always include a wait.

---

## task.wait()

`task.wait(seconds)` pauses your script for a number of seconds, then continues.

```lua
print("Starting countdown...")
task.wait(3)               -- pause for 3 seconds
print("Go!")
```

This is the modern way to wait in Roblox. (The old way was `wait()` — avoid that.)

---

## game:GetService()

Services are special built-in tools Roblox gives you. You access them like this:

```lua
local Players = game:GetService("Players")   -- access the Players service
local Teams = game:GetService("Teams")       -- access the Teams service
```

We will use many services as we build the horror game.

---

## Building the Round System

Here is the structure we will follow for every round:

```
[ LOBBY ] 15 seconds → [ GAME ] 120 seconds → [ RESET ] 5 seconds → repeat
```

See the full code in **[step-03-GameManager.lua](step-03-GameManager.lua)**.

---

## Try It Now

1. Add a Script to **ServerScriptService**
2. Paste the code from **step-03-GameManager.lua**
3. Press **Play**
4. Watch the Output panel — you will see the countdown messages appear one by one!

---

## Summary

- `while true do ... end` — loops forever
- `task.wait(n)` — pauses for n seconds
- `game:GetService("Name")` — gets a Roblox built-in service
- Game structure: Lobby → Round → Reset → repeat

**Next step:** [Step 4 — Teams and Roles](step-04-teams-roles.md)
