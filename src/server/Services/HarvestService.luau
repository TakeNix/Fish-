-- Harvestable world objects are BaseParts tagged "HarvestNode".
-- Supported attributes: ResourceType (string), Remaining (number), YieldPerHarvest (number).
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local HarvestService = {}
local initialized = false
local playerDataService

local function attachHarvestPrompt(node)
	if not node:IsA("BasePart") then
		warn("[Fish] HarvestNode tag must be placed on a BasePart:", node:GetFullName())
		return
	end

	if node:FindFirstChild("HarvestPrompt") then
		return
	end

	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "HarvestPrompt"
	prompt.ActionText = "Collect"
	prompt.ObjectText = node:GetAttribute("ResourceType") or "Reef material"
	prompt.HoldDuration = GameConfig.HarvestPromptHoldDuration
	prompt.MaxActivationDistance = GameConfig.HarvestPromptDistance
	prompt.RequiresLineOfSight = false
	prompt.Parent = node

	prompt.Triggered:Connect(function(player)
		if not node:IsDescendantOf(workspace) then
			return
		end

		-- Validate proximity on the server instead of trusting the client.
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not root or (root.Position - node.Position).Magnitude > GameConfig.HarvestPromptDistance + 2 then
			return
		end

		local remaining = node:GetAttribute("Remaining")
		if typeof(remaining) ~= "number" or remaining ~= remaining then
			remaining = 100
		end
		if remaining <= 0 then
			return
		end

		local requested = node:GetAttribute("YieldPerHarvest")
		if typeof(requested) ~= "number" or requested ~= requested then
			requested = GameConfig.DefaultHarvestAmount
		end
		requested = math.max(0, math.floor(requested))
		if requested == 0 then
			return
		end

		local accepted = playerDataService.AddResources(player, math.min(requested, remaining))
		if accepted <= 0 then
			return
		end

		node:SetAttribute("Remaining", remaining - accepted)
		if remaining - accepted <= 0 then
			prompt.Enabled = false
		end
	end)
end

function HarvestService.Init(dataService)
	if initialized then
		return
	end
	initialized = true
	playerDataService = dataService

	for _, node in ipairs(CollectionService:GetTagged("HarvestNode")) do
		attachHarvestPrompt(node)
	end

	CollectionService:GetInstanceAddedSignal("HarvestNode"):Connect(attachHarvestPrompt)
end

return HarvestService
