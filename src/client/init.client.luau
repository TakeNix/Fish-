-- Lightweight prototype HUD, backpack and reef trader dialogue.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local GameConfig = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("GameConfig"))
local vendorEvent = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("VendorEvent")

-- Shift remains reserved for Roblox Shift Lock; sprint uses LeftControl / a mobile action button.
require(script:WaitForChild("SprintController"))

local gui = Instance.new("ScreenGui")
gui.Name = "FishHUD"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local function makeLabel(parent, name, text, size, position, textSize)
	local label = Instance.new("TextLabel")
	label.Name = name
	label.Size = size
	label.Position = position
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Gotham
	label.Text = text
	label.TextColor3 = Color3.fromRGB(235, 248, 245)
	label.TextSize = textSize or 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parent
	return label
end

local function makeButton(parent, name, text, size, position)
	local button = Instance.new("TextButton")
	button.Name = name
	button.Size = size
	button.Position = position
	button.BackgroundColor3 = Color3.fromRGB(25, 105, 105)
	button.BorderSizePixel = 0
	button.Font = Enum.Font.GothamBold
	button.Text = text
	button.TextColor3 = Color3.fromRGB(240, 255, 250)
	button.TextSize = 14
	button.Parent = parent
	return button
end

local hud = Instance.new("Frame")
hud.Name = "ResourcePanel"
hud.Position = UDim2.fromOffset(18, 18)
hud.Size = UDim2.fromOffset(250, 82)
hud.BackgroundColor3 = Color3.fromRGB(8, 35, 43)
hud.BackgroundTransparency = 0.1
hud.BorderSizePixel = 0
hud.Parent = gui
makeLabel(hud, "Title", "REEF EXPLORER", UDim2.new(1, -20, 0, 22), UDim2.fromOffset(12, 7), 14).Font = Enum.Font.GothamBold
local resourceLabel = makeLabel(hud, "Resources", "Backpack: 0 / 25", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 34), 15)
local pearlLabel = makeLabel(hud, "Pearls", "Pearls: 0", UDim2.new(1, -24, 0, 18), UDim2.fromOffset(12, 55), 13)

local backpackButton = makeButton(gui, "BackpackButton", "BACKPACK", UDim2.fromOffset(130, 38), UDim2.new(0, 18, 1, -56))
local inventory = Instance.new("Frame")
inventory.Name = "BackpackPanel"
inventory.Size = UDim2.fromOffset(260, 190)
inventory.Position = UDim2.new(0, 18, 1, -258)
inventory.BackgroundColor3 = Color3.fromRGB(7, 31, 39)
inventory.BorderSizePixel = 0
inventory.Visible = false
inventory.Parent = gui
makeLabel(inventory, "InventoryTitle", "YOUR BACKPACK", UDim2.new(1, -20, 0, 25), UDim2.fromOffset(12, 8), 15).Font = Enum.Font.GothamBold
local rows = {}
for index, resourceType in ipairs(GameConfig.ResourceTypes) do
	rows[resourceType] = makeLabel(inventory, resourceType, resourceType .. ": 0", UDim2.new(1, -24, 0, 24), UDim2.fromOffset(12, 34 + (index - 1) * 28), 14)
end
local capacityLabel = makeLabel(inventory, "Capacity", "Capacity: 0 / 25", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(12, 124), 12)
makeLabel(inventory, "Hint", "Trade materials with the Reef Trader.", UDim2.new(1, -24, 0, 30), UDim2.fromOffset(12, 150), 11).TextColor3 = Color3.fromRGB(150, 195, 190)

local dialogue = Instance.new("Frame")
dialogue.Name = "TraderDialogue"
dialogue.Size = UDim2.fromOffset(340, 190)
dialogue.AnchorPoint = Vector2.new(0.5, 0.5)
dialogue.Position = UDim2.fromScale(0.5, 0.5)
dialogue.BackgroundColor3 = Color3.fromRGB(7, 31, 39)
dialogue.BorderSizePixel = 0
dialogue.Visible = false
dialogue.Parent = gui
makeLabel(dialogue, "TraderTitle", "REEF TRADER", UDim2.new(1, -50, 0, 28), UDim2.fromOffset(16, 12), 17).Font = Enum.Font.GothamBold
local dialogueText = makeLabel(dialogue, "DialogueText", "Welcome, explorer. Bring me reef materials and I'll exchange them for pearls.", UDim2.new(1, -32, 0, 62), UDim2.fromOffset(16, 48), 14)
dialogueText.TextWrapped = true
local sellButton = makeButton(dialogue, "SellAllButton", "EXCHANGE ALL MATERIALS", UDim2.new(1, -32, 0, 38), UDim2.fromOffset(16, 116))
local closeButton = makeButton(dialogue, "CloseButton", "CLOSE", UDim2.fromOffset(90, 26), UDim2.new(1, -106, 1, -36))
backpackButton.MouseButton1Click:Connect(function() inventory.Visible = not inventory.Visible end)
closeButton.MouseButton1Click:Connect(function() dialogue.Visible = false end)
sellButton.MouseButton1Click:Connect(function()
	dialogueText.Text = "Processing your materials..."
	vendorEvent:FireServer("SellAll")
end)
vendorEvent.OnClientEvent:Connect(function(action, success, message)
	if action == "Open" then
		dialogueText.Text = "Welcome, explorer. I exchange coral, algae and shells for pearls. Choose when you're ready."
		dialogue.Visible = true
	elseif action == "Result" then
		dialogueText.Text = message or (success and "Trade complete." or "No trade.")
	end
end)

local function update()
	local total = player:GetAttribute("InventoryTotal") or player:GetAttribute("ResourceCount") or 0
	local capacity = player:GetAttribute("ResourceCapacity") or GameConfig.StartingResourceCapacity
	local pearls = player:GetAttribute("Pearls") or 0
	resourceLabel.Text = string.format("Backpack: %d / %d", total, capacity)
	pearlLabel.Text = string.format("Pearls: %d", pearls)
	capacityLabel.Text = string.format("Capacity: %d / %d", total, capacity)
	for _, resourceType in ipairs(GameConfig.ResourceTypes) do
		rows[resourceType].Text = string.format("%s: %d", GameConfig.ResourceDisplayNames[resourceType] or resourceType, player:GetAttribute("Inventory_" .. resourceType) or 0)
	end
end
for _, name in ipairs({"InventoryTotal", "ResourceCount", "ResourceCapacity", "Pearls", "Inventory_Coral", "Inventory_Algae", "Inventory_Shell"}) do
	player:GetAttributeChangedSignal(name):Connect(update)
end
update()
