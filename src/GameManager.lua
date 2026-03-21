-- ============================================================
-- THE 1% CLUB OBBY — Game Manager (Server Script)
-- Location: ServerScriptService > GameManager
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local UpdateUI = RemoteEvents:WaitForChild("UpdateUI")
local RoundStart = RemoteEvents:WaitForChild("RoundStart")
local RoundEnd = RemoteEvents:WaitForChild("RoundEnd")
local PlayerEliminated = RemoteEvents:WaitForChild("PlayerEliminated")

-- ============================
-- GAME STATE
-- ============================
local gameState = {
	inRound = false,
	roundTimer = 0,
	playersInRound = {},
	totalPlayersStarted = 0,
}

-- ============================
-- HELPER FUNCTIONS
-- ============================
local function getAlivePlayers()
	local alive = {}
	for _, player in pairs(Players:GetPlayers()) do
		-- Only count players who are registered in the current round
		if gameState.playersInRound[player.UserId] and player.Character then
			local humanoid = player.Character:FindFirstChild("Humanoid")
			if humanoid and humanoid.Health > 0 then
				table.insert(alive, player)
			end
		end
	end
	return alive
end

local function broadcastUI(data)
	for _, player in pairs(Players:GetPlayers()) do
		UpdateUI:FireClient(player, data)
	end
end

-- ============================
-- LOBBY PHASE
-- ============================
local function lobbyPhase()
	gameState.inRound = false

	broadcastUI({
		type = "Status",
		message = "Waiting for players...",
		subMessage = "Round starts soon!",
	})

	-- Wait for minimum players
	while #Players:GetPlayers() < GameConfig.MinPlayersToStart do
		broadcastUI({
			type = "Status",
			message = "Waiting for players...",
			subMessage = GameConfig.MinPlayersToStart .. " player(s) needed",
		})
		task.wait(2)
	end

	-- Countdown
	for countdown = GameConfig.LobbyWaitTime, 1, -1 do
		broadcastUI({
			type = "Timer",
			time = countdown,
			message = "Round starts in...",
			playerCount = #Players:GetPlayers(),
		})
		task.wait(1)
	end
end

-- ============================
-- ROUND PHASE
-- ============================
local function roundPhase()
	gameState.inRound = true
	gameState.playersInRound = {}
	gameState.totalPlayersStarted = #Players:GetPlayers()

	-- Register all players in the round
	for _, player in pairs(Players:GetPlayers()) do
		gameState.playersInRound[player.UserId] = true
	end

	-- Notify everyone the round has started
	RoundStart:FireAllClients({
		totalPlayers = gameState.totalPlayersStarted,
	})

	broadcastUI({
		type = "RoundStart",
		message = "GO! The 1% Club begins!",
		totalPlayers = gameState.totalPlayersStarted,
	})

	-- Round timer
	gameState.roundTimer = GameConfig.RoundTimeLimit
	while gameState.roundTimer > 0 and gameState.inRound do
		task.wait(1)
		gameState.roundTimer = gameState.roundTimer - 1

		-- Update timer display
		local minutes = math.floor(gameState.roundTimer / 60)
		local seconds = gameState.roundTimer % 60

		broadcastUI({
			type = "Timer",
			time = gameState.roundTimer,
			message = string.format("%d:%02d", minutes, seconds),
			playerCount = #getAlivePlayers(),
			totalPlayers = gameState.totalPlayersStarted,
		})

		-- Check if no players remain
		if #getAlivePlayers() == 0 and #Players:GetPlayers() > 0 then
			-- All eliminated
			break
		end
	end

	-- Round over
	gameState.inRound = false
end

-- ============================
-- INTERMISSION / END
-- ============================
local function intermissionPhase()
	local alivePlayers = getAlivePlayers()

	RoundEnd:FireAllClients({
		winners = #alivePlayers,
		totalPlayers = gameState.totalPlayersStarted,
	})

	broadcastUI({
		type = "RoundEnd",
		message = "Round Over!",
		subMessage = #alivePlayers .. " / " .. gameState.totalPlayersStarted .. " survived!",
	})

	-- Intermission countdown
	for i = GameConfig.IntermissionTime, 1, -1 do
		broadcastUI({
			type = "Status",
			message = "Next round in " .. i .. "s",
			subMessage = "Get ready!",
		})
		task.wait(1)
	end
end

-- ============================
-- DEATH TRACKING
-- ============================
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid")
		humanoid.Died:Connect(function()
			if gameState.inRound then
				gameState.playersInRound[player.UserId] = nil
				PlayerEliminated:FireAllClients({
					playerName = player.Name,
					remaining = #getAlivePlayers(),
					total = gameState.totalPlayersStarted,
				})
			end
		end)
	end)
end)

-- ============================
-- MAIN GAME LOOP
-- ============================
task.spawn(function()
	while true do
		lobbyPhase()
		roundPhase()
		intermissionPhase()
	end
end)

print("✅ GameManager loaded!")
