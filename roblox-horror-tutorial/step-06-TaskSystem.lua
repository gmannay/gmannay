-- step-06-TaskSystem.lua
-- Place in: ServerScriptService
-- Before running: create Parts in Workspace named "Task1", "Task2", "Task3"
-- Make them yellow so players can see them!

-- ==========================================
-- SETTINGS
-- ==========================================

local TASKS_NEEDED = 3   -- how many tasks survivors must complete to win

-- ==========================================
-- TASK TRACKER
-- ==========================================

local tasksCompleted = 0    -- starts at 0, counts up as tasks are done

-- ==========================================
-- SETUP A SINGLE TASK
-- Call this function for each task Part
-- ==========================================

local function setupTask(taskPart)
    -- Change the task's color so players know it's active
    taskPart.BrickColor = BrickColor.new("Bright yellow")
    taskPart.Material = Enum.Material.Neon  -- makes it glow!

    -- Connect the Touched event
    taskPart.Touched:Connect(function(hit)

        -- "hit" is the limb (arm, leg, etc.) that touched the part
        -- hit.Parent is the character model
        local character = hit.Parent
        local player = game.Players:GetPlayerFromCharacter(character)

        -- Make sure a real player touched it (not a wall or NPC)
        if player == nil then
            return  -- stop here if it wasn't a player
        end

        -- Only Survivors can complete tasks
        if player.Team == nil or player.Team.Name ~= "Survivors" then
            return  -- stop here if not a survivor
        end

        -- Check if this task was already completed (avoid counting twice)
        if taskPart.BrickColor == BrickColor.new("Bright green") then
            return  -- already done, ignore
        end

        -- TASK COMPLETE!
        taskPart.BrickColor = BrickColor.new("Bright green")  -- turn green
        taskPart.Material = Enum.Material.Neon                -- still glowing

        tasksCompleted = tasksCompleted + 1  -- increase counter

        print(player.Name .. " completed a task! ("
              .. tasksCompleted .. "/" .. TASKS_NEEDED .. ")")

        -- Check if all tasks are done
        if tasksCompleted >= TASKS_NEEDED then
            print("==============================")
            print("   SURVIVORS WIN! All tasks done!")
            print("==============================")

            -- In the full game (Step 8), this will end the round
            -- For now, we just print the message
        end
    end)
end

-- ==========================================
-- RESET TASKS
-- Call this between rounds to reset all task parts
-- ==========================================

local function resetTasks()
    tasksCompleted = 0  -- reset counter

    for i = 1, TASKS_NEEDED do
        local taskPart = workspace:FindFirstChild("Task" .. i)
        if taskPart then
            taskPart.BrickColor = BrickColor.new("Bright yellow")  -- back to yellow
            print("Task" .. i .. " reset.")
        end
    end
end

-- ==========================================
-- CONNECT ALL TASKS
-- Find each task Part in Workspace and set it up
-- ==========================================

print("Setting up " .. TASKS_NEEDED .. " tasks...")

for i = 1, TASKS_NEEDED do
    local taskPart = workspace:FindFirstChild("Task" .. i)

    if taskPart then
        setupTask(taskPart)
        print("Task" .. i .. " is ready!")
    else
        -- The Part wasn't found — reminder to create it in Studio
        print("WARNING: Could not find 'Task" .. i .. "' in Workspace!")
        print("Create a Part named Task" .. i .. " in your game's Workspace.")
    end
end

print("Task system ready! Survivors need to complete " .. TASKS_NEEDED .. " tasks.")
