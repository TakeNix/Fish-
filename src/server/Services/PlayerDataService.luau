-- Session-only inventory and player progression.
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

local function giveHarvestTool(player)
	local backpack = player:WaitForChild("Backpack")
	local starterGear = player:WaitForChild("StarterGear")
	local template = starterGear:FindFirstChild(GameConfig.HarvestToolName)
	if not template then template = createHarvestTool(starterGear) end
	local character = player.Character
	if not backpack:FindFirstChild(GameConfig.HarvestToolName)
		and not (character and character:FindFirstChild(GameConfig.HarvestToolName)) then
		template:Clone().Parent = backpack
	end
end

local function getTotal(player)
	local total = 0
	for _, resourceType in ipairs(GameConfig.ResourceTypes) do
		total += player:GetAttribute("Inventory_" .. resourceType) or 0
	end
	return total
end

local function refreshTotals(player)
	local total = getTotal(player)
	player:SetAttribute("ResourceCount", total) -- compatibility with the prototype HUD
	player:SetAttribute("InventoryTotal", total)
end

local function initializePlayer(player)
	for _, resourceType in ipairs(GameConfig.ResourceTypes) do
		local attributeName = "Inventory_" .. resourceType
		if player:GetAttribute(attributeName) == nil then player:SetAttribute(attributeName, 0) end
	end
	if player:GetAttribute("ResourceCapacity") == nil then
		player:SetAttribute("ResourceCapacity", GameConfig.StartingResourceCapacity)
	end
	if player:GetAttribute("Pearls") == nil then player:SetAttribute("Pearls", GameConfig.StartingPearls) end
	refreshTotals(player)
	task.spawn(giveHarvestTool, player)
end

function PlayerDataService.Init()
	if initialized then return end
	initialized = true
	Players.PlayerAdded:Connect(initializePlayer)
	for _, player in ipairs(Players:GetPlayers()) do task.spawn(initializePlayer, player) end
end

function PlayerDataService.AddResource(player, resourceType, amount)
	if not player or not player:IsDescendantOf(Players) then return 0 end
	if typeof(resourceType) ~= "string" or player:GetAttribute("Inventory_" .. resourceType) == nil then return 0 end
	local requested = math.max(0, math.floor(amount))
	local current = getTotal(player)
	local capacity = player:GetAttribute("ResourceCapacity") or GameConfig.StartingResourceCapacity
	local accepted = math.clamp(requested, 0, math.max(0, capacity - current))
	if accepted > 0 then
		local attributeName = "Inventory_" .. resourceType
		player:SetAttribute(attributeName, (player:GetAttribute(attributeName) or 0) + accepted)
		refreshTotals(player)
	end
	return accepted
end

function PlayerDataService.AddResources(player, amount)
	return PlayerDataService.AddResource(player, "Coral", amount)
end

function PlayerDataService.GetInventory(player)
	local inventory = {}
	for _, resourceType in ipairs(GameConfig.ResourceTypes) do
		inventory[resourceType] = player:GetAttribute("Inventory_" .. resourceType) or 0
	end
	return inventory, getTotal(player), player:GetAttribute("ResourceCapacity") or GameConfig.StartingResourceCapacity
end

function PlayerDataService.SellAll(player)
	if not player or not player:IsDescendantOf(Players) then return false, "Player unavailable.", 0 end
	local inventory = PlayerDataService.GetInventory(player)
	local earned = 0
	local sold = 0
	for _, resourceType in ipairs(GameConfig.ResourceTypes) do
		local amount = inventory[resourceType] or 0
		local unitValue = GameConfig.ResourceSellValues[resourceType] or 0
		if amount > 0 and unitValue > 0 then
			earned += amount * unitValue
			sold += amount
			player:SetAttribute("Inventory_" .. resourceType, 0)
		end
	end
	if sold == 0 then return false, "Your backpack is empty.", 0 end
	player:SetAttribute("Pearls", (player:GetAttribute("Pearls") or 0) + earned)
	refreshTotals(player)
	return true, string.format("Trade complete! %d items exchanged for %d pearls.", sold, earned), earned
end

return PlayerDataService
