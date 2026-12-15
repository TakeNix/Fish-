# Fish-

A submarine exploration and collection prototype built with Luau and Rojo.

## Current playable systems

- Server-authoritative harvesting for Coral, Algae and Shell resources.
- A categorized backpack with a shared capacity.
- An automatically delivered ReefCollector tool for Tool-mode algae nodes.
- A Reef Trader NPC with a dialogue and a sell-all exchange for Pearls.
- A compact test area with three preconfigured, floating-labeled resource blocks.
- A lightweight HUD and backpack window. This is temporary prototype UI and can be replaced later.

## Quick test area

When the server starts, it automatically creates a model named `FishTestArea` in Workspace, near the Reef Trader. The blocks already have the required CollectionService tag and Attributes, so you do not need to create or configure them manually.

- **CORAL (red):** press the interaction key once.
- **ALGAE (green):** equip `ReefCollector` first, then interact.
- **SHELL (sand):** hold the interaction key until the prompt completes.

Each block has a floating label explaining its test. Open BACKPACK to check the collected quantities. The Reef Trader is nearby; use its Talk prompt to exchange all materials for Pearls.

The test area is created only once per server session. To remove it later, delete the `TestAreaService.Init()` call from `src/server/init.server.luau` and remove `src/server/Services/TestAreaService.luau`.

## Custom resource nodes

To add another resource node manually, create a Part in Workspace, add the CollectionService tag `HarvestNode`, and set these Attributes:

| Attribute | Type | Example |
|---|---|---|
| ResourceType | String | Coral / Algae / Shell |
| Remaining | Number | 100 |
| YieldPerHarvest | Number | 3 |
| InteractionMode | String | Prompt / Hold / Tool |

Set the Attributes before adding the tag so the prompt is created with the correct interaction mode.

## Reef Trader

The server automatically creates a temporary NPC named `ReefTrader` at world position (0, 0, -22). Walk to the counter and use the Talk prompt. The dialogue offers an all-materials exchange.

Prototype exchange values:
- Coral: 2 Pearls each.
- Algae: 4 Pearls each.
- Shell: 3 Pearls each.

The server verifies that the player is near the trader before selling. The exchange empties the backpack's material stacks and adds Pearls.

To move the trader, edit the positions in `src/server/Services/VendorService.luau`. To change values, edit `ResourceSellValues` in `src/shared/GameConfig.luau`.

## Backpack

The backpack starts with capacity 25 total items shared across all resource types. The HUD button opens the categorized backpack. Harvesting stops when the shared capacity is full.

## Test instructions

1. Run `git pull origin main` in the local project.
2. Keep `rojo serve` running and connect the Rojo plugin in Studio.
3. Start Play mode.
4. Find the labeled `FISH - TEST AREA` platform; the three resource blocks are already configured.
5. Collect each resource and open BACKPACK to verify the separate stacks.
6. Visit the nearby Reef Trader and use Talk.
7. Exchange all materials and verify that the stacks reset and Pearls increase.

## Prototype limitations

- Player inventory and Pearls are session-only and reset when the server closes. DataStore saving is not implemented yet.
- The NPC, test blocks and interface are temporary blockout assets; replace their appearance later without changing the service contracts.
- Selling is currently all-at-once; individual item selection and upgrades are future work.
- No quest tracker or collection missions are created by these systems.
