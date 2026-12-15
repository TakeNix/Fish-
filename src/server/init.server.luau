-- Server entry point. The server owns player progression and harvesting rewards.
local Services = script.Parent:WaitForChild("Services")

local PlayerDataService = require(Services:WaitForChild("PlayerDataService"))
local HarvestService = require(Services:WaitForChild("HarvestService"))

PlayerDataService.Init()
HarvestService.Init(PlayerDataService)

print("[Fish] Server systems initialized.")
