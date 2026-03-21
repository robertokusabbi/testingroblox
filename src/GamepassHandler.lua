-- ============================================================
-- THE 1% CLUB OBBY — Gamepass Handler (Server Script)
-- Location: ServerScriptService > GamepassHandler
-- ============================================================

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("GameConfig"))

-- ============================
-- GAMEPASS CHECKING
-- ============================
local function playerOwnsPass(player, passId)
	if passId == 0 then return false end -- not configured yet

	local success, owns = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, passId)
	end)

	return success and owns
end

-- ============================
-- APPLY GAMEPASS BENEFITS
-- ============================
-- Track which players already have CharacterAdded connected to avoid stacking
local speedCoilConnected = {}

local function applyGamepassBenefits(player)
	-- Speed Coil
	if GameConfig.Gamepasses.SpeedCoil ~= 0 then
		if playerOwnsPass(player, GameConfig.Gamepasses.SpeedCoil) then
			-- Only connect CharacterAdded once per player
			if not speedCoilConnected[player.UserId] then
				speedCoilConnected[player.UserId] = true
				player.CharacterAdded:Connect(function(character)
					local humanoid = character:WaitForChild("Humanoid")
					humanoid.WalkSpeed = GameConfig.SpeedCoilSpeed
				end)
			end

			-- Apply to current character if already spawned
			if player.Character then
				local humanoid = player.Character:FindFirstChild("Humanoid")
				if humanoid then
					humanoid.WalkSpeed = GameConfig.SpeedCoilSpeed
				end
			end
		end
	end

	-- VIP
	if GameConfig.Gamepasses.VIP ~= 0 then
		if playerOwnsPass(player, GameConfig.Gamepasses.VIP) then
			-- Only add VIP tag once
			if not player:FindFirstChild("IsVIP") then
				local vipTag = Instance.new("BoolValue")
				vipTag.Name = "IsVIP"
				vipTag.Value = true
				vipTag.Parent = player

				local chatTag = Instance.new("StringValue")
				chatTag.Name = "ChatTag"
				chatTag.Value = "VIP"
				chatTag.Parent = player
			end
		end
	end
end

-- ============================
-- PURCHASE HANDLING
-- ============================
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, passId, purchased)
	if not purchased then return end

	-- Re-apply benefits after purchase
	applyGamepassBenefits(player)

	-- Special handling per pass type
	if passId == GameConfig.Gamepasses.SpeedCoil then
		if player.Character then
			local humanoid = player.Character:FindFirstChild("Humanoid")
			if humanoid then
				humanoid.WalkSpeed = GameConfig.SpeedCoilSpeed
			end
		end
	end
end)

-- ============================
-- PLAYER SETUP
-- ============================
Players.PlayerAdded:Connect(function(player)
	-- Small delay to ensure everything is loaded
	task.wait(1)
	applyGamepassBenefits(player)
end)

Players.PlayerRemoving:Connect(function(player)
	speedCoilConnected[player.UserId] = nil
end)

print("✅ GamepassHandler loaded!")
