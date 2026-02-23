# Co-op Horror Game — Roblox Studio Setup Guide

## Game Concept

2-player cooperative horror game. One player is chased by a monster while both complete tasks to weaken and kill it. **If either player dies, both lose.**

## Folder Structure in Roblox Studio

Copy the scripts from this repository into Roblox Studio following this layout:

```
ServerScriptService/
  Modules/
    GameManagerModule   (ModuleScript) ← GameManagerModule.lua
    MonsterAIModule     (ModuleScript) ← MonsterAIModule.lua
    CoopSystemModule    (ModuleScript) ← CoopSystemModule.lua
    TaskSystemModule    (ModuleScript) ← TaskSystemModule.lua
  GameManager           (Script)       ← GameManager.lua
  MonsterAI             (Script)       ← MonsterAI.lua
  CoopSystem            (Script)       ← CoopSystem.lua
  TaskSystem            (Script)       ← TaskSystem.lua

StarterPlayerScripts/
  ClientHUD             (LocalScript)  ← ClientHUD.lua
  ClientInteraction     (LocalScript)  ← ClientInteraction.lua
```

## ReplicatedStorage Setup

Create this folder structure manually in Roblox Studio:

```
ReplicatedStorage/
  Events/
    RemoteEvents/          (Folder)
      GameStateChanged     (RemoteEvent)
      PlayerDied           (RemoteEvent)
      SyncPlayerHealth     (RemoteEvent)
      TaskStarted          (RemoteEvent)
      TaskCancelled        (RemoteEvent)
    BindableEvents/        (Folder)
      AllTasksDone         (BindableEvent)
      MonsterDied          (BindableEvent)
      AllPlayersDead       (BindableEvent)
      RoundEnd             (BindableEvent)
  Models/
    MonsterModel           (Model) ← your monster rig goes here
```

## Workspace Setup

### Monster Spawn Point
Create a Part named `MonsterSpawn` anywhere in Workspace. The monster will spawn here at round start.

### Task Objects
Create a folder named `Tasks` in Workspace. Inside it, add task models following this structure for each task:

```
Workspace/
  Tasks/                      (Folder)
    Task_Generator_1          (Model)
      TaskPart                (Part)       — the visible interactable object
      ProximityPrompt         (ProximityPrompt, inside TaskPart)
      Completed               (BoolValue)
      TaskType                (StringValue, Value = "Generator")
    Task_Valve_1              (Model)
      ...same structure...
```

**ProximityPrompt settings** (per task):
- `MaxActivationDistance`: 8
- `HoldDuration`: 0 (the script handles the 5-second timer)
- `RequiresLineOfSight`: false
- `ActionText`: "Interact"

Place 3–6 tasks around your map for a good challenge.

## NavigationMesh (for Monster Pathfinding)

1. In Roblox Studio, go to the **Model** tab
2. Click **Generate** under NavigationMesh
3. Ensure your map floor and obstacles are included

Without this step the monster will not navigate around obstacles.

## Minimum Players

The round starts when **2 or more players** join the server. You can change this in `GameManagerModule.lua` by editing the `MIN_PLAYERS` constant.

## Game Stats (adjustable in scripts)

| Setting | Value | Location |
|---|---|---|
| Player health | 100 HP | `CoopSystemModule.lua` |
| Monster health | 300 HP | `MonsterAIModule.lua` |
| Monster speed | 16 | `MonsterAIModule.lua` |
| Monster damage per hit | 50 | `MonsterAIModule.lua` |
| Monster attack cooldown | 1.5s | `MonsterAIModule.lua` |
| Damage per task completed | 100 | `MonsterAIModule.lua` |
| Task interaction time | 5s | `TaskSystemModule.lua` |
| Round start countdown | 10s | `GameManagerModule.lua` |
