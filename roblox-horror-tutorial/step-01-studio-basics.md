# Step 1 — Roblox Studio Basics

Welcome! This is the very first step. No coding yet — just getting familiar with the tools.

---

## What is Roblox Studio?

Roblox Studio is a free program where you build and script Roblox games. Everything in your game — the map, the players, the scripts — lives inside Roblox Studio.

---

## Installing Roblox Studio

1. Go to [https://www.roblox.com/create](https://www.roblox.com/create)
2. Click **Start Creating**
3. Roblox Studio will download and install automatically
4. Log in with your Roblox account

---

## Opening a New Project

1. Open Roblox Studio
2. Click **New** (top left)
3. Choose **Baseplate** — this gives you a flat ground to start with
4. You now have a blank game!

---

## The Studio Layout

When you open Studio you will see these important panels:

### Explorer (top right)
This is like a file tree — it shows everything in your game.
The key folders you will use are:

| Folder | What it's for |
|--------|--------------|
| `Workspace` | The 3D world — map, NPCs, parts |
| `ServerScriptService` | Scripts that run on the server (all players see the effects) |
| `StarterPlayer > StarterPlayerScripts` | Scripts that run for each player individually |
| `Teams` | Where you create game teams |
| `Lighting` | Controls brightness, fog, and mood |

### Properties (bottom right)
When you click on something in the Explorer, its settings appear here.
For example, clicking on a Part lets you change its color, size, and position.

### Output (bottom)
This is where `print()` messages appear. When your code runs, messages show up here.
It also shows errors in red if something goes wrong.

---

## How to Add a Script

1. In the Explorer, hover over **ServerScriptService**
2. Click the **+** button that appears
3. Select **Script**
4. A new script opens — it starts with `print("Hello world!")`
5. Press **Play** (green button at the top) to run it
6. Look at the **Output** panel — you should see: `Hello world!`

That's it — you just ran your first Roblox script!

---

## How to Stop Playing

Click the red **Stop** button at the top. This returns you to edit mode.

---

## Summary

- Roblox Studio = where you build games
- Explorer = shows all game objects
- ServerScriptService = where your server scripts go
- Output = where print() messages appear
- Play / Stop = test your game

**Next step:** [Step 2 — Lua Basics](step-02-lua-basics.md)
