-- Session-only player progression for the first prototype.
-- Persistence will be added after the core loop is tested.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local PlayerDataService = {}
local initialized = false

local function giveHarvestTool(player)
	local backpack = player:WaitForChild("Backpack")
	if backpack:FindFirstChild(GameConfig.HarvestToolName) then return end
	local tool = Instance.new("Tool")
	tool.Name = GameConfig.HarvestToolName
	tool.ToolTip = "Use this tool to gather algae and other attached resources."
	tool.RequiresHandle = true
	tool.CanBeDropped = false
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.35, 2, 0.35)
	handle.Color = Color3.fromRGB(65, 145, 135)
	handle.Material = Enum.Material.SmoothPlastic
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = tool
	tool.Parent = backpack
end

local function initializePlayer(player)
	task.spawn(giveHarvestTool, player)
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
