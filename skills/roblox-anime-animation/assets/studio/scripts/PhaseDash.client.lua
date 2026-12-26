-- PhaseDash (LocalScript, parent: StarterPlayer > StarterCharacterScripts)
-- Press Q: ask the server for a dash. When it says yes, move, pass through walls, and get out safely.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local DASH_KEY = Enum.KeyCode.Q
local DASH_DISTANCE = 35
local DASH_TIME = 0.25
local MAX_EXTRA_TIME = 0.5 -- extra phasing if the dash ends inside a wall
local COOLDOWN = 3 -- only saves useless requests; the server has the real cooldown

local PHASING_GROUP = "Players"
local WALL_GROUP = "PhaseableWalls"

local character = script.Parent
local humanoid = character:WaitForChild("Humanoid") :: Humanoid
local root = character:WaitForChild("HumanoidRootPart") :: BasePart
local head = character:WaitForChild("Head") :: BasePart
local remote = ReplicatedStorage:WaitForChild("PhaseDashEvent") :: RemoteEvent
local AnimationLibrary = require(character:WaitForChild("AnimationLibrary"))

local dashTrack = AnimationLibrary.load(humanoid, "PhaseDash", Enum.AnimationPriority.Action3, false)

local connections: { RBXScriptConnection } = {}
local lastRequest = -math.huge
local dashing = false

local attachment = Instance.new("Attachment")
attachment.Name = "PhaseDashAttachment"
attachment.Parent = root

local mover = Instance.new("LinearVelocity")
mover.Attachment0 = attachment
mover.RelativeTo = Enum.ActuatorRelativeTo.World
mover.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
mover.MaxForce = math.huge
mover.Enabled = false
mover.Parent = root

---------------------------------------------------------------- helpers

local overlap = OverlapParams.new()
overlap.FilterType = Enum.RaycastFilterType.Exclude
overlap.FilterDescendantsInstances = { character }

local function isInsideWall(): boolean
	for _, bodyPart in { root, head } do
		for _, part in Workspace:GetPartsInPart(bodyPart, overlap) do
			if part.CollisionGroup == WALL_GROUP then
				return true
			end
		end
	end
	return false
end

-- The server sets this for everyone. Setting it here too means the wall opens (and closes)
-- on this player's screen at exactly the right moment, whatever the ping is.
local function setCollisionGroup(groupName: string)
	for _, part in character:GetDescendants() do
		if part:IsA("BasePart") then
			part.CollisionGroup = groupName
		end
	end
end

---------------------------------------------------------------- the dash

local function dash()
	dashing = true
	character:SetAttribute("Dashing", true)

	local look = root.CFrame.LookVector
	local direction = Vector3.new(look.X, 0, look.Z).Unit
	local startCFrame = root.CFrame

	setCollisionGroup(PHASING_GROUP)
	mover.VectorVelocity = direction * (DASH_DISTANCE / DASH_TIME)
	mover.Enabled = true
	if dashTrack then
		dashTrack:Play(0.03)
	end

	local started = os.clock()
	while os.clock() - started < DASH_TIME and humanoid.Health > 0 do
		RunService.Heartbeat:Wait()
	end

	-- Safety check: still inside a wall? Keep phasing and keep moving forward until clear.
	local extraStarted = os.clock()
	while humanoid.Health > 0 and isInsideWall() do
		if os.clock() - extraStarted > MAX_EXTRA_TIME then
			-- the wall is thicker than the dash can cross: go back to where it began
			character:PivotTo(startCFrame)
			break
		end
		RunService.Heartbeat:Wait()
	end

	mover.Enabled = false
	-- leave with normal walking speed instead of flying on
	root.AssemblyLinearVelocity = direction * humanoid.WalkSpeed
	setCollisionGroup("Default")
	character:SetAttribute("Dashing", nil)
	dashing = false
	remote:FireServer("Finish")
end

---------------------------------------------------------------- events

table.insert(connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or input.KeyCode ~= DASH_KEY then
		return
	end
	if dashing or humanoid.Sit or os.clock() - lastRequest < COOLDOWN then
		return
	end
	lastRequest = os.clock()
	remote:FireServer("Start")
end))

table.insert(connections, remote.OnClientEvent:Connect(function(message)
	if message == "Approved" and not dashing and humanoid.Health > 0 then
		dash()
	end
end))

humanoid.Died:Once(function()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	mover:Destroy()
	attachment:Destroy()
	if dashTrack then
		dashTrack:Stop(0)
	end
end)
