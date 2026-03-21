-- ============================================================
-- THE 1% CLUB OBBY — Stats Tracker (Server Script)
-- Location: ServerScriptService > StatsTracker
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local UpdateUI = RemoteEvents:WaitForChild("UpdateUI")
-- Use BindableEvent for server-to-server communication (created by CheckpointHandler)
local StageCompletedBindable = ReplicatedStorage:WaitForChild("StageCompletedBindable", 10)

-- ============================
-- STATS DATA
-- ============================
-- Track how many unique players have attempted and cleared each stage
local stageStats = {}
for i = 1, GameConfig.TotalStages do
	stageStats[i] = {
		attempts = 0,   -- players who reached this stage
		clears = 0,     -- players who cleared this stage
	}
end

-- Track per-session stats (resets each server instance)
local sessionStats = {
	totalPlayers = 0,
	currentPlayers = 0,
	highestStageReached = 0,
	playersAtStage = {},  -- [stageNumber] = count of players currently at that stage
}

for i = 1, GameConfig.TotalStages do
	sessionStats.playersAtStage[i] = 0
end

-- Per-player tracking to avoid double counting
local playerTracking = {} -- [userId] = { highestStage = number }

-- ============================
-- STAT FUNCTIONS
-- ============================
local function recordStageAttempt(player, stage)
	if stage < 1 or stage > GameConfig.TotalStages then return end

	local userId = player.UserId
	if not playerTracking[userId] then
		playerTracking[userId] = { highestStage = 0 }
	end

	-- Only count if this is a new highest stage for this player
	if stage > playerTracking[userId].highestStage then
		playerTracking[userId].highestStage = stage
		stageStats[stage].attempts = stageStats[stage].attempts + 1

		-- Update session tracking
		if stage > sessionStats.highestStageReached then
			sessionStats.highestStageReached = stage
		end
	end
end

local function recordStageClear(player, stage)
	if stage < 1 or stage > GameConfig.TotalStages then return end

	stageStats[stage].clears = stageStats[stage].clears + 1

	-- Update player stage distribution
	local userId = player.UserId
	local prevStage = stage - 1
	if prevStage >= 1 then
		sessionStats.playersAtStage[prevStage] = math.max(0, sessionStats.playersAtStage[prevStage] - 1)
	end
	sessionStats.playersAtStage[stage] = sessionStats.playersAtStage[stage] + 1
end

local function getClearPercentage(stage)
	if stageStats[stage].attempts == 0 then
		return GameConfig.StageDifficulty[stage] or 0  -- Use default % if no data
	end
	return math.floor((stageStats[stage].clears / stageStats[stage].attempts) * 100)
end

local function getStatsSnapshot()
	local snapshot = {}
	for i = 1, GameConfig.TotalStages do
		snapshot[i] = {
			name = GameConfig.StageNames[i],
			clearPercent = getClearPercentage(i),
			attempts = stageStats[i].attempts,
			clears = stageStats[i].clears,
			playersHere = sessionStats.playersAtStage[i],
		}
	end
	return snapshot
end

-- ============================
-- EVENT LISTENERS
-- ============================
-- Listen for stage completions (fired by CheckpointHandler via BindableEvent)
StageCompletedBindable.Event:Connect(function(player, stage)
	recordStageClear(player, stage - 1)  -- cleared the previous stage
	recordStageAttempt(player, stage)      -- now attempting this stage

	-- Broadcast updated stats to all players
	local stats = getStatsSnapshot()
	for _, p in pairs(Players:GetPlayers()) do
		UpdateUI:FireClient(p, {
			type = "StatsUpdate",
			stats = stats,
			totalPlayers = sessionStats.totalPlayers,
		})
	end
end)

-- ============================
-- PLAYER TRACKING
-- ============================
Players.PlayerAdded:Connect(function(player)
	sessionStats.totalPlayers = sessionStats.totalPlayers + 1
	sessionStats.currentPlayers = sessionStats.currentPlayers + 1

	-- Record attempt at Stage 1
	recordStageAttempt(player, 1)
	sessionStats.playersAtStage[1] = sessionStats.playersAtStage[1] + 1
end)

Players.PlayerRemoving:Connect(function(player)
	sessionStats.currentPlayers = sessionStats.currentPlayers - 1

	-- Remove from stage distribution
	local userId = player.UserId
	if playerTracking[userId] then
		local stage = playerTracking[userId].highestStage
		if stage >= 1 and stage <= GameConfig.TotalStages then
			sessionStats.playersAtStage[stage] = math.max(0, sessionStats.playersAtStage[stage] - 1)
		end
		playerTracking[userId] = nil
	end
end)

-- Periodic stats broadcast (every 10 seconds)
task.spawn(function()
	while true do
		task.wait(10)
		local stats = getStatsSnapshot()
		for _, player in pairs(Players:GetPlayers()) do
			UpdateUI:FireClient(player, {
				type = "StatsUpdate",
				stats = stats,
				totalPlayers = sessionStats.totalPlayers,
			})
		end
	end
end)

print("✅ StatsTracker loaded!")
