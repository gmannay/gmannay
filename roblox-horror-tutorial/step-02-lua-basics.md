# Step 2 — Lua Basics

Now let's write your first real code! Roblox uses a language called **Luau** (based on Lua).
It is one of the easiest coding languages to learn.

---

## Variables

A variable is like a labelled box that stores information.

```lua
local gameName = "Horror Survival"   -- stores text (called a "string")
local maxPlayers = 10                -- stores a number
local isRaining = true               -- stores true or false (called a "boolean")
```

The word `local` means the variable belongs to this script only. Always use `local`.

---

## Printing to the Output

`print()` sends a message to the Output panel. Great for testing if your code works!

```lua
print("Hello!")                      -- prints: Hello!
print(42)                            -- prints: 42
print("Players: " .. maxPlayers)     -- prints: Players: 10
```

The `..` operator joins (concatenates) text and variables together.

---

## Functions

A function is a named block of code you can run any time you want.

```lua
local function greetPlayer(name)
    print("Hello, " .. name .. "! Survive if you can...")
end

greetPlayer("Annay")    -- runs the function with "Annay" as the name
greetPlayer("Player2")  -- runs it again with a different name
```

- `local function greetPlayer(name)` — defines the function
- `name` is a **parameter** — a variable passed into the function
- `greetPlayer("Annay")` — **calls** (runs) the function

---

## If Statements

If statements let your code make decisions.

```lua
local health = 50

if health > 0 then
    print("Player is alive!")
elseif health == 0 then
    print("Player just died!")
else
    print("Something went wrong...")
end
```

- `>` means "greater than"
- `==` means "equal to" (note: TWO equals signs, not one!)
- `<` means "less than"

---

## Try It Now

1. Open Roblox Studio
2. Add a Script to **ServerScriptService**
3. Delete what's there and paste the code from **[step-02-basics.lua](step-02-basics.lua)**
4. Press **Play**
5. Check the Output panel — you should see messages appear!

---

## Summary

- `local` — declares a variable
- `print()` — outputs text to the Output panel
- `..` — joins text together
- `local function name() end` — defines a reusable block of code
- `if / elseif / else / end` — makes decisions

**Next step:** [Step 3 — Game Loop](step-03-game-loop.md)
