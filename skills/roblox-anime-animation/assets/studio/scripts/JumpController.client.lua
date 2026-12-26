-- JumpController (LocalScript, parent: StarterPlayer > StarterCharacterScripts)
-- Custom jump animation, double jump with a shockwave, and hard landings.

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local DOUBLE_JUMP_SPEED = 55 -- upward studs per second (Roblox's normal jump starts at about 50)
local SHOCKWAVE_TIME = 0.2
local HARD_FALL_STUDS = 25
local LANDING_WALK_SPEED = 6
local LANDING_SLOW_TIME = 0.4

local character = script.Parent
local humanoid = character:WaitForChild("Humanoid") :: Humanoid
local root = character:WaitForChild("HumanoidRootPart") :: BasePart
local AnimationLibrary = require(character:WaitForChild("AnimationLibrary"))

local Priority = Enum.AnimationPriority
local State = Enum.HumanoidStateType

local jumpTrack = AnimationLibrary.load(humanoid, "Jump", Priority.Action, false)
local doubleJumpTrack = AnimationLibrary.load(humanoid, "DoubleJump", Priority.Action2, false)
local landingTrack = AnimationLibrary.load(humanoid, "Landing", Priority.Action2, false)

local connections: { RBXScriptConnection } = {}
local airborne = false
local usedDoubleJump = false
local highestY = root.Position.Y
local shockwaveId = 0
local landingId = 0

---------------------------------------------------------------- shockwave ring

local shockwave = Instance.new("ParticleEmitter")
shockwave.Name = "DoubleJumpShockwave"
shockwave.Enabled = false
shockwave.Rate = 250
shockwave.Lifetime = NumberRange.new(0.25, 0.35)
shockwave.Speed = NumberRange.new(22, 26)
shockwave.Drag = 4
shockwave.LightEmission = 0.8
shockwave.Color = ColorSequence.new(Color3.fromRGB(235, 215, 255), Color3.fromRGB(150, 60, 255))
shockwave.Size = NumberSequence.new(0.9, 0)
shockwave.Transparency = NumberSequence.new(0.1, 1)
-- a flat disc that only uses its outer edge = a ring moving outward
shockwave.EmissionDirection = Enum.NormalId.Top
shockwave.Shape = Enum.ParticleEmitterShape.Disc
shockwave.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
shockwave.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
shockwave.Parent = root

local function playShockwave()
	shockwaveId += 1
	local id = shockwaveId
	shockwave.Enabled = true
	task.delay(SHOCKWAVE_TIME, function()
		if id == shockwaveId then
			shockwave.Enabled = false
		end
	end)
end

---------------------------------------------------------------- double jump

local function doubleJump()
	usedDoubleJump = true

	-- replace the vertical speed, so it feels the same whether you rise or fall
	local velocity = root.AssemblyLinearVelocity
	root.AssemblyLinearVelocity = Vector3.new(velocity.X, DOUBLE_JUMP_SPEED, velocity.Z)
	highestY = root.Position.Y

	if jumpTrack then
		jumpTrack:Stop(0.05)
	end
	if doubleJumpTrack then
		doubleJumpTrack:Play(0.05)
	end
	playShockwave()
end

---------------------------------------------------------------- landing

local function slowDown()
	landingId += 1
	local id = landingId
	character:SetAttribute("SpeedOverride", LANDING_WALK_SPEED) -- MovementController reads this
	task.delay(LANDING_SLOW_TIME, function()
		if id == landingId then
			character:SetAttribute("SpeedOverride", nil)
		end
	end)
end

local function land()
	if not airborne then
		return
	end
	airborne = false
	usedDoubleJump = false

	if jumpTrack then
		jumpTrack:Stop(0.1)
	end
	if doubleJumpTrack then
		doubleJumpTrack:Stop(0.1)
	end

	if highestY - root.Position.Y > HARD_FALL_STUDS then
		if landingTrack then
			landingTrack:Play(0.05)
		end
		slowDown()
	end
end

---------------------------------------------------------------- events

table.insert(connections, humanoid.StateChanged:Connect(function(_, state)
	if state == State.Jumping then
		airborne = true
		highestY = root.Position.Y
		if jumpTrack then
			jumpTrack:Play(0.05)
		end
	elseif state == State.Freefall then
		if not airborne then -- walked off an edge
			airborne = true
			highestY = root.Position.Y
		end
	elseif state == State.Landed then
		land()
	elseif state == State.Swimming or state == State.Climbing or state == State.Seated then
		-- water, ladders and seats end the fall without a hard landing
		highestY = root.Position.Y
		land()
	end
end))

-- the fall is measured from the highest point of the jump
table.insert(connections, RunService.Heartbeat:Connect(function()
	if airborne then
		if character:GetAttribute("WallRunning") or character:GetAttribute("Dashing") then
			highestY = root.Position.Y
		else
			highestY = math.max(highestY, root.Position.Y)
		end
	end
end))

table.insert(connections, UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode ~= Enum.KeyCode.Space or UserInputService:GetFocusedTextBox() then
		return
	end
	if usedDoubleJump or not airborne or humanoid.FloorMaterial ~= Enum.Material.Air then
		return
	end
	-- next to a wall the same key is a wall jump (WallMovement handles it)
	if character:GetAttribute("CanWallJump") or character:GetAttribute("Dashing") then
		return
	end
	doubleJump()
end))

humanoid.Died:Once(function()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	shockwave:Destroy()
	character:SetAttribute("SpeedOverride", nil)
	for _, track in { jumpTrack, doubleJumpTrack, landingTrack } do
		track:Stop(0)
	end
end)
