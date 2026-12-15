-- Server entry point. This directory becomes the Server Script in Rojo.
local Services = script:WaitForChild("Services")
local PlayerDataService = require(Services:WaitForChild("PlayerDataService"))
local HarvestService = require(Services:WaitForChild("HarvestService"))
local VendorService = require(Services:WaitForChild("VendorService"))

PlayerDataService.Init()
HarvestService.Init(PlayerDataService)
VendorService.Init(PlayerDataService)
print("[Fish] Inventory, harvesting and reef vendor initialized.")
