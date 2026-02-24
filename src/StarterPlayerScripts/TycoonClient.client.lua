--[[
    ============================================================
    FILE: TycoonClient.client.lua
    LOCATION: StarterPlayerScripts > TycoonClient (LocalScript)
    ============================================================

    WHAT IS StarterPlayerScripts?
    When a player joins, everything in StarterPlayerScripts gets
    copied into their PlayerScripts folder. The LocalScript runs
    on the PLAYER'S COMPUTER (the client).

    CLIENT vs SERVER:
    SERVER: Runs on Roblox's computers. Handles game logic, money,
            data storage. All players share the same server.
    CLIENT: Runs on each player's computer. Handles visuals,
            UI, user input. Each player has their own client.

    This LocalScript:
    1. Builds the entire game UI (screens, buttons, panels)
    2. Listens for server events (money updates, purchases, etc.)
    3. Handles button clicks and sends purchase requests to server
    4. Shows animations and notifications

    LUA LESSON 44 - LOCAL PLAYER:
    In a LocalScript, game.Players.LocalPlayer always refers
    to the specific player running this script. On the server,
    you'd need to know which player specifically.
    ============================================================
--]]

-- ============================================================
-- SERVICES (client-side services)
-- ============================================================

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService      = game:GetService("TweenService")
local UserInputService  = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")

-- LUA LESSON 44 - LocalPlayer:
local localPlayer = Players.LocalPlayer

-- Wait for the player's GUI container to exist
-- PlayerGui is where all ScreenGuis live for this player
local playerGui = localPlayer:WaitForChild("PlayerGui")

-- ============================================================
-- LOAD SHARED MODULES
-- ============================================================

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local TycoonData = require(ReplicatedStorage:WaitForChild("TycoonData"))

-- ============================================================
-- CONNECT TO REMOTE EVENTS
-- ============================================================

local remoteFolder = ReplicatedStorage:WaitForChild("RemoteEvents")

local MoneyUpdatedEvent   = remoteFolder:WaitForChild("MoneyUpdated")
local ItemPurchasedEvent  = remoteFolder:WaitForChild("ItemPurchased")
local ErrorMessageEvent   = remoteFolder:WaitForChild("ErrorMessage")
local MilestoneEvent      = remoteFolder:WaitForChild("MilestoneReached")
local PurchaseItemEvent   = remoteFolder:WaitForChild("PurchaseItem")
local RequestDataEvent    = remoteFolder:WaitForChild("RequestPlayerData")

-- ============================================================
-- STATE VARIABLES
-- ============================================================

-- LUA LESSON 45 - STATE:
-- "State" = the current data your program is keeping track of.
-- These variables are the client's "memory" of game info.

local playerMoney     = 0       -- Current money balance
local ownedItems      = {}      -- Set of owned item IDs for fast lookup
local currentPanel    = nil     -- Which category panel is currently open
local notifQueue      = {}      -- Queue of notifications to show

-- ============================================================
-- BUILD THE MAIN HUD (Heads-Up Display)
-- ============================================================

--[[
    We create the UI entirely in Lua code (no Roblox Studio GUI editor).
    This is great for learning - you see exactly how every element is made.
    In a real game, you might use Studio's GUI editor for the layout
    and Lua only for the dynamic parts.

    UI HIERARCHY:
    ScreenGui                    (fills the screen)
    └── TopBar (Frame)           (top strip)
    │   ├── MoneyLabel           (shows current money)
    │   ├── UsersLabel           (shows platform users)
    │   └── MilestoneLabel       (shows current milestone)
    └── ShopButton               (big button to open shop)
    └── ShopPanel (Frame)        (the buy menu)
        ├── CategoryTabs         (Infrastructure / People / Features / Marketing)
        └── ItemList (ScrollingFrame)  (list of buyable items)
    └── NotificationFrame        (popup messages)
--]]

-- Helper: create a Frame with common properties
local function makeFrame(name, size, position, color, parent)
    local frame = Instance.new("Frame")
    frame.Name = name
    frame.Size = size
    frame.Position = position
    frame.BackgroundColor3 = color
    frame.BorderSizePixel = 0  -- No border line
    frame.Parent = parent
    return frame
end

-- Helper: create a TextLabel
local function makeLabel(name, text, size, position, textColor, fontSize, parent)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Text = text
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1  -- Invisible background
    label.TextColor3 = textColor
    label.Font = Enum.Font.GothamBold
    label.TextSize = fontSize
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = parent
    return label
end

-- Helper: create a Button
local function makeButton(name, text, size, position, bgColor, textColor, parent)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Text = text
    btn.Size = size
    btn.Position = position
    btn.BackgroundColor3 = bgColor
    btn.TextColor3 = textColor
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 16
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = true  -- Automatically darken when hovered/clicked
    btn.Parent = parent

    -- Add rounded corners
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)  -- 8px rounded corners
    corner.Parent = btn
    -- LUA LESSON 46 - UDim:
    -- UDim.new(scale, offset) - similar to UDim2 but for ONE axis

    return btn
end

-- ============================================================
-- CREATE THE MAIN SCREENGUI
-- ============================================================

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TycoonHUD"
screenGui.ResetOnSpawn = false  -- Don't destroy on character respawn
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- ============================================================
-- TOP BAR
-- ============================================================

local topBar = makeFrame("TopBar",
    UDim2.new(1, 0, 0, 70),        -- Full width, 70px tall
    UDim2.new(0, 0, 0, 0),         -- Top-left corner
    GameConfig.UIColors.Panel,
    screenGui
)

-- Roblox logo / game title on left
local titleLabel = makeLabel("Title",
    "ROBLOX HQ MANAGER",
    UDim2.new(0, 250, 1, 0),
    UDim2.new(0, 16, 0, 0),
    GameConfig.UIColors.Accent,
    22,
    topBar
)

-- Money display
local moneyIcon = makeLabel("MoneyIcon", "$",
    UDim2.new(0, 30, 1, 0),
    UDim2.new(0.35, 0, 0, 0),
    GameConfig.UIColors.MoneyGold,
    28,
    topBar
)
moneyIcon.TextXAlignment = Enum.TextXAlignment.Center

local moneyLabel = makeLabel("MoneyAmount", "0",
    UDim2.new(0, 200, 0, 35),
    UDim2.new(0.35, 35, 0.1, 0),
    GameConfig.UIColors.MoneyGold,
    26,
    topBar
)

local moneySubLabel = makeLabel("MoneySubLabel", GameConfig.CurrencyName,
    UDim2.new(0, 200, 0, 20),
    UDim2.new(0.35, 35, 0, 44),
    GameConfig.UIColors.TextDark,
    13,
    topBar
)

-- Users count display
local usersLabel = makeLabel("UsersLabel", "Users: 50",
    UDim2.new(0, 200, 1, 0),
    UDim2.new(0.65, 0, 0, 0),
    GameConfig.UIColors.Text,
    18,
    topBar
)

-- Milestone display
local milestoneLabel = makeLabel("MilestoneLabel", "Stage: Garage Startup",
    UDim2.new(0, 300, 0, 25),
    UDim2.new(0.65, 0, 0, 38),
    GameConfig.UIColors.TextDark,
    14,
    topBar
)

-- Income per tick display
local incomeLabel = makeLabel("IncomeLabel", "+0 /tick",
    UDim2.new(0, 200, 0, 25),
    UDim2.new(0.5, 0, 0.5, -10),
    Color3.fromRGB(100, 255, 100),
    18,
    topBar
)
incomeLabel.TextXAlignment = Enum.TextXAlignment.Center

-- ============================================================
-- SHOP BUTTON (bottom right)
-- ============================================================

local shopBtn = makeButton("ShopButton", "BUILD & HIRE",
    UDim2.new(0, 160, 0, 50),
    UDim2.new(1, -175, 1, -65),
    GameConfig.UIColors.Accent,
    Color3.fromRGB(255, 255, 255),
    screenGui
)

-- ============================================================
-- SHOP PANEL
-- ============================================================

local shopPanel = makeFrame("ShopPanel",
    UDim2.new(0, 480, 0.75, 0),
    UDim2.new(1, -495, 0.25, -10),
    GameConfig.UIColors.Background,
    screenGui
)
shopPanel.Visible = false  -- Hidden by default

-- Rounded corners on the shop panel
local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 12)
panelCorner.Parent = shopPanel

-- Shop panel header
local shopHeader = makeFrame("Header",
    UDim2.new(1, 0, 0, 50),
    UDim2.new(0, 0, 0, 0),
    GameConfig.UIColors.Panel,
    shopPanel
)

local shopTitle = makeLabel("Title", "ROBLOX HQ - BUILD MENU",
    UDim2.new(1, -60, 1, 0),
    UDim2.new(0, 16, 0, 0),
    GameConfig.UIColors.Text,
    18,
    shopHeader
)

local closeBtn = makeButton("CloseBtn", "X",
    UDim2.new(0, 40, 0, 40),
    UDim2.new(1, -48, 0, 5),
    Color3.fromRGB(200, 50, 50),
    Color3.fromRGB(255, 255, 255),
    shopHeader
)

-- ============================================================
-- CATEGORY TABS
-- ============================================================

local categories = { "Infrastructure", "People", "Features", "Marketing" }
local tabsFrame = makeFrame("Tabs",
    UDim2.new(1, 0, 0, 40),
    UDim2.new(0, 0, 0, 50),
    GameConfig.UIColors.Panel,
    shopPanel
)

-- LUA LESSON 47 - DYNAMIC UI CREATION:
-- We create tabs programmatically by looping through the categories array.
-- This is much cleaner than creating 4 separate buttons manually.

local categoryTabs = {}
local activeCategory = categories[1]

for i, category in ipairs(categories) do
    local tabWidth = 1 / #categories  -- Each tab takes equal share of width
    -- LUA LESSON 48 - #TABLE (LENGTH OPERATOR):
    -- "#" before a table gives you its length (number of items).
    -- #categories = 4

    local tab = makeButton("Tab_" .. category,
        category,
        UDim2.new(tabWidth, -2, 1, -4),
        UDim2.new((i - 1) * tabWidth, 1, 0, 2),
        GameConfig.UIColors.Background,
        GameConfig.UIColors.TextDark,
        tabsFrame
    )
    tab.TextSize = 13

    categoryTabs[category] = tab
end

-- ============================================================
-- SCROLLING ITEM LIST
-- ============================================================

local itemListFrame = Instance.new("ScrollingFrame")
itemListFrame.Name = "ItemList"
itemListFrame.Size = UDim2.new(1, 0, 1, -90)
itemListFrame.Position = UDim2.new(0, 0, 0, 90)
itemListFrame.BackgroundTransparency = 1
itemListFrame.BorderSizePixel = 0
itemListFrame.ScrollBarThickness = 6
itemListFrame.ScrollBarImageColor3 = GameConfig.UIColors.Accent
itemListFrame.Parent = shopPanel

-- UIListLayout automatically stacks children vertically
local listLayout = Instance.new("UIListLayout")
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Padding = UDim.new(0, 6)
listLayout.Parent = itemListFrame

local listPadding = Instance.new("UIPadding")
listPadding.PaddingAll = UDim.new(0, 8)
listPadding.Parent = itemListFrame

-- ============================================================
-- POPULATE ITEM LIST
-- ============================================================

local itemButtons = {}  -- Store button references by item id

local function formatNumber(n)
    -- LUA LESSON 49 - STRING.FORMAT():
    -- string.format() is like printf() in C/Java.
    -- It formats numbers and strings with placeholders.
    -- "%.2f" = decimal with 2 decimal places
    -- "%d" = integer
    -- "%s" = string

    if n >= 1000000 then
        return string.format("%.1fM", n / 1000000)  -- 1500000 -> "1.5M"
    elseif n >= 1000 then
        return string.format("%.1fK", n / 1000)     -- 5500 -> "5.5K"
    else
        return tostring(n)
        -- tostring() converts any value to a string
    end
end

local function createItemButton(item)
    local canAfford = playerMoney >= item.cost
    local isOwned   = ownedItems[item.id] == true

    -- Outer container
    local container = makeFrame("Item_" .. item.id,
        UDim2.new(1, -16, 0, 80),
        UDim2.new(0, 0, 0, 0),
        isOwned   and Color3.fromRGB(20, 60, 20)    -- Green if owned
        or canAfford and GameConfig.UIColors.Panel  -- Normal if can afford
        or Color3.fromRGB(40, 40, 50),              -- Dim if too expensive
        itemListFrame
    )
    container.LayoutOrder = 1  -- Will be sorted by UIListLayout

    local containerCorner = Instance.new("UICorner")
    containerCorner.CornerRadius = UDim.new(0, 8)
    containerCorner.Parent = container

    -- Item name
    makeLabel("NameLabel", item.name,
        UDim2.new(0.6, 0, 0, 28),
        UDim2.new(0, 12, 0, 8),
        isOwned and Color3.fromRGB(100, 255, 100) or GameConfig.UIColors.Text,
        16,
        container
    )

    -- Description (smaller text)
    makeLabel("DescLabel", item.description,
        UDim2.new(0.7, 0, 0, 22),
        UDim2.new(0, 12, 0, 36),
        GameConfig.UIColors.TextDark,
        12,
        container
    ).TextWrapped = true

    -- Income indicator on the right
    makeLabel("IncomeLabel",
        "+" .. formatNumber(item.incomePerTick) .. "/tick",
        UDim2.new(0, 100, 0, 25),
        UDim2.new(1, -115, 0, 8),
        Color3.fromRGB(100, 255, 100),
        14,
        container
    ).TextXAlignment = Enum.TextXAlignment.Center

    -- User count indicator
    makeLabel("UsersLabel",
        "+" .. formatNumber(item.usersAdded) .. " users",
        UDim2.new(0, 100, 0, 20),
        UDim2.new(1, -115, 0, 33),
        Color3.fromRGB(100, 180, 255),
        12,
        container
    ).TextXAlignment = Enum.TextXAlignment.Center

    -- Buy / Owned button
    if isOwned then
        -- Show a non-clickable "OWNED" label
        local ownedLabel = makeLabel("OwnedLabel", "OWNED",
            UDim2.new(0, 90, 0, 30),
            UDim2.new(1, -105, 1, -38),
            Color3.fromRGB(100, 255, 100),
            16,
            container
        )
        ownedLabel.TextXAlignment = Enum.TextXAlignment.Center
    else
        -- Show buy button with cost
        local costText = item.cost == 0 and "FREE" or formatNumber(item.cost) .. " R$"
        local buyColor = canAfford and GameConfig.UIColors.ButtonBuy
                                    or GameConfig.UIColors.ButtonLocked

        local buyBtn = makeButton("BuyBtn", costText,
            UDim2.new(0, 90, 0, 30),
            UDim2.new(1, -105, 1, -38),
            buyColor,
            Color3.fromRGB(255, 255, 255),
            container
        )
        buyBtn.TextSize = 14

        -- Connect the buy button click
        -- LUA LESSON 50 - CLOSURES:
        -- The function we pass to MouseButton1Click:Connect() is a "closure".
        -- It "closes over" the variable "item" from the outer scope.
        -- So each button remembers ITS OWN item, even after the loop ends!

        buyBtn.MouseButton1Click:Connect(function()
            if playerMoney >= item.cost then
                -- Send purchase request to the server
                PurchaseItemEvent:FireServer(item.id)
                -- :FireServer() sends a RemoteEvent to the server.
                -- It automatically attaches the LocalPlayer as the first arg.
            else
                showNotification("Not enough " .. GameConfig.CurrencyName .. "!", false)
            end
        end)

        itemButtons[item.id] = { container = container, buyBtn = buyBtn }
    end

    return container
end

-- Refresh the item list for a given category
local function refreshItemList(category)
    -- Clear existing items
    for _, child in ipairs(itemListFrame:GetChildren()) do
        if child:IsA("Frame") then
            child:Destroy()
        end
    end
    itemButtons = {}

    -- Get items for this category
    local items = TycoonData.getItemsByCategory(category)

    for _, item in ipairs(items) do
        createItemButton(item)
    end

    -- Update scroll frame canvas size
    itemListFrame.CanvasSize = UDim2.new(0, 0, 0,
        listLayout.AbsoluteContentSize.Y + 20)
    -- CanvasSize = total scrollable area. We set it to fit all items.
    -- AbsoluteContentSize.Y is computed by UIListLayout automatically.
end

-- ============================================================
-- NOTIFICATIONS SYSTEM
-- ============================================================

-- LUA LESSON 51 - QUEUE DATA STRUCTURE:
-- A queue processes items in order: first in, first out (FIFO).
-- We use it for notifications so they don't stack on top of each other.

local notifFrame = makeFrame("NotifFrame",
    UDim2.new(0, 320, 0, 60),
    UDim2.new(0.5, -160, 1, -80),
    Color3.fromRGB(0, 0, 0),
    screenGui
)
notifFrame.BackgroundTransparency = 1
notifFrame.Visible = false

local notifText = makeLabel("NotifText", "",
    UDim2.new(1, 0, 1, 0),
    UDim2.new(0, 0, 0, 0),
    GameConfig.UIColors.Text,
    18,
    notifFrame
)
notifText.TextXAlignment = Enum.TextXAlignment.Center

local notifCorner = Instance.new("UICorner")
notifCorner.CornerRadius = UDim.new(0, 10)
notifCorner.Parent = notifFrame

local isShowingNotif = false

local function showNotification(message, isSuccess)
    table.insert(notifQueue, { message = message, isSuccess = isSuccess })
end

-- Process the notification queue
local function processNotifQueue()
    if isShowingNotif or #notifQueue == 0 then return end

    isShowingNotif = true
    local notif = table.remove(notifQueue, 1)
    -- table.remove(t, 1) removes and returns the FIRST item (queue pop)

    notifFrame.BackgroundColor3 = notif.isSuccess
        and Color3.fromRGB(30, 130, 60)   -- Green for success
        or  Color3.fromRGB(150, 30, 30)   -- Red for error

    notifText.Text = notif.message
    notifFrame.BackgroundTransparency = 0
    notifFrame.Visible = true

    -- Slide up animation
    notifFrame.Position = UDim2.new(0.5, -160, 1, 20)  -- Start below screen
    local slideIn = TweenService:Create(notifFrame,
        TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        { Position = UDim2.new(0.5, -160, 1, -80) }
    )
    slideIn:Play()

    task.wait(2.5)  -- Show for 2.5 seconds

    -- Slide out
    local slideOut = TweenService:Create(notifFrame,
        TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
        { Position = UDim2.new(0.5, -160, 1, 20) }
    )
    slideOut:Play()
    slideOut.Completed:Connect(function()
        notifFrame.Visible = false
        isShowingNotif = false
        processNotifQueue()  -- Process next notification
    end)
end

-- ============================================================
-- MILESTONE CELEBRATION UI
-- ============================================================

local function showMilestoneCelebration(milestoneInfo)
    local celebFrame = makeFrame("Celebration",
        UDim2.new(0, 500, 0, 150),
        UDim2.new(0.5, -250, 0.4, -75),
        Color3.fromRGB(20, 20, 40),
        screenGui
    )

    local celebCorner = Instance.new("UICorner")
    celebCorner.CornerRadius = UDim.new(0, 16)
    celebCorner.Parent = celebFrame

    makeLabel("BannerLabel", "MILESTONE REACHED!",
        UDim2.new(1, 0, 0, 45),
        UDim2.new(0, 0, 0, 10),
        GameConfig.UIColors.MoneyGold,
        28,
        celebFrame
    ).TextXAlignment = Enum.TextXAlignment.Center

    makeLabel("NameLabel", milestoneInfo.name,
        UDim2.new(1, 0, 0, 45),
        UDim2.new(0, 0, 0, 60),
        GameConfig.UIColors.Text,
        22,
        celebFrame
    ).TextXAlignment = Enum.TextXAlignment.Center

    makeLabel("LevelLabel", "Stage " .. milestoneInfo.level,
        UDim2.new(1, 0, 0, 30),
        UDim2.new(0, 0, 0, 108),
        GameConfig.UIColors.TextDark,
        16,
        celebFrame
    ).TextXAlignment = Enum.TextXAlignment.Center

    -- Animate in and out
    celebFrame.BackgroundTransparency = 1
    local fadeIn = TweenService:Create(celebFrame,
        TweenInfo.new(0.5),
        { BackgroundTransparency = 0 }
    )
    fadeIn:Play()

    task.wait(4)

    local fadeOut = TweenService:Create(celebFrame,
        TweenInfo.new(0.5),
        { BackgroundTransparency = 1 }
    )
    fadeOut:Play()
    fadeOut.Completed:Connect(function()
        celebFrame:Destroy()
    end)
end

-- ============================================================
-- UPDATE FUNCTIONS
-- ============================================================

local function updateMoneyDisplay(amount)
    playerMoney = amount
    moneyLabel.Text = formatNumber(amount)

    -- Refresh shop button colors (can/can't afford items)
    if shopPanel.Visible then
        refreshItemList(activeCategory)
    end
end

local function updateStats(data)
    if data then
        playerMoney = data.money or 0
        usersLabel.Text = "Users: " .. formatNumber(data.users or 0)
        incomeLabel.Text = "+" .. formatNumber(data.incomePerTick or 0) .. " /tick"

        -- Update milestone label
        local milestoneInfo = GameConfig.Milestones[data.milestoneLevel or 1]
        if milestoneInfo then
            milestoneLabel.Text = "Stage: " .. milestoneInfo.name
        end

        -- Rebuild ownedItems set
        ownedItems = {}
        for _, id in ipairs(data.ownedItems or {}) do
            ownedItems[id] = true
        end

        moneyLabel.Text = formatNumber(playerMoney)
    end
end

-- ============================================================
-- TAB SWITCHING LOGIC
-- ============================================================

local function setActiveTab(category)
    activeCategory = category

    -- Update tab visual styles
    for cat, tab in pairs(categoryTabs) do
        if cat == category then
            tab.BackgroundColor3 = GameConfig.UIColors.Accent
            tab.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            tab.BackgroundColor3 = GameConfig.UIColors.Background
            tab.TextColor3 = GameConfig.UIColors.TextDark
        end
    end

    refreshItemList(category)
end

-- Connect tab buttons
for _, category in ipairs(categories) do
    categoryTabs[category].MouseButton1Click:Connect(function()
        setActiveTab(category)
    end)
end

-- ============================================================
-- SHOP OPEN/CLOSE
-- ============================================================

shopBtn.MouseButton1Click:Connect(function()
    local isOpen = shopPanel.Visible

    if isOpen then
        -- Slide out to the right
        local slideOut = TweenService:Create(shopPanel,
            TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
            { Position = UDim2.new(1, 10, 0.25, -10) }
        )
        slideOut:Play()
        slideOut.Completed:Connect(function()
            shopPanel.Visible = false
        end)
    else
        -- Slide in from the right
        shopPanel.Position = UDim2.new(1, 10, 0.25, -10)
        shopPanel.Visible = true
        local slideIn = TweenService:Create(shopPanel,
            TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
            { Position = UDim2.new(1, -495, 0.25, -10) }
        )
        slideIn:Play()

        setActiveTab(activeCategory)
    end

    shopBtn.Text = isOpen and "BUILD & HIRE" or "CLOSE MENU"
end)

closeBtn.MouseButton1Click:Connect(function()
    shopBtn.MouseButton1Click:Fire()  -- Simulate clicking the shop button to close
end)

-- ============================================================
-- REMOTE EVENT HANDLERS
-- ============================================================

-- Server tells us money changed
MoneyUpdatedEvent.OnClientEvent:Connect(function(newAmount)
    -- LUA LESSON 52 - OnClientEvent:
    -- This fires when the server calls :FireClient(player, ...)
    -- The first argument (player) is implicit - we get the rest.

    local oldAmount = playerMoney
    updateMoneyDisplay(newAmount)

    -- Show a brief "+income" floating text if money went UP
    if newAmount > oldAmount then
        local gained = newAmount - oldAmount
        -- We'll just update the income label for now
        incomeLabel.Text = "+" .. formatNumber(gained) .. " earned!"
        task.delay(2, function()
            -- task.delay(time, func) runs func after 'time' seconds
            -- without blocking the current thread
        end)
    end
end)

-- Server confirms we bought something
ItemPurchasedEvent.OnClientEvent:Connect(function(itemId)
    local item = TycoonData.getItemById(itemId)
    ownedItems[itemId] = true  -- Mark as owned locally

    if item then
        showNotification("Purchased: " .. item.name, true)
    end

    -- Refresh the shop if it's open
    if shopPanel.Visible then
        refreshItemList(activeCategory)
    end
end)

-- Server sends an error message
ErrorMessageEvent.OnClientEvent:Connect(function(message)
    showNotification(message, false)
end)

-- Server announces milestone
MilestoneEvent.OnClientEvent:Connect(function(milestoneInfo)
    local milestone = GameConfig.Milestones[milestoneInfo.level]
    milestoneLabel.Text = "Stage: " .. (milestone and milestone.name or "")
    showNotification("MILESTONE: " .. milestoneInfo.name, true)
    task.spawn(showMilestoneCelebration, milestoneInfo)
end)

-- ============================================================
-- INITIAL DATA LOAD
-- ============================================================

-- Ask the server for our current data when we first join
task.spawn(function()
    task.wait(1.5)  -- Wait for GameManager to finish setting up

    local data = RequestDataEvent:InvokeServer()
    -- InvokeServer() calls OnServerInvoke and WAITS for the return value.

    if data then
        updateStats(data)
        showNotification("Welcome to Roblox HQ Manager!", true)
    else
        showNotification("Loading your data...", true)
    end
end)

-- ============================================================
-- NOTIFICATION LOOP
-- ============================================================

-- Check notification queue every frame
RunService.Heartbeat:Connect(function()
    -- LUA LESSON 53 - RunService.Heartbeat:
    -- Heartbeat fires every frame (60 times per second).
    -- Use it for things that need to update constantly.
    -- Heartbeat runs AFTER physics simulation each frame.

    if #notifQueue > 0 and not isShowingNotif then
        processNotifQueue()
    end
end)

print("[TycoonClient] Client UI loaded for:", localPlayer.Name)
