# WYX HUB — Obsidian

Independent Luau UI for authorized Roblox experiences. No Rayfield or Highfield dependencies.

## Installation

Use Rojo with `default.project.json` or import `src` under StarterPlayerScripts and `server/WYXService.server.lua` under ServerScriptService. Alternatively, paste `dist/WYX_HUB.lua` into a LocalScript in StarterPlayerScripts and install the server script separately. Do not install both client variants.

## Interface

Six icon-only categories: Home, Aim (aim, trigger, hitbox), Visuals, Misc, Server and Settings. Black theme, animated particles, hover feedback, HSV wheel, HEX entry, live player roster and avatar inspector. Portuguese, English, Spanish and Simplified Chinese cover main navigation and controls; some technical strings remain untranslated. HD logo and icons use EditableImage when available, with a native fallback. Enable Mesh & Image APIs when needed.

## Server features and persistence

Install the server script in an experience you own or administer. The server permits movement, flight authorization and player teleport only for Studio, the user creator, or explicitly allowed developer UserIds. In group experiences, add the appropriate UserIds to the server allowlist. Local movement can still be overridden by game logic. Flight uses WASD, Space and Ctrl. Rejoin requests a normal teleport; New Server creates a reserved session, not a public server browser. TeleportService requires a published experience. The player friend marker is an internal WYX exclusion list, not a Roblox friend request.

Auto Save uses a per-user DataStore with a 6-second debounce and one retry. Publish the experience and enable Studio API access when testing. Without the server or DataStore access, settings are session-only. No persistence system can guarantee saves after abrupt disconnection or service failure.

## Discord for Windows

Extract the repository ZIP, open Discord desktop and run `start.bat`. Install Python 3 if it is missing. The launcher installs pypresence into a local virtual environment and asks for the Discord Application ID and game name. It stores only non-secret configuration in %APPDATA%/WYX HUB/presence.json. See discord/README.md.

Roblox and Windows/Discord end-to-end runtime tests are still required.
