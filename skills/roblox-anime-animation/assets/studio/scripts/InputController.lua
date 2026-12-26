-- InputController (ModuleScript, child of MovementController)
-- Answers one question: which mode do the held keys ask for?

local UserInputService = game:GetService("UserInputService")

local InputController = {}

function InputController.getMode(config): string
	-- typing in chat must not start a run
	if UserInputService:GetFocusedTextBox() == nil then
		if UserInputService:IsKeyDown(config.SprintKey) then
			return "AnimeSprint"
		end
		if UserInputService:IsKeyDown(config.RunKey) then
			return "NormalRun"
		end
	end

	return if config.RunByDefault then "NormalRun" else "Walk"
end

return InputController
