# The 1% Club Obby — Roblox Game

A Roblox obstacle course (obby) inspired by The 1% Club TV show. 100 players start, 15 stages get progressively harder, and the game tracks what percentage of players clear each stage.

## Files

| File | Location in Roblox Studio | Script Type |
|------|--------------------------|-------------|
| `StageBuilder_PasteInCommandBar.lua` | Command Bar (one-time use) | Paste & run once |
| `GameConfig.lua` | ReplicatedStorage → GameConfig | ModuleScript |
| `CheckpointHandler.lua` | ServerScriptService | Script |
| `GameManager.lua` | ServerScriptService | Script |
| `StatsTracker.lua` | ServerScriptService | Script |
| `GamepassHandler.lua` | ServerScriptService | Script |
| `GameUI.lua` | StarterGui → MainUI (ScreenGui) → GameUI | LocalScript |
| `ClientEffects.lua` | StarterPlayerScripts | LocalScript |
| `ObstacleScripts.lua` | Inside individual Parts | Script (per obstacle) |

## Quick Start

1. Open Roblox Studio and create a new Baseplate project
2. Delete the Baseplate from Workspace
3. Enable DataStore access: File → Game Settings → Security → Enable Studio Access to API Services
4. Open the Command Bar (View → Command Bar)
5. Paste and run `StageBuilder_PasteInCommandBar.lua` to auto-generate all stages
6. Add each script to the correct location (see table above)
7. Press Play to test!

## Features

- 15 stages with increasing difficulty (90% → 1%)
- Automatic checkpoint saving with DataStore
- Live clear-rate statistics (like the TV show)
- Pass system (earned at Stage 5, lets you skip one stage)
- Round-based gameplay with lobby countdown
- HUD with timer, player count, and stage display
- Death effects (red flash, screen shake)
- Checkpoint effects (green flash, particles)
- Elimination feed
- Stats panel (press Tab)
- Gamepass support (VIP, Speed Coil, Skip Stage)
- 10 obstacle types: Kill Brick, Moving Platform, Disappearing Block, Conveyor Belt, Rotating Spinner, Shrinking Platform, Invisible Path, Glass Bridge, Laser Beam, Timed Crumble
