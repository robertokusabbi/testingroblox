-- ============================================================
-- THE 1% CLUB OBBY — Obstacle Scripts Reference
-- Copy the section you need into a Script INSIDE each obstacle Part
-- ============================================================


-- ################################################################
-- ##                     KILL BRICK                              ##
-- ## Touch it = instant death. Use for lava, spikes, hazards.    ##
-- ## Best for: ALL STAGES                                        ##
-- ################################################################

--[[
-- KILL BRICK: Paste this into a Script inside any Part
local part = script.Parent
part.Touched:Connect(function(hit)
    local humanoid = hit.Parent:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.Health = 0
    end
end)
]]


-- ################################################################
-- ##                   MOVING PLATFORM                           ##
-- ## Slides back and forth between two points.                   ##
-- ## Change 'offset' to set direction and distance.              ##
-- ## Best for: Stages 2, 5, 7, 12                                ##
-- ################################################################

--[[
-- MOVING PLATFORM: Paste this into a Script inside any Part
local TweenService = game:GetService("TweenService")
local part = script.Parent

local startPos = part.Position
local offset = Vector3.new(10, 0, 0) -- Change this! (X, Y, Z distance)
local endPos = startPos + offset
local moveTime = 3 -- seconds for one trip

local tweenInfo = TweenInfo.new(moveTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
local tween = TweenService:Create(part, tweenInfo, {Position = endPos})
tween:Play()
]]


-- ################################################################
-- ##                  DISAPPEARING BLOCK                         ##
-- ## Flashes red as warning, then vanishes! Reappears later.     ##
-- ## Best for: Stages 3, 6, 12                                   ##
-- ################################################################

--[[
-- DISAPPEARING BLOCK: Paste this into a Script inside any Part
local part = script.Parent
local originalColor = part.Color
local originalTransparency = part.Transparency
local warningColor = Color3.fromRGB(255, 0, 0)
local visibleTime = 4    -- seconds visible
local invisibleTime = 3  -- seconds invisible
local warningTime = 1.5  -- seconds of warning flash

while true do
    -- Visible phase
    part.CanCollide = true
    part.Transparency = originalTransparency
    part.Color = originalColor
    task.wait(visibleTime)

    -- Warning phase (flash red)
    for i = 1, 3 do
        part.Color = warningColor
        task.wait(warningTime / 6)
        part.Color = originalColor
        task.wait(warningTime / 6)
    end

    -- Disappear
    part.CanCollide = false
    part.Transparency = 1
    task.wait(invisibleTime)
end
]]


-- ################################################################
-- ##                    CONVEYOR BELT                            ##
-- ## Pushes players in a direction when they stand on it.        ##
-- ## Best for: Stages 4, 7, 12                                   ##
-- ################################################################

--[[
-- CONVEYOR BELT: Paste this into a Script inside any Part
local part = script.Parent
local speed = 10 -- How fast it pushes
local direction = Vector3.new(1, 0, 0) -- Change direction! (X, Y, Z)

-- Visual: make the surface move (optional)
part.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0, 0, 0, 0)

part.Touched:Connect(function(hit)
    local humanoid = hit.Parent:FindFirstChild("Humanoid")
    if humanoid then
        local hrp = hit.Parent:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.AssemblyLinearVelocity = hrp.AssemblyLinearVelocity + (direction.Unit * speed)
        end
    end
end)
]]


-- ################################################################
-- ##                   ROTATING SPINNER                          ##
-- ## Spins continuously. Great barrier to dodge.                 ##
-- ## Best for: Stages 7, 11, 13                                  ##
-- ################################################################

--[[
-- ROTATING SPINNER: Paste this into a Script inside any Part
-- The part should be long and thin (like a beam)
-- Also add a Kill Brick script if you want it to kill on touch!

local part = script.Parent
local spinSpeed = 45 -- degrees per second

-- Make sure the part is anchored
part.Anchored = true

game:GetService("RunService").Heartbeat:Connect(function(dt)
    part.CFrame = part.CFrame * CFrame.Angles(0, math.rad(spinSpeed * dt), 0)
end)
]]


-- ################################################################
-- ##                  SHRINKING PLATFORM                         ##
-- ## Slowly gets smaller until it disappears.                    ##
-- ## Players must jump off in time!                              ##
-- ## Best for: Stages 8, 12, 13                                  ##
-- ################################################################

--[[
-- SHRINKING PLATFORM: Paste this into a Script inside any Part
local part = script.Parent
local originalSize = part.Size
local shrinkTime = 5     -- seconds until fully shrunk
local resetTime = 3      -- seconds before it comes back
local minSize = Vector3.new(0.5, originalSize.Y, 0.5)

local TweenService = game:GetService("TweenService")
local triggered = false

part.Touched:Connect(function(hit)
    if triggered then return end
    local humanoid = hit.Parent:FindFirstChild("Humanoid")
    if not humanoid then return end

    triggered = true

    -- Shrink
    local shrinkTween = TweenService:Create(part,
        TweenInfo.new(shrinkTime, Enum.EasingStyle.Linear),
        {Size = minSize})
    shrinkTween:Play()
    shrinkTween.Completed:Wait()

    -- Disappear
    part.CanCollide = false
    part.Transparency = 1

    task.wait(resetTime)

    -- Reset
    part.Size = originalSize
    part.CanCollide = true
    part.Transparency = 0
    triggered = false
end)
]]


-- ################################################################
-- ##                   INVISIBLE PATH                            ##
-- ## Some blocks are real (safe), some are fake (fall through).  ##
-- ## All look identical!                                         ##
-- ## Best for: Stages 6, 14                                      ##
-- ################################################################

--[[
-- INVISIBLE PATH (FAKE BLOCK): Paste this into a Script inside a FAKE Part
-- The Part will LOOK solid but players fall through
local part = script.Parent

-- Make it look normal but not solid
part.CanCollide = false

-- Optional: make it shatter when touched
part.Touched:Connect(function(hit)
    local humanoid = hit.Parent:FindFirstChild("Humanoid")
    if humanoid then
        -- Visual break effect
        part.Transparency = 0.8
        part.Color = Color3.fromRGB(255, 100, 100)
        task.wait(2)
        part.Transparency = 0
        part.Color = Color3.fromRGB(200, 200, 200) -- reset look
    end
end)
]]


-- ################################################################
-- ##                    GLASS BRIDGE                             ##
-- ## 10 pairs of glass panels — one safe, one shatters.          ##
-- ## Already built by StageBuilder! Just add this script.        ##
-- ## Best for: Stage 9                                           ##
-- ################################################################

--[[
-- GLASS BRIDGE: Paste this into a Script inside the GlassBridge folder
local GlassBridge = script.Parent
local Players = game:GetService("Players")

-- Randomise which side is safe for each pair
local safeSides = {}
for i = 1, 10 do
    safeSides[i] = (math.random(1, 2) == 1) and "L" or "R"
end

-- Setup each panel
for _, panel in pairs(GlassBridge:GetChildren()) do
    if panel:IsA("BasePart") then
        local pairIndex = panel:GetAttribute("PairIndex")
        local side = panel:GetAttribute("Side")

        if pairIndex and side then
            local isSafe = (side == safeSides[pairIndex])

            if not isSafe then
                -- FAKE panel: shatters when stepped on
                local shattered = false
                panel.Touched:Connect(function(hit)
                    if shattered then return end
                    local humanoid = hit.Parent:FindFirstChild("Humanoid")
                    if humanoid then
                        shattered = true

                        -- Shatter effect
                        panel.Transparency = 0.9
                        panel.CanCollide = false
                        panel.Color = Color3.fromRGB(255, 100, 100)

                        task.wait(0.3)

                        -- Kill the player (they fall)
                        humanoid.Health = 0

                        -- Reset after a delay
                        task.wait(5)
                        panel.Transparency = 0.3
                        panel.CanCollide = true
                        panel.Color = Color3.fromRGB(200, 230, 255)
                        shattered = false
                    end
                end)
            end
        end
    end
end
]]


-- ################################################################
-- ##                     LASER BEAM                              ##
-- ## A red neon Part that sweeps back and forth.                  ##
-- ## Touching it = death!                                        ##
-- ## Best for: Stages 11, 13, 15                                 ##
-- ################################################################

--[[
-- LASER BEAM: Paste this into a Script inside a thin, long neon Part
-- Set the Part's Material to Neon and Color to bright red
local TweenService = game:GetService("TweenService")
local part = script.Parent

-- Kill on touch
part.Touched:Connect(function(hit)
    local humanoid = hit.Parent:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.Health = 0
    end
end)

-- Sweep motion
local startCFrame = part.CFrame
local sweepAngle = 60 -- degrees to sweep
local sweepTime = 2   -- seconds per sweep

local tweenInfo = TweenInfo.new(sweepTime, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
local endCFrame = startCFrame * CFrame.Angles(0, math.rad(sweepAngle), 0)
local tween = TweenService:Create(part, tweenInfo, {CFrame = endCFrame})
tween:Play()
]]


-- ################################################################
-- ##                   TIMED CRUMBLE                             ##
-- ## Platform shakes and breaks shortly after you step on it.    ##
-- ## Best for: Stages 8, 13, 14                                  ##
-- ################################################################

--[[
-- TIMED CRUMBLE: Paste this into a Script inside any Part
local TweenService = game:GetService("TweenService")
local part = script.Parent
local originalPosition = part.Position
local originalColor = part.Color
local crumbleDelay = 1.5   -- seconds before it breaks after stepping on
local respawnDelay = 4     -- seconds before it reappears
local triggered = false

part.Touched:Connect(function(hit)
    if triggered then return end
    local humanoid = hit.Parent:FindFirstChild("Humanoid")
    if not humanoid then return end

    triggered = true

    -- Shake warning
    for i = 1, 10 do
        local shake = Vector3.new(
            (math.random() - 0.5) * 0.3,
            (math.random() - 0.5) * 0.1,
            (math.random() - 0.5) * 0.3
        )
        part.Position = originalPosition + shake
        part.Color = (i % 2 == 0) and Color3.fromRGB(255, 100, 0) or originalColor
        task.wait(crumbleDelay / 10)
    end

    -- Crumble!
    part.CanCollide = false
    part.Transparency = 1
    part.Position = originalPosition

    -- Respawn
    task.wait(respawnDelay)
    part.CanCollide = true
    part.Transparency = 0
    part.Color = originalColor
    part.Position = originalPosition
    triggered = false
end)
]]


print("📖 ObstacleScripts reference loaded. Copy sections from this file into Scripts inside your obstacle Parts!")
