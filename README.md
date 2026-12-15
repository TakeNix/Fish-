# Fish-

A submarine exploration and collection prototype built with Luau and Rojo.

## Current playable systems

- Server-authoritative harvesting for Coral, Algae and Shell resources.
- A categorized backpack with a shared capacity.
- An automatically delivered ReefCollector tool for Tool-mode algae nodes.
- A Reef Trader NPC with a dialogue and a sell-all exchange for Pearls.
- A lightweight HUD and backpack window. This is temporary prototype UI and can be replaced later.

## Set up resource nodes in Roblox Studio

Create a Part in Workspace. Add the CollectionService tag `HarvestNode` and these Attributes:

| Attribute | Type | Example |
|---|---|---|
| ResourceType | String | Coral / Algae / Shell |
| Remaining | Number | 100 |
| YieldPerHarvest | Number | 3 |
| InteractionMode | String | Prompt / Hold / Tool |

- Coral: `Prompt` (quick interaction).
- Shell: `Hold` (hold the prompt).
- Algae: `Tool` (equip `ReefCollector`, then use the prompt).

The server checks the resource type, distance, equipped tool, remaining stock and backpack capacity.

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
4. Add three tagged Parts to Workspace with the attributes above, or use existing test nodes.
5. Collect coral, shells and algae; open BACKPACK to verify the separate stacks.
6. Visit the automatically spawned Reef Trader and use Talk.
7. Exchange all materials and verify that the stacks reset and Pearls increase.

## Prototype limitations

- Player inventory and Pearls are session-only and reset when the server closes. DataStore saving is not implemented yet.
- The NPC and interface are temporary blockout assets; replace their appearance later without changing the service contracts.
- Selling is currently all-at-once; individual item selection and upgrades are future work.
- No quest tracker or collection missions are created by these systems.
