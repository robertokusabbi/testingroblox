-- ============================================================
-- THE 1% CLUB OBBY — Checkpoint Handler (Server Script)
-- Location: ServerScriptService > CheckpointHandler
-- ============================================================

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local UpdateUI = RemoteEvents:WaitForChild("UpdateUI")
local StageCompletedRemote = RemoteEvents:WaitForChild("StageCompleted")
local UsePass = RemoteEvents:WaitForChild("UsePass")

-- BindableEvent for server-to-server communication (e.g. StatsTracker)
local StageCompletedBindable = Instance.new("BindableEvent")
StageCompletedBindable.Name = "StageCompletedBindable"
StageCompletedBindable.Parent = ReplicatedStorage

local dataStore = DataStoreService:GetDataStore(GameConfig.DataStoreKey)
local Stages = game.Workspace:WaitForChild("Stages")

-- Player data cache
local playerData = {}

-- ============================
-- DATA LOADING / SAVING
-- ============================
local function loadPlayerData(player)
	local key = "Player_" .. player.UserId
	local success, data = pcall(function()
		return dataStore:GetAsync(key)
	end)

	if success and data then
		playerData[player.UserId] = data
	else
		playerData[player.UserId] = {
			[GameConfig.StageKey] = 1,
			[GameConfig.WinsKey] = 0,
			[GameConfig.PassKey] = false,
		}
	end

	return playerData[player.UserId]
end

local function savePlayerData(player)
	local key = "Player_" .. player.UserId
	local data = playerData[player.UserId]
	if not data then return end

	pcall(function()
		dataStore:SetAsync(key, data)
	end)
end

-- ============================
-- STAGE / CHECKPOINT LOGIC
-- ============================
local function getPlayerStage(player)
	local data = playerData[player.UserId]
	if data then
		return data[GameConfig.StageKey] or 1
	end
	return 1
end

local function setPlayerStage(player, stage)
	local data = playerData[player.UserId]
	if data then
		data[GameConfig.StageKey] = stage

		-- Award pass at PassStage
		if stage > GameConfig.PassStage and not data[GameConfig.PassKey] then
			data[GameConfig.PassKey] = true
		end

		-- Check for game completion
		if stage > GameConfig.TotalStages then
			data[GameConfig.WinsKey] = (data[GameConfig.WinsKey] or 0) + 1
			data[GameConfig.StageKey] = GameConfig.TotalStages
			stage = GameConfig.TotalStages
		end

		-- Update leaderboard
		local leaderstats = player:FindFirstChild("leaderstats")
		if leaderstats then
			local stageVal = leaderstats:FindFirstChild("Stage")
			if stageVal then
				stageVal.Value = stage
			end
		end

		-- Notify client
		UpdateUI:FireClient(player, {
			type = "StageUpdate",
			stage = stage,
			stageName = GameConfig.StageNames[stage] or ("Stage " .. stage),
			hasPass = data[GameConfig.PassKey],
		})

		-- Notify stats tracker (server-to-server via BindableEvent)
		StageCompletedBindable:Fire(player, stage)

		-- Save
		savePlayerData(player)
	end
end

local function respawnAtCheckpoint(player)
	local stage = getPlayerStage(player)
	local stageName = "Stage" .. stage
	local stageFolder = Stages:FindFirstChild(stageName)
	if stageFolder then
		local checkpoint = stageFolder:FindFirstChild("Checkpoint")
		if checkpoint and player.Character then
			local hrp = player.Character:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.CFrame = checkpoint.CFrame + Vector3.new(0, 5, 0)
			end
		end
	end
end

-- ============================
-- CHECKPOINT TOUCH DETECTION
-- ============================
local function setupCheckpoints()
	for i = 1, GameConfig.TotalStages do
		local stageName = "Stage" .. i
		local stageFolder = Stages:FindFirstChild(stageName)
		if stageFolder then
			local checkpoint = stageFolder:FindFirstChild("Checkpoint")
			if checkpoint then
				checkpoint.Touched:Connect(function(hit)
					local player = Players:GetPlayerFromCharacter(hit.Parent)
					if player then
						local currentStage = getPlayerStage(player)
						-- Only advance if this is the next stage
						if i == currentStage + 1 then
							setPlayerStage(player, i)
							-- Notify client for visual effects
							StageCompletedRemote:FireClient(player, i)
						elseif i == 1 and currentStage == 1 then
							-- Touching Stage 1 checkpoint sets spawn
							respawnAtCheckpoint(player)
						end
					end
				end)
			end
		end
	end
end

-- ============================
-- KILL BRICK DETECTION
-- ============================
local function setupKillBricks()
	local function scanForKillBricks(parent)
		for _, child in pairs(parent:GetDescendants()) do
			if child:IsA("BasePart") and (child:GetAttribute("IsKillBrick") or child.Name == "Lava" or child.Name == "KillBrick") then
				child.Touched:Connect(function(hit)
					local player = Players:GetPlayerFromCharacter(hit.Parent)
					if player then
						local humanoid = hit.Parent:FindFirstChild("Humanoid")
						if humanoid and humanoid.Health > 0 then
							humanoid.Health = 0
						end
					end
				end)
			end
		end
	end

	scanForKillBricks(game.Workspace)

	-- Also detect new kill bricks added later
	game.Workspace.DescendantAdded:Connect(function(child)
		if child:IsA("BasePart") and (child:GetAttribute("IsKillBrick") or child.Name == "Lava" or child.Name == "KillBrick") then
			child.Touched:Connect(function(hit)
				local player = Players:GetPlayerFromCharacter(hit.Parent)
				if player then
					local humanoid = hit.Parent:FindFirstChild("Humanoid")
					if humanoid and humanoid.Health > 0 then
						humanoid.Health = 0
					end
				end
			end)
		end
	end)
end

-- ============================
-- PASS SYSTEM
-- ============================
UsePass.OnServerEvent:Connect(function(player)
	local data = playerData[player.UserId]
	if data and data[GameConfig.PassKey] then
		local currentStage = data[GameConfig.StageKey]
		if currentStage < GameConfig.TotalStages then
			data[GameConfig.PassKey] = false -- consume the pass
			setPlayerStage(player, currentStage + 1)
			respawnAtCheckpoint(player)
		end
	end
end)

-- ============================
-- PLAYER JOIN / LEAVE
-- ============================
Players.PlayerAdded:Connect(function(player)
	-- Load saved data
	local data = loadPlayerData(player)
	local stage = data[GameConfig.StageKey] or 1

	-- Create leaderboard
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local stageVal = Instance.new("IntValue")
	stageVal.Name = "Stage"
	stageVal.Value = stage
	stageVal.Parent = leaderstats

	local winsVal = Instance.new("IntValue")
	winsVal.Name = "Wins"
	winsVal.Value = data[GameConfig.WinsKey] or 0
	winsVal.Parent = leaderstats

	-- When character spawns, teleport to checkpoint
	player.CharacterAdded:Connect(function(character)
		-- Wait for character to fully load
		character:WaitForChild("HumanoidRootPart")
		task.wait(0.5)
		respawnAtCheckpoint(player)

		-- Send initial UI data (read current values, not stale captured ones)
		local currentData = playerData[player.UserId]
		local currentStage = currentData and currentData[GameConfig.StageKey] or 1
		UpdateUI:FireClient(player, {
			type = "StageUpdate",
			stage = currentStage,
			stageName = GameConfig.StageNames[currentStage] or ("Stage " .. currentStage),
			hasPass = currentData and currentData[GameConfig.PassKey] or false,
		})
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	savePlayerData(player)
	playerData[player.UserId] = nil
end)

-- Save all data on server shutdown
game:BindToClose(function()
	for _, player in pairs(Players:GetPlayers()) do
		savePlayerData(player)
	end
end)

-- ============================
-- INITIALIZE
-- ============================
setupCheckpoints()
setupKillBricks()

print("✅ CheckpointHandler loaded!")
