-- Shared tuning values. Keep gameplay balance in one place.
local GameConfig = {
	StartingResourceCapacity = 25,
	StartingPearls = 0,
	DefaultHarvestAmount = 3,
	HarvestPromptDistance = 12,
	HarvestPromptHoldDuration = 0.35,
	ShellHoldDuration = 1.1,
	HarvestCooldown = 0.45,
	HarvestToolName = "ReefCollector",
	SprintMultiplier = 1.4,

	ResourceTypes = { "Coral", "Algae", "Shell" },
	ResourceDisplayNames = {
		Coral = "Coral fragments",
		Algae = "Algae",
		Shell = "Shells",
	},
	ResourceSellValues = {
		Coral = 2,
		Algae = 4,
		Shell = 3,
	},
	VendorName = "ReefTrader",
	VendorPromptDistance = 12,
}
return GameConfig
