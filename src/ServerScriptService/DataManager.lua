--[[
    ============================================================
    FILE: DataManager.lua
    LOCATION: ServerScriptService > DataManager (ModuleScript)
    ============================================================

    WHAT IS THIS FILE?
    This ModuleScript handles SAVING and LOADING player data.
    Without this, every time a player leaves the game they
    lose ALL their progress. With DataStores, progress is saved
    forever on Roblox's servers.

    WHAT IS A DATASTORE?
    DataStoreService is Roblox's built-in database system.
    Think of it like a giant dictionary in the cloud:
      key   = a string (we use the player's UserId)
      value = any Lua table/value (we save their game data)

    IMPORTANT NOTES:
    - DataStores only work in PUBLISHED games (not in Studio by default)
    - In Studio: go to Game Settings > Security > Enable Studio Access to APIs
    - DataStore calls can FAIL (network errors, rate limits) - always use pcall!

    LUA LESSON 26 - PROTECTED CALLS WITH pcall():
    pcall() = "Protected Call"
    It runs a function and catches any errors instead of crashing.

    Usage:
        local success, result = pcall(function()
            -- code that might error
            return someValue
        end)

        if success then
            print("It worked! Result:", result)
        else
            warn("It failed! Error:", result)
        end

    ALWAYS use pcall() with DataStore operations!
    ============================================================
--]]

-- ============================================================
-- SERVICES
-- ============================================================

local DataStoreService  = game:GetService("DataStoreService")
local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))

-- ============================================================
-- SETUP THE DATASTORE
-- ============================================================

-- DataStores are identified by a name string.
-- Changing this name creates a FRESH datastore (all data lost!).
-- Add a version number to the name when you change the data format.
local DATASTORE_NAME = "RobloxTycoonV1"
local DATASTORE_KEY_PREFIX = "Player_"  -- keys look like "Player_12345678"

-- LUA LESSON 27 - pcall WITH SERVICES:
-- If the game is running in Studio without API access enabled,
-- GetDataStore() itself throws an error. We handle this gracefully.

local dataStore
local storeAvailable = false

local success, result = pcall(function()
    dataStore = DataStoreService:GetDataStore(DATASTORE_NAME)
end)

if success then
    storeAvailable = true
    print("[DataManager] DataStore connected:", DATASTORE_NAME)
else
    warn("[DataManager] DataStore unavailable (Studio?). Data won't be saved this session.")
    warn("[DataManager] Error:", result)
end

-- ============================================================
-- DEFAULT DATA STRUCTURE
-- ============================================================

-- LUA LESSON 28 - FUNCTION THAT RETURNS A TABLE:
-- We define a function that RETURNS a new default data table.
-- Why a function instead of just a table?
-- Because if we used one shared table, all new players would
-- share the SAME table object (and editing one would edit all!).
-- A function creates a FRESH, independent table each time.

local function getDefaultData()
    return {
        money          = GameConfig.StartingMoney,
        totalEarned    = GameConfig.StartingMoney,
        ownedItems     = { "garage_office" },
        users          = 50,
        milestoneLevel = 1,
        joinDate       = os.time(),
        playTime       = 0,
        version        = 1,  -- data format version (increment when structure changes)
    }
end

-- ============================================================
-- DATA MIGRATION
-- ============================================================

--[[
    When you update the game and change the data format,
    old saved data might be missing new fields.
    "Migration" fills in missing fields with safe defaults.
    This prevents errors when loading old player saves.
--]]

local function migrateData(data)
    local defaults = getDefaultData()

    -- For each key in the default data, if the player's data
    -- is missing that key, add it from defaults.
    for key, defaultValue in pairs(defaults) do
        if data[key] == nil then
            data[key] = defaultValue
            print("[DataManager] Migrated missing field:", key)
        end
    end

    return data
end

-- ============================================================
-- LOAD PLAYER DATA
-- ============================================================

local function loadData(player)
    -- If DataStore is not available, just return defaults
    if not storeAvailable or GameConfig.Debug.SkipDataLoad then
        print("[DataManager] Using default data for:", player.Name)
        return getDefaultData()
    end

    local key = DATASTORE_KEY_PREFIX .. player.UserId
    -- LUA LESSON 29 - STRING CONCATENATION:
    -- ".." joins two strings together.
    -- DATASTORE_KEY_PREFIX .. player.UserId = "Player_12345678"

    local data
    local attempts = 0
    local maxAttempts = 3

    -- LUA LESSON 30 - RETRY LOOPS:
    -- DataStore calls can fail temporarily (Roblox server hiccup).
    -- We retry up to 3 times before giving up.
    -- "repeat ... until condition" is another type of Lua loop.

    repeat
        attempts = attempts + 1

        local ok, result = pcall(function()
            return dataStore:GetAsync(key)
            -- GetAsync() fetches saved data from Roblox's cloud.
            -- Returns nil if this player has never played before.
        end)

        if ok then
            -- Success! result is either nil (new player) or saved data
            if result then
                data = migrateData(result)
                print(string.format("[DataManager] Loaded data for %s (attempt %d)",
                    player.Name, attempts))
            else
                -- First time player!
                data = getDefaultData()
                print("[DataManager] New player detected:", player.Name)
            end
            break  -- Exit the retry loop

        else
            -- DataStore call failed
            warn(string.format("[DataManager] Load attempt %d failed for %s: %s",
                attempts, player.Name, tostring(result)))

            if attempts < maxAttempts then
                task.wait(2 ^ attempts)  -- Wait 2s, then 4s, then 8s (exponential backoff)
                -- LUA LESSON 31 - EXPONENT OPERATOR:
                -- "^" is the power operator. 2^3 = 8. Math.pow() is not in Lua!
            end
        end

    until data or attempts >= maxAttempts

    -- If all retries failed, use defaults to not break the game
    if not data then
        warn("[DataManager] All load attempts failed for", player.Name, "- using defaults")
        data = getDefaultData()
    end

    return data
end

-- ============================================================
-- SAVE PLAYER DATA
-- ============================================================

local function saveData(player, data)
    if not storeAvailable then
        return false  -- Can't save, but don't crash
    end

    local key = DATASTORE_KEY_PREFIX .. player.UserId

    -- Update play time before saving
    -- (In a real game, track when they joined this session)
    data.playTime = (data.playTime or 0) + GameConfig.AutoSaveInterval

    local attempts = 0
    local maxAttempts = 3
    local saved = false

    repeat
        attempts = attempts + 1

        local ok, err = pcall(function()
            dataStore:SetAsync(key, data)
            -- SetAsync() overwrites the stored value with the new data.
            -- The data table gets serialized (converted to JSON) automatically.
        end)

        if ok then
            saved = true
            print(string.format("[DataManager] Saved data for %s (attempt %d)",
                player.Name, attempts))
        else
            warn(string.format("[DataManager] Save attempt %d failed for %s: %s",
                attempts, player.Name, tostring(err)))

            if attempts < maxAttempts then
                task.wait(2 ^ attempts)
            end
        end

    until saved or attempts >= maxAttempts

    if not saved then
        warn("[DataManager] All save attempts failed for", player.Name)
    end

    return saved
end

-- ============================================================
-- WIPE DATA (for testing / debugging)
-- ============================================================

local function wipeData(player)
    if not storeAvailable then return false end

    local key = DATASTORE_KEY_PREFIX .. player.UserId

    local ok, err = pcall(function()
        dataStore:RemoveAsync(key)
        -- RemoveAsync() deletes the entry entirely.
        -- Next load will treat them as a new player.
    end)

    if ok then
        print("[DataManager] Wiped data for:", player.Name)
    else
        warn("[DataManager] Wipe failed for", player.Name, ":", err)
    end

    return ok
end

-- ============================================================
-- RETURN THE MODULE
-- ============================================================

-- LUA LESSON 32 - MODULE PATTERN SUMMARY:
-- A ModuleScript defines local functions, then returns them
-- in a table so other scripts can use them.
-- This is the "Module pattern" - a clean way to organize code.

return {
    loadData  = loadData,
    saveData  = saveData,
    wipeData  = wipeData,
}
