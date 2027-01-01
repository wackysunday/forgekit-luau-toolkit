# ForgeKit

A starter toolkit for learning Roblox game development in Luau. Includes a small playable demo and reusable server-side modules.

**Status:** initial prototype (0.1.0). AI-assisted code, not a mature or audited framework. No Roblox Studio runtime test has been performed. Independent of Roblox Corporation.

## Systems

- Sprint and stamina with keyboard, gamepad and touch input.
- Session-only inventory and in-game coins; server-side balance and quantity checks.
- Shop: buy a healing potion using fictional coins, then use it in the HUD.
- Quest: talk to the guide, collect distinct crystals, return for a one-time reward.
- NPC-style dialogue via ProximityPrompt and client message display.
- Configurable HUD, stamina bar, and reusable widget helpers.

## Install manually (recommended for beginners)

1. Open a new Baseplate experience in Roblox Studio. Open Explorer from View.
2. In ReplicatedStorage, insert a Folder named **ForgeKit**.
3. Inside that folder insert ModuleScripts named **Config** and **Widgets**. Replace their contents with the corresponding files.
4. In ServerScriptService, create a Folder named **ForgeKitServer**. Insert ModuleScripts named **Inventory**, **Economy**, **Quest**, and **Sprint**; paste the matching files.
5. In ForgeKitServer, insert a regular Script called **Bootstrap**. Paste Bootstrap.server.lua.
6. Under StarterPlayer > StarterPlayerScripts, insert a LocalScript named **ForgeKitClient**. Paste ForgeKitClient.client.lua.
7. Press Play. Near the spawn point, the blue Guide, gold Potion Shop and green crystal blocks should appear.
8. Hold Left Shift (or gamepad L3 / on-screen Sprint) while moving; use E or the touch prompt near blocks. Talk to the Guide first.
9. Modify Config to tune prices, speed, stamina, target (recommended 1–8), and colors. Restart the play session after changes.

Alternatively, the supplied default.project.json maps the same source files for a Rojo workflow. Open a blank place before syncing. Do not sync into an existing project without a backup.

## Server API

- Inventory.Init(player), Count(player, id), Add(player, id, amount), Remove(player, id, amount), Cleanup(player)
- Economy.Init(player, startingCoins), Balance(player), Credit(player, amount), Spend(player, amount), Cleanup(player)
- Quest.Init(player, target), Start(player), Collect(player, crystalId), Claim(player, nonYieldingGrantReward), Cleanup(player)
- Sprint.Init(player, config), Request(player, enabled), Step(dt, config), Reset(player, config), Cleanup(player)

Bootstrap wires these systems together. Treat item IDs, prices, quest IDs and rewards as trusted server data. Do not accept them directly from clients. Keep Config values positive integers (see defaults) and do not use multiple movement systems that fight over Humanoid.WalkSpeed.

## Scope and limitations

Data resets when players leave. There is no persistence, marketplace/real money, anti-cheat framework, NPC model or production-grade game server. The guide is a sample interactive block, not a character model. Customize it with your own NPC and game assets. Test in Studio before using it in a live game.

See tests/MANUAL_TESTS.md for a playtest checklist and CONTRIBUTING.md for proposed contributions. MIT license.

## Website

[ForgeKit documentation and downloads](https://forgekit-luau-toolkit.peakedtulip7.chatgpt.site).
