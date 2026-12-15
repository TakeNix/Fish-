-- Server entry point. This directory becomes the Server Script in Rojo.
local Services = script:WaitForChild("Services")
local PlayerDataService = require(Services:WaitForChild("PlayerDataService"))
local HarvestService = require(Services:WaitForChild("HarvestService"))
local VendorService = require(Services:WaitForChild("VendorService"))
local TestAreaService = require(Services:WaitForChild("TestAreaService"))

PlayerDataService.Init()
HarvestService.Init(PlayerDataService)
VendorService.Init(PlayerDataService)
TestAreaService.Init()
print("[Fish] Inventory, harvesting, vendor and test area initialized.")
