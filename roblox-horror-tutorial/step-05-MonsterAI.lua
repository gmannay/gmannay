-- step-05-MonsterAI.lua
-- Place INSIDE your MonsterNPC model in Workspace
-- (NOT in ServerScriptService)
-- The NPC model needs: Humanoid, HumanoidRootPart

-- ==========================================
-- SERVICES
-- ==========================================

local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")

-- ==========================================
-- MONSTER SETUP
-- script.Parent = the NPC model this script lives inside
-- ==========================================

local monster = script.Parent                           -- the whole NPC model
local humanoid = monster:WaitForChild("Humanoid")       -- controls movement
local rootPart = monster:WaitForChild("HumanoidRootPart") -- the center of the NPC body

-- Monster settings
humanoid.WalkSpeed = 14     -- how fast the monster moves (players default to 16)
                            -- keep it slightly slower so survivors can run!

print("Monster AI started! Hunting survivors...")

-- ==========================================
-- FIND NEAREST SURVIVOR
-- Looks at every player and finds the closest Survivor
-- ==========================================

local function findNearestSurvivor()
    local nearestCharacter = nil
    local shortestDistance = 200  -- only chase survivors within 200 studs
                                  -- increase this to make the monster more aggressive

    for _, player in ipairs(Players:GetPlayers()) do
        -- Only target players on the Survivors team
        if player.Team and player.Team.Name == "Survivors" then
            local character = player.Character

            -- Make sure the character exists and has a root part
            if character and character:FindFirstChild("HumanoidRootPart") then

                -- Magnitude = distance between two 3D positions
                local distance = (rootPart.Position - character.HumanoidRootPart.Position).Magnitude

                -- Is this survivor closer than the current nearest?
                if distance < shortestDistance then
                    shortestDistance = distance
                    nearestCharacter = character  -- remember this one
                end
            end
        end
    end

    return nearestCharacter  -- return the closest survivor (or nil if none found)
end

-- ==========================================
-- CHASE TARGET
-- Calculates and walks a path toward the target
-- ==========================================

local function chaseTarget(target)
    -- Create a path from monster to target
    local path = PathfindingService:CreatePath({
        AgentRadius = 2,      -- how wide the monster is
        AgentHeight = 5,      -- how tall the monster is
        AgentCanJump = true,  -- can the monster jump over obstacles?
    })

    -- Calculate the route (ComputeAsync finds the walkable path)
    local success, errorMessage = pcall(function()
        path:ComputeAsync(rootPart.Position, target.HumanoidRootPart.Position)
    end)

    -- pcall catches errors so our script doesn't crash
    if not success then
        print("Pathfinding error: " .. errorMessage)
        return
    end

    -- Get the list of waypoints (steps along the path)
    local waypoints = path:GetWaypoints()

    -- Walk to each waypoint one at a time
    for _, waypoint in ipairs(waypoints) do
        humanoid:MoveTo(waypoint.Position)        -- start moving to this point
        humanoid.MoveToFinished:Wait()            -- wait until we arrive

        -- Check if target is still alive and on Survivors team
        if not target.Parent or not target:FindFirstChild("Humanoid") then
            break  -- stop chasing if target is gone
        end
    end
end

-- ==========================================
-- CATCH SURVIVORS
-- When the monster touches a survivor, they are caught!
-- ==========================================

local function catchSurvivor(otherPart)
    -- Check if we touched a player character
    local character = otherPart.Parent
    local player = Players:GetPlayerFromCharacter(character)

    if player and player.Team and player.Team.Name == "Survivors" then
        -- Caught! Remove the survivor from the Survivors team
        print("Monster caught " .. player.Name .. "!")
        player.Team = nil  -- remove from team (mark as caught)

        -- In a full game, you could: teleport to a "caught" area,
        -- give them a ghost role, or remove them from the round
    end
end

-- Connect the catch function to when the monster touches anything
rootPart.Touched:Connect(catchSurvivor)

-- ==========================================
-- MAIN LOOP
-- Every 0.5 seconds: find closest survivor and chase them
-- ==========================================

while task.wait(0.5) do  -- task.wait(0.5) also returns true, so the loop keeps going
    local target = findNearestSurvivor()

    if target then
        chaseTarget(target)
    else
        -- No survivors nearby — stand still and wait
        humanoid:MoveTo(rootPart.Position)
    end
end
