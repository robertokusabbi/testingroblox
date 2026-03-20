-- ============================================================
-- THE 1% CLUB OBBY — Stage Builder (Paste into Command Bar)
-- This script auto-generates: Lobby, 15 Stages, Hub, GlassBridge
-- ============================================================

local Workspace = game:GetService("Workspace")

-- Utility: create a Part with common properties
local function makePart(parent, name, size, position, color, material, anchored, transparency)
	local p = Instance.new("Part")
	p.Name = name or "Part"
	p.Size = size or Vector3.new(4, 1, 4)
	p.Position = position or Vector3.new(0, 0, 0)
	p.Color = color or Color3.fromRGB(163, 162, 165)
	p.Material = material or Enum.Material.SmoothPlastic
	p.Anchored = (anchored == nil) and true or anchored
	p.Transparency = transparency or 0
	p.Parent = parent
	return p
end

-- Utility: create a floating label (BillboardGui) above a part
local function addLabel(part, text, textColor)
	local bb = Instance.new("BillboardGui")
	bb.Name = "Label"
	bb.Size = UDim2.new(0, 200, 0, 50)
	bb.StudsOffset = Vector3.new(0, 4, 0)
	bb.AlwaysOnTop = true
	bb.Parent = part

	local tl = Instance.new("TextLabel")
	tl.Size = UDim2.new(1, 0, 1, 0)
	tl.BackgroundTransparency = 1
	tl.Text = text
	tl.TextColor3 = textColor or Color3.new(1, 1, 1)
	tl.TextScaled = true
	tl.Font = Enum.Font.GothamBold
	tl.Parent = bb
end

-- Stage data: name, checkpoint colour, difficulty label
local stageData = {
	{name = "Stage1",  pct = "90%", color = Color3.fromRGB(0, 200, 0)},
	{name = "Stage2",  pct = "80%", color = Color3.fromRGB(0, 220, 0)},
	{name = "Stage3",  pct = "70%", color = Color3.fromRGB(50, 220, 0)},
	{name = "Stage4",  pct = "60%", color = Color3.fromRGB(100, 220, 0)},
	{name = "Stage5",  pct = "50%", color = Color3.fromRGB(200, 200, 0)},
	{name = "Stage6",  pct = "40%", color = Color3.fromRGB(220, 180, 0)},
	{name = "Stage7",  pct = "35%", color = Color3.fromRGB(220, 150, 0)},
	{name = "Stage8",  pct = "25%", color = Color3.fromRGB(220, 120, 0)},
	{name = "Stage9",  pct = "20%", color = Color3.fromRGB(220, 80, 0)},
	{name = "Stage10", pct = "15%", color = Color3.fromRGB(220, 50, 0)},
	{name = "Stage11", pct = "10%", color = Color3.fromRGB(200, 0, 0)},
	{name = "Stage12", pct = "8%",  color = Color3.fromRGB(180, 0, 50)},
	{name = "Stage13", pct = "5%",  color = Color3.fromRGB(150, 0, 100)},
	{name = "Stage14", pct = "3%",  color = Color3.fromRGB(120, 0, 150)},
	{name = "Stage15", pct = "1%",  color = Color3.fromRGB(100, 0, 200)},
}

-- ============================
-- Create the Stages folder
-- ============================
local stagesFolder = Instance.new("Folder")
stagesFolder.Name = "Stages"
stagesFolder.Parent = Workspace

local stageSpacing = 60 -- distance between stages along Z

for i, data in ipairs(stageData) do
	local folder = Instance.new("Folder")
	folder.Name = data.name
	folder.Parent = stagesFolder

	local zPos = i * stageSpacing

	-- Checkpoint
	local cp = makePart(folder, "Checkpoint", Vector3.new(6, 1, 6), Vector3.new(0, 1, zPos), data.color, Enum.Material.Neon)
	addLabel(cp, data.name .. " — " .. data.pct, data.color)

	-- Stage 1 gets starter platforms and lava
	if i == 1 then
		-- Lava floor under Stage 1
		local lava = makePart(folder, "Lava", Vector3.new(80, 1, 50), Vector3.new(0, -10, zPos + 25), Color3.fromRGB(255, 50, 0), Enum.Material.Neon)
		lava:SetAttribute("IsKillBrick", true)

		-- Starter platforms (zigzag)
		for p = 1, 8 do
			local xOff = (p % 2 == 0) and 8 or -8
			makePart(folder, "Platform" .. p,
				Vector3.new(8, 2, 6),
				Vector3.new(xOff, -5, zPos + 5 + p * 6),
				Color3.fromRGB(100, 100, 100),
				Enum.Material.SmoothPlastic)
		end
	end
end

-- ============================
-- Create the Lobby
-- ============================
local lobbyFolder = Instance.new("Folder")
lobbyFolder.Name = "Lobby"
lobbyFolder.Parent = Workspace

local lobbyFloor = makePart(lobbyFolder, "LobbyFloor", Vector3.new(60, 2, 60), Vector3.new(0, 0, -30), Color3.fromRGB(80, 80, 120), Enum.Material.SmoothPlastic)

-- Spawn Location in the lobby
local spawn = Instance.new("SpawnLocation")
spawn.Name = "LobbySpawn"
spawn.Size = Vector3.new(8, 1, 8)
spawn.Position = Vector3.new(0, 1.5, -30)
spawn.Color = Color3.fromRGB(0, 170, 255)
spawn.Material = Enum.Material.Neon
spawn.Anchored = true
spawn.CanCollide = true
spawn.Parent = lobbyFolder

addLabel(spawn, "THE 1% CLUB OBBY", Color3.fromRGB(255, 215, 0))

-- ============================
-- Create the Hub
-- ============================
local hubFolder = Instance.new("Folder")
hubFolder.Name = "Hub"
hubFolder.Parent = Workspace

local hubFloor = makePart(hubFolder, "HubFloor", Vector3.new(100, 2, 100), Vector3.new(200, 0, 0), Color3.fromRGB(40, 40, 60), Enum.Material.SmoothPlastic)

addLabel(hubFloor, "HUB — Hang Out & Spectate", Color3.fromRGB(255, 255, 100))

-- ============================
-- Create the Glass Bridge (Stage 9)
-- ============================
local glassBridgeFolder = Instance.new("Folder")
glassBridgeFolder.Name = "GlassBridge"
glassBridgeFolder.Parent = Workspace

local bridgeZ = 9 * stageSpacing + 10 -- near Stage 9

for pair = 1, 10 do
	local zOff = bridgeZ + (pair - 1) * 8

	-- Left panel
	local left = makePart(glassBridgeFolder, "GlassPanel_" .. pair .. "_L",
		Vector3.new(6, 1, 6),
		Vector3.new(-5, -5, zOff),
		Color3.fromRGB(200, 230, 255),
		Enum.Material.Glass,
		true, 0.3)
	left:SetAttribute("PairIndex", pair)
	left:SetAttribute("Side", "L")

	-- Right panel
	local right = makePart(glassBridgeFolder, "GlassPanel_" .. pair .. "_R",
		Vector3.new(6, 1, 6),
		Vector3.new(5, -5, zOff),
		Color3.fromRGB(200, 230, 255),
		Enum.Material.Glass,
		true, 0.3)
	right:SetAttribute("PairIndex", pair)
	right:SetAttribute("Side", "R")
end

print("✅ 1% Club Obby — Stage Builder Complete!")
print("   Created: Lobby, 15 Stages, Hub, GlassBridge")
print("   Check the Explorer panel to see everything!")
