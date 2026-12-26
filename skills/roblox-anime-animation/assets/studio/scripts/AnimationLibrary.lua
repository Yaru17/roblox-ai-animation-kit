-- AnimationLibrary (ModuleScript, parent: StarterPlayer > StarterCharacterScripts)
-- The ONE place for every animation ID. All movement scripts load through here.
-- R6 and R15 need different animations: an R6 animation does not move an R15 body.
-- Fill in the row for your rig; the script checks the character and picks the right row.

local IDS = {
	R6 = {
		NormalRun = "rbxassetid://NORMAL_RUN_ID",
		AnimeSprint = "rbxassetid://ANIME_RUN_ID",
		Jump = "rbxassetid://JUMP_ID",
		DoubleJump = "rbxassetid://DOUBLE_JUMP_ID",
		Landing = "rbxassetid://LANDING_ID",
		WallRunLeft = "rbxassetid://WALL_RUN_LEFT_ID",
		WallRunRight = "rbxassetid://WALL_RUN_RIGHT_ID",
		WallJump = "rbxassetid://WALL_JUMP_ID",
		PhaseDash = "rbxassetid://PHASE_DASH_ID",
	},
	R15 = {
		NormalRun = "rbxassetid://NORMAL_RUN_ID",
		AnimeSprint = "rbxassetid://ANIME_RUN_ID",
		Jump = "rbxassetid://JUMP_ID",
		DoubleJump = "rbxassetid://DOUBLE_JUMP_ID",
		Landing = "rbxassetid://LANDING_ID",
		WallRunLeft = "rbxassetid://WALL_RUN_LEFT_ID",
		WallRunRight = "rbxassetid://WALL_RUN_RIGHT_ID",
		WallJump = "rbxassetid://WALL_JUMP_ID",
		PhaseDash = "rbxassetid://PHASE_DASH_ID",
	},
}

-- Before you upload anything: put the "AnimePack" folder in ReplicatedStorage. In Studio playtests the
-- script then plays those R6 clips directly. A published game always needs the real IDs above.
local TEST_CLIPS = {
	NormalRun = "NormalRun", AnimeSprint = "AnimeSprint", Jump = "Jump", DoubleJump = "DoubleJump", Landing = "Landing",
	WallRunLeft = "WallRunLeft", WallRunRight = "WallRunRight", WallJump = "WallJump", PhaseDash = "PhaseDash",
}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AnimationLibrary = {}

local function testId(humanoid: Humanoid, name: string): string?
	if not RunService:IsStudio() or humanoid.RigType ~= Enum.HumanoidRigType.R6 then
		return nil
	end
	local folder = ReplicatedStorage:FindFirstChild("AnimePack")
	local clip = folder and folder:FindFirstChild(TEST_CLIPS[name])
	if not clip then
		return nil
	end
	return game:GetService("KeyframeSequenceProvider"):RegisterKeyframeSequence(clip)
end

-- Returns an AnimationTrack, or nil (with a warning) when there is no ID and no test clip,
-- so the movement itself can be tested before the animations exist.
function AnimationLibrary.load(humanoid: Humanoid, name: string, priority: Enum.AnimationPriority, looped: boolean): AnimationTrack?
	local id: string? = IDS[humanoid.RigType.Name][name]
	if not string.match(id :: string, "%d+$") then
		id = testId(humanoid, name)
	end
	if not id then
		warn(`[Movement] No {humanoid.RigType.Name} animation ID for {name} yet. Add it in AnimationLibrary.`)
		return nil
	end

	local animation = Instance.new("Animation")
	animation.Name = name
	animation.AnimationId = id :: string

	local animator = humanoid:WaitForChild("Animator") :: Animator
	local track = animator:LoadAnimation(animation)
	track.Priority = priority
	track.Looped = looped
	return track
end

return AnimationLibrary
