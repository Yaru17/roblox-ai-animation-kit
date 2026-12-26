-- PhaseDashServer (Script, parent: ServerScriptService)
-- Decides who may phase and for how long. Players can only ask; they never choose the group or the time.

local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local PHASING_GROUP = "Players"
local WALL_GROUP = "PhaseableWalls"

local COOLDOWN = 3
local DASH_TIME = 0.25
local MAX_PHASE_TIME = 1.1 -- dash 0.25 + extra 0.5 + room for a slow connection
local PHASE_TRANSPARENCY = 0.5

local remote = ReplicatedStorage:WaitForChild("PhaseDashEvent") :: RemoteEvent

---------------------------------------------------------------- collision groups
-- Creates the groups if they were not made in the editor, and makes sure the rule is right.

for _, name in { PHASING_GROUP, WALL_GROUP } do
	if not PhysicsService:IsCollisionGroupRegistered(name) then
		PhysicsService:RegisterCollisionGroup(name)
	end
end
PhysicsService:CollisionGroupSetCollidable(PHASING_GROUP, WALL_GROUP, false)
PhysicsService:CollisionGroupSetCollidable(PHASING_GROUP, "Default", true)

---------------------------------------------------------------- one record per player

type Phase = {
	character: Model,
	started: number,
	startCFrame: CFrame,
	oldLook: { [Instance]: number },
}

local lastDash: { [Player]: number } = {}
local active: { [Player]: Phase } = {}

local overlap = OverlapParams.new()
overlap.FilterType = Enum.RaycastFilterType.Exclude

local function isInsideWall(character: Model): boolean
	overlap.FilterDescendantsInstances = { character }
	for _, name in { "HumanoidRootPart", "Head" } do
		local bodyPart = character:FindFirstChild(name)
		if bodyPart then
			for _, part in Workspace:GetPartsInPart(bodyPart, overlap) do
				if part.CollisionGroup == WALL_GROUP then
					return true
				end
			end
		end
	end
	return false
end

local function setTrail(character: Model, enabled: boolean)
	local trail = character:FindFirstChild("PhaseTrail", true)
	if trail then
		trail.Enabled = enabled
	end
end

local function addTrail(character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not root then
		return
	end

	local top = Instance.new("Attachment")
	top.Name = "PhaseTrailTop"
	top.Position = Vector3.new(0, 1.8, 0)
	top.Parent = root

	local bottom = Instance.new("Attachment")
	bottom.Name = "PhaseTrailBottom"
	bottom.Position = Vector3.new(0, -2.4, 0)
	bottom.Parent = root

	local trail = Instance.new("Trail")
	trail.Name = "PhaseTrail"
	trail.Attachment0 = top
	trail.Attachment1 = bottom
	trail.Lifetime = 0.35
	trail.LightEmission = 0.8
	trail.FaceCamera = true
	trail.Color = ColorSequence.new(Color3.fromRGB(215, 170, 255), Color3.fromRGB(120, 30, 255))
	trail.Transparency = NumberSequence.new(0.2, 1)
	trail.Enabled = false
	trail.Parent = root
end

---------------------------------------------------------------- start and stop

local function stopPhase(player: Player)
	local phase = active[player]
	if not phase then
		return
	end
	active[player] = nil

	local character = phase.character
	if not character.Parent then
		return
	end

	-- last safety net: never switch collisions back on while the body is inside a wall
	if isInsideWall(character) then
		character:PivotTo(phase.startCFrame)
	end

	for item, transparency in phase.oldLook do
		if item.Parent then
			(item :: any).Transparency = transparency
		end
	end
	for _, part in character:GetDescendants() do
		if part:IsA("BasePart") then
			part.CollisionGroup = "Default"
		end
	end
	setTrail(character, false)
end

local function startPhase(player: Player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 or humanoid.Sit or active[player] then
		return
	end

	local now = os.clock()
	if now - (lastDash[player] or -math.huge) < COOLDOWN then
		return
	end
	lastDash[player] = now

	local phase: Phase = {
		character = character,
		started = now,
		startCFrame = character:GetPivot(),
		oldLook = {},
	}
	active[player] = phase

	for _, item in character:GetDescendants() do
		if item:IsA("BasePart") then
			item.CollisionGroup = PHASING_GROUP
		end
		-- decals too, or the face stays solid on a see-through head
		if (item:IsA("BasePart") or item:IsA("Decal")) and item.Transparency < PHASE_TRANSPARENCY then
			phase.oldLook[item] = item.Transparency
			item.Transparency = PHASE_TRANSPARENCY
		end
	end
	setTrail(character, true)

	remote:FireClient(player, "Approved")

	-- the server always ends it, even if the player never answers
	task.delay(MAX_PHASE_TIME, function()
		if active[player] == phase then
			stopPhase(player)
		end
	end)
end

---------------------------------------------------------------- events

remote.OnServerEvent:Connect(function(player, message)
	if message == "Start" then
		startPhase(player)
	elseif message == "Finish" then
		local phase = active[player]
		-- the server sees the character a moment late: wait for it to leave the wall
		while phase and active[player] == phase and (os.clock() - phase.started < DASH_TIME or isInsideWall(phase.character)) do
			task.wait()
		end
		if phase and active[player] == phase then
			stopPhase(player)
		end
	end
end)

local function onPlayerAdded(player: Player)
	player.CharacterAdded:Connect(function(character)
		active[player] = nil
		addTrail(character)
	end)
	if player.Character then
		addTrail(player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	task.spawn(onPlayerAdded, player)
end

Players.PlayerRemoving:Connect(function(player)
	active[player] = nil
	lastDash[player] = nil
end)
