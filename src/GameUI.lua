-- ============================================================
-- THE 1% CLUB OBBY — Game UI (LocalScript)
-- Location: StarterGui > MainUI (ScreenGui) > GameUI
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local UpdateUI = RemoteEvents:WaitForChild("UpdateUI")
local UsePass = RemoteEvents:WaitForChild("UsePass")
local PlayerEliminated = RemoteEvents:WaitForChild("PlayerEliminated")

local screenGui = script.Parent

-- ============================
-- UI CREATION HELPERS
-- ============================
local function createFrame(parent, name, size, position, bgColor, transparency)
	local frame = Instance.new("Frame")
	frame.Name = name or "Frame"
	frame.Size = size or UDim2.new(0, 200, 0, 50)
	frame.Position = position or UDim2.new(0.5, -100, 0, 0)
	frame.BackgroundColor3 = bgColor or GameConfig.Colors.DarkBG
	frame.BackgroundTransparency = transparency or 0.3
	frame.BorderSizePixel = 0
	frame.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame

	return frame
end

local function createLabel(parent, name, size, position, text, textColor, textSize, font)
	local label = Instance.new("TextLabel")
	label.Name = name or "Label"
	label.Size = size or UDim2.new(1, 0, 1, 0)
	label.Position = position or UDim2.new(0, 0, 0, 0)
	label.Text = text or ""
	label.TextColor3 = textColor or GameConfig.Colors.White
	label.TextSize = textSize or 18
	label.Font = font or Enum.Font.GothamBold
	label.BackgroundTransparency = 1
	label.Parent = parent
	return label
end

-- ============================
-- TOP HUD BAR
-- ============================
local topBar = createFrame(screenGui, "TopBar",
	UDim2.new(0, 500, 0, 60),
	UDim2.new(0.5, -250, 0, 10),
	GameConfig.Colors.DarkBG, 0.2)

-- Stage display (left side)
local stageDisplay = createLabel(topBar, "StageDisplay",
	UDim2.new(0.4, 0, 1, 0),
	UDim2.new(0, 10, 0, 0),
	"Stage 1 — 90%",
	GameConfig.Colors.Safe, 20)
stageDisplay.TextXAlignment = Enum.TextXAlignment.Left

-- Timer display (center)
local timerDisplay = createLabel(topBar, "TimerDisplay",
	UDim2.new(0.3, 0, 1, 0),
	UDim2.new(0.35, 0, 0, 0),
	"10:00",
	GameConfig.Colors.White, 28)

-- Player count (right side)
local playerCount = createLabel(topBar, "PlayerCount",
	UDim2.new(0.25, 0, 1, 0),
	UDim2.new(0.7, 0, 0, 0),
	"0 Players",
	GameConfig.Colors.Gold, 18)
playerCount.TextXAlignment = Enum.TextXAlignment.Right

-- ============================
-- STATUS MESSAGE (center screen)
-- ============================
local statusFrame = createFrame(screenGui, "StatusFrame",
	UDim2.new(0, 400, 0, 80),
	UDim2.new(0.5, -200, 0.4, -40),
	GameConfig.Colors.DarkBG, 0.4)
statusFrame.Visible = false

local statusText = createLabel(statusFrame, "StatusText",
	UDim2.new(1, 0, 0.6, 0),
	UDim2.new(0, 0, 0, 0),
	"",
	GameConfig.Colors.Gold, 24)

local statusSub = createLabel(statusFrame, "StatusSub",
	UDim2.new(1, 0, 0.4, 0),
	UDim2.new(0, 0, 0.6, 0),
	"",
	GameConfig.Colors.White, 16, Enum.Font.Gotham)

-- ============================
-- BOTTOM SCORE BAR
-- ============================
local bottomBar = createFrame(screenGui, "BottomBar",
	UDim2.new(0, 300, 0, 50),
	UDim2.new(0.5, -150, 1, -70),
	GameConfig.Colors.DarkBG, 0.3)

local scoreLabel = createLabel(bottomBar, "ScoreLabel",
	UDim2.new(1, 0, 1, 0),
	UDim2.new(0, 0, 0, 0),
	"Wins: 0",
	GameConfig.Colors.Gold, 20)

-- ============================
-- PASS BUTTON
-- ============================
local passButton = Instance.new("TextButton")
passButton.Name = "PassButton"
passButton.Size = UDim2.new(0, 120, 0, 40)
passButton.Position = UDim2.new(1, -140, 1, -130)
passButton.Text = "USE PASS"
passButton.TextColor3 = GameConfig.Colors.White
passButton.TextSize = 16
passButton.Font = Enum.Font.GothamBold
passButton.BackgroundColor3 = GameConfig.Colors.Elite
passButton.BorderSizePixel = 0
passButton.Visible = false
passButton.Parent = screenGui

local passCorner = Instance.new("UICorner")
passCorner.CornerRadius = UDim.new(0, 8)
passCorner.Parent = passButton

passButton.MouseButton1Click:Connect(function()
	UsePass:FireServer()
	passButton.Visible = false
end)

-- ============================
-- ELIMINATION FEED
-- ============================
local feedFrame = createFrame(screenGui, "FeedFrame",
	UDim2.new(0, 300, 0, 200),
	UDim2.new(0, 10, 0.3, 0),
	GameConfig.Colors.DarkBG, 0.7)

local feedLayout = Instance.new("UIListLayout")
feedLayout.SortOrder = Enum.SortOrder.LayoutOrder
feedLayout.Padding = UDim.new(0, 2)
feedLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
feedLayout.Parent = feedFrame

local function addFeedMessage(text, color)
	local label = createLabel(feedFrame, "FeedItem",
		UDim2.new(1, -10, 0, 20),
		UDim2.new(0, 5, 0, 0),
		text,
		color or GameConfig.Colors.Danger, 14, Enum.Font.Gotham)
	label.TextXAlignment = Enum.TextXAlignment.Left

	-- Auto-remove after 5 seconds
	task.delay(5, function()
		if label and label.Parent then
			label:Destroy()
		end
	end)

	-- Keep only last 8 messages
	local children = feedFrame:GetChildren()
	local feedItems = {}
	for _, child in pairs(children) do
		if child:IsA("TextLabel") then
			table.insert(feedItems, child)
		end
	end
	while #feedItems > 8 do
		feedItems[1]:Destroy()
		table.remove(feedItems, 1)
	end
end

-- ============================
-- STATS PANEL (toggle with Tab)
-- ============================
local statsFrame = createFrame(screenGui, "StatsFrame",
	UDim2.new(0, 300, 0, 500),
	UDim2.new(1, -320, 0.5, -250),
	GameConfig.Colors.DarkBG, 0.15)
statsFrame.Visible = false

local statsTitle = createLabel(statsFrame, "StatsTitle",
	UDim2.new(1, 0, 0, 30),
	UDim2.new(0, 0, 0, 5),
	"LIVE CLEAR RATES",
	GameConfig.Colors.Gold, 18)

local statsLayout = Instance.new("UIListLayout")
statsLayout.SortOrder = Enum.SortOrder.LayoutOrder
statsLayout.Padding = UDim.new(0, 2)
statsLayout.Parent = statsFrame

local statsLabels = {}
for i = 1, GameConfig.TotalStages do
	local row = createLabel(statsFrame, "StageRow" .. i,
		UDim2.new(1, -20, 0, 28),
		UDim2.new(0, 10, 0, 30 + i * 30),
		GameConfig.StageNames[i] .. ": ---%",
		GameConfig.Colors.White, 14, Enum.Font.Gotham)
	row.TextXAlignment = Enum.TextXAlignment.Left
	row.LayoutOrder = i
	statsLabels[i] = row
end

-- Toggle stats with Tab key
local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.Tab then
		statsFrame.Visible = not statsFrame.Visible
	end
end)

-- ============================
-- UI UPDATE HANDLER
-- ============================
local function showStatus(message, subMessage, duration)
	statusText.Text = message or ""
	statusSub.Text = subMessage or ""
	statusFrame.Visible = true

	if duration then
		task.delay(duration, function()
			statusFrame.Visible = false
		end)
	end
end

local function getStageColor(stage)
	if stage <= 4 then return GameConfig.Colors.Safe
	elseif stage <= 8 then return GameConfig.Colors.Warning
	elseif stage <= 12 then return GameConfig.Colors.Danger
	else return GameConfig.Colors.Elite end
end

UpdateUI.OnClientEvent:Connect(function(data)
	if not data or not data.type then return end

	if data.type == "StageUpdate" then
		local stage = data.stage or 1
		stageDisplay.Text = data.stageName or ("Stage " .. stage)
		stageDisplay.TextColor3 = getStageColor(stage)

		-- Show/hide pass button
		if data.hasPass then
			passButton.Visible = true
		end

	elseif data.type == "Timer" then
		if data.time then
			if data.message then
				timerDisplay.Text = data.message
			else
				local m = math.floor(data.time / 60)
				local s = data.time % 60
				timerDisplay.Text = string.format("%d:%02d", m, s)
			end
		end
		if data.playerCount then
			playerCount.Text = data.playerCount .. " Players"
		end

	elseif data.type == "Status" then
		showStatus(data.message, data.subMessage, 5)

	elseif data.type == "RoundStart" then
		showStatus("GO! The 1% Club begins!", data.totalPlayers .. " players competing", 3)

		if data.totalPlayers then
			playerCount.Text = data.totalPlayers .. " Players"
		end

	elseif data.type == "RoundEnd" then
		showStatus(data.message, data.subMessage, 5)

	elseif data.type == "StatsUpdate" then
		if data.stats then
			for i, stat in pairs(data.stats) do
				if statsLabels[i] then
					statsLabels[i].Text = stat.name .. ": " .. stat.clearPercent .. "% cleared"
					statsLabels[i].TextColor3 = getStageColor(i)
				end
			end
		end
	end
end)

-- ============================
-- ELIMINATION FEED
-- ============================
PlayerEliminated.OnClientEvent:Connect(function(data)
	if data and data.playerName then
		addFeedMessage(
			data.playerName .. " eliminated! (" .. (data.remaining or "?") .. "/" .. (data.total or "?") .. " left)",
			GameConfig.Colors.Danger
		)
		playerCount.Text = (data.remaining or 0) .. " Players"
	end
end)

-- ============================
-- INITIAL SETUP
-- ============================
local leaderstats = player:WaitForChild("leaderstats", 10)
if leaderstats then
	local wins = leaderstats:WaitForChild("Wins", 5)
	if wins then
		scoreLabel.Text = "Wins: " .. wins.Value
		wins.Changed:Connect(function(newVal)
			scoreLabel.Text = "Wins: " .. newVal
		end)
	end
end

print("✅ GameUI loaded!")
