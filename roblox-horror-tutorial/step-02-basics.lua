-- step-02-basics.lua
-- Place in: ServerScriptService
-- How to add: In Explorer, click + on ServerScriptService > choose Script > paste this code

-- ==========================================
-- VARIABLES
-- A variable is a labelled box that stores data
-- ==========================================

local gameName = "Horror Survival"  -- this is a string (text)
local maxPlayers = 10               -- this is a number
local isNight = true                -- this is a boolean (true or false)

-- Print them to the Output panel
print("Game name: " .. gameName)
print("Max players: " .. maxPlayers)
print("Is it night? " .. tostring(isNight))  -- tostring converts true/false to text


-- ==========================================
-- FUNCTIONS
-- A function is a block of code you can run anytime
-- ==========================================

local function greetPlayer(name)
    -- name is a parameter: a value passed into the function
    print("Hello, " .. name .. "! Survive if you can...")
end

-- Call the function (run it)
greetPlayer("Annay")
greetPlayer("Player2")
greetPlayer("Monster")


-- ==========================================
-- IF STATEMENTS
-- Let your code make decisions
-- ==========================================

local health = 50

if health > 0 then
    print("The player is alive!")
elseif health == 0 then
    print("The player just died!")
else
    print("Invalid health value.")
end


-- ==========================================
-- EXPECTED OUTPUT in Roblox Studio:
-- Game name: Horror Survival
-- Max players: 10
-- Is it night? true
-- Hello, Annay! Survive if you can...
-- Hello, Player2! Survive if you can...
-- Hello, Monster! Survive if you can...
-- The player is alive!
-- ==========================================
