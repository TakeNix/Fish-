-- Toggle sprint input. LeftControl is independent from Roblox Shift Lock.
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local sprintEvent = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SprintEvent")
local ACTION_NAME = "FishSprint"
local sprinting = false

local function setSprinting(enabled)
	if sprinting == enabled then
		return
	end

	sprinting = enabled
	sprintEvent:FireServer(sprinting)
end

local function handleSprint(_, inputState)
	-- Toggle only on press. Releasing Control does not cancel sprint.
	if inputState == Enum.UserInputState.Begin then
		setSprinting(not sprinting)
	end

	return Enum.ContextActionResult.Sink
end

-- LeftControl toggles sprint; LeftShift remains available for Shift Lock.
-- The same action creates a tap-to-toggle button on touch devices.
ContextActionService:BindAction(ACTION_NAME, handleSprint, true, Enum.KeyCode.LeftControl)
ContextActionService:SetTitle(ACTION_NAME, "RUN")
ContextActionService:SetDescription(ACTION_NAME, "Tap to toggle sprint")
ContextActionService:SetPosition(ACTION_NAME, UDim2.new(1, -118, 1, -190))

local player = Players.LocalPlayer
player.CharacterRemoving:Connect(function()
	setSprinting(false)
end)

player.CharacterAdded:Connect(function()
	-- Ensure the next character starts in the normal movement state.
	setSprinting(false)
end)

return true
