-- step-03-GameManager.lua
-- Place in: ServerScriptService
-- This script runs the game in repeating rounds

-- ==========================================
-- SETTINGS
-- Change these numbers to adjust your game
-- ==========================================

local LOBBY_TIME = 15    -- seconds players wait in lobby before the game starts
local ROUND_TIME = 120   -- seconds the horror round lasts
local RESET_TIME = 5     -- seconds between rounds

-- ==========================================
-- SERVICES
-- These are built-in Roblox tools
-- ==========================================

local Players = game:GetService("Players")  -- lets us see who is in the game

-- ==========================================
-- ROUND FUNCTION
-- This runs once per round
-- ==========================================

local function startRound()

    -- PHASE 1: LOBBY
    -- Players see a message and wait for the game to start
    print("=== LOBBY PHASE ===")
    print("Game starts in " .. LOBBY_TIME .. " seconds. Get ready!")

    task.wait(LOBBY_TIME)  -- pause here, waiting for lobby time to pass

    -- PHASE 2: ACTIVE ROUND
    -- The horror begins!
    print("=== ROUND STARTED ===")
    print("Survive for " .. ROUND_TIME .. " seconds!")

    -- Count down to show the timer (in 10-second steps)
    local timeLeft = ROUND_TIME
    while timeLeft > 0 do
        task.wait(10)              -- wait 10 seconds
        timeLeft = timeLeft - 10  -- subtract 10 from the timer
        if timeLeft > 0 then
            print("Time remaining: " .. timeLeft .. " seconds")
        end
    end

    -- PHASE 3: RESET
    -- The round is over, prepare for the next one
    print("=== ROUND OVER ===")
    print("Resetting in " .. RESET_TIME .. " seconds...")
    task.wait(RESET_TIME)

end

-- ==========================================
-- MAIN LOOP
-- Keep repeating rounds forever
-- ==========================================

print("Game server started! Waiting for players...")

while true do
    local playerCount = #Players:GetPlayers()  -- # means "count of"
    print("Players in game: " .. playerCount)

    if playerCount >= 2 then
        startRound()   -- run a round!
    else
        print("Need at least 2 players to start. Waiting...")
        task.wait(5)   -- check again in 5 seconds
    end
end
