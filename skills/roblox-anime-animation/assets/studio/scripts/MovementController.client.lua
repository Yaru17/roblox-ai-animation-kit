-- MovementController (LocalScript, parent: StarterPlayer > StarterCharacterScripts)
-- Walk, normal run and anime sprint. Works with R6 and R15.
-- Roblox runs a fresh copy every time the character spawns.

local RunService = game:GetService("RunService")

local character = script.Parent
local humanoid = character:WaitForChild("Humanoid") :: Humanoid

local Config = require(script:WaitForChild("Config"))
local InputController = require(script:WaitForChild("InputController"))
local AnimationController = require(script:WaitForChild("AnimationController"))
local CameraController = require(script:WaitForChild("CameraController"))
local AnimationLibrary = require(character:WaitForChild("AnimationLibrary"))

local animations = AnimationController.new(humanoid, AnimationLibrary, Config)
local camera = CameraController.new(Config.CameraTween)

local connections: { RBXScriptConnection } = {}

local function update()
	local modeName = InputController.getMode(Config)
	local mode = Config.Modes[modeName]

	local moving = humanoid.MoveDirection.Magnitude > 0
	local grounded = humanoid.FloorMaterial ~= Enum.Material.Air

	-- JumpController sets "SpeedOverride" while the player recovers from a hard landing
	local speed = character:GetAttribute("SpeedOverride") or mode.WalkSpeed
	if humanoid.WalkSpeed ~= speed then
		humanoid.WalkSpeed = speed
	end

	-- run animation: only while moving on the ground
	animations:play(if moving and grounded and mode.Animation then modeName else nil)

	-- the wider view stays through a jump, and goes back to normal when you stand still
	camera:setFieldOfView(if moving then mode.FieldOfView else Config.Modes.Walk.FieldOfView)
end

local function cleanUp()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	animations:destroy()
	camera:setFieldOfView(Config.Modes.Walk.FieldOfView)
end

table.insert(connections, RunService.Heartbeat:Connect(update))

-- a jump stops the run at once, without waiting for the feet to leave the floor
table.insert(connections, humanoid.StateChanged:Connect(function(_, state)
	if state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall then
		animations:play(nil)
	end
end))

humanoid.Died:Once(cleanUp)
