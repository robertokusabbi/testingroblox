-- ============================================================
-- THE 1% CLUB OBBY — Game Configuration (ModuleScript)
-- Location: ReplicatedStorage > GameConfig
-- ============================================================

local GameConfig = {}

-- ============================
-- STAGE SETTINGS
-- ============================
GameConfig.TotalStages = 15

GameConfig.StageNames = {
	[1]  = "Stage 1 — 90%",
	[2]  = "Stage 2 — 80%",
	[3]  = "Stage 3 — 70%",
	[4]  = "Stage 4 — 60%",
	[5]  = "Stage 5 — 50%",
	[6]  = "Stage 6 — 40%",
	[7]  = "Stage 7 — 35%",
	[8]  = "Stage 8 — 25%",
	[9]  = "Stage 9 — 20%",
	[10] = "Stage 10 — 15%",
	[11] = "Stage 11 — 10%",
	[12] = "Stage 12 — 8%",
	[13] = "Stage 13 — 5%",
	[14] = "Stage 14 — 3%",
	[15] = "Stage 15 — 1%",
}

GameConfig.StageDifficulty = {
	[1]  = 90,
	[2]  = 80,
	[3]  = 70,
	[4]  = 60,
	[5]  = 50,
	[6]  = 40,
	[7]  = 35,
	[8]  = 25,
	[9]  = 20,
	[10] = 15,
	[11] = 10,
	[12] = 8,
	[13] = 5,
	[14] = 3,
	[15] = 1,
}

-- The stage where players earn their "Pass" (skip token)
GameConfig.PassStage = 5

-- ============================
-- ROUND / TIMER SETTINGS
-- ============================
GameConfig.LobbyWaitTime = 30       -- seconds to wait in lobby before round starts
GameConfig.MinPlayersToStart = 1     -- minimum players needed to start a round
GameConfig.RoundTimeLimit = 600      -- 10 minutes max per round
GameConfig.IntermissionTime = 15     -- seconds between rounds

-- ============================
-- PLAYER SETTINGS
-- ============================
GameConfig.DefaultWalkSpeed = 16
GameConfig.DefaultJumpPower = 50
GameConfig.SpeedCoilSpeed = 24       -- walk speed with Speed Coil gamepass

-- ============================
-- DATASTORE KEYS
-- ============================
GameConfig.DataStoreKey = "OnePercentClubObby_v1"
GameConfig.StageKey = "CurrentStage"
GameConfig.WinsKey = "TotalWins"
GameConfig.PassKey = "HasPass"

-- ============================
-- GAMEPASS IDS (Replace 0 with your real IDs after creating them)
-- ============================
GameConfig.Gamepasses = {
	VIP = 0,           -- VIP badge, special effects
	SpeedCoil = 0,     -- Faster walk speed
	SkipStage = 0,     -- Skip one stage per round
	DoubleCoins = 0,   -- Earn 2x coins (if you add a coins system)
}

-- ============================
-- UI COLOURS
-- ============================
GameConfig.Colors = {
	Safe      = Color3.fromRGB(0, 200, 0),
	Warning   = Color3.fromRGB(255, 200, 0),
	Danger    = Color3.fromRGB(255, 50, 0),
	Elite     = Color3.fromRGB(150, 0, 255),
	Gold      = Color3.fromRGB(255, 215, 0),
	White     = Color3.fromRGB(255, 255, 255),
	DarkBG    = Color3.fromRGB(30, 30, 50),
}

-- ============================
-- GLASS BRIDGE SETTINGS
-- ============================
GameConfig.GlassBridgePairs = 10
GameConfig.GlassBreakDelay = 0.5     -- seconds before fake glass shatters

return GameConfig
