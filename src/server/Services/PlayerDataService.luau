-- Session-only player progression for the first prototype.
-- Persistence will be added after the core loop is tested.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local PlayerDataService = {}
local initialized = false

local function initializePlayer(player)
	if player:GetAttribute("ResourceCount") == nil then
		player:SetAttribute("ResourceCount", 0)
	end
	if player:GetAttribute("ResourceCapacity") == nil then
		player:SetAttribute("ResourceCapacity", GameConfig.StartingResourceCapacity)
	end
	if player:GetAttribute("Pearls") == nil then
		player:SetAttribute("Pearls", GameConfig.StartingPearls)
	end
end

function PlayerDataService.Init()
	if initialized then
		return
	end
	initialized = true

	Players.PlayerAdded:Connect(initializePlayer)
	for _, player in ipairs(Players:GetPlayers()) do
		initializePlayer(player)
	end
end

function PlayerDataService.AddResources(player, amount)
	if not player or not player:IsDescendantOf(Players) then
		return 0
	end

	local current = player:GetAttribute("ResourceCount") or 0
	local capacity = player:GetAttribute("ResourceCapacity") or GameConfig.StartingResourceCapacity
	local accepted = math.clamp(math.floor(amount), 0, math.max(0, capacity - current))

	if accepted > 0 then
		player:SetAttribute("ResourceCount", current + accepted)
	end

	return accepted
end

return PlayerDataService
