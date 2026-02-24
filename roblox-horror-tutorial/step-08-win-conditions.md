# Step 8 — Win Conditions (The Final Game!)

This is it — the final step! We combine everything into one complete game.

In this step you will learn how to:
- Track who wins and who loses
- End a round when a win condition is met
- Reset everything and start a new round

---

## Win Conditions

Our horror game has two possible win conditions:

| Who wins | Condition |
|----------|-----------|
| **Survivors** | Complete all tasks before time runs out |
| **Monster** | Catch all survivors before time runs out |

---

## Checking for a Winner

We need to keep checking during the round whether someone has won. We can do this
by checking inside our time countdown loop:

```lua
while timeLeft > 0 do
    task.wait(1)
    timeLeft = timeLeft - 1

    -- Check: have all survivors been caught?
    local survivors = countSurvivors()
    if survivors == 0 then
        print("Monster wins! All survivors caught.")
        return "monster"   -- end the round early
    end

    -- Check: are all tasks done?
    if tasksCompleted >= TASKS_NEEDED then
        print("Survivors win! All tasks complete.")
        return "survivors"
    end
end

return "draw"  -- time ran out, nobody won
```

---

## Ending a Round Early

The `return` keyword stops a function immediately and sends back a value:

```lua
local function checkWinner()
    if allSurvivorsCaught then
        return "monster"    -- stops here and returns "monster"
    end
    return "nobody"
end

local winner = checkWinner()
print("Winner: " .. winner)
```

---

## Resetting the Game

Between rounds, we need to clean up:
- Remove players from teams
- Reset task colors
- Clear any caught-player tracking
- Teleport players back to spawn

---

## The Full Game (step-08-WinConditions.lua)

The final script combines:
- Atmosphere setup (Step 7)
- Team creation (Step 4)
- Role assignment (Step 4)
- Task system (Step 6)
- Round loop (Step 3)
- Win condition checking (this step)
- Round reset

This is your complete horror game in one file!

---

## Try It Now

1. **Remove** the individual step scripts from ServerScriptService
   (Step 03, 04, 06, 07 scripts — they're all combined now)
2. Add a **new Script** to ServerScriptService
3. Paste the code from **[step-08-WinConditions.lua](step-08-WinConditions.lua)**
4. Make sure you have:
   - `Task1`, `Task2`, `Task3` Parts in Workspace
   - A `MonsterNPC` model with the MonsterAI script inside it
5. Press **Start Server** (not just Play) to test with multiple players!

---

## Congratulations!

You have built a complete team-based horror game from scratch!
You learned:

- Roblox Studio UI and script placement
- Lua variables, functions, if statements
- Loops and timing with `task.wait()`
- Roblox services: Players, Teams, Lighting, PathfindingService
- Touch events
- NPC AI with pathfinding
- Game rounds with win/lose conditions

**Where to go from here:**
- Add more task types (puzzles, buttons to press)
- Give the Monster special abilities (speed boost, jumpscare)
- Add a GUI (screen display) to show task count and timer
- Add more maps with different layouts
- Publish your game and invite friends!
