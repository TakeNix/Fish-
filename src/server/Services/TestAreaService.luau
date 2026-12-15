-- Creates a compact, clearly labeled test station. Safe to remove after prototyping.
local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local TestAreaService = {}
local AREA_NAME = "FishTestArea"
local CENTER = Vector3.new(0, 0, -52)

local function makePart(parent, name, size, position, color, material)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Position = position
	part.Anchored = true
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function addLabel(adornee, title, detail, color)
	local gui = Instance.new("BillboardGui")
	gui.Name = "TestObjectLabel"
	gui.Adornee = adornee
	gui.Size = UDim2.fromOffset(230, 76)
	gui.StudsOffset = Vector3.new(0, adornee.Size.Y * 0.5 + 2.2, 0)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 100
	gui.Parent = adornee

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.fromRGB(8, 28, 34)
	frame.BackgroundTransparency = 0.12
	frame.BorderSizePixel = 0
	frame.Parent = gui

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -12, 0, 30)
	titleLabel.Position = UDim2.fromOffset(6, 4)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Text = title
	titleLabel.TextColor3 = color
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.TextScaled = true
	titleLabel.Parent = frame

	local detailLabel = Instance.new("TextLabel")
	detailLabel.Size = UDim2.new(1, -12, 0, 34)
	detailLabel.Position = UDim2.fromOffset(6, 36)
	detailLabel.BackgroundTransparency = 1
	detailLabel.Text = detail
	detailLabel.TextColor3 = Color3.fromRGB(230, 245, 245)
	detailLabel.Font = Enum.Font.Gotham
	detailLabel.TextScaled = true
	detailLabel.TextWrapped = true
	detailLabel.Parent = frame
end

local function createResourceNode(parent, name, resourceType, mode, position, color, instruction)
	local node = makePart(parent, name, Vector3.new(5, 4, 5), position, color, Enum.Material.Slate)
	node:SetAttribute("ResourceType", resourceType)
	node:SetAttribute("Remaining", 100)
	node:SetAttribute("YieldPerHarvest", 3)
	node:SetAttribute("InteractionMode", mode)
	CollectionService:AddTag(node, "HarvestNode")
	addLabel(node, string.upper(resourceType), instruction, Color3.fromRGB(142, 255, 222))
	return node
end

function TestAreaService.Init()
	if Workspace:FindFirstChild(AREA_NAME) then return end

	local area = Instance.new("Model")
	area.Name = AREA_NAME
	area.Parent = Workspace

	makePart(area, "TestPlatform", Vector3.new(38, 1, 22), CENTER + Vector3.new(0, -0.5, 0),
		Color3.fromRGB(20, 58, 64), Enum.Material.Slate)

	local title = makePart(area, "TestAreaSign", Vector3.new(16, 1, 1), CENTER + Vector3.new(0, 5, -9),
		Color3.fromRGB(10, 45, 54), Enum.Material.Neon)
	title.CanCollide = false
	addLabel(title, "FISH - TEST AREA", "Three resource blocks • Backpack • Trader nearby", Color3.fromRGB(255, 230, 150))

	createResourceNode(area, "Test_Coral_Prompt", "Coral", "Prompt",
		CENTER + Vector3.new(-11, 2, 1), Color3.fromRGB(220, 112, 95), "PROMPT • press E to collect")
	createResourceNode(area, "Test_Algae_Tool", "Algae", "Tool",
		CENTER + Vector3.new(0, 2, 1), Color3.fromRGB(85, 170, 112), "TOOL • equip ReefCollector, then E")
	createResourceNode(area, "Test_Shell_Hold", "Shell", "Hold",
		CENTER + Vector3.new(11, 2, 1), Color3.fromRGB(190, 174, 137), "HOLD • keep E pressed to collect")

	print("[Fish] Test area created at", CENTER)
end

return TestAreaService
