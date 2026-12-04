# Rich Presence — Windows

1. Create an application named WYX HUB at https://discord.com/developers/applications.
2. Copy its Application ID from General Information. Never provide a user token.
3. Open Discord desktop and enable activity sharing.
4. Extract the ZIP and double-click start.bat. Python 3 is required; the batch installs the dependency.
5. Enter your Application ID and game name. The launcher saves settings in %APPDATA%/WYX HUB/presence.json and starts the activity. Subsequent runs offer to reuse or edit the saved values.
6. Keep the terminal open. Ctrl+C clears the presence.

The game name is manual because Roblox LocalScripts cannot reach Discord IPC. The existing hosted GIF is the default image; if Discord does not animate it, set a static asset key using the edit prompt. No user token or password is needed.
