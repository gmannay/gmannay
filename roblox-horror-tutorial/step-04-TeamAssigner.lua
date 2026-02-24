-- step-04-TeamAssigner.lua
-- Place in: ServerScriptService
-- This script creates two teams and randomly assigns players to them

-- ==========================================
-- SERVICES
-- ==========================================

local Players = game:GetService("Players")
local Teams = game:GetService("Teams")

-- ==========================================
-- CREATE TEAMS
-- We create both teams when the server starts
-- ==========================================

-- Create the Monster team (one player)
local monsterTeam = Instance.new("Team")
monsterTeam.Name = "Monster"
monsterTeam.TeamColor = BrickColor.new("Really red")  -- red name tag
monsterTeam.AutoAssignable = false  -- we assign manually, not automatically
monsterTeam.Parent = Teams

-- Create the Survivors team (everyone else)
local survivorTeam = Instance.new("Team")
survivorTeam.Name = "Survivors"
survivorTeam.TeamColor = BrickColor.new("Bright blue")  -- blue name tag
survivorTeam.AutoAssignable = false
survivorTeam.Parent = Teams

print("Teams created: Monster and Survivors")

-- ==========================================
-- SHUFFLE FUNCTION
-- Randomly mix up a list (so we pick a random Monster)
-- ==========================================

local function shuffleList(list)
    -- Fisher-Yates shuffle algorithm
    for i = #list, 2, -1 do         -- go backwards through the list
        local j = math.random(i)    -- pick a random position from 1 to i
        -- swap items at positions i and j
        list[i], list[j] = list[j], list[i]
    end
    return list
end

-- ==========================================
-- ASSIGN ROLES FUNCTION
-- Randomly gives each player Monster or Survivor
-- ==========================================

local function assignRoles()
    local playerList = Players:GetPlayers()  -- get everyone in the game

    -- Need at least 2 players (1 monster + 1 survivor)
    if #playerList < 2 then
        print("Not enough players! Need at least 2.")
        return
    end

    -- Shuffle the list so the Monster is chosen randomly
    shuffleList(playerList)

    -- First player in the shuffled list becomes the Monster
    local monster = playerList[1]
    monster.Team = monsterTeam
    print("*** " .. monster.Name .. " is the MONSTER! ***")

    -- Everyone else becomes a Survivor
    for i = 2, #playerList do
        local survivor = playerList[i]
        survivor.Team = survivorTeam
        print(survivor.Name .. " is a SURVIVOR.")
    end

    print("Roles assigned! Monster: 1, Survivors: " .. (#playerList - 1))
end

-- ==========================================
-- RESET FUNCTION
-- Removes everyone from their team (used between rounds)
-- ==========================================

local function resetTeams()
    for _, player in ipairs(Players:GetPlayers()) do
        player.Team = nil  -- no team = lobby
    end
    print("Teams reset.")
end

-- ==========================================
-- TEST IT (runs once when script starts)
-- In a real game, you'd call assignRoles() inside your round function
-- ==========================================

task.wait(3)    -- wait 3 seconds for players to join
assignRoles()
