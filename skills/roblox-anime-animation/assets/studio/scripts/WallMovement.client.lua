-- WallMovement (LocalScript, parent: StarterPlayer > StarterCharacterScripts)
-- Wall run (hold W beside a wall in the air) and wall jump (Space while touching a wall).

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local WALL_DISTANCE = 3.5
local MAX_WALL_SLOPE = 0.3 -- 0 = only perfectly vertical walls

local GRAVITY_CANCELLED = 0.85 -- 0.85 = the wall run feels 15% of normal gravity
local MAX_WALL_RUN_TIME = 1.6
local MIN_WALL_RUN_SPEED = 6
local START_FALL_SPEED = -4 -- a fast fall is softened to this when the run starts

local WALL_JUMP_AWAY = 42
local WALL_JUMP_UP = 52
local WALL_JUMP_HOLD = 0.2 -- seconds the launch direction is protected from the movement keys
local WALL_COOLDOWN = 0.35
local ALLOW_SAME_WALL_CLIMB = false -- true = the same flat wall can be jumped again after the cooldown

local character = script.Parent
local humanoid = character:WaitForChild("Humanoid") :: Humanoid
local root = character:WaitForChild("HumanoidRootPart") :: BasePart
local AnimationLibrary = require(character:WaitForChild("AnimationLibrary"))

local Priority = Enum.AnimationPriority
local runTracks = {
	Left = AnimationLibrary.load(humanoid, "WallRunLeft", Priority.Action2, true),
	Right = AnimationLibrary.load(humanoid, "WallRunRight", Priority.Action2, true),
}
local wallJumpTrack = AnimationLibrary.load(humanoid, "WallJump", Priority.Action3, false)

local connections: { RBXScriptConnection } = {}

---------------------------------------------------------------- physics movers

local attachment = Instance.new("Attachment")
attachment.Name = "WallMovementAttachment"
attachment.Parent = root

-- pushes up against gravity during a wall run
local antiGravity = Instance.new("VectorForce")
antiGravity.Attachment0 = attachment
antiGravity.RelativeTo = Enum.ActuatorRelativeTo.World
antiGravity.ApplyAtCenterOfMass = true
antiGravity.Enabled = false
antiGravity.Parent = root

-- holds only the sideways launch of a wall jump; up and down stay free for gravity
local launch = Instance.new("LinearVelocity")
launch.Attachment0 = attachment
launch.RelativeTo = Enum.ActuatorRelativeTo.World
launch.VelocityConstraintMode = Enum.VelocityConstraintMode.Plane
launch.PrimaryTangentAxis = Vector3.xAxis
launch.SecondaryTangentAxis = Vector3.zAxis
launch.MaxForce = math.huge
launch.Enabled = false
launch.Parent = root

---------------------------------------------------------------- finding walls

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.FilterDescendantsInstances = { character }
rayParams.RespectCanCollide = true

local function castWall(direction: Vector3): RaycastResult?
	local result = Workspace:Raycast(root.Position, direction * WALL_DISTANCE, rayParams)
	if result and math.abs(result.Normal.Y) <= MAX_WALL_SLOPE then
		return result
	end
	return nil
end

local function findWalls()
	local right = root.CFrame.RightVector
	return {
		Left = castWall(-right),
		Right = castWall(right),
		Front = castWall(root.CFrame.LookVector),
	}
end

local function nearestWall(walls): RaycastResult?
	local nearest = nil
	for _, result in walls do
		if not nearest or result.Distance < nearest.Distance then
			nearest = result
		end
	end
	return nearest
end

---------------------------------------------------------------- one-wall rules

local lastJumpTimes = setmetatable({}, { __mode = "k" }) -- [wall part] = time of the last wall jump
local lastWall: Instance? = nil
local lastNormal = Vector3.zero

local function canJumpFrom(wall: RaycastResult): boolean
	if os.clock() - (lastJumpTimes[wall.Instance] or -math.huge) < WALL_COOLDOWN then
		return false
	end
	-- the same face twice in a row is climbing; the other side of the part is allowed
	local sameFace = wall.Instance == lastWall and wall.Normal:Dot(lastNormal) > 0.95
	return ALLOW_SAME_WALL_CLIMB or not sameFace
end

---------------------------------------------------------------- wall run

local runSide: string? = nil
local runStarted = 0
local runSpent = false -- one wall run per wall; touching the ground or a wall jump gives it back

local function stopWallRun()
	if not runSide then
		return
	end
	if runTracks[runSide] then
		runTracks[runSide]:Stop(0.1)
	end
	runSide = nil
	runSpent = true
	antiGravity.Enabled = false
	character:SetAttribute("WallRunning", nil)
end

local function startWallRun(side: string)
	runSide = side
	runStarted = os.clock()

	antiGravity.Force = Vector3.yAxis * root.AssemblyMass * Workspace.Gravity * GRAVITY_CANCELLED
	antiGravity.Enabled = true

	local velocity = root.AssemblyLinearVelocity
	root.AssemblyLinearVelocity = Vector3.new(velocity.X, math.max(velocity.Y, START_FALL_SPEED), velocity.Z)

	if runTracks[side] then
		runTracks[side]:Play(0.1)
	end
	character:SetAttribute("WallRunning", true)
end

local function wantsWallRun(): boolean
	if UserInputService:GetFocusedTextBox() or not UserInputService:IsKeyDown(Enum.KeyCode.W) then
		return false
	end
	-- moving forward: real speed in the direction the character faces
	return humanoid.MoveDirection.Magnitude > 0
		and root.AssemblyLinearVelocity:Dot(root.CFrame.LookVector) > MIN_WALL_RUN_SPEED
end

---------------------------------------------------------------- wall jump

local launchId = 0

local function wallJump(wall: RaycastResult)
	stopWallRun()
	runSpent = false
	lastJumpTimes[wall.Instance] = os.clock()
	lastWall = wall.Instance
	lastNormal = wall.Normal

	local away = Vector3.new(wall.Normal.X, 0, wall.Normal.Z).Unit

	-- face the new direction, and keep AutoRotate from turning the character straight back
	humanoid.AutoRotate = false
	root.CFrame = CFrame.lookAt(root.Position, root.Position + away)
	root.AssemblyLinearVelocity = away * WALL_JUMP_AWAY + Vector3.yAxis * WALL_JUMP_UP

	launch.PlaneVelocity = Vector2.new(away.X, away.Z) * WALL_JUMP_AWAY
	launch.Enabled = true
	if wallJumpTrack then
		wallJumpTrack:Play(0.05)
	end

	launchId += 1
	local id = launchId
	task.delay(WALL_JUMP_HOLD, function()
		if id == launchId then
			launch.Enabled = false
			humanoid.AutoRotate = true
		end
	end)
end

---------------------------------------------------------------- events

table.insert(connections, RunService.Heartbeat:Connect(function()
	local inAir = humanoid.FloorMaterial == Enum.Material.Air
	if not inAir then
		runSpent = false
		lastWall = nil
	end

	if character:GetAttribute("Dashing") and launch.Enabled then
		launch.Enabled = false -- a dash replaces the launch
		humanoid.AutoRotate = true
	end

	if not inAir or character:GetAttribute("Dashing") or humanoid.Sit then
		stopWallRun()
		character:SetAttribute("CanWallJump", nil)
		return
	end

	local walls = findWalls()
	local nearest = nearestWall(walls)
	-- JumpController reads this, so one press of Space is never two jumps
	character:SetAttribute("CanWallJump", if nearest and canJumpFrom(nearest) then true else nil)

	if runSide then
		local timedOut = os.clock() - runStarted > MAX_WALL_RUN_TIME
		if timedOut or not walls[runSide] or not wantsWallRun() then
			stopWallRun()
		end
	elseif not runSpent and not launch.Enabled and wantsWallRun() then
		if walls.Left then
			startWallRun("Left")
		elseif walls.Right then
			startWallRun("Right")
		end
	end
end))

table.insert(connections, UserInputService.InputBegan:Connect(function(input)
	if input.KeyCode ~= Enum.KeyCode.Space or UserInputService:GetFocusedTextBox() then
		return
	end
	-- the attribute was set on the last frame, so both scripts agree on what this press means
	if not character:GetAttribute("CanWallJump") or humanoid.FloorMaterial ~= Enum.Material.Air then
		return
	end
	local wall = nearestWall(findWalls())
	if wall and canJumpFrom(wall) then
		wallJump(wall)
	end
end))

humanoid.Died:Once(function()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	stopWallRun()
	launchId += 1
	attachment:Destroy()
	antiGravity:Destroy()
	launch:Destroy()
	character:SetAttribute("CanWallJump", nil)
	if wallJumpTrack then
		wallJumpTrack:Stop(0)
	end
end)
