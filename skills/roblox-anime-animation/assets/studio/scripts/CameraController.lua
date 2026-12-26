-- CameraController (ModuleScript, child of MovementController)
-- Smoothly changes the camera's field of view.

local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local CameraController = {}
CameraController.__index = CameraController

function CameraController.new(tweenInfo: TweenInfo)
	return setmetatable({ _info = tweenInfo, _target = nil, _tween = nil }, CameraController)
end

function CameraController:setFieldOfView(fieldOfView: number)
	local camera = Workspace.CurrentCamera
	if not camera or self._target == fieldOfView then
		return
	end
	self._target = fieldOfView

	if self._tween then
		self._tween:Cancel()
	end
	self._tween = TweenService:Create(camera, self._info, { FieldOfView = fieldOfView })
	self._tween:Play()
end

function CameraController:destroy()
	if self._tween then
		self._tween:Cancel()
		self._tween = nil
	end
end

return CameraController
