-- Session-only player progression for the first prototype.
-- Persistence will be added after the core loop is tested.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local PlayerDataService = {}
local initialized = false

local function createHarvestTool(parent)
	local tool = Instance.new("Tool")
	tool.Name = GameConfig.HarvestToolName
	tool.ToolTip = "Equip this tool to harvest algae."
	tool.RequiresHandle = true
	tool.CanBeDropped = false

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.35, 2, 0.35)
	handle.Color = Color3.fromRGB(65, 145, 135)
	handle.Material = Enum.Material.SmoothPlastic
	handle.CanCollide = false
	handle.CanTouch = false
	handle.CanQuery = false
	handle.Massless = true
	handle.Parent = tool

	tool.Parent = parent
	return tool
end

local function playerHasToolEquippedOrStored(player, backpack)
	local character = player.Character
	return backpack:FindFirstChild(GameConfig.HarvestToolName) ~= nil
		or (character and character:FindFirstChild(GameConfig.HarvestToolName) ~= nil)
end

local function giveHarvestTool(player)
	local backpack = player:WaitForChild("Backpack")
	local starterGear = player:WaitForChild("StarterGear")

	-- StarterGear keeps the tool available after the player respawns.
	local template = starterGear:FindFirstChild(GameConfig.HarvestToolName)
	if not template then
		template = createHarvestTool(starterGear)
	end

	-- StarterGear is copied to Backpack on spawn. Also cover players whose
	-- character already spawned before this service finished initializing.
	if not playerHasToolEquippedOrStored(player, backpack) then
		template:Clone().Parent = backpack
	end
end

local function initializePlayer(player)
	giveHarvestTool(player)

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
		task.spawn(initializePlayer, player)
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
