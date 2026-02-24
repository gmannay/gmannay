--[[
    ============================================================
    FILE: TycoonData.lua
    LOCATION: ReplicatedStorage > TycoonData (ModuleScript)
    ============================================================

    WHAT IS THIS FILE?
    This file defines every building and upgrade you can buy
    in the game. It's like the "catalog" of your tycoon.

    Each item has:
      - id:           A unique name used to track if you own it
      - name:         The display name shown to the player
      - description:  A short sentence explaining what it does
      - cost:         How much it costs to buy
      - incomePerTick: How much money it gives you every IncomeTickRate seconds
      - usersAdded:   How many "platform users" it represents (for milestones)
      - category:     Groups items together (Infrastructure, People, Marketing...)
      - requires:     (optional) Another item's id that must be bought first
      - modelName:    The name of the 3D model in Workspace to show when bought

    LUA LESSON 7 - ARRAYS vs DICTIONARIES:
    Tables in Lua can work in two ways:

    ARRAY (numbered list):
        local fruits = { "apple", "banana", "cherry" }
        fruits[1] = "apple"   -- Lua arrays start at INDEX 1, not 0!

    DICTIONARY (key-value pairs):
        local player = { name = "David", age = 25 }
        player.name = "David"   -- access with dot notation
        player["age"] = 25      -- OR with bracket notation

    Our TycoonData is an array of dictionaries (a list of item-objects).
    ============================================================
--]]

-- LUA LESSON 8 - LOCAL VARIABLES:
-- "local" means this variable only exists in this file (this "scope").
-- Always use "local" unless you specifically need a global variable.
-- Global variables are dangerous - they can be accidentally overwritten
-- by any other script in the game!

local TycoonData = {

    -- ============================================================
    -- CATEGORY 1: INFRASTRUCTURE
    -- The physical buildings and servers that power Roblox
    -- ============================================================

    {
        id              = "garage_office",
        name            = "Garage Office",
        description     = "Every great company starts somewhere. Set up your first office in a garage!",
        cost            = 0,          -- Free! This is your starting building
        incomePerTick   = 10,         -- Earns 10 Robux every income tick
        usersAdded      = 50,
        category        = "Infrastructure",
        requires        = nil,        -- nil means "no requirement"
        modelName       = "GarageOffice",
    },

    {
        id              = "first_server",
        name            = "First Game Server",
        description     = "Buy a real server so players can actually play your games!",
        cost            = 250,
        incomePerTick   = 25,
        usersAdded      = 200,
        category        = "Infrastructure",
        requires        = "garage_office",
        modelName       = "ServerRack",
    },

    {
        id              = "small_office",
        name            = "Small Office",
        description     = "Upgrade from the garage to a proper office space. Now you have a ping-pong table!",
        cost            = 750,
        incomePerTick   = 50,
        usersAdded      = 500,
        category        = "Infrastructure",
        requires        = "first_server",
        modelName       = "SmallOffice",
    },

    {
        id              = "datacenter",
        name            = "Data Center",
        description     = "A full data center to handle thousands of concurrent players.",
        cost            = 5000,
        incomePerTick   = 200,
        usersAdded      = 5000,
        category        = "Infrastructure",
        requires        = "small_office",
        modelName       = "DataCenter",
    },

    {
        id              = "hq_building",
        name            = "Roblox HQ Building",
        description     = "A real corporate headquarters! The big leagues.",
        cost            = 25000,
        incomePerTick   = 800,
        usersAdded      = 50000,
        category        = "Infrastructure",
        requires        = "datacenter",
        modelName       = "HQBuilding",
    },

    {
        id              = "global_servers",
        name            = "Global Server Network",
        description     = "Server farms across 5 continents for ultra-low ping worldwide.",
        cost            = 150000,
        incomePerTick   = 3000,
        usersAdded      = 500000,
        category        = "Infrastructure",
        requires        = "hq_building",
        modelName       = "GlobalServers",
    },

    -- ============================================================
    -- CATEGORY 2: PEOPLE
    -- The talented team that builds Roblox
    -- ============================================================

    {
        id              = "first_developer",
        name            = "Hire First Developer",
        description     = "Bring on your first engineer to write game engine code.",
        cost            = 500,
        incomePerTick   = 40,
        usersAdded      = 300,
        category        = "People",
        requires        = "garage_office",
        modelName       = "DeveloperDesk",
    },

    {
        id              = "artist_team",
        name            = "Art Team",
        description     = "Hire artists to design avatars, UI, and game assets.",
        cost            = 2000,
        incomePerTick   = 100,
        usersAdded      = 2000,
        category        = "People",
        requires        = "first_developer",
        modelName       = "ArtStudio",
    },

    {
        id              = "community_team",
        name            = "Community Team",
        description     = "A team dedicated to listening to and growing the player community.",
        cost            = 4000,
        incomePerTick   = 180,
        usersAdded      = 8000,
        category        = "People",
        requires        = "artist_team",
        modelName       = "CommunityRoom",
    },

    {
        id              = "engineering_dept",
        name            = "Engineering Department",
        description     = "A full engineering department with 50+ developers.",
        cost            = 20000,
        incomePerTick   = 700,
        usersAdded      = 40000,
        category        = "People",
        requires        = "community_team",
        modelName       = "EngineeringFloor",
    },

    {
        id              = "ceo_office",
        name            = "CEO Office",
        description     = "A corner office for the CEO. The view is incredible.",
        cost            = 80000,
        incomePerTick   = 2500,
        usersAdded      = 200000,
        category        = "People",
        requires        = "engineering_dept",
        modelName       = "CEOOffice",
    },

    -- ============================================================
    -- CATEGORY 3: FEATURES
    -- The actual products and features that make Roblox great
    -- ============================================================

    {
        id              = "avatar_shop",
        name            = "Avatar Shop",
        description     = "Let players customize their avatars! This is huge for revenue.",
        cost            = 1500,
        incomePerTick   = 80,
        usersAdded      = 3000,
        category        = "Features",
        requires        = "first_developer",
        modelName       = "AvatarShop",
    },

    {
        id              = "game_creation_tools",
        name            = "Game Creation Tools",
        description     = "Build tools so players can create and publish their own games!",
        cost            = 8000,
        incomePerTick   = 300,
        usersAdded      = 20000,
        category        = "Features",
        requires        = "avatar_shop",
        modelName       = "CreationLab",
    },

    {
        id              = "devex_program",
        name            = "Developer Exchange (DevEx)",
        description     = "Let developers exchange Robux for real money. Creators flock to Roblox!",
        cost            = 30000,
        incomePerTick   = 1000,
        usersAdded      = 100000,
        category        = "Features",
        requires        = "game_creation_tools",
        modelName       = "DevExCenter",
    },

    {
        id              = "mobile_app",
        name            = "Mobile App",
        description     = "Launch Roblox on iOS and Android. Access explodes!",
        cost            = 50000,
        incomePerTick   = 1800,
        usersAdded      = 300000,
        category        = "Features",
        requires        = "devex_program",
        modelName       = "MobileStudio",
    },

    {
        id              = "voice_chat",
        name            = "Spatial Voice Chat",
        description     = "Add voice chat so players can talk to each other in-game.",
        cost            = 200000,
        incomePerTick   = 5000,
        usersAdded      = 1000000,
        category        = "Features",
        requires        = "mobile_app",
        modelName       = "VoiceStudio",
    },

    -- ============================================================
    -- CATEGORY 4: MARKETING
    -- Spread the word about Roblox!
    -- ============================================================

    {
        id              = "social_media",
        name            = "Social Media Team",
        description     = "Post on Twitter, YouTube, and TikTok to grow your audience.",
        cost            = 3000,
        incomePerTick   = 120,
        usersAdded      = 5000,
        category        = "Marketing",
        requires        = "small_office",
        modelName       = "SocialMediaDesk",
    },

    {
        id              = "youtube_channel",
        name            = "Official YouTube Channel",
        description     = "Launch tutorials and game spotlights. Millions of views!",
        cost            = 10000,
        incomePerTick   = 400,
        usersAdded      = 30000,
        category        = "Marketing",
        requires        = "social_media",
        modelName       = "YouTubeStudio",
    },

    {
        id              = "brand_partnerships",
        name            = "Brand Partnerships",
        description     = "Partner with Nike, Netflix, and Star Wars for exclusive items.",
        cost            = 100000,
        incomePerTick   = 3500,
        usersAdded      = 500000,
        category        = "Marketing",
        requires        = "youtube_channel",
        modelName       = "PartnershipSuite",
    },

    {
        id              = "superbowl_ad",
        name            = "Super Bowl Commercial",
        description     = "A 30-second Super Bowl ad. The whole world knows Roblox now.",
        cost            = 500000,
        incomePerTick   = 10000,
        usersAdded      = 5000000,
        category        = "Marketing",
        requires        = "brand_partnerships",
        modelName       = "AdvertisingBoard",
    },
}

-- LUA LESSON 9 - HELPER FUNCTIONS INSIDE A MODULE:
-- You can add functions to your returned table too.
-- This keeps related logic together.

-- This function searches TycoonData to find an item by its id string.
-- LUA LESSON 10 - FOR LOOPS:
-- "for i, item in ipairs(table)" loops through an array.
-- "i" is the index number (1, 2, 3...)
-- "item" is the value at that index
-- ipairs() is the safe iterator for arrays

local function getItemById(id)
    for i, item in ipairs(TycoonData) do
        if item.id == id then
            return item  -- Stop the loop and return the item we found
        end
    end
    return nil  -- Return nil (nothing) if not found
end

-- This function returns all items in a specific category
local function getItemsByCategory(category)
    -- LUA LESSON 11 - BUILDING A NEW TABLE IN A FUNCTION:
    local result = {}  -- Start with an empty table

    for i, item in ipairs(TycoonData) do
        if item.category == category then
            -- table.insert() adds a value to the end of an array-style table
            table.insert(result, item)
        end
    end

    return result
end

-- Add these helper functions to the module so other scripts can use them
-- We do this by attaching them to a wrapper table
local Module = {
    Items            = TycoonData,
    getItemById      = getItemById,
    getItemsByCategory = getItemsByCategory,
}

return Module
