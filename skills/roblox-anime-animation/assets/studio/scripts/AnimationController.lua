-- AnimationController (ModuleScript, child of MovementController)
-- Loads the two run animations and makes sure only one of them plays at a time.

local AnimationController = {}
AnimationController.__index = AnimationController

function AnimationController.new(humanoid: Humanoid, library, config)
	local self = setmetatable({}, AnimationController)
	self._config = config
	self._tracks = {}
	self._current = nil

	for modeName, mode in config.Modes do
		if mode.Animation then
			self._tracks[modeName] = library.load(humanoid, mode.Animation, mode.Priority, true)
		end
	end

	return self
end

-- modeName = "NormalRun", "AnimeSprint", or nil for no run animation
function AnimationController:play(modeName: string?)
	local nextTrack = if modeName then self._tracks[modeName] else nil
	if nextTrack == self._current and (nextTrack == nil or nextTrack.IsPlaying) then
		return
	end

	if self._current and self._current ~= nextTrack then
		-- run to sprint blends; stopping and jumping cut at once
		self._current:Stop(if nextTrack then self._config.FadeIn else self._config.FadeOut)
	end

	self._current = nextTrack
	if nextTrack then
		nextTrack:Play(self._config.FadeIn)
	end
end

function AnimationController:destroy()
	for _, track in self._tracks do
		track:Stop(0)
		track:Destroy()
	end
	table.clear(self._tracks)
	self._current = nil
end

return AnimationController
