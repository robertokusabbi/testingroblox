-- ============================================================
-- THE 1% CLUB OBBY — Client Effects (LocalScript)
-- Location: StarterPlayerScripts > ClientEffects
-- ============================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local StageCompleted = RemoteEvents:WaitForChild("StageCompleted")
local PlayerEliminated = RemoteEvents:WaitForChild("PlayerEliminated")
local GlassBridgeStep = RemoteEvents:WaitForChild("GlassBridgeStep")

local camera = workspace.CurrentCamera

-- ============================
-- SCREEN OVERLAY SETUP
-- ============================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "EffectsGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = player:WaitForChild("PlayerGui")

local overlay = Instance.new("Frame")
overlay.Name = "Overlay"
overlay.Size = UDim2.new(1, 0, 1, 0)
overlay.Position = UDim2.new(0, 0, 0, 0)
overlay.BackgroundColor3 = Color3.new(1, 0, 0)
overlay.BackgroundTransparency = 1
overlay.BorderSizePixel = 0
overlay.ZIndex = 100
overlay.Parent = screenGui

-- ============================
-- SCREEN FLASH EFFECT
-- ============================
local function flashScreen(color, duration)
	overlay.BackgroundColor3 = color or Color3.new(1, 0, 0)
	overlay.BackgroundTransparency = 0.3

	local tween = TweenService:Create(overlay, TweenInfo.new(duration or 0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		BackgroundTransparency = 1
	})
	tween:Play()
end

-- ============================
-- SCREEN SHAKE EFFECT
-- ============================
local function shakeScreen(intensity, duration)
	intensity = intensity or 2
	duration = duration or 0.3

	local startTime = tick()
	local originalCFrame = camera.CFrame

	local connection
	connection = game:GetService("RunService").RenderStepped:Connect(function()
		local elapsed = tick() - startTime
		if elapsed >= duration then
			connection:Disconnect()
			return
		end

		local progress = elapsed / duration
		local currentIntensity = intensity * (1 - progress) -- fade out

		local offsetX = (math.random() - 0.5) * 2 * currentIntensity
		local offsetY = (math.random() - 0.5) * 2 * currentIntensity

		camera.CFrame = camera.CFrame * CFrame.new(offsetX, offsetY, 0)
	end)
end

-- ============================
-- CHECKPOINT REACHED EFFECT
-- ============================
local function checkpointEffect()
	-- Green flash
	flashScreen(Color3.fromRGB(0, 255, 0), 0.8)

	-- Celebration particles (if character exists)
	if player.Character then
		local hrp = player.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			-- Sparkle effect
			local sparkle = Instance.new("ParticleEmitter")
			sparkle.Color = ColorSequence.new(Color3.fromRGB(255, 215, 0))
			sparkle.Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0),
			})
			sparkle.Lifetime = NumberRange.new(0.5, 1)
			sparkle.Rate = 50
			sparkle.Speed = NumberRange.new(5, 10)
			sparkle.SpreadAngle = Vector2.new(360, 360)
			sparkle.Parent = hrp

			-- Remove after burst
			task.delay(1, function()
				sparkle.Enabled = false
				task.delay(1, function()
					sparkle:Destroy()
				end)
			end)
		end
	end
end

-- ============================
-- DEATH EFFECT
-- ============================
local function deathEffect()
	-- Red flash
	flashScreen(Color3.fromRGB(255, 0, 0), 1)

	-- Screen shake
	shakeScreen(3, 0.4)
end

-- ============================
-- GLASS BRIDGE SHATTER EFFECT
-- ============================
local function glassShatterEffect(position)
	flashScreen(Color3.fromRGB(200, 230, 255), 0.3)
	shakeScreen(1.5, 0.2)
end

-- ============================
-- EVENT CONNECTIONS
-- ============================

-- Stage completed
StageCompleted.OnClientEvent:Connect(function(stage)
	checkpointEffect()
end)

-- Glass bridge step
GlassBridgeStep.OnClientEvent:Connect(function(data)
	if data and data.shattered then
		glassShatterEffect(data.position)
	end
end)

-- Death detection
player.CharacterAdded:Connect(function(character)
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.Died:Connect(function()
		deathEffect()
	end)
end)

-- Apply to current character if already spawned
if player.Character then
	local humanoid = player.Character:FindFirstChild("Humanoid")
	if humanoid then
		humanoid.Died:Connect(function()
			deathEffect()
		end)
	end
end

print("✅ ClientEffects loaded!")
