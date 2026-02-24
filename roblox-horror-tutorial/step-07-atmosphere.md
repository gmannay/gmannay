# Step 7 — Horror Atmosphere

A horror game is nothing without the right feel! In this step we use the **Lighting** service
to make the game dark, foggy, and creepy.

---

## The Lighting Service

Roblox's `Lighting` service controls the entire look of your game world:

```lua
local Lighting = game:GetService("Lighting")

Lighting.Brightness = 0.1             -- very dark (default is around 2)
Lighting.FogEnd = 80                  -- fog starts 80 studs away
Lighting.Ambient = Color3.fromRGB(15, 10, 20)  -- dark purple tint
```

---

## Color3.fromRGB()

Colors in Roblox use RGB (Red, Green, Blue) values from 0 to 255:

```lua
Color3.fromRGB(255, 0, 0)    -- pure red
Color3.fromRGB(0, 0, 0)      -- black
Color3.fromRGB(15, 10, 20)   -- very dark purple (great for horror!)
```

---

## Fog

Fog hides what is far away — perfect for horror since you can't see what's coming!

```lua
Lighting.FogStart = 10    -- fog begins 10 studs away
Lighting.FogEnd = 80      -- fog is completely solid at 80 studs
Lighting.FogColor = Color3.fromRGB(20, 10, 30)  -- purple-black fog
```

---

## Post-Processing Effects

Roblox supports visual effects you can add to Lighting:

| Effect | What it does |
|--------|-------------|
| `BlurEffect` | Makes the edges of the screen blurry |
| `ColorCorrectionEffect` | Shifts colors (great for a sickly green or red tint) |
| `DepthOfFieldEffect` | Blurs things that are far away |

```lua
local blur = Instance.new("BlurEffect")
blur.Size = 8          -- how blurry
blur.Parent = Lighting -- add it to Lighting to apply it
```

---

## Try It Now

1. Add a Script to **ServerScriptService**
2. Paste the code from **[step-07-Atmosphere.lua](step-07-Atmosphere.lua)**
3. Press **Play** — the game will suddenly look much darker and scarier!

Try adjusting the numbers to customize the look:
- Higher `FogEnd` = fog further away (less scary)
- Lower `FogEnd` = fog closer (more claustrophobic and scary)
- Higher `blur.Size` = more blur (disorienting)

---

## Summary

- `Lighting` service — controls game lighting and atmosphere
- `Brightness` — overall light level
- `FogStart` / `FogEnd` — control where fog begins and ends
- `Color3.fromRGB(r, g, b)` — creates a color from red/green/blue values
- `BlurEffect` — adds blur post-processing
- `Instance.new("EffectName")` — creates any Roblox object

**Next step:** [Step 8 — Win Conditions (Final Game)](step-08-win-conditions.md)
