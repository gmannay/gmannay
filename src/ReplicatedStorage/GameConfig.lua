--[[
    ============================================================
    FILE: GameConfig.lua
    LOCATION: ReplicatedStorage > GameConfig (ModuleScript)
    ============================================================

    WHAT IS THIS FILE?
    This is a ModuleScript. It stores all the settings/numbers
    for our game in one place. If you want to change how fast
    players earn money, you change it HERE, not in 5 different files.

    WHAT IS ReplicatedStorage?
    ReplicatedStorage is a special Roblox container that is
    accessible by BOTH the Server (the computer running the game)
    AND the Client (the player's computer). It's great for
    shared data like config files.

    LUA LESSON 1 - COMMENTS:
    - A double dash "--" starts a single-line comment (ignored by the game)
    - "--[[" and "]]" wrap a multi-line comment block like this one

    LUA LESSON 2 - MODULES:
    A ModuleScript must return something at the end.
    We return a "table" (a collection of key-value pairs, like a dictionary).
    Other scripts can then "require()" this module to use its values.
    ============================================================
--]]

-- LUA LESSON 3 - TABLES:
-- A table is like a container that holds multiple values.
-- You create one with curly braces: {}
-- Each entry is written as: key = value,
-- You can nest tables inside tables!

local GameConfig = {

    -- --------------------------------------------------------
    -- GENERAL GAME SETTINGS
    -- --------------------------------------------------------

    -- The name shown in the game UI
    GameName = "Roblox HQ Manager",

    -- How many seconds between each time the game auto-saves a player's data
    AutoSaveInterval = 60,  -- 60 seconds = 1 minute

    -- The starting amount of money every new player gets
    StartingMoney = 500,

    -- The currency name displayed in the UI
    CurrencyName = "Robux",

    -- --------------------------------------------------------
    -- INCOME SETTINGS
    -- --------------------------------------------------------

    -- How often (in seconds) the server gives players their income
    -- Lower = more frequent payments but more server work
    IncomeTickRate = 5,  -- Every 5 seconds

    -- The base income multiplier. Increase this to make the game easier.
    -- Example: 1.0 = normal speed, 2.0 = double income speed
    BaseIncomeMultiplier = 1.0,

    -- --------------------------------------------------------
    -- PLOT SETTINGS
    -- --------------------------------------------------------

    -- How many tycoon plots exist in the game world
    -- Each plot = one player's HQ building area
    MaxPlots = 6,

    -- The size (in studs) of each plot. Studs are Roblox's unit of distance.
    PlotSize = Vector3.new(100, 1, 100),

    -- --------------------------------------------------------
    -- UI SETTINGS (colors for the screen interface)
    -- --------------------------------------------------------

    -- LUA LESSON 4 - Color3.fromRGB():
    -- Roblox uses Color3 objects for colors.
    -- Color3.fromRGB(red, green, blue) takes values from 0-255.
    -- Just like HTML colors!

    UIColors = {
        Background      = Color3.fromRGB(15, 15, 30),     -- Dark navy
        Panel           = Color3.fromRGB(30, 30, 60),     -- Dark purple-blue
        Accent          = Color3.fromRGB(255, 68, 68),    -- Roblox red
        Text            = Color3.fromRGB(255, 255, 255),  -- White
        TextDark        = Color3.fromRGB(180, 180, 200),  -- Light grey
        ButtonBuy       = Color3.fromRGB(46, 213, 115),   -- Green (can afford)
        ButtonLocked    = Color3.fromRGB(100, 100, 120),  -- Grey (can't afford)
        MoneyGold       = Color3.fromRGB(255, 200, 50),   -- Gold
        ProgressBar     = Color3.fromRGB(255, 68, 68),    -- Red progress bar
    },

    -- --------------------------------------------------------
    -- MILESTONE NAMES
    -- These are the company "stages" the player progresses through.
    -- Think of it like a level system with story flavor!
    -- --------------------------------------------------------

    Milestones = {
        [1]  = { name = "Garage Startup",        requiredUsers = 0           },
        [2]  = { name = "Small Studio",          requiredUsers = 100         },
        [3]  = { name = "Growing Platform",      requiredUsers = 1000        },
        [4]  = { name = "Popular Game Site",     requiredUsers = 10000       },
        [5]  = { name = "Major Gaming Platform", requiredUsers = 100000      },
        [6]  = { name = "Global Phenomenon",     requiredUsers = 1000000     },
        [7]  = { name = "Metaverse Giant",       requiredUsers = 10000000    },
        [8]  = { name = "Roblox Corporation",    requiredUsers = 100000000   },
    },

    -- --------------------------------------------------------
    -- DEVELOPER SETTINGS (turn these on/off while building)
    -- --------------------------------------------------------

    -- LUA LESSON 5 - BOOLEANS:
    -- A boolean is either "true" or "false". Nothing else.
    -- Used for on/off switches.

    Debug = {
        PrintIncome    = false,   -- Set true to print income calculations to console
        FreeMoney      = false,   -- Set true to give players unlimited money (testing)
        SkipDataLoad   = false,   -- Set true to ignore saved data (fresh start each time)
    },
}

-- LUA LESSON 6 - RETURNING FROM A MODULE:
-- Every ModuleScript MUST end with "return <something>"
-- Other scripts use require() to get this returned value.
-- Example in another script:
--   local Config = require(game.ReplicatedStorage.GameConfig)
--   print(Config.StartingMoney)  --> prints 500

return GameConfig
