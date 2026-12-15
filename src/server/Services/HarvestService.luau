-- Shared harvest handler for coral, algae, shells and future resource nodes.
-- Tag resource BaseParts with HarvestNode.
-- Attributes: ResourceType, Remaining, YieldPerHarvest, InteractionMode.
-- Modes: Prompt (quick), Hold (longer interaction), Tool (requires ReefCollector equipped).
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local HarvestService = {}
local initialized = false
local playerDataService
local lastHarvestAt = {}

local function getNumberAttribute(node, name, fallback)
	local value = node:GetAttribute(name)
	if typeof(value) ~= "number" or value ~= value then
		return fallback
	end
	return value
end

local function hasRequiredTool(player)
	local character = player.Character
	if not character then return false end
	local tool = character:FindFirstChild(GameConfig.HarvestToolName)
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

	local now = os.clock()
	local cooldown = getNumberAttribute(node, "HarvestCooldown", GameConfig.HarvestCooldown)
	local key = tostring(player.UserId) .. ":" .. node:GetDebugId()
	if lastHarvestAt[key] and now - lastHarvestAt[key] < cooldown then return end

	local remaining = getNumberAttribute(node, "Remaining", 100)
	if remaining <= 0 then return end
	local requested = math.max(0, math.floor(getNumberAttribute(node, "YieldPerHarvest", GameConfig.DefaultHarvestAmount)))
	if requested == 0 then return end

	local accepted = playerDataService.AddResources(player, math.min(requested, remaining))
	if accepted <= 0 then return end

	lastHarvestAt[key] = now
	local left = remaining - accepted
	node:SetAttribute("Remaining", left)
	local prompt = node:FindFirstChild("HarvestPrompt")
	if left <= 0 and prompt then prompt.Enabled = false end
end

local function attachHarvestPrompt(node)
	if not node:IsA("BasePart") then
		warn("[Fish] HarvestNode tag must be placed on a BasePart:", node:GetFullName())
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
	prompt.Triggered:Connect(function(player)
		harvest(player, node)
	end)
end

function HarvestService.Init(dataService)
	if initialized then return end
	initialized = true
	playerDataService = dataService
	for _, node in ipairs(CollectionService:GetTagged("HarvestNode")) do
		attachHarvestPrompt(node)
	end
	CollectionService:GetInstanceAddedSignal("HarvestNode"):Connect(attachHarvestPrompt)
	Players.PlayerRemoving:Connect(function(player)
		local prefix = tostring(player.UserId) .. ":"
		for key in pairs(lastHarvestAt) do
			if string.sub(key, 1, #prefix) == prefix then lastHarvestAt[key] = nil end
		end
	end)
end

return HarvestService
