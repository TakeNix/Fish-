-- Client input for sprint. Shift remains reserved for Roblox's built-in Shift Lock.
local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local sprintEvent = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("SprintEvent")
local ACTION_NAME = "FishSprint"
local sprinting = false

local function setSprinting(enabled)
	if sprinting == enabled then
		return
	end

	sprinting = enabled
	sprintEvent:FireServer(enabled)
end

local function handleSprint(_, inputState)
	if inputState == Enum.UserInputState.Begin then
		setSprinting(true)
	elseif inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
		setSprinting(false)
	end

	return Enum.ContextActionResult.Sink
end

-- LeftControl is intentionally separate from Shift Lock (LeftShift).
-- ContextActionService also creates a touch button for mobile players.
ContextActionService:BindAction(ACTION_NAME, handleSprint, true, Enum.KeyCode.LeftControl)
ContextActionService:SetTitle(ACTION_NAME, "RUN")
ContextActionService:SetDescription(ACTION_NAME, "Hold to sprint")
ContextActionService:SetPosition(ACTION_NAME, UDim2.new(1, -118, 1, -190))

local player = game:GetService("Players").LocalPlayer
player.CharacterRemoving:Connect(function()
	setSprinting(false)
end)

return true
