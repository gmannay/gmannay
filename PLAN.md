# Simple Horror Co-op Game Plan

4 players. Monster chases. Solve tasks to kill it. Anyone dies = everyone loses.

## Scripts to write

1. **FirstPersonCamera.lua** — First-person view + white dot crosshair in center
2. **Flashlight.lua** — F key toggles a SpotLight on/off
3. **MonsterAI.lua** — 3 stages: slow → equal → fast + corner teleport chance
4. **TaskSystem.lua** — 3 tasks; each one completed bumps monster to next stage; all 3 done = monster dies
5. **GameManager.lua** — Start/win/lose logic; if any player dies, everyone loses

That's it. You handle the map, VFX, SFX, and lighting.
