-- Client entry point. This script only presents replicated player state.
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FishHUD"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "ResourcePanel"
panel.AnchorPoint = Vector2.new(0, 0)
panel.Position = UDim2.fromOffset(18, 18)
panel.Size = UDim2.fromOffset(230, 82)
panel.BackgroundColor3 = Color3.fromRGB(8, 35, 43)
panel.BackgroundTransparency = 0.12
panel.BorderSizePixel = 0
panel.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = panel

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(55, 170, 180)
stroke.Transparency = 0.25
stroke.Thickness = 1
stroke.Parent = panel

local title = Instance.new("TextLabel")
title.Name = "Title"
title.Position = UDim2.fromOffset(12, 7)
title.Size = UDim2.new(1, -24, 0, 22)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "REEF EXPLORER"
title.TextColor3 = Color3.fromRGB(150, 230, 225)
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local resources = Instance.new("TextLabel")
resources.Name = "Resources"
resources.Position = UDim2.fromOffset(12, 34)
resources.Size = UDim2.new(1, -24, 0, 20)
resources.BackgroundTransparency = 1
resources.Font = Enum.Font.GothamMedium
resources.TextColor3 = Color3.fromRGB(240, 250, 245)
resources.TextSize = 15
resources.TextXAlignment = Enum.TextXAlignment.Left
resources.Parent = panel

local pearls = Instance.new("TextLabel")
pearls.Name = "Pearls"
pearls.Position = UDim2.fromOffset(12, 55)
pearls.Size = UDim2.new(1, -24, 0, 18)
pearls.BackgroundTransparency = 1
pearls.Font = Enum.Font.Gotham
pearls.TextColor3 = Color3.fromRGB(255, 220, 140)
pearls.TextSize = 13
pearls.TextXAlignment = Enum.TextXAlignment.Left
pearls.Parent = panel

local function updateHud()
	local count = player:GetAttribute("ResourceCount") or 0
	local capacity = player:GetAttribute("ResourceCapacity") or 25
	local currency = player:GetAttribute("Pearls") or 0

	resources.Text = string.format("Reef material: %d / %d", count, capacity)
	pearls.Text = string.format("Pearls: %d", currency)
end

for _, attributeName in ipairs({ "ResourceCount", "ResourceCapacity", "Pearls" }) do
	player:GetAttributeChangedSignal(attributeName):Connect(updateHud)
end

updateHud()
