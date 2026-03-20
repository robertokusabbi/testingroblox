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
local function applyGamepassBenefits(player)
	-- Speed Coil
	if GameConfig.Gamepasses.SpeedCoil ~= 0 then
		if playerOwnsPass(player, GameConfig.Gamepasses.SpeedCoil) then
			player.CharacterAdded:Connect(function(character)
				local humanoid = character:WaitForChild("Humanoid")
				humanoid.WalkSpeed = GameConfig.SpeedCoilSpeed
			end)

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
			-- Add a VIP tag (visible on leaderboard or nametag)
			local vipTag = Instance.new("BoolValue")
			vipTag.Name = "IsVIP"
			vipTag.Value = true
			vipTag.Parent = player

			-- VIP chat tag (optional)
			local chatTag = Instance.new("StringValue")
			chatTag.Name = "ChatTag"
			chatTag.Value = "VIP"
			chatTag.Parent = player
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

print("✅ GamepassHandler loaded!")
