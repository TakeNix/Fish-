-- Server entry point. This directory becomes the Server Script in Rojo.
local Services = script:WaitForChild("Services")
local PlayerDataService = require(Services:WaitForChild("PlayerDataService"))
local HarvestService = require(Services:WaitForChild("HarvestService"))
local VendorService = require(Services:WaitForChild("VendorService"))
local TestAreaService = require(Services:WaitForChild("TestAreaService"))
local MovementService = require(Services:WaitForChild("MovementService"))

PlayerDataService.Init()
HarvestService.Init(PlayerDataService)
VendorService.Init(PlayerDataService)
MovementService.Init()
TestAreaService.Init()
print("[Fish] Inventory, harvesting, vendor, movement and test area initialized.")
