-- Config (ModuleScript, child of MovementController)
-- Speeds, keys and camera. Animation IDs live in AnimationLibrary.

local Config = {}

-- Keys (hold). If both are held, the sprint wins.
Config.RunKey = Enum.KeyCode.LeftControl
Config.SprintKey = Enum.KeyCode.LeftShift

-- true = the character runs without holding a key (walking is then never used)
Config.RunByDefault = false

Config.Modes = {
	Walk = {
		WalkSpeed = 12,
		FieldOfView = 70,
		-- no Animation: Roblox's own Animate script plays the walk
	},
	NormalRun = {
		WalkSpeed = 20,
		FieldOfView = 76,
		Animation = "NormalRun",
		Priority = Enum.AnimationPriority.Movement,
	},
	AnimeSprint = {
		WalkSpeed = 36,
		FieldOfView = 88,
		Animation = "AnimeSprint",
		Priority = Enum.AnimationPriority.Action,
	},
}

Config.FadeIn = 0.12 -- seconds to blend into a run
Config.FadeOut = 0 -- 0 = stops immediately when you stop or jump

Config.CameraTween = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

return Config
