-- Server-authoritative harvesting for tagged reef nodes.
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local HarvestService = {}
local initialized = false
local playerDataService
local lastHarvestAt = {}

local function numberAttribute(node, name, fallback)
	local value = node:GetAttribute(name)
	if typeof(value) ~= "number" or value ~= value then return fallback end
	return value
end

local function hasRequiredTool(player)
	local character = player.Character
	local tool = character and character:FindFirstChild(GameConfig.HarvestToolName)
	return tool ~= nil and tool:IsA("Tool")
end

local function harvest(player, node)
	if not node:IsA("BasePart") or not node:IsDescendantOf(workspace) then return end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or (root.Position - node.Position).Magnitude > GameConfig.HarvestPromptDistance + 2 then return end
	local mode = node:GetAttribute("InteractionMode") or "Prompt"
	if mode == "Tool" and not hasRequiredTool(player) then return end
	if mode ~= "Prompt" and mode ~= "Hold" and mode ~= "Tool" then return end
	local resourceType = node:GetAttribute("ResourceType") or "Coral"
	if not table.find(GameConfig.ResourceTypes, resourceType) then return end

	local now = os.clock()
	local cooldown = numberAttribute(node, "HarvestCooldown", GameConfig.HarvestCooldown)
	local playerTimes = lastHarvestAt[player] or {}
	lastHarvestAt[player] = playerTimes
	if playerTimes[node] and now - playerTimes[node] < cooldown then return end

	local remaining = numberAttribute(node, "Remaining", 100)
	local requested = math.max(0, math.floor(numberAttribute(node, "YieldPerHarvest", GameConfig.DefaultHarvestAmount)))
	if remaining <= 0 or requested <= 0 then return end
	local accepted = playerDataService.AddResource(player, resourceType, math.min(requested, remaining))
	if accepted <= 0 then return end
	playerTimes[node] = now
	local left = remaining - accepted
	node:SetAttribute("Remaining", left)
	local prompt = node:FindFirstChild("HarvestPrompt")
	if left <= 0 and prompt then prompt.Enabled = false end
end

local function attachHarvestPrompt(node)
	if not node:IsA("BasePart") then
		warn("[Fish] HarvestNode tag must be on a BasePart:", node:GetFullName())
		return
	end
	if node:FindFirstChild("HarvestPrompt") then return end
	local mode = node:GetAttribute("InteractionMode") or "Prompt"
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "HarvestPrompt"
	prompt.ActionText = mode == "Tool" and "Harvest with tool" or "Collect"
	prompt.ObjectText = node:GetAttribute("ResourceType") or "Reef material"
	prompt.HoldDuration = mode == "Hold" and GameConfig.ShellHoldDuration or GameConfig.HarvestPromptHoldDuration
	prompt.MaxActivationDistance = GameConfig.HarvestPromptDistance
	prompt.RequiresLineOfSight = false
	prompt.Parent = node
	prompt.Triggered:Connect(function(player) harvest(player, node) end)
end

function HarvestService.Init(dataService)
	if initialized then return end
	initialized = true
	playerDataService = dataService
	for _, node in ipairs(CollectionService:GetTagged("HarvestNode")) do attachHarvestPrompt(node) end
	CollectionService:GetInstanceAddedSignal("HarvestNode"):Connect(attachHarvestPrompt)
	Players.PlayerRemoving:Connect(function(player) lastHarvestAt[player] = nil end)
end
return HarvestService
