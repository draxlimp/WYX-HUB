# WYX HUB

Interface Luau independente, sem Highfield ou Rayfield. Tema grafite/azul royal, abertura transparente com logo vetorial e spinner. Projeto para Roblox Studio em uma experiência autorizada.

## Instalação
Use Rojo com `default.project.json` ou importe os módulos de `src` em StarterPlayerScripts. O LocalScript `Loader.client.lua` inicia a interface. `UI.lua` expõe componentes reutilizáveis; `Intro.lua` desenha a marca.

## Discord
O Rich Presence é opcional e roda em um aplicativo desktop separado. Veja `discord/README.md`. Não usa token pessoal.

A execução no Roblox Studio e no Discord deve ser validada no dispositivo local.

## Sapphire update

- 384 × 512 antialiased gradient logo via EditableImage, with native fallback if unavailable. Enable Mesh & Image APIs in experience security settings if needed.
- Translucent sapphire glass panel. Roblox BlurEffect is global; this project deliberately uses no global blur. The glass appearance does not actually blur the live scene.
- Movement now runs locally outside Studio as well; server authority can override changes. Use in experiences where you are authorized.
- Standalone: `dist/WYX_HUB.lua` can be pasted as a LocalScript. Use either the standalone or modular installation, not both.
