# Fish-

A submarine exploration and collection prototype built with Luau and Rojo.

## First playable foundation

The initial gameplay loop is being built in small, testable pieces:

1. Explore the reef.
2. Harvest reef materials from resource nodes.
3. Store materials up to the player's capacity.
4. Later, exchange materials for Pearls and use them for upgrades.

The first code milestone adds:
- Server-owned player resource, capacity, and Pearl attributes.
- Tagged harvest nodes with ProximityPrompts.
- A small HUD that displays the player's current resources and Pearls.

## Add a harvest node in Roblox Studio

1. Create a Part in Workspace and give it a visible reef/coral appearance.
2. Add the CollectionService tag `HarvestNode` to that Part.
3. Add these Attributes to the Part:
   - `ResourceType` (String): for example `Coral`.
   - `Remaining` (Number): for example `100`.
   - `YieldPerHarvest` (Number): for example `3`.
4. Start a Play test. Approach the Part and use its Collect prompt.

If no attributes are added, the node defaults to 100 remaining units and 3 units per harvest.

## Current prototype limitations

- Player progression is session-only; it is not saved between sessions yet.
- The first milestone does not include selling, upgrades, fish companions, combat, or the full underwater movement controller.
- Harvest rewards and player capacity are handled on the server. The client HUD only displays replicated attributes.

## Project layout

- `src/server`: authoritative gameplay systems.
- `src/server/Services`: server services for player progression and harvesting.
- `src/shared`: shared configuration and reusable modules.
- `src/client`: player-facing interface and client presentation.
