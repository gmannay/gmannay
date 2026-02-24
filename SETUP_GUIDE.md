# Roblox HQ Manager - Tycoon Game
## Complete Setup Guide for Roblox Studio

Welcome! This guide walks you through setting up your tycoon game step by step.
You do NOT need prior Roblox experience - everything is explained.

---

## WHAT YOU NEED

1. **A Roblox account** (free) - https://www.roblox.com
2. **Roblox Studio** (free download) - https://www.roblox.com/create
3. **The script files** from this repository (the `src/` folder)

---

## STEP 1 - INSTALL ROBLOX STUDIO

1. Go to https://www.roblox.com/create
2. Click "Start Creating" and download Roblox Studio
3. Sign in with your Roblox account
4. Create a **New Baseplate** project

---

## STEP 2 - UNDERSTAND THE ROBLOX HIERARCHY

In Roblox Studio, you'll see an "Explorer" panel (usually on the right).
The game is organized like a folder tree:

```
game
├── Workspace              ← The 3D world. Parts/Models go here.
├── ServerScriptService   ← Server Scripts (secure, runs on Roblox servers)
├── ReplicatedStorage     ← Shared data (both server & client can access)
├── StarterPlayerScripts  ← LocalScripts (run on each player's computer)
├── StarterGui            ← GUI templates (copied into PlayerGui on join)
└── Players               ← Created automatically when players join
```

**Server vs Client - The Golden Rule:**
- NEVER trust the client (player's computer) for game logic
- ALWAYS validate purchases, money, etc. on the SERVER
- Our GameManager.server.lua handles all validation on the server

---

## STEP 3 - ADD THE SCRIPTS

For each script file below, follow these steps:

### A. ReplicatedStorage Scripts (ModuleScripts)

1. In Explorer, right-click **ReplicatedStorage**
2. Click **Insert Object** → choose **ModuleScript**
3. Rename it (click the name field) to match the filename
4. Double-click it to open the script editor
5. **Delete all default code** (select all, delete)
6. **Paste** the contents from the `.lua` file in this repo

**Files to add to ReplicatedStorage:**
| File in repo | Name in Studio | Type |
|---|---|---|
| `src/ReplicatedStorage/GameConfig.lua` | `GameConfig` | ModuleScript |
| `src/ReplicatedStorage/TycoonData.lua` | `TycoonData` | ModuleScript |

### B. ServerScriptService Scripts

1. Right-click **ServerScriptService**
2. For `GameManager.server.lua` and `TycoonManager.server.lua`: Insert **Script**
3. For `DataManager.lua`: Insert **ModuleScript**

**Files to add to ServerScriptService:**
| File in repo | Name in Studio | Type |
|---|---|---|
| `src/ServerScriptService/GameManager.server.lua` | `GameManager` | Script |
| `src/ServerScriptService/DataManager.lua` | `DataManager` | ModuleScript |
| `src/ServerScriptService/TycoonManager.server.lua` | `TycoonManager` | Script |

### C. StarterPlayerScripts Script

1. Right-click **StarterPlayerScripts**
2. Insert **LocalScript**
3. Rename to `TycoonClient`
4. Paste contents from `src/StarterPlayerScripts/TycoonClient.client.lua`

---

## STEP 4 - ENABLE DATASTORES IN STUDIO

By default, DataStore (saving player progress) is disabled in Studio testing.

1. Click **File** → **Game Settings**
2. Go to the **Security** tab
3. Turn ON **"Enable Studio Access to Game API Services"**
4. Click **Save**

Without this, data saves won't work during testing (but will work in the published game).

---

## STEP 5 - CREATE BUILDING TEMPLATES (Optional but Fun!)

The game works without 3D models (it uses colored blocks as placeholders).
To add real building models:

1. In Workspace, create a **Folder** named `BuildingTemplates`
2. Inside it, create **Models** named after the `modelName` values in `TycoonData.lua`:
   - `GarageOffice`
   - `ServerRack`
   - `SmallOffice`
   - `DataCenter`
   - `HQBuilding`
   - `GlobalServers`
   - `DeveloperDesk`
   - `ArtStudio`
   - (and so on - see TycoonData.lua for the full list)

**Tip:** You can find free building models in the Roblox Toolbox (View → Toolbox).
Just make sure to rename them to match the `modelName` in TycoonData.lua.

**What happens without models?**
The game still works! `TycoonManager.server.lua` creates colorful placeholder
blocks and labels for any model it can't find. Great for testing!

---

## STEP 6 - TEST THE GAME

1. Press **Play** (the green triangle) in Roblox Studio
2. You should see:
   - A colored plot area appear in the world
   - A HUD appear at the top of the screen
   - A "BUILD & HIRE" button in the bottom right
3. Click "BUILD & HIRE" to open the shop
4. Your starting money is **500 Robux** (from `GameConfig.lua`)
5. The first item "Garage Office" is free - it should already be owned

**Check the Output window (View → Output) for log messages:**
- `[GameManager] Game Manager loaded successfully!` ✓
- `[TycoonManager] Created 6 tycoon plots` ✓
- `[DataManager] DataStore connected` ✓ (or a warning if API not enabled)
- `[TycoonClient] Client UI loaded for: [your name]` ✓

---

## STEP 7 - PUBLISH THE GAME

1. **File** → **Publish to Roblox**
2. Give your game a name: "Roblox HQ Manager"
3. Set it to **Public** if you want others to play
4. After publishing, DataStores work automatically
5. Players' progress will be saved permanently!

---

## HOW THE MONEY SYSTEM WORKS

```
Every 5 seconds (IncomeTickRate in GameConfig.lua):
    For each player:
        Loop through owned items
        Add up all incomePerTick values
        Add total to their money balance
        Send MoneyUpdated event to their client
```

Example: You own Garage Office (+10) and First Developer (+40)
= 50 Robux every 5 seconds = 10 Robux per second = 600 per minute

---

## HOW TO CUSTOMIZE THE GAME

### Change Starting Money
Open `GameConfig.lua` → change `StartingMoney = 500`

### Add a New Building
Open `TycoonData.lua` → add a new entry to the list:
```lua
{
    id            = "my_building",       -- unique id (no spaces)
    name          = "My Cool Building",  -- shown in shop
    description   = "Does cool things!", -- shown in shop
    cost          = 10000,               -- how much it costs
    incomePerTick = 500,                 -- money earned per tick
    usersAdded    = 25000,               -- users milestone progress
    category      = "Infrastructure",    -- tab in the shop
    requires      = "datacenter",        -- must own this first (or nil)
    modelName     = "MyCoolBuilding",    -- name of model in BuildingTemplates
},
```

### Make Income Faster
Open `GameConfig.lua` → change `IncomeTickRate = 5` to a smaller number
(e.g., `2` = pay every 2 seconds instead of 5)

### Add More Milestone Stages
Open `GameConfig.lua` → add more entries to the `Milestones` table

---

## ROBLOX LUA CHEAT SHEET

The scripts are filled with educational comments. Here's a quick reference:

| Concept | Example |
|---|---|
| Variable | `local x = 10` |
| String | `local name = "Roblox"` |
| Boolean | `local isOn = true` |
| Table (array) | `local list = {1, 2, 3}` |
| Table (dict) | `local obj = {name = "Bob", age = 25}` |
| Function | `local function greet(name) return "Hi " .. name end` |
| If statement | `if x > 5 then print("big") end` |
| For loop | `for i = 1, 10 do print(i) end` |
| For array | `for i, v in ipairs(list) do print(v) end` |
| For dict | `for k, v in pairs(obj) do print(k, v) end` |
| While loop | `while true do task.wait(1) end` |
| Module | `return { myFunc = myFunc }` |
| Require | `local M = require(path.to.Module)` |
| String format | `string.format("Hello %s, you have %d gold", name, amount)` |
| Math | `math.floor()`, `math.ceil()`, `math.random()`, `math.max()` |

---

## TROUBLESHOOTING

**"Infinite yield" warning:**
A script is waiting for an object that doesn't exist. Check that:
- All scripts are in the correct locations
- All modules are named correctly (GameConfig, TycoonData, DataManager)

**Money doesn't save:**
- Enable Studio API Access (Step 4 above)
- Or publish the game first (DataStores are always on in published games)

**Shop doesn't open:**
- Check the Output window for errors (red text)
- Make sure TycoonClient is a LocalScript in StarterPlayerScripts

**No plots appearing:**
- Check TycoonManager is a Script (not LocalScript) in ServerScriptService

---

## WHAT YOU LEARNED

By reading through the scripts, you've been introduced to:

1. **Lua syntax** - variables, tables, functions, loops, conditionals
2. **Roblox architecture** - Server vs Client, Services, Instances
3. **ModuleScripts** - organizing code into reusable modules
4. **RemoteEvents** - client-server communication
5. **DataStores** - permanent data storage
6. **TweenService** - smooth animations
7. **CollectionService** - tagging and finding objects
8. **UI creation** - building GUIs entirely in code
9. **Game loops** - income ticks, auto-save, notification queues
10. **Security** - validating ALL purchases server-side

Good luck building your Roblox HQ! Keep expanding and customizing - the best
way to learn is to try changing things and see what happens!
