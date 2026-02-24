--[[
    ============================================================
    FILE: TycoonManager.server.lua
    LOCATION: ServerScriptService > TycoonManager (Script)
    ============================================================

    WHAT DOES THIS FILE DO?
    This script manages the PHYSICAL WORLD side of the tycoon.
    When a player buys a building/upgrade, this script:
    1. Finds the 3D model template in the game world
    2. Clones (copies) it and places it on the player's plot
    3. Assigns each player their own plot when they join

    KEY ROBLOX CONCEPTS TAUGHT HERE:
    - Workspace (the 3D world)
    - Parts and Models
    - CFrame (position + rotation)
    - Cloning objects
    - TweenService (smooth animations)
    - CollectionService (tagging objects)

    LUA LESSON 33 - VECTOR3:
    Vector3 represents a point or direction in 3D space.
    Vector3.new(x, y, z) creates one.
    x = left/right, y = up/down, z = forward/backward

    LUA LESSON 34 - CFRAME:
    CFrame = Coordinate Frame. It describes BOTH:
    - The POSITION of an object (where it is in the world)
    - The ROTATION of an object (which way it faces)
    CFrame.new(x, y, z) = positioned at that point, no rotation
    ============================================================
--]]

-- ============================================================
-- SERVICES
-- ============================================================

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local TweenService      = game:GetService("TweenService")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local TycoonData = require(ReplicatedStorage:WaitForChild("TycoonData"))

-- ============================================================
-- CONSTANTS
-- ============================================================

local PLOT_TAG      = "TycoonPlot"    -- Tag applied to all plot baseplates
local BUILDING_TAG  = "TycoonBuilding" -- Tag applied to spawned buildings
local TEMPLATES_FOLDER_NAME = "BuildingTemplates"  -- Folder in Workspace

-- How far apart plots are placed (x-axis spacing in studs)
local PLOT_SPACING = 120

-- ============================================================
-- FIND THE TEMPLATES FOLDER
-- ============================================================

--[[
    In Roblox Studio, you create a Folder in Workspace called
    "BuildingTemplates". Inside it, you place all your building
    models (named to match the "modelName" in TycoonData.lua).
    These templates are hidden from players (not Visible / Archivable).
    We CLONE them when a player buys something.

    LUA LESSON 35 - :WaitForChild() vs :FindFirstChild():
    :FindFirstChild("name") = looks RIGHT NOW, returns nil if not found
    :WaitForChild("name")   = WAITS until it exists (with optional timeout)
    Use WaitForChild() when scripts might load before the world.
--]]

local workspace = game:GetService("Workspace")

local templatesFolder = workspace:FindFirstChild(TEMPLATES_FOLDER_NAME)
if not templatesFolder then
    -- Create a placeholder folder so the game doesn't crash
    -- In Studio, you'd create this manually and add models
    templatesFolder = Instance.new("Folder")
    templatesFolder.Name = TEMPLATES_FOLDER_NAME
    templatesFolder.Parent = workspace
    warn("[TycoonManager] No BuildingTemplates folder found in Workspace!")
    warn("[TycoonManager] Create a Folder named 'BuildingTemplates' in Workspace")
    warn("[TycoonManager] and add building Models inside it with matching names.")
end

-- ============================================================
-- PLOT MANAGEMENT
-- ============================================================

--[[
    WHAT IS A PLOT?
    A plot is a rectangular area of the game world that belongs
    to one player. Think of it as their piece of land.
    Visually, it's a large flat Part (the baseplate for their HQ).

    We create plots programmatically and tag them with CollectionService.
    CollectionService lets us find all objects with a specific tag.
--]]

-- Track which plot belongs to which player (UserId -> plot object)
local playerPlots = {}
-- Track which plots are currently taken (plotIndex -> UserId)
local plotOwners  = {}

-- Create the physical plot baseplates in the world
local function createPlot(index)
    -- Calculate position: spread plots out in a row
    local xPos = (index - 1) * PLOT_SPACING
    local position = Vector3.new(xPos, 0, 0)

    -- Create the baseplate Part
    local plot = Instance.new("Part")
    plot.Name = "TycoonPlot_" .. index
    plot.Size = GameConfig.PlotSize
    plot.Position = position
    plot.Anchored = true       -- Anchored = doesn't fall with gravity
    plot.Material = Enum.Material.SmoothPlastic
    plot.Color = Color3.fromRGB(100, 100, 120)  -- Default grey color
    plot.Parent = workspace

    -- LUA LESSON 36 - ENUMS:
    -- Roblox uses Enums (Enumerations) for named options.
    -- Instead of typing a magic number for material type,
    -- you use Enum.Material.SmoothPlastic - readable and safe!
    -- Common Enums: Enum.Material, Enum.NormalId, Enum.KeyCode

    -- Add a label above the plot showing "AVAILABLE"
    local gui = Instance.new("BillboardGui")
    gui.Name = "PlotLabel"
    gui.Size = UDim2.new(0, 200, 0, 50)
    gui.StudsOffset = Vector3.new(0, 5, 0)  -- Float 5 studs above the part
    gui.AlwaysOnTop = true
    gui.Parent = plot

    -- LUA LESSON 37 - UDim2:
    -- UDim2 is used for UI sizing. It has two components per axis:
    -- UDim2.new(scaleX, offsetX, scaleY, offsetY)
    -- Scale = relative to parent (0.5 = 50% of parent size)
    -- Offset = absolute pixels
    -- UDim2.new(0, 200, 0, 50) = 200px wide, 50px tall, no scaling

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)      -- Fill the BillboardGui
    label.BackgroundTransparency = 1         -- Invisible background
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Text = "AVAILABLE"
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Parent = gui

    -- Tag the plot so CollectionService can find it
    CollectionService:AddTag(plot, PLOT_TAG)

    -- Store plot index for reference
    plot:SetAttribute("PlotIndex", index)
    -- LUA LESSON 38 - ATTRIBUTES:
    -- Attributes let you store custom data on any Roblox Instance.
    -- SetAttribute("key", value) stores a value.
    -- GetAttribute("key") retrieves it later.
    -- Useful for storing metadata without creating extra Parts.

    return plot
end

-- Initialize all plots at game start
local plots = {}
for i = 1, GameConfig.MaxPlots do
    plots[i] = createPlot(i)
end

print("[TycoonManager] Created", #plots, "tycoon plots")

-- ============================================================
-- ASSIGN A PLOT TO A PLAYER
-- ============================================================

local function assignPlot(player)
    -- Find the first available (unclaimed) plot
    for i, plot in ipairs(plots) do
        if not plotOwners[i] then
            -- Claim this plot
            plotOwners[i] = player.UserId
            playerPlots[player.UserId] = plot

            -- Color the plot with the player's team color (or a nice blue)
            plot.Color = Color3.fromRGB(30, 100, 200)

            -- Update the label
            local label = plot:FindFirstChild("PlotLabel") and
                          plot.PlotLabel:FindFirstChild("TextLabel")
            if label then
                label.Text = player.Name .. "'s HQ"
                label.TextColor3 = GameConfig.UIColors.MoneyGold
            end

            -- Store owner info as an attribute
            plot:SetAttribute("OwnerName", player.Name)
            plot:SetAttribute("OwnerUserId", player.UserId)

            print("[TycoonManager] Assigned plot", i, "to", player.Name)
            return plot
        end
    end

    warn("[TycoonManager] No plots available for", player.Name)
    return nil
end

local function releasePlot(player)
    local plot = playerPlots[player.UserId]
    if not plot then return end

    -- Find the plot index
    for i, p in ipairs(plots) do
        if p == plot then
            plotOwners[i] = nil
            break
        end
    end

    -- Remove all buildings on the plot
    -- LUA LESSON 39 - FINDING CHILDREN BY TAG:
    -- CollectionService:GetTagged("tag") returns ALL instances with that tag.

    for _, building in ipairs(CollectionService:GetTagged(BUILDING_TAG)) do
        -- Check if this building belongs to this player's plot
        if building:GetAttribute("OwnerUserId") == player.UserId then
            building:Destroy()
            -- Destroy() removes the Instance from the game completely.
        end
    end

    -- Reset the plot visually
    plot.Color = Color3.fromRGB(100, 100, 120)
    plot:SetAttribute("OwnerName", nil)
    plot:SetAttribute("OwnerUserId", nil)

    local label = plot:FindFirstChild("PlotLabel") and
                  plot.PlotLabel:FindFirstChild("TextLabel")
    if label then
        label.Text = "AVAILABLE"
        label.TextColor3 = Color3.fromRGB(255, 255, 255)
    end

    playerPlots[player.UserId] = nil
    print("[TycoonManager] Released plot from", player.Name)
end

-- ============================================================
-- SPAWN A BUILDING ON A PLAYER'S PLOT
-- ============================================================

--[[
    When a player buys an item, this function:
    1. Finds the model template by name
    2. Clones it
    3. Positions it on the player's plot
    4. Plays a "pop in" animation using TweenService
--]]

local function spawnBuilding(player, itemData)
    local plot = playerPlots[player.UserId]
    if not plot then
        warn("[TycoonManager] No plot for player:", player.Name)
        return
    end

    -- Find the template model
    local template = templatesFolder:FindFirstChild(itemData.modelName)

    if not template then
        -- No model found - create a simple placeholder block so the
        -- game still WORKS even without fancy 3D models
        warn("[TycoonManager] No model named '" .. itemData.modelName ..
             "' in BuildingTemplates. Using placeholder.")

        local placeholder = Instance.new("Part")
        placeholder.Name = itemData.modelName
        placeholder.Size = Vector3.new(8, 8, 8)
        placeholder.Material = Enum.Material.Neon
        placeholder.Color = Color3.fromRGB(
            math.random(100, 255),
            math.random(100, 255),
            math.random(100, 255)
        )
        -- math.random(min, max) returns a random integer in the range

        -- Calculate position: place buildings in a grid on the plot
        local buildingCount = 0
        for _, b in ipairs(CollectionService:GetTagged(BUILDING_TAG)) do
            if b:GetAttribute("OwnerUserId") == player.UserId then
                buildingCount = buildingCount + 1
            end
        end

        local row = math.floor(buildingCount / 5)
        local col = buildingCount % 5
        -- "%" is the modulo operator - gives the remainder after division
        -- 7 % 5 = 2 (7 = 5*1 + 2)

        local plotPos = plot.Position
        local offset = Vector3.new(col * 12 - 24, 4, row * 12 - 24)
        placeholder.Position = plotPos + offset
        placeholder.Anchored = true
        placeholder.Parent = workspace

        -- Add a label above the placeholder
        local gui = Instance.new("BillboardGui")
        gui.Size = UDim2.new(0, 150, 0, 40)
        gui.StudsOffset = Vector3.new(0, 6, 0)
        gui.Parent = placeholder

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        lbl.BackgroundTransparency = 0.5
        lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
        lbl.Text = itemData.name
        lbl.Font = Enum.Font.Gotham
        lbl.TextScaled = true
        lbl.Parent = gui

        -- Tag and mark ownership
        CollectionService:AddTag(placeholder, BUILDING_TAG)
        placeholder:SetAttribute("OwnerUserId", player.UserId)
        placeholder:SetAttribute("ItemId", itemData.id)

        -- Play a "pop in" animation using TweenService
        -- LUA LESSON 40 - TWEENSERVICE:
        -- TweenService smoothly animates a property from one value to another.
        -- TweenInfo.new(duration, easingStyle, easingDirection, repeatCount, reverses, delay)
        placeholder.Size = Vector3.new(0.1, 0.1, 0.1)  -- Start tiny
        local tween = TweenService:Create(
            placeholder,
            TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
            { Size = Vector3.new(8, 8, 8) }  -- Animate to full size
        )
        tween:Play()

        return
    end

    -- Clone the real model template
    local building = template:Clone()
    -- LUA LESSON 41 - CLONE():
    -- :Clone() creates an exact copy of an Instance, including all children.
    -- Useful for templates! The clone starts with no Parent.

    -- Calculate where to place it on the plot
    local buildingCount = 0
    for _, b in ipairs(CollectionService:GetTagged(BUILDING_TAG)) do
        if b:GetAttribute("OwnerUserId") == player.UserId then
            buildingCount = buildingCount + 1
        end
    end

    local row = math.floor(buildingCount / 5)
    local col = buildingCount % 5
    local plotPos = plot.Position
    local offset = Vector3.new(col * 14 - 28, 0, row * 14 - 28)

    -- Use PrimaryPart CFrame if model has one, otherwise use first part
    if building:IsA("Model") and building.PrimaryPart then
        building:SetPrimaryPartCFrame(CFrame.new(plotPos + offset))
    elseif building:IsA("Part") then
        building.Position = plotPos + offset
        building.Anchored = true
    end

    -- Parent to workspace (this makes it visible)
    building.Parent = workspace

    -- Tag and mark ownership
    CollectionService:AddTag(building, BUILDING_TAG)
    building:SetAttribute("OwnerUserId", player.UserId)
    building:SetAttribute("ItemId", itemData.id)

    print(string.format("[TycoonManager] Spawned '%s' on %s's plot",
        itemData.name, player.Name))
end

-- ============================================================
-- LISTEN FOR PURCHASE EVENTS
-- ============================================================

-- The GameManager fires ItemPurchased to clients. We also need
-- the server to know about purchases to spawn buildings.
-- We listen to the same PurchaseItem event here.

local remoteFolder = ReplicatedStorage:WaitForChild("RemoteEvents")
local ItemPurchasedEvent = remoteFolder:WaitForChild("ItemPurchased")

ItemPurchasedEvent.OnClientEvent = nil  -- This is server-side, ignore client events

-- Actually we connect to the SERVER event differently.
-- GameManager handles the purchase validation.
-- We need GameManager to tell TycoonManager when a purchase succeeds.
-- Solution: Use a BindableEvent (server-to-server communication)

-- LUA LESSON 42 - BINDABLE EVENTS:
-- BindableEvent = server-to-server OR client-to-client events
-- (not across the client/server boundary like RemoteEvents)
-- We use them for communication between server scripts.

local buildingSpawnEvent = Instance.new("BindableEvent")
buildingSpawnEvent.Name = "SpawnBuilding"
buildingSpawnEvent.Parent = ServerScriptService

-- Listen for the signal from GameManager to spawn a building
buildingSpawnEvent.Event:Connect(function(player, itemId)
    local item = TycoonData.getItemById(itemId)
    if item then
        spawnBuilding(player, item)
    end
end)

-- ============================================================
-- PLAYER JOIN / LEAVE
-- ============================================================

Players.PlayerAdded:Connect(function(player)
    task.wait(0.5)  -- Brief wait for everything to initialize
    assignPlot(player)
end)

Players.PlayerRemoving:Connect(function(player)
    releasePlot(player)
end)

-- Handle players already in game
for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(function()
        task.wait(0.5)
        assignPlot(player)
    end)
end

-- Expose the BindableEvent reference so GameManager can use it
-- by finding it in ServerScriptService
_G.SpawnBuildingEvent = buildingSpawnEvent
-- LUA LESSON 43 - _G (GLOBAL TABLE):
-- _G is a special table that is truly global across all scripts.
-- Use it sparingly - only for things that genuinely need to be
-- accessed everywhere. Prefer ModuleScripts for sharing code.

print("[TycoonManager] Tycoon Manager loaded!")
