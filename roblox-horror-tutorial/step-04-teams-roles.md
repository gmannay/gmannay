# Step 4 — Teams and Roles

This is where the horror game really begins! We will randomly assign players to two teams:
- **Monster** — one player who hunts the others
- **Survivors** — everyone else, trying to stay alive

---

## The Teams Service

Roblox has a built-in Teams system. You access it like this:

```lua
local Teams = game:GetService("Teams")
```

To create a team in code:

```lua
local monsterTeam = Instance.new("Team")   -- create a new Team object
monsterTeam.Name = "Monster"               -- give it a name
monsterTeam.TeamColor = BrickColor.new("Really red")  -- choose a color
monsterTeam.Parent = Teams                 -- add it to the game's Teams folder
```

`Instance.new("Team")` creates any kind of Roblox object — not just Teams!
For example: `Instance.new("Part")` creates a new Part.

---

## Getting All Players

```lua
local Players = game:GetService("Players")

local playerList = Players:GetPlayers()   -- returns a table (list) of all players
print("Players online: " .. #playerList) -- # counts items in a table
```

---

## Random Shuffling

To pick a random Monster, we shuffle the player list:

```lua
-- Fisher-Yates shuffle (a classic algorithm)
for i = #playerList, 2, -1 do         -- count backwards from end to 2
    local j = math.random(i)           -- pick a random position
    playerList[i], playerList[j] = playerList[j], playerList[i]  -- swap them
end
```

After shuffling, `playerList[1]` is random — so we make that player the Monster!

---

## Assigning a Player to a Team

```lua
player.Team = monsterTeam   -- puts the player on the Monster team
```

---

## Try It Now

1. Add a Script to **ServerScriptService**
2. Paste the code from **[step-04-TeamAssigner.lua](step-04-TeamAssigner.lua)**
3. Press **Play**
4. Open a local server with 2 players to see role assignment in Output

> **Tip:** In Roblox Studio, click the dropdown next to **Play** and choose
> **Start Server** to test with multiple players.

---

## Summary

- `Teams` service — manages game teams
- `Instance.new("Team")` — creates a new team object
- `Players:GetPlayers()` — returns a list of all players
- `#table` — counts items in a list
- `math.random(n)` — random number from 1 to n
- `player.Team = teamObject` — assigns a player to a team

**Next step:** [Step 5 — Monster AI](step-05-monster.md)
