-- step-08-WinConditions.lua
-- THE FINAL COMPLETE HORROR GAME MANAGER
-- Place in: ServerScriptService (remove step-03, step-04, step-06, step-07 scripts first)
--
-- Requirements in Workspace:
--   - Parts named "Task1", "Task2", "Task3" (yellow colored)
--   - MonsterNPC model with step-05-MonsterAI.lua inside it
--
-- Test with: Play > Start Server (add 2 test players)

-- ==========================================
-- SERVICES
-- ==========================================

local Players = game:GetService("Players")
local Teams = game:GetService("Teams")
local Lighting = game:GetService("Lighting")

-- ==========================================
-- GAME SETTINGS
-- Change these to tune your game
-- ==========================================

local LOBBY_TIME = 15      -- seconds in lobby before round starts
local ROUND_TIME = 120     -- seconds per round (2 minutes)
local RESET_TIME = 8       -- seconds between rounds
local TASKS_NEEDED = 3     -- tasks survivors must complete to win

-- ==========================================
-- TEAM SETUP
-- Create teams once at server start
-- ==========================================

local monsterTeam = Instance.new("Team")
monsterTeam.Name = "Monster"
monsterTeam.TeamColor = BrickColor.new("Really red")
monsterTeam.AutoAssignable = false
monsterTeam.Parent = Teams

local survivorTeam = Instance.new("Team")
survivorTeam.Name = "Survivors"
survivorTeam.TeamColor = BrickColor.new("Bright blue")
survivorTeam.AutoAssignable = false
survivorTeam.Parent = Teams

print("Teams created.")

-- ==========================================
-- ATMOSPHERE SETUP
-- Run once at server start
-- ==========================================

local function setupAtmosphere()
    Lighting.Brightness = 0.1
    Lighting.Ambient = Color3.fromRGB(15, 10, 20)
    Lighting.OutdoorAmbient = Color3.fromRGB(10, 5, 15)
    Lighting.ClockTime = 0
    Lighting.FogColor = Color3.fromRGB(20, 10, 30)
    Lighting.FogStart = 5
    Lighting.FogEnd = 70

    -- Remove old effects if they exist (in case of reset)
    for _, effect in ipairs(Lighting:GetChildren()) do
        if effect:IsA("PostEffect") then
            effect:Destroy()
        end
    end

    local blur = Instance.new("BlurEffect")
    blur.Size = 6
    blur.Parent = Lighting

    local colorCorrection = Instance.new("ColorCorrectionEffect")
    colorCorrection.Brightness = -0.05
    colorCorrection.Contrast = 0.1
    colorCorrection.Saturation = -0.3
    colorCorrection.TintColor = Color3.fromRGB(180, 160, 255)
    colorCorrection.Parent = Lighting

    print("Horror atmosphere ready.")
end

setupAtmosphere()

-- ==========================================
-- TASK SYSTEM
-- Tracks task completion during a round
-- ==========================================

local tasksCompleted = 0      -- resets each round
local survivorsWon = false    -- flag: did survivors win this round?

local function setupTasks()
    tasksCompleted = 0
    survivorsWon = false

    for i = 1, TASKS_NEEDED do
        local taskPart = workspace:FindFirstChild("Task" .. i)

        if taskPart then
            -- Reset task color
            taskPart.BrickColor = BrickColor.new("Bright yellow")
            taskPart.Material = Enum.Material.Neon

            -- Connect Touched event
            taskPart.Touched:Connect(function(hit)
                if survivorsWon then return end  -- round already over

                local character = hit.Parent
                local player = Players:GetPlayerFromCharacter(character)

                if not player then return end
                if not player.Team or player.Team.Name ~= "Survivors" then return end
                if taskPart.BrickColor == BrickColor.new("Bright green") then return end

                -- Task completed!
                taskPart.BrickColor = BrickColor.new("Bright green")
                tasksCompleted = tasksCompleted + 1

                print(player.Name .. " completed Task" .. i
                      .. "! (" .. tasksCompleted .. "/" .. TASKS_NEEDED .. ")")

                if tasksCompleted >= TASKS_NEEDED then
                    survivorsWon = true  -- flag triggers round end
                end
            end)
        else
            print("WARNING: Task" .. i .. " not found in Workspace!")
        end
    end
end

-- ==========================================
-- ROLE ASSIGNMENT
-- Randomly picks Monster and Survivors
-- ==========================================

local function assignRoles()
    local playerList = Players:GetPlayers()

    -- Shuffle (Fisher-Yates algorithm)
    for i = #playerList, 2, -1 do
        local j = math.random(i)
        playerList[i], playerList[j] = playerList[j], playerList[i]
    end

    -- First = Monster, rest = Survivors
    playerList[1].Team = monsterTeam
    print("=== " .. playerList[1].Name .. " is the MONSTER! ===")

    for i = 2, #playerList do
        playerList[i].Team = survivorTeam
        print(playerList[i].Name .. " is a Survivor.")
    end
end

-- ==========================================
-- COUNT SURVIVORS
-- Returns how many survivors are still in the game
-- ==========================================

local function countSurvivors()
    local count = 0
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Team and player.Team.Name == "Survivors" then
            count = count + 1
        end
    end
    return count
end

-- ==========================================
-- RESET ROUND
-- Cleans up after a round ends
-- ==========================================

local function resetRound()
    -- Remove all players from their teams
    for _, player in ipairs(Players:GetPlayers()) do
        player.Team = nil
    end

    -- Reset task parts to yellow
    for i = 1, TASKS_NEEDED do
        local taskPart = workspace:FindFirstChild("Task" .. i)
        if taskPart then
            taskPart.BrickColor = BrickColor.new("Bright yellow")
        end
    end

    tasksCompleted = 0
    survivorsWon = false

    print("Round reset complete.")
end

-- ==========================================
-- MAIN ROUND FUNCTION
-- Runs one complete round
-- ==========================================

local function runRound()

    -- PHASE 1: LOBBY
    print("---- LOBBY (" .. LOBBY_TIME .. "s) ----")
    print("Waiting for the horror to begin...")
    task.wait(LOBBY_TIME)

    -- PHASE 2: SETUP
    setupTasks()   -- reset and connect task events
    assignRoles()  -- assign Monster and Survivors

    print("---- ROUND STARTED (" .. ROUND_TIME .. "s) ----")

    -- PHASE 3: ROUND TIMER
    -- Count down second by second and check win conditions
    local timeLeft = ROUND_TIME
    local winner = "draw"

    while timeLeft > 0 do
        task.wait(1)
        timeLeft = timeLeft - 1

        -- Check: Survivors win condition
        if survivorsWon then
            winner = "survivors"
            break  -- exit the countdown loop immediately
        end

        -- Check: Monster win condition (all survivors caught)
        if countSurvivors() == 0 then
            winner = "monster"
            break
        end

        -- Print time remaining every 30 seconds
        if timeLeft % 30 == 0 and timeLeft > 0 then
            print("Time remaining: " .. timeLeft .. "s | Tasks: "
                  .. tasksCompleted .. "/" .. TASKS_NEEDED
                  .. " | Survivors left: " .. countSurvivors())
        end
    end

    -- PHASE 4: ANNOUNCE WINNER
    print("---- ROUND OVER ----")
    if winner == "survivors" then
        print("SURVIVORS WIN! They completed all the tasks!")
    elseif winner == "monster" then
        print("MONSTER WINS! All survivors have been caught!")
    else
        print("TIME'S UP! It's a draw — survivors survived but didn't finish!")
    end

    -- PHASE 5: RESET
    print("Next round in " .. RESET_TIME .. " seconds...")
    task.wait(RESET_TIME)
    resetRound()
end

-- ==========================================
-- GAME LOOP
-- Keep running rounds forever
-- ==========================================

print("Horror Survival game server started!")
print("Waiting for players to join...")

while true do
    local playerCount = #Players:GetPlayers()

    if playerCount >= 2 then
        runRound()
    else
        print("Need at least 2 players. Currently: " .. playerCount)
        task.wait(5)  -- check again in 5 seconds
    end
end
