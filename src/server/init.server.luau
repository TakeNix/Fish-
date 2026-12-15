-- Server entry point. The init.server.luau file turns this directory into the Server Script.
-- Its sibling folders (including Services) are children of this Script, not of script.Parent.
local Services = script:WaitForChild("Services")

local PlayerDataService = require(Services:WaitForChild("PlayerDataService"))
local HarvestService = require(Services:WaitForChild("HarvestService"))

PlayerDataService.Init()
HarvestService.Init(PlayerDataService)

print("[Fish] Server systems initialized.")
