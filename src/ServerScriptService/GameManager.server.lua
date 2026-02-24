--[[
    ============================================================
    FILE: GameManager.server.lua
    LOCATION: ServerScriptService > GameManager (Script)
    ============================================================

    WHAT IS ServerScriptService?
    This is the most important container for server scripts.
    Code here runs on the SERVER - the powerful computer that
    Roblox hosts your game on. Players cannot see or tamper
    with scripts in here. This is where your game's "brain" lives.

    WHAT DOES ".server.lua" MEAN?
    In Roblox, a Script (not a LocalScript) runs on the server.
    The ".server.lua" extension is a naming convention to remind
    us that this code runs server-side. In Roblox Studio, you
    would create a "Script" object (not a LocalScript).

    WHAT DOES THIS FILE DO?
    This is the main coordinator. It:
    1. Waits for players to join the game
    2. Sets up their tycoon plot
    3. Runs the income loop (gives money every few seconds)
    4. Listens for purchase requests from players
    5. Talks to DataManager to save/load progress

    LUA LESSON 12 - ROBLOX SERVICES:
    Roblox has built-in "Services" - objects with powerful functions.
    You get them with game:GetService("ServiceName").
    Common ones:
      - Players:         Manages player joining/leaving
      - RunService:      Game loop and timing
      - DataStoreService: Saves data permanently
      - ReplicatedStorage: Shared storage
      - TweenService:    Smooth animations
    ============================================================
--]]

-- ============================================================
-- STEP 1: GET THE SERVICES WE NEED
-- ============================================================

-- LUA LESSON 13 - game:GetService():
-- "game" is the root object of every Roblox game.
-- GetService() gives us a handle to a built-in Roblox system.

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

-- ============================================================
-- STEP 2: LOAD OUR MODULE SCRIPTS
-- ============================================================

-- LUA LESSON 14 - require():
-- require() loads a ModuleScript and returns whatever that
-- module's "return" statement gives back.
-- We wait for them to exist first using WaitForChild() because
-- scripts can load in any order - we want to be safe.

local GameConfig  = require(ReplicatedStorage:WaitForChild("GameConfig"))
local TycoonData  = require(ReplicatedStorage:WaitForChild("TycoonData"))

-- ============================================================
-- STEP 3: SET UP REMOTE EVENTS
-- ============================================================

--[[
    WHAT ARE REMOTE EVENTS?
    The server and client (player) can't directly call each other's
    functions. Instead they "fire" events across the network.

    RemoteEvent = one-way message (fire and forget)
    RemoteFunction = two-way call (ask and wait for answer)

    We store them in ReplicatedStorage so both sides can find them.

    CLIENT -> SERVER: player clicks a buy button
    SERVER -> CLIENT: server tells player their money updated
--]]

-- Create a folder to organize our remote events
local remoteFolder = Instance.new("Folder")
remoteFolder.Name = "RemoteEvents"
remoteFolder.Parent = ReplicatedStorage

-- LUA LESSON 15 - Instance.new():
-- In Roblox, everything in the game world is an "Instance".
-- Instance.new("ClassName") creates a new object.
-- We set its Parent to put it somewhere in the game hierarchy.

local function createRemote(name, isFunction)
    local className = isFunction and "RemoteFunction" or "RemoteEvent"
    local remote = Instance.new(className)
    remote.Name = name
    remote.Parent = remoteFolder
    return remote
end

-- Events the CLIENT fires to the SERVER:
local PurchaseItemEvent     = createRemote("PurchaseItem")      -- Player wants to buy something
local RequestDataEvent      = createRemote("RequestPlayerData", true)  -- Player asks for their data

-- Events the SERVER fires to the CLIENT:
local MoneyUpdatedEvent     = createRemote("MoneyUpdated")      -- Tell player their new balance
local ItemPurchasedEvent    = createRemote("ItemPurchased")     -- Confirm a purchase succeeded
local ErrorMessageEvent     = createRemote("ErrorMessage")      -- Send an error to show the player
local MilestoneEvent        = createRemote("MilestoneReached")  -- Player hit a new milestone

-- ============================================================
-- STEP 4: PLAYER DATA STORAGE (IN MEMORY)
-- ============================================================

--[[
    We keep each player's current session data in this table.
    When they leave, we save it to DataStore (permanent storage).
    When they join, we load from DataStore into this table.

    This is a "dictionary" where the key is the player's UserId
    (a unique number every Roblox account has) and the value
    is another table with their game data.
--]]

local playerData = {}

-- Default values for a brand new player who has never played before
local function getDefaultData()
    return {
        money         = GameConfig.StartingMoney,
        totalEarned   = GameConfig.StartingMoney,
        ownedItems    = { "garage_office" },  -- Start with the free garage
        users         = 50,                   -- Start with 50 users on the platform
        milestoneLevel = 1,
        joinDate      = os.time(),            -- Current Unix timestamp
        playTime      = 0,                    -- Total seconds played
    }
end

-- ============================================================
-- STEP 5: INCOME CALCULATION
-- ============================================================

--[[
    This function calculates how much a player earns per income tick.
    It loops through all their owned items and adds up the incomePerTick values.

    LUA LESSON 16 - PAIRS() vs IPAIRS():
    - ipairs() = for arrays (numbered lists) - stops at first nil gap
    - pairs()  = for dictionaries (key-value) - iterates ALL keys

    ownedItems is an array, so we use ipairs().
--]]

local function calculateIncome(data)
    local total = 0

    -- LUA LESSON 17 - TABLES AS SETS:
    -- We convert the ownedItems array into a "set" (a dictionary where
    -- the key is the item id and value is true). This makes checking
    -- "do I own X?" O(1) fast instead of looping every time.

    local ownedSet = {}
    for _, itemId in ipairs(data.ownedItems) do
        ownedSet[itemId] = true
    end

    -- Now loop through all items in the game catalog
    for _, item in ipairs(TycoonData.Items) do
        if ownedSet[item.id] then
            total = total + item.incomePerTick
        end
    end

    -- Apply the global multiplier from config
    return math.floor(total * GameConfig.BaseIncomeMultiplier)
end

-- ============================================================
-- STEP 6: MILESTONE CHECKING
-- ============================================================

local function checkMilestone(player, data)
    local milestones = GameConfig.Milestones

    -- Find the highest milestone the player qualifies for
    local newLevel = 1
    for level, info in pairs(milestones) do
        if data.users >= info.requiredUsers and level > newLevel then
            newLevel = level
        end
    end

    -- Did they reach a NEW milestone since we last checked?
    if newLevel > data.milestoneLevel then
        data.milestoneLevel = newLevel
        local info = milestones[newLevel]

        -- Fire an event to the client so they see a celebration UI
        MilestoneEvent:FireClient(player, {
            level = newLevel,
            name  = info.name,
        })

        print(string.format("[GameManager] %s reached milestone %d: %s",
            player.Name, newLevel, info.name))
    end
end

-- ============================================================
-- STEP 7: PLAYER JOIN HANDLER
-- ============================================================

--[[
    LUA LESSON 18 - EVENTS AND CONNECTIONS:
    Roblox objects have "events" that fire when something happens.
    You "connect" a function to an event with :Connect(function).
    That function is called an "event handler" or "callback".

    Players.PlayerAdded fires every time a player joins.
--]]

local DataManager  -- We'll get this once it's loaded (circular dependency trick)

local function onPlayerJoined(player)
    print("[GameManager] Player joined:", player.Name)

    -- Wait for DataManager to be ready (it loads after us sometimes)
    -- We load DataManager lazily (on first use) to avoid circular requires
    if not DataManager then
        DataManager = require(ServerScriptService:WaitForChild("DataManager"))
    end

    -- Load the player's saved data (or default if new player)
    local data = DataManager.loadData(player)
    playerData[player.UserId] = data

    print(string.format("[GameManager] %s loaded. Money: %d, Items owned: %d",
        player.Name, data.money, #data.ownedItems))

    -- Tell the client what data they have so the UI can display it
    -- We use a short wait to make sure the client LocalScript is ready
    task.wait(1)

    -- LUA LESSON 19 - task.wait() vs wait():
    -- task.wait() is the modern Roblox way to pause a coroutine.
    -- Never use the old wait() function - it's been deprecated.
    -- task.wait(1) pauses THIS function for 1 second, but other
    -- code in the game keeps running normally!

    MoneyUpdatedEvent:FireClient(player, data.money)
    checkMilestone(player, data)
end

-- ============================================================
-- STEP 8: PLAYER LEAVE HANDLER
-- ============================================================

local function onPlayerLeft(player)
    print("[GameManager] Player left:", player.Name)

    local data = playerData[player.UserId]

    if data then
        -- Save to DataStore before cleaning up
        if DataManager then
            DataManager.saveData(player, data)
        end

        -- Remove from our in-memory table to free up memory
        -- LUA LESSON 20 - REMOVING TABLE ENTRIES:
        -- Setting a key to nil removes it from the table.
        playerData[player.UserId] = nil
    end
end

-- Connect the handlers to the events
Players.PlayerAdded:Connect(onPlayerJoined)
Players.PlayerRemoving:Connect(onPlayerLeft)

-- Handle players who joined BEFORE this script finished loading
-- (This can happen during Studio testing)
for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(onPlayerJoined, player)
    -- LUA LESSON 21 - task.spawn():
    -- task.spawn() runs a function in a new "thread" (coroutine).
    -- This means it won't block our setup code if it takes time.
end

-- ============================================================
-- STEP 9: PURCHASE HANDLER
-- ============================================================

--[[
    When a player clicks "Buy" on an item, the client fires
    PurchaseItemEvent to the server. The server validates it
    (can they afford it? do they own the requirement?) and
    then processes the purchase.

    IMPORTANT: ALWAYS validate on the server!
    A hacker could fake a client event. The server is the
    "source of truth" - never trust the client blindly.
--]]

PurchaseItemEvent.OnServerEvent:Connect(function(player, itemId)
    -- LUA LESSON 22 - FUNCTION PARAMETERS:
    -- OnServerEvent automatically passes the "player" object as
    -- the first argument. Additional arguments come from FireServer().

    local data = playerData[player.UserId]
    if not data then
        warn("[GameManager] No data found for", player.Name)
        return  -- "return" exits the function immediately
    end

    -- Find the item in our catalog
    local item = TycoonData.getItemById(itemId)
    if not item then
        ErrorMessageEvent:FireClient(player, "Unknown item: " .. itemId)
        return
    end

    -- Check if player already owns it
    for _, owned in ipairs(data.ownedItems) do
        if owned == itemId then
            ErrorMessageEvent:FireClient(player, "You already own: " .. item.name)
            return
        end
    end

    -- Check if the prerequisite item is owned
    if item.requires then
        local hasRequirement = false
        for _, owned in ipairs(data.ownedItems) do
            if owned == item.requires then
                hasRequirement = true
                break  -- "break" exits the loop early
            end
        end

        if not hasRequirement then
            local reqItem = TycoonData.getItemById(item.requires)
            local reqName = reqItem and reqItem.name or item.requires
            ErrorMessageEvent:FireClient(player, "You need '" .. reqName .. "' first!")
            return
        end
    end

    -- Check if player has enough money
    if data.money < item.cost then
        local shortage = item.cost - data.money
        ErrorMessageEvent:FireClient(player,
            string.format("Need %d more %s!", shortage, GameConfig.CurrencyName))
        return
    end

    -- ALL CHECKS PASSED - Process the purchase!
    data.money = data.money - item.cost
    data.users = data.users + item.usersAdded
    table.insert(data.ownedItems, itemId)

    -- Tell the client the purchase succeeded
    ItemPurchasedEvent:FireClient(player, itemId)
    MoneyUpdatedEvent:FireClient(player, data.money)

    -- Check if this pushed them to a new milestone
    checkMilestone(player, data)

    print(string.format("[GameManager] %s bought '%s' for %d. Balance: %d",
        player.Name, item.name, item.cost, data.money))
end)

-- ============================================================
-- STEP 10: DATA REQUEST HANDLER
-- ============================================================

-- When the client needs all the player data (like on first load)
RequestDataEvent.OnServerInvoke = function(player)
    -- LUA LESSON 23 - REMOTEFUNCTION vs REMOTEEVENT:
    -- RemoteFunction uses OnServerInvoke (not OnServerEvent)
    -- and you can RETURN a value back to the client.
    -- It's like a regular function call, but across the network.

    local data = playerData[player.UserId]
    if not data then
        return nil
    end

    -- Return a copy of the data (table of tables)
    return {
        money         = data.money,
        ownedItems    = data.ownedItems,
        users         = data.users,
        milestoneLevel = data.milestoneLevel,
        incomePerTick = calculateIncome(data),
    }
end

-- ============================================================
-- STEP 11: THE INCOME LOOP
-- ============================================================

--[[
    This is the game's heartbeat. Every IncomeTickRate seconds,
    every player earns money based on what they own.

    LUA LESSON 24 - task.spawn() FOR BACKGROUND LOOPS:
    We run this in task.spawn() so it runs independently.
    Inside, we use an infinite loop with task.wait() to pace it.
--]]

task.spawn(function()
    -- LUA LESSON 25 - WHILE LOOPS:
    -- "while condition do ... end" repeats as long as condition is true.
    -- "while true do" is an INFINITE loop. Pair with task.wait() or
    -- it will freeze the game! The wait gives other code time to run.

    while true do
        task.wait(GameConfig.IncomeTickRate)

        -- Loop through every online player
        for _, player in ipairs(Players:GetPlayers()) do
            local data = playerData[player.UserId]

            if data then
                local income = calculateIncome(data)

                -- Debug mode: print income details
                if GameConfig.Debug.PrintIncome then
                    print(string.format("[Income] %s earns %d per tick", player.Name, income))
                end

                -- Free money cheat (for testing only!)
                if GameConfig.Debug.FreeMoney then
                    income = income + 999999
                end

                data.money = data.money + income
                data.totalEarned = data.totalEarned + income

                -- Tell the player's UI about the new balance
                MoneyUpdatedEvent:FireClient(player, data.money)
            end
        end
    end
end)

-- ============================================================
-- STEP 12: AUTO-SAVE LOOP
-- ============================================================

task.spawn(function()
    while true do
        task.wait(GameConfig.AutoSaveInterval)

        if DataManager then
            for _, player in ipairs(Players:GetPlayers()) do
                local data = playerData[player.UserId]
                if data then
                    DataManager.saveData(player, data)
                end
            end
            print("[GameManager] Auto-save complete for", #Players:GetPlayers(), "players")
        end
    end
end)

print("[GameManager] Game Manager loaded successfully!")
print("[GameManager] Roblox HQ Manager is RUNNING!")
