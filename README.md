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

## Horizon interface update

The toolbar is horizontal, with monochrome curved icons, FPS and real connection status. Login is omitted. The original flame silhouette uses an antialiased 768 × 1024 EditableImage when supported; the native fallback can be less sharp. Roblox controls the image API permissions and memory budget.

**Training hitbox:** version 3 creates independent anchored, noncolliding, non-touching query volumes only for owner-tagged non-player targets. It never changes player character parts. Select Head or HumanoidRootPart, tag the matching NPC BasePart `WYXHitboxTarget`, and enable the Physical mode. The multiplier is 1–20x with a 64-stud per-axis size cap. The optional preview draws the actual generated volume. The server-side `ServerStorage.WYXTrainingContainsPoint` BindableFunction accepts a Vector3 and returns matching tagged target parts for the experience's own training hit detection. It does not automatically integrate with weapon scripts or third-party games.

**Modo local:** if WYXHubService does not exist in ReplicatedStorage, the menu still opens and local UI features work. Server-owned features require the installed Script in ServerScriptService; running a LocalScript or the desktop start.bat does not install code into someone else's server. DataStore initialization is now lazy so a DataStore failure does not prevent the service from being created.

The Roblox runtime has not been tested in this environment.

## Horizon Minimal

Reduced control rows to 38 px, compact toggles, thin sliders, subtler containers, smaller action buttons and tighter vertical spacing. All 20 configuration flags from the supplied `1.lua` are present in the menu. Existing extra categories and flags were retained. No Rayfield library imported. Training volumes require the updated server module; existing servers need to be republished/restarted. Runtime testing in Roblox is still required.

## Authorized movement update

Install the updated client AND `server/WYXService.server.lua` in your own experience, then publish/restart the server. The Misc tab now has NoClip and server-created LinearVelocity flight (WASD horizontal, Space up, Ctrl down, 10–100 studs/s). NoClip affects only the authorized user's own character, restoring original collision settings when disabled. Both modes require the server's developer authorization, stop on respawn/disconnection, and are intentionally not enabled automatically when loading settings. This does not bypass third-party game permissions. Roblox runtime testing is still required.
