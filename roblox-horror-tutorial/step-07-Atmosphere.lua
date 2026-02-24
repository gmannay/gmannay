-- step-07-Atmosphere.lua
-- Place in: ServerScriptService
-- This script creates a dark, foggy, creepy horror atmosphere

-- ==========================================
-- SERVICES
-- ==========================================

local Lighting = game:GetService("Lighting")

-- ==========================================
-- DARKNESS
-- Make the world very dark
-- ==========================================

-- Brightness: normal is ~2. Horror should be very low (0 to 0.5)
Lighting.Brightness = 0.1

-- Ambient: the base color of light in shadows
-- Dark purple tint for that horror movie feel
Lighting.Ambient = Color3.fromRGB(15, 10, 20)

-- Outdoor ambient: color of light outside (for outdoor maps)
Lighting.OutdoorAmbient = Color3.fromRGB(10, 5, 15)

-- ClockTime: set time of day (0 = midnight, 12 = noon, 14 = 2pm)
Lighting.ClockTime = 0   -- midnight

print("Darkness applied.")

-- ==========================================
-- FOG
-- Makes things hard to see in the distance
-- ==========================================

-- FogColor: the color of the fog (dark purple-black)
Lighting.FogColor = Color3.fromRGB(20, 10, 30)

-- FogStart: how close fog starts appearing
Lighting.FogStart = 5

-- FogEnd: distance where fog is completely solid (can't see past here)
Lighting.FogEnd = 70    -- try changing this! Lower = scarier

print("Fog applied. Vision reduced to " .. Lighting.FogEnd .. " studs.")

-- ==========================================
-- POST-PROCESSING EFFECTS
-- Extra visual effects for atmosphere
-- ==========================================

-- Blur effect (makes the screen edges fuzzy and disorienting)
local blur = Instance.new("BlurEffect")
blur.Size = 6           -- how blurry (0 = none, 56 = maximum)
blur.Parent = Lighting  -- always parent effects to Lighting to activate them
print("Blur effect applied.")

-- Color correction (shifts the color tone of the whole screen)
local colorCorrection = Instance.new("ColorCorrectionEffect")
colorCorrection.Brightness = -0.05     -- slightly darker
colorCorrection.Contrast = 0.1         -- slightly more contrast
colorCorrection.Saturation = -0.3      -- less color = more eerie
colorCorrection.TintColor = Color3.fromRGB(180, 160, 255)  -- slight purple tint
colorCorrection.Parent = Lighting
print("Color correction applied.")

-- ==========================================
-- AMBIENT SOUND (optional)
-- Add a creepy sound to the entire game
-- ==========================================

-- To add a sound effect:
-- 1. Find a creepy ambient sound in the Roblox audio library
-- 2. Note its sound ID number
-- 3. Uncomment and use this code:

-- local ambientSound = Instance.new("Sound")
-- ambientSound.SoundId = "rbxassetid://YOUR_SOUND_ID_HERE"
-- ambientSound.Volume = 0.3
-- ambientSound.Looped = true   -- keep playing on repeat
-- ambientSound.Parent = workspace
-- ambientSound:Play()

-- ==========================================
-- DONE
-- ==========================================

print("Horror atmosphere is active!")
print("The dark has awoken... Survivors beware.")
