-- Server-authoritative sprint speed handling.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local MovementService = {}
local DEFAULT_WALK_SPEED = 16

local function getSprintEvent()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	if not remotes then
		remotes = Instance.new("Folder")
		remotes.Name = "Remotes"
		remotes.Parent = ReplicatedStorage
	end

	local event = remotes:FindFirstChild("SprintEvent")
	if not event then
		event = Instance.new("RemoteEvent")
		event.Name = "SprintEvent"
		event.Parent = remotes
	end

	return event
end

local function setupCharacter(player, character)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid then
		return
	end

	local baseSpeed = humanoid:GetAttribute("BaseWalkSpeed")
	if typeof(baseSpeed) ~= "number" then
		baseSpeed = DEFAULT_WALK_SPEED
		humanoid:SetAttribute("BaseWalkSpeed", baseSpeed)
	end

	humanoid.WalkSpeed = baseSpeed
	player:SetAttribute("IsSprinting", false)
end

function MovementService.Init()
	local sprintEvent = getSprintEvent()

	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function(character)
			setupCharacter(player, character)
		end)

		if player.Character then
			task.spawn(setupCharacter, player, player.Character)
		end
	end)

	for _, player in ipairs(Players:GetPlayers()) do
		player.CharacterAdded:Connect(function(character)
			setupCharacter(player, character)
		end)

		if player.Character then
			task.spawn(setupCharacter, player, player.Character)
		end
	end

	sprintEvent.OnServerEvent:Connect(function(player, enabled)
		if typeof(enabled) ~= "boolean" then
			return
		end

		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			return
		end

		local baseSpeed = humanoid:GetAttribute("BaseWalkSpeed")
		if typeof(baseSpeed) ~= "number" then
			baseSpeed = DEFAULT_WALK_SPEED
			humanoid:SetAttribute("BaseWalkSpeed", baseSpeed)
		end

		local sprinting = enabled == true
		humanoid.WalkSpeed = sprinting and baseSpeed * GameConfig.SprintMultiplier or baseSpeed
		player:SetAttribute("IsSprinting", sprinting)
	end)
end

return MovementService
