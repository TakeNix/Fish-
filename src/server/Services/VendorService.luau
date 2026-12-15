-- Creates a simple coral reef trader and handles secure all-inventory sales.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))

local VendorService = {}
local initialized = false
local playerDataService
local lastRequest = {}

local remotes = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage
local vendorEvent = remotes:FindFirstChild("VendorEvent") or Instance.new("RemoteEvent")
vendorEvent.Name = "VendorEvent"
vendorEvent.Parent = remotes

local function createPart(parent, name, size, position, color, material)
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

local function createVendor()
	local existing = Workspace:FindFirstChild(GameConfig.VendorName)
	if existing then return existing end
	local model = Instance.new("Model")
	model.Name = GameConfig.VendorName
	local base = createPart(model, "CoralCounter", Vector3.new(8, 2, 3), Vector3.new(0, 1, -22), Color3.fromRGB(26, 105, 104), Enum.Material.Slate)
	local body = createPart(model, "CoralMerchantBody", Vector3.new(2, 3, 1.5), Vector3.new(0, 3.5, -22), Color3.fromRGB(235, 133, 93))
	local head = createPart(model, "CoralMerchantHead", Vector3.new(2.1, 2.1, 2.1), Vector3.new(0, 6, -22), Color3.fromRGB(235, 184, 139))
	local sign = createPart(model, "VendorSign", Vector3.new(5, 1.2, 0.25), Vector3.new(0, 7.8, -22), Color3.fromRGB(10, 55, 60), Enum.Material.Neon)
	sign.CanCollide = false
	local face = Instance.new("BillboardGui")
	face.Name = "VendorLabel"
	face.Size = UDim2.fromOffset(220, 48)
	face.StudsOffset = Vector3.new(0, 1.1, 0)
	face.AlwaysOnTop = true
	face.Parent = head
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Text = "REEF TRADER"
	label.TextColor3 = Color3.fromRGB(190, 255, 238)
	label.TextStrokeTransparency = 0.35
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Parent = face
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "TalkToTrader"
	prompt.ActionText = "Talk"
	prompt.ObjectText = "Coral Trader"
	prompt.HoldDuration = 0.25
	prompt.MaxActivationDistance = GameConfig.VendorPromptDistance
	prompt.RequiresLineOfSight = false
	prompt.Parent = base
	prompt.Triggered:Connect(function(player)
		vendorEvent:FireClient(player, "Open")
	end)
	model.PrimaryPart = base
	model.Parent = Workspace
	return model
end

local function isNearVendor(player)
	local model = Workspace:FindFirstChild(GameConfig.VendorName)
	local base = model and model:FindFirstChild("CoralCounter")
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	return base and root and (root.Position - base.Position).Magnitude <= GameConfig.VendorPromptDistance + 3
end

function VendorService.Init(dataService)
	if initialized then return end
	initialized = true
	playerDataService = dataService
	createVendor()
	vendorEvent.OnServerEvent:Connect(function(player, action)
		if action ~= "SellAll" or not isNearVendor(player) then return end
		local now = os.clock()
		if lastRequest[player] and now - lastRequest[player] < 1 then return end
		lastRequest[player] = now
		local success, message = playerDataService.SellAll(player)
		vendorEvent:FireClient(player, "Result", success, message)
	end)
	Players.PlayerRemoving:Connect(function(player) lastRequest[player] = nil end)
end
return VendorService
