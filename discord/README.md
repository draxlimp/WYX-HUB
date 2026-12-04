# Rich Presence

1. Crie uma aplicação chamada **WYX HUB** no Discord Developer Portal e copie seu Application ID (não use token pessoal).
2. Abra o Discord desktop e permita a exibição de atividade.
3. Instale `python -m pip install -r discord/requirements.txt`.
4. Execute `python discord/presence.py --app-id SEU_ID --game "Nome do jogo" --place-id 123456` (substitua o ID do jogo; é opcional).

O nome do jogo é fornecido manualmente ao aplicativo auxiliar, pois LocalScripts do Roblox não possuem acesso ao IPC do Discord. O menu não afirma que o Discord está conectado. O GIF é uma URL externa; caso o cliente não o anime, use `--image` com a chave de uma imagem estática cadastrada no Developer Portal.

Pressione Ctrl+C para limpar a atividade. O aplicativo não usa token de usuário, não envia credenciais e não monitora outros processos.
